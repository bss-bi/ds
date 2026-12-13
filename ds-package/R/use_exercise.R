# Create a standalone Quarto exercise file without replacing student work.
use_exercise <- function(file = "exercise.qmd") {
  if (!is.character(file) || length(file) != 1L || is.na(file) ||
      !nzchar(file) || !grepl("\\.qmd$", file)) {
    stop("'file' must be a single filename ending in '.qmd'.", call. = FALSE)
  }

  destination <- path.expand(file)
  if (!dir.exists(dirname(destination))) {
    stop("The destination directory must already exist.", call. = FALSE)
  }
  if (file.exists(destination)) {
    stop(
      "'", destination, "' already exists. Choose another filename; ",
      "your work has not been overwritten.",
      call. = FALSE
    )
  }

  template <- system.file("templates", "exercise.qmd", package = "ds", mustWork = TRUE)
  if (!file.copy(template, destination, overwrite = FALSE)) {
    stop("Could not copy the template to '", destination, "'.", call. = FALSE)
  }

  destination <- normalizePath(destination, winslash = "/", mustWork = TRUE)
  message("Created '", destination, "'. Open it in RStudio and click Render.")
  invisible(destination)
}
