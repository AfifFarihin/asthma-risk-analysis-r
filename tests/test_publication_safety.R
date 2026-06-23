source("R/schema.R")
source("R/clean_data.R")

headers <- names(read_asthma_data("data/raw/asthma_course_dataset.csv"))
stopifnot(!any(tolower(headers) %in% c(
  "patient_id", "patientid", "doctor_in_charge", "doctorincharge",
  "name", "email", "phone", "address", "date_of_birth"
)))

all_files <- list.files(
  ".", recursive = TRUE, full.names = TRUE, all.files = TRUE,
  include.dirs = FALSE
)
text_files <- all_files[
  grepl("(\\.R|\\.Rmd|\\.md|\\.html|\\.ya?ml|Dockerfile|\\.gitignore)$", all_files) &
    !grepl("test_publication_safety\\.R$", all_files) &
    !grepl("(^|[/\\\\])\\.git([/\\\\]|$)", all_files)
]

patterns <- c(
  student_id = "TP[0-9]{6}",
  local_windows_path = "[A-Za-z]:\\\\Users\\\\",
  github_token = "gh[pousr]_[A-Za-z0-9]{20,}",
  aws_key = "AKIA[0-9A-Z]{16}"
)

for (file in text_files) {
  content <- paste(readLines(file, warn = FALSE, encoding = "UTF-8"), collapse = "\n")
  for (name in names(patterns)) {
    if (grepl(patterns[[name]], content, perl = TRUE)) {
      stop("Publication safety pattern '", name, "' found in ", file, call. = FALSE)
    }
  }
}
