# Stage images for the two slide formats without changing canonical book assets.
# Run directly to prepare image copies for the nested RevealJS project.
# Legacy xaringan rendering sources this file and calls prepare_slide_assets().

#' Copy shared images needed by legacy xaringan decks.
#'
#' The older slide sources expect these three images under img/. Their
#' canonical versions are stored in book/img/ to avoid maintaining duplicates.
#' This helper is still used by both slides/setup.R and the publishing build.
#' @param root Repository root.
#' @param destination Directory where the legacy deck is rendered or staged.
#' @return Invisibly, the paths of the copied (or unchanged) images.
prepare_slide_assets <- function(root, destination) {
  sources <- file.path(root, c(
    "book/img/logo.png", "book/img/process.png", "book/img/rstudio-anatomy.png"
  ))
  targets <- file.path(destination, c(
    "img/logo.png", "img/process.png", "img/rstudio-anatomy.png"
  ))
  if (!all(file.exists(sources))) stop("Cannot find shared book images.")
  dir.create(file.path(destination, "img"), recursive = TRUE, showWarnings = FALSE)

  # inf_mr watches images. Recopying unchanged files would trigger rebuilds.
  for (i in seq_along(sources)) {
    unchanged <- file.exists(targets[i]) && identical(
      unname(tools::md5sum(sources[i])), unname(tools::md5sum(targets[i]))
    )
    if (!unchanged && !file.copy(sources[i], targets[i], overwrite = TRUE)) {
      stop("Cannot stage slide asset: ", sources[i])
    }
  }
  invisible(targets)
}

#' Stage the flat collection of book images for the nested RevealJS project.
#'
#' Quarto expects assets inside its project directory when making output
#' self-contained with respect to the shared images. Keep book/img/ canonical;
#' the generated, Git-ignored book/slides/img/ mirror is refreshed only when
#' assets change, and obsolete generated copies are removed.
#' @param root Repository root.
#' @return Paths of the generated image copies, invisibly.
prepare_reveal_assets <- function(root) {
  source_dir <- file.path(root, "book", "img")
  destination <- file.path(root, "book", "slides", "img")
  sources <- list.files(source_dir, full.names = TRUE)
  if (!length(sources) || any(dir.exists(sources))) {
    stop("Expected a flat collection of shared images in book/img/.")
  }
  dir.create(destination, recursive = TRUE, showWarnings = FALSE)
  targets <- file.path(destination, basename(sources))
  # Quarto preview watches the project, so only replace changed assets.
  for (i in seq_along(sources)) {
    unchanged <- file.exists(targets[i]) && identical(
      unname(tools::md5sum(sources[i])), unname(tools::md5sum(targets[i]))
    )
    if (!unchanged && !file.copy(sources[i], targets[i], overwrite = TRUE)) {
      stop("Cannot stage RevealJS asset: ", sources[i])
    }
  }
  # Delete files only from the generated mirror, not book/img/.
  stale <- setdiff(list.files(destination, full.names = TRUE), targets)
  if (length(stale)) unlink(stale, recursive = TRUE)
  invisible(targets)
}

# The nested Quarto project's pre-render hook calls this file directly.
# Sourcing the script exposes both functions without performing any copies.
if (sys.nframe() == 0L) {
  here::i_am("scripts/prepare-slide-assets.R")
  prepare_reveal_assets(here::here())
}
