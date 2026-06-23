source("R/schema.R")
source("R/clean_data.R")

stopifnot(abs(repair_numeric("3.570_168") - 3.570168) < 1e-10)
stopifnot(is.na(clean_continuous("99", 0, 10)))
stopifnot(is.na(clean_category("0.25", c("0", "1"))))

raw <- read_asthma_data("data/raw/asthma_course_dataset.csv")
result <- clean_asthma_data(raw)
cleaned <- result$data

stopifnot(ncol(cleaned) == 27)
stopifnot(nrow(cleaned) == nrow(raw) - sum(duplicated(raw)))
stopifnot(sum(duplicated(cleaned)) == 0)
stopifnot(all(stats::na.omit(cleaned$diagnosis) %in% c(0L, 1L)))

for (field in ASTHMA_CONTINUOUS_RANGES$field) {
  rule <- ASTHMA_CONTINUOUS_RANGES[ASTHMA_CONTINUOUS_RANGES$field == field, ]
  values <- stats::na.omit(cleaned[[field]])
  stopifnot(all(values >= rule$minimum), all(values <= rule$maximum))
}

for (field in setdiff(names(ASTHMA_CATEGORY_LEVELS), "diagnosis")) {
  stopifnot(identical(levels(cleaned[[field]]), ASTHMA_CATEGORY_LABELS[[field]]))
}

stopifnot(result$summary$valid_outcome_rows > 1000)
stopifnot(any(result$audit$repaired_format > 0))
stopifnot(any(result$audit$invalid_domain > 0))
