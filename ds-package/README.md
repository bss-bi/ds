# Data Science course package

Install from the course repository root:

```r
install.packages("ds-package", repos = NULL, type = "source")
```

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

The DS Exercise R Markdown template is available in RStudio under
File > New File > R Markdown > From Template after installing this package.
See DATA-SOURCES.md for the origins of the bundled files.
