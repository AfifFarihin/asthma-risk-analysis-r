repair_numeric <- function(x) {
  normalized <- gsub("_", "", as.character(x), fixed = TRUE)
  suppressWarnings(as.numeric(normalized))
}

clean_continuous <- function(x, minimum, maximum) {
  parsed <- repair_numeric(x)
  parsed[!is.na(parsed) & (parsed < minimum | parsed > maximum)] <- NA_real_
  parsed
}

clean_category <- function(x, allowed, labels = allowed) {
  value <- trimws(as.character(x))
  value[is.na(x) | !(value %in% allowed)] <- NA_character_
  factor(value, levels = allowed, labels = labels)
}

mode_value <- function(x) {
  values <- as.character(x[!is.na(x)])
  if (length(values) == 0) {
    stop("Cannot calculate a mode for an entirely missing field.", call. = FALSE)
  }
  counts <- table(values)
  names(counts)[which.max(counts)]
}

read_asthma_data <- function(path) {
  raw <- readr::read_csv(
    path,
    col_types = readr::cols(.default = readr::col_character()),
    na = c("", "NA"),
    trim_ws = TRUE,
    show_col_types = FALSE,
    progress = FALSE
  )
  assert_asthma_schema(names(raw))
  names(raw) <- ASTHMA_CLEAN_COLUMNS
  raw
}

audit_data_quality <- function(raw) {
  rows <- vector("list", length(ASTHMA_CLEAN_COLUMNS))

  for (i in seq_along(ASTHMA_CLEAN_COLUMNS)) {
    field <- ASTHMA_CLEAN_COLUMNS[[i]]
    x <- raw[[field]]
    missing_input <- sum(is.na(x))
    repaired_format <- 0L
    malformed <- 0L
    invalid_domain <- 0L

    if (field %in% ASTHMA_CONTINUOUS_RANGES$field) {
      rule <- ASTHMA_CONTINUOUS_RANGES[ASTHMA_CONTINUOUS_RANGES$field == field, ]
      parsed <- repair_numeric(x)
      repaired_format <- sum(grepl("_", x, fixed = TRUE), na.rm = TRUE)
      malformed <- sum(!is.na(x) & is.na(parsed))
      invalid_domain <- sum(
        !is.na(parsed) & (parsed < rule$minimum | parsed > rule$maximum)
      )
    } else {
      allowed <- ASTHMA_CATEGORY_LEVELS[[field]]
      invalid_domain <- sum(!is.na(x) & !(trimws(as.character(x)) %in% allowed))
    }

    issue_rows <- missing_input + malformed + invalid_domain
    rows[[i]] <- data.frame(
      field = field,
      missing_input = missing_input,
      repaired_format = repaired_format,
      malformed = malformed,
      invalid_domain = invalid_domain,
      issue_rows = issue_rows,
      issue_rate = issue_rows / nrow(raw),
      stringsAsFactors = FALSE
    )
  }

  dplyr::bind_rows(rows)
}

clean_asthma_data <- function(raw) {
  audit <- audit_data_quality(raw)
  duplicate_rows <- duplicated(raw)
  deduplicated <- raw[!duplicate_rows, , drop = FALSE]
  cleaned <- deduplicated

  for (field in ASTHMA_CONTINUOUS_RANGES$field) {
    rule <- ASTHMA_CONTINUOUS_RANGES[ASTHMA_CONTINUOUS_RANGES$field == field, ]
    cleaned[[field]] <- clean_continuous(
      deduplicated[[field]], rule$minimum, rule$maximum
    )
  }

  for (field in names(ASTHMA_CATEGORY_LEVELS)) {
    if (field == "diagnosis") {
      factor_value <- clean_category(
        deduplicated[[field]], ASTHMA_CATEGORY_LEVELS[[field]]
      )
      cleaned[[field]] <- as.integer(as.character(factor_value))
    } else {
      cleaned[[field]] <- clean_category(
        deduplicated[[field]],
        ASTHMA_CATEGORY_LEVELS[[field]],
        ASTHMA_CATEGORY_LABELS[[field]]
      )
    }
  }

  summary <- data.frame(
    raw_rows = nrow(raw),
    duplicate_rows_removed = sum(duplicate_rows),
    cleaned_rows = nrow(cleaned),
    valid_outcome_rows = sum(!is.na(cleaned$diagnosis)),
    positive_outcomes = sum(cleaned$diagnosis == 1, na.rm = TRUE),
    negative_outcomes = sum(cleaned$diagnosis == 0, na.rm = TRUE),
    positive_rate = mean(cleaned$diagnosis == 1, na.rm = TRUE),
    stringsAsFactors = FALSE
  )

  list(data = cleaned, audit = audit, summary = summary)
}
