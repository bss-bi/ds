library(tidyverse)
library(htmltools)
library(conflicted)
conflict_prefer("filter", "dplyr", quiet = TRUE)
conflict_prefer("select", "dplyr", quiet = TRUE)
conflict_prefer("lag", "dplyr", quiet = TRUE)
knitr::opts_chunk$set(comment = "#>", collapse = TRUE, fig.align = "center",
                      fig.show = "hold")
options(dplyr.summarise.inform = FALSE, readr.show_col_types = FALSE,
        width = 100, digits = 3, knitr.kable.NA = "", crayon.enabled = FALSE)
set.seed(2026)

link_slide_file_text <- function(module_number_prefix, module_name) {
  tags$p(tags$a(
    href = paste0("slides/", module_number_prefix,
                  "_", module_name, "-slides.html"),
    "Slides for this module", target = "_blank"))
}

#' Link available slide translations in the order used throughout the book.
#'
#' The book is built before the slides, so check the source decks. The slide
#' build verifies that every linked HTML file was actually rendered.
#' @param number Lecture number, with or without a leading zero.
#' @param title English lecture title.
#' @param root Course repository root.
#' @return Markdown for the lecture heading and links, or an empty string.
lecture_slide_links <- function(number, title, root = here::here()) {
  number <- as.integer(number)
  labels <- c(uk = "English", dk = "Dansk")
  stems <- sprintf("%02d-slides-%s", number, names(labels))
  available <- file.exists(file.path(root, "book", "slides", paste0(stems, ".qmd")))
  if (!any(available)) return("")
  links <- sprintf("[%s](slides/%s.html)", labels[available], stems[available])
  sprintf("### Lecture %d – %s\n\n**Lecture slides** · %s\n\n",
          number, title, paste(links, collapse = " | "))
}
