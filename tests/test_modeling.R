source("R/schema.R")
source("R/clean_data.R")
source("R/metrics.R")
source("R/model.R")

cleaned <- clean_asthma_data(
  read_asthma_data("data/raw/asthma_course_dataset.csv")
)$data
results <- run_model_comparison(cleaned, seed = 2026)

stopifnot(nrow(results$metrics) == 3)
stopifnot(all(results$metrics$roc_auc >= 0 & results$metrics$roc_auc <= 1))
stopifnot(all(results$metrics$balanced_accuracy >= 0 & results$metrics$balanced_accuracy <= 1))
stopifnot(nrow(results$split$train) + nrow(results$split$test) == sum(!is.na(cleaned$diagnosis)))
stopifnot(isTRUE(results$risk$model$converged))
stopifnot(isTRUE(results$symptom$model$converged))
stopifnot(all(is.finite(results$risk$probability)))
stopifnot(all(is.finite(results$symptom$probability)))
