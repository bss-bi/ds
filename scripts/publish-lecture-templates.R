# Publish student downloads for the Quarto book.
#
# Used by book/_quarto.yml twice: --stage before rendering, to generate and
# stage files for chapter links; without --stage after rendering, to ensure the
# same files reach the output directory. Never include presenter-note handouts.

# Quarto supplies project and output directories to hook scripts. Defaults
# allow manual invocation from the repository root; the output path may be
# relative to the project or an absolute path (including Windows paths).
book_dir <- Sys.getenv("QUARTO_PROJECT_DIR", unset = "book")
book_dir <- normalizePath(book_dir, winslash = "/", mustWork = TRUE)
output_dir <- Sys.getenv("QUARTO_PROJECT_OUTPUT_DIR", unset = "_book")
if (!grepl("^(/|[A-Za-z]:[/\\\\])", output_dir)) {
  output_dir <- file.path(book_dir, output_dir)
}
root <- dirname(book_dir)
stage <- "--stage" %in% commandArgs(trailingOnly = TRUE)
source(file.path(root, "scripts", "generate-lecture-templates.R"))
# Generate before rendering only; reuse those files for publication.
if (stage) generate_lecture_templates(root)

# Publish only templates for currently registered book chapters, plus the
# general exercise template bundled with the course package.
template_dir <- file.path(root, "ds-package", "inst", "lectures")
templates <- list.files(template_dir, pattern = "^[0-9]{2}-template\\.qmd$", full.names = TRUE)
templates <- templates[substr(basename(templates), 1L, 2L) %in% book_lecture_numbers(root)]
exercise_template <- file.path(root, "ds-package", "inst", "templates", "exercise.qmd")
if (!file.exists(exercise_template)) {
  stop("Exercise template not found: ", exercise_template)
}
templates <- c(templates, exercise_template)
# Stage inside book/ for its render; publish inside the actual output location
# for the post-render hook.
if (stage) {
  download_dir <- file.path(book_dir, "downloads")
} else {
  download_dir <- file.path(output_dir, "downloads")
}
dir.create(download_dir, recursive = TRUE, showWarnings = FALSE)
# Remove obsolete lecture downloads (including older lNN.qmd names), leaving
# other files such as the general exercise template alone.
old <- list.files(download_dir, "^(l[0-9]+|[0-9]{2}-template)\\.qmd$", full.names = TRUE)
unlink(old[!basename(old) %in% basename(templates)])
if (!all(file.copy(templates, download_dir, overwrite = TRUE))) {
  stop("Could not publish all lecture templates to ", download_dir)
}
message("Published ", length(templates), " Quarto template(s) to ", download_dir)
