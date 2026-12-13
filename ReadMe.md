# Data Science course

Data Science is a 5 ECTS course at bachelor level (4th semester) for HA (Højre Afsætning, taught in Danish) and BSc(B) (Bachelor of Science in Business, taught in English).

The course repository serves as a central hub for all course-related materials, including lecture notes, assignments, and administrative documents. It is designed to facilitate easy access and organization of course content for instructors.

The [course notes](https://bss-bi.github.io/ds/) is written in Quarto with executable R examples. GitHub Actions rebuilds
and publishes it whenever changes are pushed to `main`.

The course utilizes the following tools:

   * Programming language: R
   * Packages: tidyverse packages such as ggplot2, dplyr, the `ds` course package for course datasets and the DS Exercise Quarto template, and other packages as needed.
   * IDE: RStudio (used during exam and tutorials)
   
   
## Getting started

Install R, RStudio and [Quarto](https://quarto.org/docs/get-started/), then open
`ds.Rproj`. Run these commands from the repository root:

```r
renv::restore()
source("scripts/render-book.R")
```

The build script installs the local `ds` package and renders the book and lecture slides to
`book/_book/index.html` and `book/_book/slides/index.html`. After the first build, preview changes with:

```r
# Open a live preview
quarto::quarto_preview("book", navigate = TRUE)

# Stop the preview
quarto::quarto_preview_stop()

# Build the complete book
quarto::quarto_render("book", output_format = "html")
```

See [BUILDING.md](BUILDING.md) for dependency management, migration details and
publishing instructions.

## Repository structure

| Path | Contents |
| --- | --- |
| `book/` | Quarto chapters (`.qmd`), images, bibliography and shared R setup. |
| `book/_quarto.yml` | Book metadata, chapter order and output settings. |
| `slides/` | R Markdown/xaringan slide decks, shared setup, styling and source images. |
| `ds-package/` | The `ds` package: course datasets and the DS Exercise Quarto template. |
| `scripts/render-book.R` | Installs the course package and compiles the book and slides. |
| `scripts/render-slides.R` | Compiles the introduction, eight R module decks and slide index into the book output. |
| `DESCRIPTION` | R dependencies used to build the book. |
| `renv/`, `renv.lock` | Project environment configuration and recorded package versions. |
| `.github/workflows/render_book.yml` | Automated build and GitHub Pages publishing. |
| `AGENTS.md` | Instructions for agents working in this repository. |

## Course data

The local package stores datasets in `ds-package/inst/extdata`. Once installed,
load CSV files explicitly:

```r
companies <- readr::read_csv(
  system.file("extdata", "companies.csv", package = "ds")
)
```

Run the build script again after changing the package. Dataset sources and format
notes are documented in [ds-package/DATA-SOURCES.md](ds-package/DATA-SOURCES.md).

## Publishing

The [Publish course book workflow](https://github.com/bss-bi/ds/actions/workflows/render_book.yml)
restores the R environment, installs `ds`, renders the book and slides and publishes the
output to `gh-pages`. GitHub Pages serves that branch at
[bss-bi.github.io/ds](https://bss-bi.github.io/ds/).

Commit chapter sources, supporting assets and dependency changes. Generated HTML,
figures and caches stay out of `main`.

## Lecture slides

The introduction (`slides/01-a-intro-slides.Rmd`) and modules 07–14 use R Markdown and xaringan, preserving the original
TFA slide layouts with DS branding and links to this course book.

To rebuild only the slides from the repository root:

```sh
Rscript scripts/render-slides.R
```

Open `book/_book/slides/index.html` to choose a deck. Arrow keys move between
slides; **P** opens presenter mode. The shared logo is taken from
`book/img/logo.png` on each build. Animated join diagrams and exercise countdowns
are included. Original TFA practice projects remain labelled external resources.

## Appendices and learning goals

The book includes working in groups, annotation, getting help, coding conventions,
learning goals, Business Analytics and a software colophon. These were adapted
from the TFA appendices; its VBA-specific appendix is excluded.

The 13 course learning goals follow the final text of the approved spring 2027
Data Science course description in `admin/course-desc/`. The Word document stays
unchanged. Chapter links use the DS goal numbers and local appendix pages.
