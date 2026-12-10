# Building the course book

Open `ds.Rproj`, then restore the R environment once:

```r
renv::restore()
```

From the repository root, install the local data package and compile all chapters:

```r
source("scripts/render-book.R")
```

Or run `Rscript scripts/render-book.R` in a terminal. The script uses Quarto from
PATH or QUARTO_PATH, and can find the macOS RStudio bundle. Install Quarto from
https://quarto.org/docs/get-started/ if it is unavailable.

Open `book/_book/index.html` to view the result. After the initial build, use
`quarto::quarto_preview("book")` while editing. Run the build script again after
changing datasets or package templates, so the installed `ds` package is current.

## Data package

Course data live in `ds-package/inst/extdata`. Import a dataset with:

```r
companies <- readr::read_csv(
  system.file("extdata", "companies.csv", package = "ds")
)
```

See `ds-package/DATA-SOURCES.md` for provenance. CSV imports do not preserve
factor classes from R objects; convert columns to factors when an example needs
them. `persons.csv` deliberately retains its original encoding for the encoding
exercise. The coronavirus example uses a fixed compressed CSV snapshot and
measures recent periods relative to the last observation in that snapshot.

The local package is installed from source on every build. It is intentionally
excluded from renv's snapshot because GitHub Actions installs the current checkout
rather than restoring an external copy. R dependencies are declared in the root
DESCRIPTION; after adding one, install it and run `renv::snapshot()`.

## Migration scope

The introduction and chapters 07 through 14 were imported from the TFA book.
Learning-path diagrams and Google Sheets sections, exercises and helpers were
excluded. Hints and solutions use the same collapsible warning callouts as the RL
book. Each chapter sources its own setup and can execute in a fresh R session.

The original course descriptions, external resources and R Markdown teaching
material are retained, with Data Science book metadata and DS package references.
References to omitted TFA chapters link to the original published course.
The original acknowledgements and content license are retained in the introduction.
The DS Exercise R Markdown template is included because the imported exercises
use it; it is available under RStudio's File > New File > R Markdown > From Template.

## GitHub Actions

`.github/workflows/render_book.yml` restores renv, installs the local package,
compiles the book and publishes the rendered output to the gh-pages branch.
It runs on pushes to main and can also be started manually. Build errors stop
publishing. Generated HTML, figures and caches are not committed on main.
