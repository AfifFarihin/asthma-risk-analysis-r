source("R/schema.R")
source("R/clean_data.R")
source("R/metrics.R")
source("R/model.R")
source("R/visualize.R")

args <- commandArgs(trailingOnly = TRUE)
render_report <- !("--skip-report" %in% args)

directories <- c(
  "data/processed", "outputs/figures", "outputs/metrics", "outputs/report"
)
invisible(lapply(directories, dir.create, recursive = TRUE, showWarnings = FALSE))

input_path <- "data/raw/asthma_course_dataset.csv"
if (!file.exists(input_path)) {
  stop("Raw dataset not found at ", input_path, call. = FALSE)
}

message("Reading and validating the course dataset...")
raw <- read_asthma_data(input_path)
cleaned <- clean_asthma_data(raw)

readr::write_csv(cleaned$data, "data/processed/asthma_clean.csv", na = "")
readr::write_csv(cleaned$audit, "outputs/metrics/data_quality_audit.csv")
readr::write_csv(cleaned$summary, "outputs/metrics/dataset_summary.csv")

message("Training and evaluating logistic models...")
model_results <- run_model_comparison(cleaned$data)
model_metrics <- model_results$metrics |>
  dplyr::select(
    model, threshold, accuracy, balanced_accuracy, sensitivity, specificity,
    precision, f1, roc_auc, brier_score,
    true_positive, true_negative, false_positive, false_negative
  )

readr::write_csv(model_metrics, "outputs/metrics/model_comparison.csv")
readr::write_csv(model_results$coefficients, "outputs/metrics/model_coefficients.csv")
readr::write_csv(model_results$predictions, "outputs/metrics/test_predictions.csv")

figures <- list(
  "data-quality.png" = plot_data_quality(cleaned$audit),
  "outcome-prevalence.png" = plot_outcome_prevalence(cleaned$data),
  "model-comparison.png" = plot_model_comparison(model_metrics),
  "roc-curves.png" = plot_roc_curves(model_results$roc, model_metrics),
  "calibration.png" = plot_calibration(model_results$predictions)
)

for (filename in names(figures)) {
  ggplot2::ggsave(
    filename = file.path("outputs/figures", filename),
    plot = figures[[filename]], width = 9, height = 5.5, dpi = 160,
    bg = "white"
  )
}

if (render_report) {
  message("Rendering the recruiter-facing HTML report...")
  rmarkdown::render(
    input = "analysis/report.Rmd",
    output_file = "asthma-analysis.html",
    output_dir = normalizePath("outputs/report", mustWork = FALSE),
    knit_root_dir = normalizePath(".", mustWork = TRUE),
    quiet = TRUE,
    envir = new.env(parent = globalenv())
  )
}

best <- model_metrics[which.max(model_metrics$balanced_accuracy), ]
message(
  sprintf(
    "Complete: %s achieved %.3f ROC AUC and %.3f balanced accuracy on held-out data.",
    best$model, best$roc_auc, best$balanced_accuracy
  )
)
