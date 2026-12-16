#' Convert column names to snake case
#'
#' Splits camel case and acronyms at word boundaries, replaces runs of
#' punctuation or spaces with underscores, and lowercases the names.
#'
#' @param data A data frame or tibble.
#' @return `data` with renamed columns. The values and column order are preserved.
#' @export
#' @examples
#' data <- data.frame("Product Cost" = 12, listedWomen = 3, check.names = FALSE)
#' snake_case_columns(data)
snake_case_columns <- function(data) {
  column_names <- names(data) |>
    stringr::str_replace_all("([A-Z]+)([A-Z][a-z])", "\\1_\\2") |>
    stringr::str_replace_all("([a-z0-9])([A-Z])", "\\1_\\2") |>
    stringr::str_replace_all("[^A-Za-z0-9]+", "_") |>
    stringr::str_to_lower() |>
    stringr::str_remove_all("^_|_$")
  names(data) <- column_names
  data
}
