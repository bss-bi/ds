#' Create a Quarto lecture file
#'
#' Creates a Quarto file from the bundled lecture template when available, or
#' a blank starter otherwise.
#'
#' @param lecture A single positive whole number identifying the lecture.
#' @param path An existing project directory. Defaults to the current working
#'   directory.
#' @details
#' Lecture 1 is saved as `lectures/01.qmd` and lecture 12 as
#' `lectures/12.qmd`. The function creates the `lectures` folder if needed.
#' In the R Console, the function asks before replacing an existing file.
#' Non-interactive runs keep existing files.
#' @return The absolute path of the saved file, or `NULL` if an existing file
#'   was kept, invisibly.
#' @seealso [get_exercise()]
#' @export
#' @examples
#' lecture_dir <- tempfile("lecture-")
#' dir.create(lecture_dir)
#' get_lecture(1, path = lecture_dir)
#' unlink(lecture_dir, recursive = TRUE)
get_lecture <- function(lecture, path = ".") {
  if (!is.numeric(lecture) || length(lecture) != 1L ||
      !is.finite(lecture) || lecture < 1 || lecture != floor(lecture)) {
    stop("'lecture' must be a single positive whole number.", call. = FALSE)
  }
  number <- sprintf("%02.0f", lecture)
  template <- system.file("lectures", paste0(number, "-template.qmd"), package = "ds")
  replacement <- "the lecture template"
  if (!nzchar(template)) {
    template <- tempfile(fileext = ".qmd")
    on.exit(unlink(template), add = TRUE)
    writeLines(
      c("---", sprintf('title: "Lecture %s"', number), 'author: "Your name"',
        "format: html", "---", ""),
      template
    )
    replacement <- "a blank lecture starter"
  }
  result <- save_course_file(template, path, "lectures", paste0(number, ".qmd"), replacement)
  if (!is.null(result) && replacement == "a blank lecture starter") {
    message("No bundled template for lecture ", number, ". Used a blank starter.")
  }
  invisible(result)
}
