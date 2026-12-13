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

This copies `01-template.qmd`, containing the Your turn sections from the Lecture 1
slides and space for answers. Open it in RStudio and use **Render** to create an
HTML document. Existing files are never overwritten. Use
`path = "an/existing/directory"` to choose another destination. Templates are included for lectures with Your turn slides.

Instructors edit `slides/NN-slides.Rmd` in the repository. The build generates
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
