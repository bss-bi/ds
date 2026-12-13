# Quarto hooks: stage downloads for link checking, then publish the same files.
book_dir <- Sys.getenv("QUARTO_PROJECT_DIR", unset = "book")
book_dir <- normalizePath(book_dir, winslash = "/", mustWork = TRUE)
output_dir <- Sys.getenv("QUARTO_PROJECT_OUTPUT_DIR", unset = "_book")
if (!grepl("^(/|[A-Za-z]:[/\\\\])", output_dir)) {
  output_dir <- file.path(book_dir, output_dir)
}
template_dir <- file.path(dirname(book_dir), "ds-package", "inst", "lectures")
templates <- list.files(template_dir, pattern = "^l[0-9]+\\.qmd$", full.names = TRUE)
if (length(templates) == 0L) {
  stop("No lecture templates found in ", template_dir)
}
exercise_template <- file.path(dirname(book_dir), "ds-package", "inst", "templates", "exercise.qmd")
if (!file.exists(exercise_template)) {
  stop("Exercise template not found: ", exercise_template)
}
templates <- c(templates, exercise_template)
if ("--stage" %in% commandArgs(trailingOnly = TRUE)) {
  download_dir <- file.path(book_dir, "downloads")
} else {
  download_dir <- file.path(output_dir, "downloads")
}
dir.create(download_dir, recursive = TRUE, showWarnings = FALSE)
if (!all(file.copy(templates, download_dir, overwrite = TRUE))) {
  stop("Could not publish all lecture templates to ", download_dir)
}
message("Published ", length(templates), " Quarto template(s) to ", download_dir)
