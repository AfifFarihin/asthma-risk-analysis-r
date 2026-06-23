make_stratified_split <- function(data, train_fraction = 0.75, seed = 2026) {
  model_data <- data[!is.na(data$diagnosis), , drop = FALSE]
  set.seed(seed)
  train_indices <- unlist(lapply(split(seq_len(nrow(model_data)), model_data$diagnosis), function(index) {
    sample(index, size = floor(length(index) * train_fraction), replace = FALSE)
  }))
  list(
    train = model_data[train_indices, , drop = FALSE],
    test = model_data[-train_indices, , drop = FALSE]
  )
}

fit_preprocessor <- function(data, predictors) {
  continuous <- intersect(predictors, ASTHMA_CONTINUOUS_RANGES$field)
  categorical <- setdiff(predictors, continuous)
  prep <- list(
    predictors = predictors,
    continuous = continuous,
    categorical = categorical,
    medians = list(),
    centers = list(),
    scales = list(),
    modes = list(),
    factor_levels = list(),
    missing_indicators = list()
  )

  for (field in continuous) {
    median_value <- stats::median(data[[field]], na.rm = TRUE)
    imputed <- data[[field]]
    imputed[is.na(imputed)] <- median_value
    scale_value <- stats::sd(imputed)
    if (is.na(scale_value) || scale_value == 0) scale_value <- 1
    prep$medians[[field]] <- median_value
    prep$centers[[field]] <- mean(imputed)
    prep$scales[[field]] <- scale_value
    prep$missing_indicators[[field]] <- any(is.na(data[[field]]))
  }

  for (field in categorical) {
    prep$modes[[field]] <- mode_value(data[[field]])
    prep$factor_levels[[field]] <- levels(data[[field]])
    prep$missing_indicators[[field]] <- any(is.na(data[[field]]))
  }

  prep
}

apply_preprocessor <- function(data, prep) {
  output <- data.frame(diagnosis = data$diagnosis)

  for (field in prep$predictors) {
    missing <- is.na(data[[field]])
    if (isTRUE(prep$missing_indicators[[field]])) {
      output[[paste0(field, "_missing")]] <- as.integer(missing)
    }

    if (field %in% prep$continuous) {
      value <- data[[field]]
      value[missing] <- prep$medians[[field]]
      output[[field]] <- (value - prep$centers[[field]]) / prep$scales[[field]]
    } else {
      value <- as.character(data[[field]])
      value[missing] <- prep$modes[[field]]
      output[[field]] <- factor(value, levels = prep$factor_levels[[field]])
    }
  }

  output
}

fit_model_specification <- function(train, test, predictors, model_name) {
  prep <- fit_preprocessor(train, predictors)
  train_ready <- apply_preprocessor(train, prep)
  test_ready <- apply_preprocessor(test, prep)
  model <- stats::glm(
    diagnosis ~ ., data = train_ready, family = stats::binomial(),
    na.action = stats::na.fail
  )
  train_probability <- stats::predict(model, newdata = train_ready, type = "response")
  threshold <- select_threshold(train_ready$diagnosis, train_probability)
  test_probability <- stats::predict(model, newdata = test_ready, type = "response")
  metrics <- binary_metrics(test_ready$diagnosis, test_probability, threshold)
  metrics$model <- model_name

  list(
    name = model_name,
    model = model,
    preprocessor = prep,
    threshold = threshold,
    metrics = metrics,
    truth = test_ready$diagnosis,
    probability = test_probability
  )
}

coefficient_table <- function(model_result) {
  coefficients <- stats::coef(model_result$model)
  standard_errors <- sqrt(diag(stats::vcov(model_result$model)))
  z_value <- coefficients / standard_errors
  p_value <- 2 * stats::pnorm(abs(z_value), lower.tail = FALSE)
  data.frame(
    model = model_result$name,
    term = names(coefficients),
    estimate = unname(coefficients),
    standard_error = unname(standard_errors),
    odds_ratio = exp(unname(coefficients)),
    confidence_low = exp(unname(coefficients - 1.96 * standard_errors)),
    confidence_high = exp(unname(coefficients + 1.96 * standard_errors)),
    p_value = unname(p_value),
    stringsAsFactors = FALSE
  )
}

run_model_comparison <- function(cleaned_data, seed = 2026) {
  split <- make_stratified_split(cleaned_data, seed = seed)
  risk <- fit_model_specification(
    split$train, split$test, ASTHMA_RISK_PREDICTORS, "Risk factors only"
  )
  symptom <- fit_model_specification(
    split$train, split$test,
    c(ASTHMA_RISK_PREDICTORS, ASTHMA_SYMPTOM_PREDICTORS),
    "Risk factors + symptoms"
  )

  prevalence <- mean(split$train$diagnosis)
  baseline_probability <- rep(prevalence, nrow(split$test))
  baseline_metrics <- binary_metrics(split$test$diagnosis, baseline_probability, 0.5)
  baseline_metrics$model <- "Prevalence baseline"

  predictions <- dplyr::bind_rows(
    data.frame(
      model = risk$name, truth = risk$truth, probability = risk$probability
    ),
    data.frame(
      model = symptom$name, truth = symptom$truth, probability = symptom$probability
    )
  )

  list(
    split = split,
    risk = risk,
    symptom = symptom,
    metrics = dplyr::bind_rows(baseline_metrics, risk$metrics, symptom$metrics),
    coefficients = dplyr::bind_rows(
      coefficient_table(risk), coefficient_table(symptom)
    ),
    predictions = predictions,
    roc = dplyr::bind_rows(
      roc_points(risk$truth, risk$probability, risk$name),
      roc_points(symptom$truth, symptom$probability, symptom$name)
    )
  )
}
