# Loaded automatically by testthat before the tests: source all R/ files.
for (f in list.files(test_path("../../R"), pattern = "\\.R$", full.names = TRUE)) source(f)
root <- function(...) test_path("../..", ...)
