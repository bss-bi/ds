# knitr writes plots before the Lua filter removes private blocks. Keep only
# generated figures referenced by the final deck, including in RStudio renders.
here::i_am("scripts/clean-slide-figures.R")
output_dir <- here::here("book", "slides", "_output")
decks <- list.files(output_dir, "^[0-9]{2}-slides-(uk|dk)\\.html$", full.names = TRUE)

for (deck in decks) {
  deck_files <- paste0(tools::file_path_sans_ext(deck), "_files")
  figure_dir <- file.path(deck_files, "figure-revealjs")
  figures <- list.files(figure_dir, full.names = TRUE)
  if (!length(figures)) next

  html <- readLines(deck, warn = FALSE, encoding = "UTF-8")
  # Match the generated URL in an HTML attribute, not a filename in prose.
  paths <- paste0(basename(deck_files), "/figure-revealjs/", basename(figures))
  referenced <- vapply(paths, function(path) {
    any(grepl(paste0('="', path, '"'), html, fixed = TRUE))
  }, logical(1))
  unused <- figures[!referenced]
  if (length(unused) && unlink(unused) != 0L) {
    stop("Could not remove unused figures for ", basename(deck))
  }
}
