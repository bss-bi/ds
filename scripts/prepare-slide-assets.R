# Shared by the publishing build and direct xaringan previews.
prepare_slide_assets <- function(root, destination) {
  sources <- file.path(root, c(
    "book/img/logo.png", "book/img/process.png"
  ))
  targets <- file.path(destination, c(
    "img/logo.png", "img/process.png"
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
