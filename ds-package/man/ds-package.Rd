\name{ds-package}
\alias{ds-package}
\alias{ds}
\docType{package}
\title{Data Science Course Data}
\description{Course datasets in CSV format and an Excel workbook, plus an R Markdown exercise template.}
\details{Use \code{system.file("extdata", "companies.csv", package = "ds")} to locate a dataset, then import it with \code{readr::read_csv()}. See the package's \file{DATA-SOURCES.md} for provenance.}
\examples{
path <- system.file("extdata", "companies.csv", package = "ds")
if (requireNamespace("readr", quietly = TRUE)) {
  companies <- readr::read_csv(path, show_col_types = FALSE)
  head(companies)
}
}
