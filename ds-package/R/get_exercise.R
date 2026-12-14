#' Create a numbered Quarto exercise file
#'
#' Copies the bundled Quarto exercise template into the project's `exercises`
#' folder, creating the folder if needed.
#'
#' @param number The exercise number as a string, such as `"3.4.6"`. Defaults
#'   to an empty string.
#' @details
#' `get_exercise("3.4.6")` saves `exercises/ex-3-4-6.qmd` with the title
#' "Exercise 3.4.6 - Title". With no number, it saves `exercises/ex-n-n-n.qmd`
#' with the title "Exercise n.n.n - Title".
#' In the R Console, the function asks before replacing an existing file.
#' Non-interactive runs keep existing files.
#' @return The absolute path of the saved file, or `NULL` if an existing file
#'   was kept, invisibly.
#' @seealso [get_lecture()]
#' @export
#' @examples
#' local({
#'   project <- tempfile("exercise-project-")
#'   dir.create(project)
#'   previous_dir <- setwd(project)
#'   on.exit({
#'     setwd(previous_dir)
#'     unlink(project, recursive = TRUE)
#'   })
#'   get_exercise("3.4.6")
#' })
get_exercise <- function(number = "") {
  if (!is.character(number) || length(number) != 1L || is.na(number) ||
      (nzchar(number) && !grepl("^[0-9]+(\\.[0-9]+)*$", number))) {
    stop("'number' must be empty or a dotted string such as '3.4.6'.", call. = FALSE)
  }

  filename_number <- if (nzchar(number)) number else "n.n.n"
  filename <- paste0("ex-", chartr(".", "-", filename_number), ".qmd")
  template <- system.file("templates", "exercise.qmd", package = "ds", mustWork = TRUE)
  if (nzchar(number)) {
    content <- readLines(template, encoding = "UTF-8")
    content <- sub('^title: "Exercise n[.]n[.]n - Title"$',
                   paste0('title: "Exercise ', number, ' - Title"'), content)
    template <- tempfile(fileext = ".qmd")
    on.exit(unlink(template), add = TRUE)
    writeLines(enc2utf8(content), template, useBytes = TRUE)
  }

  save_course_file(template, ".", "exercises", filename, "the exercise template")
}
