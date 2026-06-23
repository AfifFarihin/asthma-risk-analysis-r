safe_ratio <- function(numerator, denominator) {
  if (denominator == 0) NA_real_ else numerator / denominator
}

roc_auc <- function(truth, probability) {
  keep <- !is.na(truth) & !is.na(probability)
  truth <- truth[keep]
  probability <- probability[keep]
  positives <- sum(truth == 1)
  negatives <- sum(truth == 0)
  if (positives == 0 || negatives == 0) return(NA_real_)
  ranks <- rank(probability, ties.method = "average")
  (sum(ranks[truth == 1]) - positives * (positives + 1) / 2) /
    (positives * negatives)
}

binary_metrics <- function(truth, probability, threshold = 0.5) {
  prediction <- ifelse(probability >= threshold, 1L, 0L)
  tp <- sum(prediction == 1 & truth == 1)
  tn <- sum(prediction == 0 & truth == 0)
  fp <- sum(prediction == 1 & truth == 0)
  fn <- sum(prediction == 0 & truth == 1)
  sensitivity <- safe_ratio(tp, tp + fn)
  specificity <- safe_ratio(tn, tn + fp)
  precision <- safe_ratio(tp, tp + fp)
  recall <- sensitivity

  data.frame(
    threshold = threshold,
    accuracy = safe_ratio(tp + tn, length(truth)),
    balanced_accuracy = mean(c(sensitivity, specificity), na.rm = TRUE),
    sensitivity = sensitivity,
    specificity = specificity,
    precision = precision,
    f1 = safe_ratio(2 * precision * recall, precision + recall),
    roc_auc = roc_auc(truth, probability),
    brier_score = mean((probability - truth)^2),
    true_positive = tp,
    true_negative = tn,
    false_positive = fp,
    false_negative = fn,
    stringsAsFactors = FALSE
  )
}

select_threshold <- function(truth, probability) {
  candidates <- unique(as.numeric(stats::quantile(
    probability, probs = seq(0.02, 0.98, by = 0.01), na.rm = TRUE
  )))
  scores <- vapply(candidates, function(threshold) {
    binary_metrics(truth, probability, threshold)$balanced_accuracy
  }, numeric(1))
  candidates[[which.max(scores)]]
}

roc_points <- function(truth, probability, model_name) {
  thresholds <- sort(unique(c(Inf, probability, -Inf)), decreasing = TRUE)
  if (length(thresholds) > 500) {
    thresholds <- unique(as.numeric(stats::quantile(
      probability, probs = seq(0, 1, length.out = 500), na.rm = TRUE
    )))
    thresholds <- sort(c(Inf, thresholds, -Inf), decreasing = TRUE)
  }
  points <- lapply(thresholds, function(threshold) {
    predicted <- ifelse(probability >= threshold, 1L, 0L)
    data.frame(
      false_positive_rate = safe_ratio(
        sum(predicted == 1 & truth == 0), sum(truth == 0)
      ),
      true_positive_rate = safe_ratio(
        sum(predicted == 1 & truth == 1), sum(truth == 1)
      )
    )
  })
  result <- dplyr::bind_rows(points)
  result$model <- model_name
  result
}
