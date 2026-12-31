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

**Preview course notes using**:

```r
# Open a live preview
quarto::quarto_preview(here::here("book"), navigate = TRUE)

# Build the complete book
quarto::quarto_render(here::here("book"), output_format = "html")
```

**Preview the slides**:

```r
quarto::quarto_preview(
  here::here("book/slides/01-slides-uk.qmd"),
  browse = function(url) {
    rstudioapi::viewer(
      sub("^(https?://[^/]+).*$", "\\1/01-slides-uk.html", url)
    )
  }
)
```

Feel free to edit the layour of the slides by modifying `book/slides/reveal.scss`. 


## Publish the book and slides

Commit and push. GitHub actions automatically rebuild and publish the book and slides.


## Adding content

Lecture notes are placed in `book` and slides in `book/slides/`. To add a new lecture:

- Add the lecture by copying and modifying an existing file (e.g. 01.qmd). Name 
  it `NN.qmd` where `NN` is the lecture number. 
- Add the lecture to `book/_quarto.yml`. 
- Add the lectures slides by copying and modifying an existing file (e.g. 
  `01-slides-uk.qmd`). Name it `NN-slides-uk.qmd` where `NN` is the lecture number.
- Use GPT to translate it to Danish and save it as `NN-slides-dk.qmd`.
  Follow the Danish translation instructions in `AGENTS.md`.
  Update the path in `here::i_am()` in each deck. Set the chapter's `lecture-number`
  metadata to `"NN"` and include `_lecture-files.qmd` to link available slide decks
  and the student template.
  The English deck supplies the shared interactions when both languages exist.
- Put images in `book/img/`.
- Put guiding solutions and presenter notes in `::: {.private}` blocks. The slide
  project removes these blocks after running the R chunks. The generator reads
  them from the source decks to create the presenter notes.
- Start a slide interaction heading with `Your turn` to include it in the student
  lecture template. The build generates `ds-package/inst/lectures/NN-template.qmd`
  for every lecture listed in `book/_quarto.yml`, even before slides are available.
  Students can copy the result to `lectures/01.qmd` with `ds::get_lecture(1)`
  or download it from the book.
- Presenter notes are stored in `book/slides-notes/NN-slides-notes-{uk,dk}.qmd`. They are
  rendered to HTML by `Rscript scripts/render-book.R` for each available language. Slide
  content is shown in a static preview box styled by the tracked
  `book/slides-notes/slides-notes.css`. Generated files in this directory are
  ignored by Git, and the entire directory is excluded from website publication.
- You may need to use data in the exercises. These are stored in the local package `ds` 
  which stores datasets in `ds-package/inst/extdata`. Once installed, load CSV files explicitly:

   ```r
   companies <- readr::read_csv(
     system.file("extdata", "companies.csv", package = "ds")
   )
   ```

  Run the build script again after changing the package.
  
## Using DataCamp

Login to our free DataCamp Classroom and add the courses you need for the course. 
If students have signed up using the classroom link, then can access the courses for free. 