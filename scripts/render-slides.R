# Run from the repository root: Rscript scripts/render-slides.R
#
# This script can also be sourced by the full book build to expose the render
# function without automatically running or installing the local package.

#' Render and stage the RevealJS and legacy xaringan lecture presentations.
#'
#' Quarto renders its independent project under book/slides/. The remaining
#' xaringan decks and slide index render from a clean staging directory, so
#' generated figures and dependencies do not overwrite source assets. Merge
#' rendered output from both formats and copy it to book/_book/slides/ for
#' the shared GitHub Pages publication target. This function expects the
#' current course package to be installed by the calling build script.
#' @return Invisibly NULL; creates HTML presentations and supporting files in
#'   the staging and book output directories as side effects.
render_slides <- function() {
  here::i_am("scripts/render-slides.R")
  # A terminal session may not inherit the path to RStudio's bundled Quarto.
  if (is.null(quarto::quarto_path())) {
    bundled <- "/Applications/RStudio.app/Contents/Resources/app/quarto/bin/quarto"
    if (file.exists(bundled)) Sys.setenv(QUARTO_PATH = bundled)
  }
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
  # Keep the staging area separate from the sources.
  source_dir <- file.path(root, "slides")
  reveal_dir <- here::here("book", "slides")
  output_dir <- tempfile("slide-stage-", tmpdir = root)
  dir.create(output_dir)
  on.exit(unlink(output_dir, recursive = TRUE), add = TRUE)
  index <- file.path(reveal_dir, "slide-index.Rmd")
  if (!file.copy(index, file.path(output_dir, "index.Rmd"))) {
    stop("Cannot stage the slide index.")
  }
  if (dir.exists(source_dir)) {
    sources <- list.files(source_dir, pattern = "[.](Rmd|css)$", full.names = TRUE)
    if (!all(file.copy(sources, output_dir, overwrite = TRUE))) stop("Cannot stage slide sources.")
    for (asset_dir in c("img", "assets")) {
      if (!file.copy(file.path(source_dir, asset_dir), output_dir, recursive = TRUE)) {
        stop("Cannot stage slide assets: ", asset_dir)
      }
    }
    source(file.path(root, "scripts/prepare-slide-assets.R"), local = TRUE)
    prepare_slide_assets(root, output_dir)
  }
  # Reuse the same source discovery rules as the student-template generator.
  source(file.path(root, "scripts/generate-lecture-templates.R"), local = TRUE)
  decks <- lecture_deck_sources(root)
  if (!length(decks)) stop("No numbered slide decks found.")
  reveal_decks <- decks[endsWith(decks, ".qmd")]
  if (length(reveal_decks)) {
    # Render the independent project just as RStudio does. Its pre-render
    # hook stages the shared images, regenerates handouts and Quarto writes
    # the presentations and their assets to _output/.
    message("Rendering RevealJS project: ", reveal_dir)
    quarto::quarto_render(reveal_dir, output_format = "revealjs")
    reveal_output <- file.path(reveal_dir, "_output")
    expected <- file.path(reveal_output, sub("\\.qmd$", ".html", basename(reveal_decks)))
    if (!all(file.exists(expected))) stop("Missing rendered RevealJS deck(s).")
    # Merge Quarto output into the common staging directory used for publication.
    # Exclude old decks and their supporting files, including obsolete plots.
    assets <- list.files(reveal_output, full.names = TRUE)
    expected_files <- paste0(tools::file_path_sans_ext(expected), "_files")
    deck_assets <- grepl("(\\.html|_files)$", assets)
    assets <- assets[!deck_assets | assets %in% c(expected, expected_files)]
    if (!all(file.copy(assets, output_dir, recursive = TRUE, overwrite = TRUE))) {
      stop("Cannot stage rendered RevealJS decks and assets.")
    }
  }
  # The notes project is a sibling of the decks, outside the publishing tree.
  notes <- file.path(root, "book", "slides-notes")
  if (length(list.files(notes, "^[0-9]{2}-slides-notes.*[.]qmd$"))) {
    quarto::quarto_render(notes, output_format = "html")
  }
  # Render each legacy deck in its own environment to isolate deck variables.
  for (deck in basename(decks[endsWith(decks, ".Rmd")])) {
    message("Rendering slides: ", deck)
    rmarkdown::render(file.path(output_dir, deck),
                      envir = new.env(parent = globalenv()), quiet = TRUE)
  }
  # Use the same ordered list of decks for the index and the published files.
  index_env <- list2env(list(decks = decks), parent = globalenv())
  rmarkdown::render(file.path(output_dir, "index.Rmd"), envir = index_env, quiet = TRUE)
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

# A direct invocation owns package installation; render-book.R already
# performs both of these preparation steps before sourcing this file.
if (sys.nframe() == 0L) {
  source("scripts/generate-lecture-templates.R")
  generate_lecture_templates()
  install.packages("ds-package", repos = NULL, type = "source")
  render_slides()
}
