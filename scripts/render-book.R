# Run from the repository root: Rscript scripts/render-book.R
# RStudio supplies Quarto in interactive sessions; locate its macOS bundle when
# this script is called from a terminal without Quarto on PATH.
if (is.null(quarto::quarto_path())) {
  bundled <- "/Applications/RStudio.app/Contents/Resources/app/quarto/bin/quarto"
  if (file.exists(bundled)) Sys.setenv(QUARTO_PATH = bundled)
}
if (is.null(quarto::quarto_path())) {
  stop("Install Quarto or set QUARTO_PATH to its executable before rendering.")
}
source("scripts/generate-lecture-templates.R")
generate_lecture_templates()
install.packages("ds-package", repos = NULL, type = "source")
quarto::quarto_render("book", output_format = "html")

source("scripts/render-slides.R")
render_slides()
