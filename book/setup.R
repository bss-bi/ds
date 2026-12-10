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

link_rcloud_text <- function(module_number) {
  paste0("The original TFA practice project is available on [Posit Cloud][r-cloud-mod",
         module_number, "].")
}
link_slide_file_text <- function(module_number_prefix, module_name) {
  tags$p(tags$a(
    href = paste0("https://bss-osca.github.io/tfa/slides/", module_number_prefix,
                  "_", module_name, "-slides.html"),
    "Slides for this module (original TFA course)", target = "_blank"))
}
exercises_r_text <- function(project_name_prefix) {
  paste0("Try the exercises yourself before meeting your study group. ",
         "Expand the Hint or Solution callouts when you need help. ",
         "Use the DS Exercise template from File > New File > R Markdown > From Template. ",
         "Practice using the shortcuts in Tools > Keyboard Shortcuts Help.")
}
