# Small general helpers.

# `a %||% b`: a, or b when a is NULL (base R has it only from R 4.4).
`%||%` <- function(a, b) if (is.null(a)) b else a
