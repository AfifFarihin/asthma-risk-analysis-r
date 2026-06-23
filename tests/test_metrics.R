source("R/metrics.R")

truth <- c(0L, 0L, 1L, 1L)
perfect <- c(0.05, 0.15, 0.85, 0.95)
reversed <- rev(perfect)

stopifnot(abs(roc_auc(truth, perfect) - 1) < 1e-12)
stopifnot(abs(roc_auc(truth, reversed) - 0) < 1e-12)

metrics <- binary_metrics(truth, perfect, 0.5)
stopifnot(metrics$accuracy == 1)
stopifnot(metrics$balanced_accuracy == 1)
stopifnot(metrics$sensitivity == 1)
stopifnot(metrics$specificity == 1)
stopifnot(metrics$brier_score < 0.03)

threshold <- select_threshold(truth, perfect)
stopifnot(threshold > 0.15, threshold <= 0.85)
