# Dataset sources

The course data were imported from the original Tools for Analytics package:
https://github.com/bss-osca/tfa-package
Commit: 78b8b2ac9ddd1f75c7be1ddd0ae951722c0ad85d
Author: Lars Relund Nielsen.
The upstream package declares GPL; this package uses GPL (>= 3).
Original source descriptions are preserved in upstream R/data.R and data-raw/.

Unmodified files from inst/extdata:
companies.csv, continents.csv, covid.csv, datasets.xlsx, elections.csv,
fisheries.csv, jobs.csv, nurses.csv, orders.csv, persons.csv, profit_raw.csv,
shifts.csv and titanic.csv.

Exported from the corresponding upstream .rda objects with readr::write_csv:
profit.csv, world_pop.csv and zips.csv. CSV imports do not retain R factor
classes, so chapters explicitly restore factors where relevant. World population
data originate from Gapminder (http://gapm.io/dl_pop).

lego_sales.csv was exported from dsbox's lego_sales.rda:
https://github.com/rstudio-education/dsbox
Commit: 244ecdfe3c8d68b25db3024d9fdd0465ae991059
It contains simulated Lego sales data. The MIT license notice is included in
LICENSE-dsbox.txt.

coronavirus.csv.gz is a compressed snapshot retrieved on 2026-12-10 from:
https://raw.githubusercontent.com/RamiKrispin/coronavirus/master/csv/coronavirus.csv
Source: Rami Krispin's coronavirus project, derived from Johns Hopkins CSSE.
See https://github.com/RamiKrispin/coronavirus for source attribution and terms.
The snapshot keeps the imported exercise reproducible without a live download.

Standard teaching data from babynames, dslabs, gapminder and nycflights13 remain
provided by their original R packages, recorded in the book's renv.lock.

The saved sink examples ex1.log and ex2.log come from the TFA book. Unrelated
interactive-session output was removed from ex2.log.

The transformation slides additionally use hotels.csv, copied unchanged from
inst/extdata/hotels.csv at the same TFA package commit listed above.
