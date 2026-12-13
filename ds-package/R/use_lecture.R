# Copy a bundled lecture template into the student's project.
use_lecture <- function(lecture, path = ".") {
  if (!is.numeric(lecture) || length(lecture) != 1L ||
      !is.finite(lecture) || lecture < 1 || lecture != floor(lecture)) {
    stop("'lecture' must be a single positive whole number.", call. = FALSE)
  }
  if (!is.character(path) || length(path) != 1L || is.na(path) ||
      !dir.exists(path.expand(path))) {
    stop("'path' must be an existing directory.", call. = FALSE)
  }

  filename <- sprintf("%02.0f-template.qmd", lecture)
  template <- system.file("lectures", filename, package = "ds")
  if (!nzchar(template)) {
    stop(
      "No template is bundled for lecture ", lecture,
      ". Update the course package or check the lecture's download link.",
      call. = FALSE
    )
  }

  destination <- file.path(path.expand(path), filename)
  if (file.exists(destination)) {
    stop(
      "'", destination, "' already exists. Move or rename it first; ",
      "your work has not been overwritten.",
      call. = FALSE
    )
  }
  if (!file.copy(template, destination, overwrite = FALSE)) {
    stop("Could not copy the template to '", destination, "'.", call. = FALSE)
  }

  destination <- normalizePath(destination, winslash = "/", mustWork = TRUE)
  message("Created '", destination, "'. Open it in RStudio to get started.")
  invisible(destination)
}
