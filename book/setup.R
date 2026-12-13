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

# Keep bundled source files unchanged while using snake_case in course examples.
snake_case_columns <- function(data) {
  column_names <- names(data) |>
    stringr::str_replace_all("([A-Z]+)([A-Z][a-z])", "\\1_\\2") |>
    stringr::str_replace_all("([a-z0-9])([A-Z])", "\\1_\\2") |>
    stringr::str_replace_all("[^A-Za-z0-9]+", "_") |>
    stringr::str_to_lower() |>
    stringr::str_remove_all("^_|_$")
  names(data) <- column_names
  data
}

link_rcloud_text <- function(module_number) {
  paste0("The original TFA practice project is available on [Posit Cloud][r-cloud-mod",
         module_number, "].")
}

link_slide_file_text <- function(module_number_prefix, module_name) {
  tags$p(tags$a(
    href = paste0("slides/", module_number_prefix,
                  "_", module_name, "-slides.html"),
    "Slides for this module", target = "_blank"))
}

exercises_text <- function() {
  paste0("Exercises to be done after the lecture. Try to solve the exercises yourself before meeting with your study group in tutorial class. ",
         "Expand the Hint or Solution when you need help. ",
         "Create a Quarto exercise file with `ds::use_exercise(\"exercise-1.qmd\")` in the R Console, choosing a different filename for each exercise. ",
         "Open it in RStudio and click **Render**. See the [template instructions](99-a-r-install.qmd#sec-rinstall-exercise) to update the course package or download the file. ",
         "Practice using the shortcuts in Tools > Keyboard Shortcuts Help.")
}
