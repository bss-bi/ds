#' Data Science course data and templates
#'
#' Course datasets and Quarto templates for the Aarhus BSS Data Science course.
#' Use [get_lecture()] for a lecture file or [get_exercise()] for an exercise
#' file.
#'
#' @details
#' The data files live in the installed package's `extdata` folder. Locate a
#' file with [system.file()] and read it with [readr::read_csv()] or
#' [readxl::read_excel()]. See [companies] for a CSV example and [datasets]
#' for the workbook. Use `help(package = "ds")` to browse the available topics.
#'
#' The installed `DATA-SOURCES.md` lists the origins and preparation of the
#' bundled files.
#' @aliases ds
#' @keywords internal
"_PACKAGE"
