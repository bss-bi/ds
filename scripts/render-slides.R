# Run from the repository root: Rscript scripts/render-slides.R
render_slides <- function() {
  here::i_am("scripts/render-slides.R")
  # Quarto bundles Pandoc, but its tools directory may not be on PATH in CI.
  if (!rmarkdown::pandoc_available()) {
    quarto_path <- quarto::quarto_path()
    bundled <- "/Applications/RStudio.app/Contents/Resources/app/quarto/bin/quarto"
    if (is.null(quarto_path) && file.exists(bundled)) quarto_path <- bundled
    if (!is.null(quarto_path)) {
      candidates <- list.files(file.path(dirname(quarto_path), "tools"),
                               pattern = "^pandoc(\\.exe)?$", recursive = TRUE,
                               full.names = TRUE)
      if (length(candidates)) Sys.setenv(RSTUDIO_PANDOC = dirname(candidates[1]))
    }
    if (!rmarkdown::pandoc_available()) stop("Install Pandoc or Quarto to render slides.")
  }
  root <- here::here()
  source_dir <- file.path(root, "slides")
  output_dir <- file.path(source_dir, "_output")
  dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)
  # Render a staged copy so figures and widget dependencies cannot overwrite
  # source assets. Refresh that staging directory on each build.
  unlink(list.files(output_dir, full.names = TRUE, all.files = TRUE,
                    no.. = TRUE), recursive = TRUE)
  sources <- list.files(source_dir, pattern = "\\.(Rmd|css)$", full.names = TRUE)
  if (!all(file.copy(sources, output_dir, overwrite = TRUE))) stop("Cannot stage slide sources.")
  for (asset_dir in c("img", "assets")) {
    if (!file.copy(file.path(source_dir, asset_dir), output_dir, recursive = TRUE)) {
      stop("Cannot stage slide assets: ", asset_dir)
    }
  }
  source(file.path(root, "scripts/prepare-slide-assets.R"), local = TRUE)
  prepare_slide_assets(root, output_dir)
  decks <- sort(list.files(output_dir,
                            pattern = "^[0-9]{2}([_-].+)?-slides\\.Rmd$"))
  if (!length(decks)) stop("No numbered slide decks found.")
  for (deck in c(decks, "index.Rmd")) {
    message("Rendering slides: ", deck)
    rmarkdown::render(file.path(output_dir, deck),
                      envir = new.env(parent = globalenv()), quiet = TRUE)
  }
  # The book and slides share the existing GitHub Pages publishing target.
  book_output <- file.path(root, "book/_book")
  dir.create(book_output, recursive = TRUE, showWarnings = FALSE)
  destination <- file.path(book_output, "slides")
  unlink(destination, recursive = TRUE)
  dir.create(destination, showWarnings = FALSE)
  assets <- list.files(output_dir, full.names = TRUE)
  # Publish HTML and assets; editable sources remain in the repository.
  assets <- assets[!grepl("\\.(Rmd|qmd|md)$", assets)]
  if (!all(file.copy(assets, destination, recursive = TRUE, overwrite = TRUE))) {
    stop("Cannot copy rendered slides into book output.")
  }
  message("Slides ready: ", file.path(destination, "index.html"))
}

if (sys.nframe() == 0L) {
  source("scripts/generate-lecture-templates.R")
  generate_lecture_templates()
  install.packages("ds-package", repos = NULL, type = "source")
  render_slides()
}
