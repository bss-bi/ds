# Document the bundled files without loading them as R data objects.

#' Company financial records
#'
#' Company names, countries, categories, sales, profits, assets and market values.
#'
#' @format CSV file `companies.csv` in the package's `extdata` folder.
#' @source Bundled with the Tools for Analytics course
#' @name companies
#' @aliases companies.csv
#' @keywords datasets
#' @examples
#' path <- system.file("extdata", "companies.csv", package = "ds")
#' readr::read_csv(path, n_max = 5, show_col_types = FALSE)
NULL

#' Countries and continents
#'
#' A lookup table mapping each listed country to its continent.
#'
#' @format CSV file `continents.csv` in the package's `extdata` folder.
#' @source Bundled with the Tools for Analytics course
#' @name continents
#' @aliases continents.csv
#' @keywords datasets
#' @examples
#' path <- system.file("extdata", "continents.csv", package = "ds")
#' readr::read_csv(path, n_max = 5, show_col_types = FALSE)
NULL

#' Coronavirus case counts
#'
#' A compressed daily snapshot with location, case type and count, geographic identifiers and population.
#'
#' @format Gzip-compressed CSV file `coronavirus.csv.gz` in the package's `extdata` folder.
#' @source Rami Krispin's coronavirus project, derived from Johns Hopkins CSSE.
#' @name coronavirus
#' @aliases coronavirus.csv.gz
#' @keywords datasets
#' @examples
#' path <- system.file("extdata", "coronavirus.csv.gz", package = "ds")
#' readr::read_csv(path, n_max = 5, show_col_types = FALSE)
NULL

#' COVID-19 indicators by country
#'
#' Daily country records with cases, deaths, hospital and ICU counts, testing, vaccinations and population.
#'
#' @format CSV file `covid.csv` in the package's `extdata` folder.
#' @source Our World in Data, distributed with the Tools for Analytics course.
#' @name covid
#' @aliases covid.csv
#' @keywords datasets
#' @examples
#' path <- system.file("extdata", "covid.csv", package = "ds")
#' readr::read_csv(path, n_max = 5, show_col_types = FALSE)
NULL

#' Course data workbook
#'
#' An Excel workbook with the sheets `seats`, `distances`, `deaths`, `jobs`, `container` and `Emdrup Data`.
#'
#' @format Excel workbook `datasets.xlsx` in the package's `extdata` folder.
#' @source Bundled with the Tools for Analytics course
#' @name datasets
#' @aliases datasets.xlsx
#' @keywords datasets
#' @examples
#' path <- system.file("extdata", "datasets.xlsx", package = "ds")
#' readxl::read_excel(path, sheet = "seats", n_max = 5)
NULL

#' Danish municipal elections
#'
#' Election records by area, party and year, with valid and personal votes and counts of listed and elected candidates by gender.
#'
#' @format CSV file `elections.csv` in the package's `extdata` folder.
#' @source Bundled with the Tools for Analytics course
#' @name elections
#' @aliases elections.csv
#' @keywords datasets
#' @examples
#' path <- system.file("extdata", "elections.csv", package = "ds")
#' readr::read_csv(path, n_max = 5, show_col_types = FALSE)
NULL

#' First example log
#'
#' A plain-text output file used in the course example on redirecting R output with `sink()`.
#'
#' @format Plain-text file `ex1.log` in the package's `extdata` folder.
#' @source Tools for Analytics course examples.
#' @name ex1
#' @aliases ex1.log
#' @keywords datasets
#' @examples
#' path <- system.file("extdata", "ex1.log", package = "ds")
#' readLines(path, n = 5)
NULL

#' Second example log
#'
#' A plain-text output file used in the course example on redirecting R output with `sink()`.
#'
#' @format Plain-text file `ex2.log` in the package's `extdata` folder.
#' @source Tools for Analytics course examples. Unrelated console output was removed.
#' @name ex2
#' @aliases ex2.log
#' @keywords datasets
#' @examples
#' path <- system.file("extdata", "ex2.log", package = "ds")
#' readLines(path, n = 5)
NULL

#' Fish production by country
#'
#' Country records with capture fisheries, aquaculture and total production.
#'
#' @format CSV file `fisheries.csv` in the package's `extdata` folder.
#' @source Bundled with the Tools for Analytics course
#' @name fisheries
#' @aliases fisheries.csv
#' @keywords datasets
#' @examples
#' path <- system.file("extdata", "fisheries.csv", package = "ds")
#' readr::read_csv(path, n_max = 5, show_col_types = FALSE)
NULL

#' Hotel bookings
#'
#' Hotel reservations with arrival dates, booking lead times, party sizes, room categories, room rates, cancellations and reservation status.
#'
#' @format CSV file `hotels.csv` in the package's `extdata` folder.
#' @source Bundled with the Tools for Analytics course
#' @name hotels
#' @aliases hotels.csv
#' @keywords datasets
#' @examples
#' path <- system.file("extdata", "hotels.csv", package = "ds")
#' readr::read_csv(path, n_max = 5, show_col_types = FALSE)
NULL

#' Ship maintenance jobs
#'
#' Ship maintenance records with job, item and component identifiers, quantities and completion dates.
#'
#' @format CSV file `jobs.csv` in the package's `extdata` folder.
#' @source Bundled with the Tools for Analytics course
#' @name jobs
#' @aliases jobs.csv
#' @keywords datasets
#' @examples
#' path <- system.file("extdata", "jobs.csv", package = "ds")
#' readr::read_csv(path, n_max = 5, show_col_types = FALSE)
NULL

#' Simulated Lego sales
#'
#' Simulated customer and order records with Lego set details, prices and quantities.
#'
#' @format CSV file `lego_sales.csv` in the package's `extdata` folder.
#' @source The `lego_sales` dataset from the dsbox package. The installed `LICENSE-dsbox.txt` contains the license.
#' @name lego_sales
#' @aliases lego_sales.csv
#' @keywords datasets
#' @examples
#' path <- system.file("extdata", "lego_sales.csv", package = "ds")
#' readr::read_csv(path, n_max = 5, show_col_types = FALSE)
NULL

#' Nurses and experience
#'
#' A list of nurse names with their recorded experience.
#'
#' @format CSV file `nurses.csv` in the package's `extdata` folder.
#' @source Bundled with the Tools for Analytics course
#' @name nurses
#' @aliases nurses.csv
#' @keywords datasets
#' @examples
#' path <- system.file("extdata", "nurses.csv", package = "ds")
#' readr::read_csv(path, n_max = 5, show_col_types = FALSE)
NULL

#' Ship orders and deliveries
#'
#' Orders by ship and item, with quantities, prices, suppliers, delivery dates and delivery costs.
#'
#' @format CSV file `orders.csv` in the package's `extdata` folder.
#' @source Bundled with the Tools for Analytics course
#' @name orders
#' @aliases orders.csv
#' @keywords datasets
#' @examples
#' path <- system.file("extdata", "orders.csv", package = "ds")
#' readr::read_csv(path, n_max = 5, show_col_types = FALSE)
NULL

#' Names in Latin-1 encoding
#'
#' A small names file for practising character encoding. The original ISO-8859-1 encoding and spaces in the file are preserved.
#'
#' @format CSV file `persons.csv` in the package's `extdata` folder.
#' @source Bundled with the Tools for Analytics course
#' @name persons
#' @aliases persons.csv
#' @keywords datasets
#' @examples
#' path <- system.file("extdata", "persons.csv", package = "ds")
#' readr::read_csv(path, locale = readr::locale(encoding = "ISO-8859-1"))
NULL

#' Revenue, costs and profit
#'
#' Financial records by quarter, sales channel, customer, country and product line. Columns include revenue, two types of cost and profit.
#'
#' @format CSV file `profit.csv` in the package's `extdata` folder.
#' @source Exported from the Tools for Analytics package's `profit` data object.
#' @name profit
#' @aliases profit.csv
#' @keywords datasets
#' @examples
#' path <- system.file("extdata", "profit.csv", package = "ds")
#' readr::read_csv(path, n_max = 5, show_col_types = FALSE)
NULL

#' Raw revenue, costs and profit
#'
#' The original CSV used in the data-cleaning example, with revenue, costs and profit by quarter, channel, customer, country and product line.
#'
#' @format CSV file `profit_raw.csv` in the package's `extdata` folder.
#' @source Bundled with the Tools for Analytics course
#' @name profit_raw
#' @aliases profit_raw.csv
#' @keywords datasets
#' @examples
#' path <- system.file("extdata", "profit_raw.csv", package = "ds")
#' readr::read_csv(path, n_max = 5, show_col_types = FALSE)
NULL

#' Department shifts
#'
#' Shift schedules with department name, day, start time and end time.
#'
#' @format CSV file `shifts.csv` in the package's `extdata` folder.
#' @source Bundled with the Tools for Analytics course
#' @name shifts
#' @aliases shifts.csv
#' @keywords datasets
#' @examples
#' path <- system.file("extdata", "shifts.csv", package = "ds")
#' readr::read_csv(path, n_max = 5, show_col_types = FALSE)
NULL

#' Titanic passengers
#'
#' Passenger records with class, survival status, name, sex, age, fare, cabin, port of embarkation and lifeboat.
#'
#' @format CSV file `titanic.csv` in the package's `extdata` folder.
#' @source Bundled with the Tools for Analytics course
#' @name titanic
#' @aliases titanic.csv
#' @keywords datasets
#' @examples
#' path <- system.file("extdata", "titanic.csv", package = "ds")
#' readr::read_csv(path, n_max = 5, show_col_types = FALSE)
NULL

#' World population by country and year
#'
#' Population estimates indexed by country and year.
#'
#' @format CSV file `world_pop.csv` in the package's `extdata` folder.
#' @source Gapminder population data, exported from the Tools for Analytics package's `world_pop` data object.
#' @name world_pop
#' @aliases world_pop.csv
#' @keywords datasets
#' @examples
#' path <- system.file("extdata", "world_pop.csv", package = "ds")
#' readr::read_csv(path, n_max = 5, show_col_types = FALSE)
NULL

#' Postal codes and coordinates
#'
#' Postal codes and place names with latitude and longitude.
#'
#' @format CSV file `zips.csv` in the package's `extdata` folder.
#' @source Exported from the Tools for Analytics package's `zips` data object.
#' @name zips
#' @aliases zips.csv
#' @keywords datasets
#' @examples
#' path <- system.file("extdata", "zips.csv", package = "ds")
#' readr::read_csv(path, n_max = 5, show_col_types = FALSE)
NULL

#' Email campaign orders
#'
#' A synthetic example of two email campaigns with different mixes of new and
#' returning customers. Each of the 2,200 rows represents one delivered email.
#'
#' @format CSV file `campaign_orders.csv` in the package's `extdata` folder.
#'   Columns are `email_id` (unique email identifier), `campaign` (A or B),
#'   `customer_type` (New or Returning), and `ordered` (1 if the recipient
#'   placed an order and 0 otherwise).
#' @source Synthetic teaching example created for Lecture 1 of the Aarhus BSS
#'   Data Science course. The file contains no real customer records.
#' @name campaign_orders
#' @aliases campaign_orders.csv
#' @keywords datasets
#' @examples
#' readr::read_csv(system.file("extdata", "campaign_orders.csv", package = "ds"),
#'                 n_max = 5, show_col_types = FALSE)
NULL
