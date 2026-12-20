# Data Science course package

Install from the course repository root:

```r
install.packages("ds-package", repos = NULL, type = "source")
```

Or install/update from GitHub:

```r
remotes::install_github("bss-bi/ds", subdir = "ds-package")
```

Installing from GitHub also installs the required packages listed in `Imports`:
devtools, DT, readr, readxl, rmarkdown and tidyverse. Tidyverse already includes
ggplot2, so a separate dependency entry is unnecessary. Students still attach
the packages they use explicitly, for example with `library(tidyverse)`.
The local `repos = NULL` installation above assumes these dependencies are
already installed, as they are in the repository's build environment.

Create the Lecture 1 Quarto file in your current project:

```r
ds::get_lecture(1)
```

This creates `lectures/01.qmd` from the bundled Lecture 1 template. The function
creates the `lectures` folder if needed and asks before overwriting an existing
file in the R Console. In a non-interactive session it keeps existing files.
`ds::get_lecture(12)` creates `lectures/12.qmd`, with a blank starter when there
is no bundled template. Use `path = "an/existing/project"` to choose the project
folder. Open the saved file in RStudio and use *Render* to create an HTML document.

Instructors edit `book/slides/NN-slides-uk.qmd` and optionally
`book/slides/NN-slides-dk.qmd` (RevealJS) or existing legacy
`slides/NN-slides.Rmd` (xaringan) in the repository. The build generates
`inst/lectures/NN-template.qmd` from slides whose first heading starts with
`Your turn`, preserving that heading and omitting presenter notes. Run
`Rscript scripts/generate-lecture-templates.R` from the repository root before a
manual package installation, and commit the updated generated templates. The
book and slide build scripts do this automatically before installing ds. The
website publishes the same files as downloads.

Import CSV files explicitly:

```r
companies <- readr::read_csv(
  system.file("extdata", "companies.csv", package = "ds")
)
```

No datasets are attached automatically by `library(ds)`. The Excel workbook
supports the chapter on importing spreadsheet files. `persons.csv` deliberately
retains its original ISO-8859-1 encoding for the encoding exercise; specify
`locale = readr::locale(encoding = "ISO-8859-1")` when reading it correctly.

Browse the help index with `help(package = "ds")` or open a data topic with
`help("persons", package = "ds")`. Each topic includes an import example.

Create a general Quarto exercise document from the R Console:

```r
ds::get_exercise(number = "3.4.5")
```

This saves `exercises/ex-3-4-5.qmd` with the title “Exercise 3.4.5 - Title”.
Without a number, `ds::get_exercise()` saves `exercises/ex-n-n-n.qmd` with the
placeholder title. The function creates the `exercises` folder if needed. The R Console asks before replacing an existing file.
Non-interactive runs keep existing files. The function returns the absolute
path invisibly when it creates or replaces the file.

Open the file in RStudio, edit the title and author, and replace the question and
answer prompts. Click *Render* to produce HTML. Code chunks start with
`eval: false`. Change this to `true` when the code is ready to run.

The editable source is `inst/templates/exercise.qmd`. The website publishes the
same file at `downloads/exercise.qmd`. This replaces the old DS Exercise R Markdown
template; students no longer use RStudio's **From Template** menu.
See DATA-SOURCES.md for the origins of the bundled files.

## Maintaining help pages

Edit the roxygen comments in `ds-package/R/`. From the repository root, run
`Rscript -e 'roxygen2::roxygenise("ds-package")'` to regenerate the help pages
and `NAMESPACE`. Commit the generated files with the source changes.
