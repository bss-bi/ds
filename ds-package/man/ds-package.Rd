\name{ds-package}
\alias{ds-package}
\alias{ds}
\docType{package}
\title{Data Science Course Data}
\description{Course datasets in CSV format and an Excel workbook, plus Quarto lecture and exercise templates.}
\details{Use \code{system.file("extdata", "companies.csv", package = "ds")} to locate a dataset, then import it with \code{readr::read_csv()}. See the package's \file{DATA-SOURCES.md} for provenance.}
\seealso{\code{\link{use_exercise}} for a general Quarto exercise file, or
\code{\link{use_lecture}} for a lecture-specific template.}
\examples{
path <- system.file("extdata", "companies.csv", package = "ds")
if (requireNamespace("readr", quietly = TRUE)) {
  companies <- readr::read_csv(path, show_col_types = FALSE)
  head(companies)
}
}
