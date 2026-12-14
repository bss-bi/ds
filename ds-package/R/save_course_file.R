#' Save a course template in a project folder
#'
#' @param template Path to the template to copy.
#' @param path Existing project directory.
#' @param folder Name of the destination folder within the project.
#' @param filename Name of the file to create.
#' @param replacement Description of the replacement shown in the overwrite prompt.
#' @return The absolute output path, or `NULL` if the existing file was kept,
#'   invisibly.
#' @noRd
save_course_file <- function(template, path, folder, filename, replacement) {
  if (!is.character(path) || length(path) != 1L || is.na(path) ||
      !dir.exists(path.expand(path))) {
    stop("'path' must be an existing directory.", call. = FALSE)
  }

  destination_dir <- file.path(path.expand(path), folder)
  if (!dir.exists(destination_dir)) {
    dir.create(destination_dir, showWarnings = FALSE)
    if (!dir.exists(destination_dir)) {
      stop("Could not create '", destination_dir, "'.", call. = FALSE)
    }
  }

  destination <- file.path(destination_dir, filename)
  if (dir.exists(destination)) {
    stop("'", destination, "' is a directory.", call. = FALSE)
  }
  overwrite <- file.exists(destination)
  if (overwrite) {
    prompt <- paste0("Replace '", destination, "' with ", replacement, "?")
    if (!interactive() || !isTRUE(utils::askYesNo(prompt, default = FALSE))) {
      message("Kept existing file '", destination, "'.")
      return(invisible(NULL))
    }
  }

  if (!file.copy(template, destination, overwrite = overwrite)) {
    stop("Could not write '", destination, "'.", call. = FALSE)
  }

  destination <- normalizePath(destination, winslash = "/", mustWork = TRUE)
  message(if (overwrite) "Updated '" else "Created '", destination, "'.")
  invisible(destination)
}
