# Data Science course

Data Science is a 5 ECTS course at bachelor level (4th semester) for HA (Højre 
Afsætning, taught in Danish) and BSc(B) (Bachelor of Science in Business, taught in English).

The course repository serves as a central hub for all course-related materials, 
including lecture notes, assignments, and administrative documents. It is designed 
to facilitate easy access and organization of course content for instructors.

The [course notes](https://bss-bi.github.io/ds/) is written in Quarto with 
executable R examples. GitHub Actions rebuilds and publishes it whenever changes 
are pushed to `main`.

The course utilizes the following tools:

   * Programming language: R
   * Packages: tidyverse packages such as ggplot2, dplyr, the `ds` course package for course datasets and the DS Exercise Quarto template, and other packages as needed.
   * IDE: RStudio (used during exam and tutorials)
   
## Getting started 

Download the repo using RStudio, then open `ds.Rproj`. Run these commands from the repository root:

```r
renv::restore()
source("scripts/render-book.R")
```

The build script installs the local `ds` package and renders the book and lecture slides. 

After the first build, preview changes with:

```r
# Open a live preview
quarto::quarto_preview("book", navigate = TRUE)

# Stop the preview
quarto::quarto_preview_stop()

# Build the complete book
quarto::quarto_render("book", output_format = "html")

# To preview slides (current active file)
xaringan::inf_mr(cast_from = ".", quiet = T)
```

## Adding content

- Add lectures by copying and modifying an existing in `book` and add the lecture 
  to `book/_quarto.yml`. Name if `NN.qmd` where `NN` is the lecture number. 
  Add a link to the lecture in the index page `book/index.qmd`.
- Add slides for for lecture in `slides` by copying and modifying an existing file.
  Name the file `NN-slides.Rmd` where `NN` is the lecture number.
  To rebuild only the slides from the repository root:

   ```sh
   Rscript scripts/render-slides.R
   ```

- Start a slide heading with `Your turn` to include it in the student lecture
  template. The build generates `ds-package/inst/lectures/NN-template.qmd` from
  these slides for lectures listed under `book.chapters` in `book/_quarto.yml`,
  retaining the headings and omitting presenter notes. Edit the
  slides and commit the updated generated templates. To regenerate without
  rendering, run `Rscript scripts/generate-lecture-templates.R`. Students copy
  the result to `lectures/01.qmd` with `ds::get_lecture(1)` or download it from the book.
  Put guiding solutions after `???` on the same slides. The generator pairs
  each task with its notes in `slides/NN-slides-solution.qmd`. The website
  downloads and the package contain the student templates. The rendered slides
  still include the presenter notes.
  See [BUILDING.md](BUILDING.md) for the extraction rules.

- You may need to use data in the exercises. These are stored in the local package `ds` 
  which stores datasets in `ds-package/inst/extdata`. Once installed, load CSV files explicitly:

```r
companies <- readr::read_csv(
  system.file("extdata", "companies.csv", package = "ds")
)
```

Run the build script again after changing the package. 


## Repository structure

| Path | Contents |
| --- | --- |
| `book/` | Quarto chapters (`.qmd`), images, bibliography and shared R setup. |
| `book/_quarto.yml` | Book metadata, chapter order and output settings. |
| `slides/` | R Markdown/xaringan slide decks, shared setup, styling and source images. |
| `ds-package/` | The `ds` package: course datasets and the DS Exercise Quarto template. |
| `scripts/render-book.R` | Installs the course package and compiles the book and slides. |
| `scripts/render-slides.R` | Compiles numbered slide decks and the slide index into the book output. |
| `scripts/generate-lecture-templates.R` | Generates lecture Quarto templates from Your turn slides. |
| `DESCRIPTION` | R dependencies used to build the book. |
| `renv/`, `renv.lock` | Project environment configuration and recorded package versions. |
| `.github/workflows/render_book.yml` | Automated build and GitHub Pages publishing. |
| `AGENTS.md` | Instructions for agents working in this repository. |



