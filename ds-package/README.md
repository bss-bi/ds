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
ds::use_lecture(1)
```

This copies `l1.qmd`, containing exercise questions and space for answers for L1a
and L1b. Open it in RStudio and use **Render** to create an HTML document. Existing
files are never overwritten. Use `path = "an/existing/directory"` to choose another
destination. Only Lecture 1 is currently included.

The editable source is `inst/lectures/l1.qmd`. The website publishes this same
file as a download; add future templates as `inst/lectures/l2.qmd`, etc.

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

Create a general Quarto exercise document from the R Console:

```r
ds::use_exercise()                  # Creates exercise.qmd
ds::use_exercise("exercise-2.qmd")  # Choose a different filename
```

Open the file in RStudio, edit the title and author, and replace the question and
answer prompts. Click **Render** to produce HTML. Code chunks start with
`eval: false`; change this to `true` when the code is ready to run. The file
renders independently of the course book. Existing files are never overwritten,
and the destination directory must already exist. The function returns the saved
file's absolute path invisibly.

The editable source is `inst/templates/exercise.qmd`. The website publishes the
same file at `downloads/exercise.qmd`. This replaces the old DS Exercise R Markdown
template; students no longer use RStudio's **From Template** menu.
See DATA-SOURCES.md for the origins of the bundled files.
