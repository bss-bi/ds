# Run from the repository root: Rscript scripts/render-book.R
#
# This is the full build entry point used locally and in GitHub Actions.
# It regenerates distributed student files, installs the current checkout of
# the course package, renders the book and then publishes the rendered slides
# into the same local output directory. The workflow handles the actual GitHub
# Pages deployment separately.

# RStudio supplies Quarto in interactive sessions; locate its macOS bundle when
# this script is called from a terminal without Quarto on PATH.
if (is.null(quarto::quarto_path())) {
  bundled <- "/Applications/RStudio.app/Contents/Resources/app/quarto/bin/quarto"
  if (file.exists(bundled)) Sys.setenv(QUARTO_PATH = bundled)
}
if (is.null(quarto::quarto_path())) {
  stop("Install Quarto or set QUARTO_PATH to its executable before rendering.")
}
# Generate before installation because the student's templates are bundled
# in ds-package/inst/lectures/ and must be current in the installed package.
source("scripts/generate-lecture-templates.R")
generate_lecture_templates()
install.packages("ds-package", repos = NULL, type = "source")
# The book's pre- and post-render hooks stage and publish its download links.
quarto::quarto_render("book", output_format = "html")

# Render slides afterwards, because a book render may replace its output
# directory. Sourcing render-slides.R makes its function available without
# repeating the package installation in this session.
source("scripts/render-slides.R")
render_slides()
