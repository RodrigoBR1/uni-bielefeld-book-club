# Run all tests of the pipeline:  Rscript tests/run-tests.R
testthat::test_dir("tests/testthat", stop_on_failure = TRUE)
