test_files <- sort(list.files("tests", pattern = "^test_.*\\.R$", full.names = TRUE))
if (length(test_files) == 0) stop("No test files found.", call. = FALSE)

for (test_file in test_files) {
  message("Running ", test_file)
  source(test_file, local = new.env(parent = globalenv()))
}

message("All ", length(test_files), " test files passed.")
