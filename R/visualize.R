portfolio_theme <- function() {
  ggplot2::theme_minimal(base_size = 12) +
    ggplot2::theme(
      plot.title = ggplot2::element_text(face = "bold", color = "#17324d"),
      plot.subtitle = ggplot2::element_text(color = "#4b6278"),
      panel.grid.minor = ggplot2::element_blank(),
      legend.position = "bottom"
    )
}

plot_data_quality <- function(audit) {
  data <- audit |>
    dplyr::arrange(issue_rate) |>
    dplyr::mutate(field = factor(field, levels = field))
  ggplot2::ggplot(data, ggplot2::aes(x = issue_rate, y = field)) +
    ggplot2::geom_col(fill = "#d95f59") +
    ggplot2::scale_x_continuous(labels = scales::percent_format(accuracy = 1)) +
    ggplot2::labs(
      title = "Input quality issues vary sharply by field",
      subtitle = "Missing, malformed, or domain-invalid values before cleaning",
      x = "Rows requiring a cleaning decision", y = NULL
    ) +
    portfolio_theme()
}

plot_outcome_prevalence <- function(cleaned_data) {
  data <- cleaned_data |>
    dplyr::filter(!is.na(diagnosis)) |>
    dplyr::count(diagnosis) |>
    dplyr::mutate(
      diagnosis = factor(diagnosis, levels = c(0, 1), labels = c("No asthma", "Asthma")),
      rate = n / sum(n)
    )
  ggplot2::ggplot(data, ggplot2::aes(x = diagnosis, y = rate, fill = diagnosis)) +
    ggplot2::geom_col(width = 0.65, show.legend = FALSE) +
    ggplot2::geom_text(
      ggplot2::aes(label = scales::percent(rate, accuracy = 0.1)),
      vjust = -0.45, fontface = "bold"
    ) +
    ggplot2::scale_fill_manual(values = c("#4c78a8", "#e45756")) +
    ggplot2::scale_y_continuous(
      labels = scales::percent_format(), limits = c(0, max(data$rate) * 1.12)
    ) +
    ggplot2::labs(
      title = "The valid outcome records are strongly imbalanced",
      subtitle = "Accuracy alone would therefore be misleading",
      x = NULL, y = "Share of valid diagnoses"
    ) +
    portfolio_theme()
}

plot_model_comparison <- function(metrics) {
  data <- metrics |>
    dplyr::select(model, balanced_accuracy, sensitivity, specificity, roc_auc) |>
    tidyr::pivot_longer(-model, names_to = "metric", values_to = "value") |>
    dplyr::mutate(
      model = factor(
        model,
        levels = c("Prevalence baseline", "Risk factors only", "Risk factors + symptoms")
      ),
      metric = factor(
        metric,
        levels = c("balanced_accuracy", "roc_auc", "sensitivity", "specificity"),
        labels = c("Balanced accuracy", "ROC AUC", "Sensitivity", "Specificity")
      )
    )
  ggplot2::ggplot(data, ggplot2::aes(x = metric, y = value, fill = model)) +
    ggplot2::geom_col(position = ggplot2::position_dodge(width = 0.75), width = 0.68) +
    ggplot2::scale_y_continuous(labels = scales::percent_format(), limits = c(0, 1)) +
    ggplot2::scale_fill_manual(values = c("#a0a7ad", "#f28e2b", "#4c78a8")) +
    ggplot2::labs(
      title = "Held-out model performance",
      subtitle = "Thresholds were selected on training data using balanced accuracy",
      x = NULL, y = "Score", fill = NULL
    ) +
    portfolio_theme()
}

plot_roc_curves <- function(roc_data, metrics) {
  labels <- metrics |>
    dplyr::filter(model != "Prevalence baseline") |>
    dplyr::mutate(model = factor(
      model, levels = c("Risk factors only", "Risk factors + symptoms")
    )) |>
    dplyr::arrange(model) |>
    dplyr::transmute(model, label = paste0(model, " (AUC ", sprintf("%.3f", roc_auc), ")"))
  data <- dplyr::left_join(roc_data, labels, by = "model") |>
    dplyr::mutate(label = factor(label, levels = labels$label))
  ggplot2::ggplot(
    data,
    ggplot2::aes(x = false_positive_rate, y = true_positive_rate, color = label)
  ) +
    ggplot2::geom_abline(slope = 1, intercept = 0, linetype = "dashed", color = "#9aa0a6") +
    ggplot2::geom_line(linewidth = 1) +
    ggplot2::coord_equal() +
    ggplot2::scale_color_manual(values = c("#f28e2b", "#4c78a8")) +
    ggplot2::labs(
      title = "Receiver operating characteristic curves",
      x = "False-positive rate", y = "True-positive rate", color = NULL
    ) +
    portfolio_theme()
}

plot_calibration <- function(predictions) {
  data <- predictions |>
    dplyr::mutate(model = factor(
      model, levels = c("Risk factors only", "Risk factors + symptoms")
    )) |>
    dplyr::group_by(model) |>
    dplyr::mutate(bin = dplyr::ntile(probability, 10)) |>
    dplyr::group_by(model, bin) |>
    dplyr::summarise(
      predicted = mean(probability), observed = mean(truth), n = dplyr::n(),
      .groups = "drop"
    )
  ggplot2::ggplot(data, ggplot2::aes(x = predicted, y = observed, color = model)) +
    ggplot2::geom_abline(slope = 1, intercept = 0, linetype = "dashed", color = "#9aa0a6") +
    ggplot2::geom_line(linewidth = 0.9) +
    ggplot2::geom_point(size = 3, alpha = 0.85) +
    ggplot2::coord_equal(xlim = c(0, 1), ylim = c(0, 1)) +
    ggplot2::scale_color_manual(values = c("#f28e2b", "#4c78a8")) +
    ggplot2::labs(
      title = "Calibration on held-out data",
      subtitle = "Each point summarizes one probability decile",
      x = "Mean predicted probability", y = "Observed asthma rate",
      color = NULL
    ) +
    portfolio_theme()
}
