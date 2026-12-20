here::i_am("slides/setup.R")
source(here::here("scripts", "prepare-slide-assets.R"), local = TRUE)
slide_render_dir <- knitr::opts_knit$get("output.dir")
if (is.null(slide_render_dir)) slide_render_dir <- getwd()
slide_render_dir <- normalizePath(slide_render_dir)
prepare_slide_assets(here::here(), slide_render_dir)
slide_links_file <- here::here("book", "_links.md")

# Resolve images inside the staged deck when publishing, so HTML stays portable.
slide_image_path <- function(filename) {
  if (identical(slide_render_dir, here::here("slides", "_output"))) {
    here::here("slides", "_output", "img", filename)
  } else {
    here::here("slides", "img", filename)
  }
}

# knitr embeds fig.path in the HTML, so express the here-based path relatively.
slide_figure_path <- function(prefix = "figure-") {
  absolute_path <- slide_image_path(prefix)
  output_prefix <- paste0(slide_render_dir, "/")
  if (!startsWith(absolute_path, output_prefix)) {
    stop("Figure output must be inside the slide rendering directory.")
  }
  substring(absolute_path, nchar(output_prefix) + 1L)
}

options(htmltools.dir.version = FALSE, dplyr.print_min = 6,
        dplyr.print_max = 6, width = 78)
knitr::opts_chunk$set(echo = TRUE, fig.width = 6, fig.asp = 0.5,
                     fig.path = slide_figure_path(), out.width = "100%",
                     fig.align = "center", dpi = 300, message = FALSE)
set.seed(1234)
library(countdown)
library(tidyverse)
library(htmltools)
library(kableExtra)
library(conflicted)
conflict_prefer("filter", "dplyr", quiet = TRUE)
conflict_prefer("select", "dplyr", quiet = TRUE)
conflict_prefer("lag", "dplyr", quiet = TRUE)
options(dplyr.summarise.inform = FALSE, readr.show_col_types = FALSE)

# Register the clipboard assets in the HTML head from this hidden setup.
copy_icon <- tags$svg(
  width = "20",
  height = "20",
  viewBox = "0 0 24 24",
  `aria-hidden` = "true",
  tags$rect(width = "24", height = "24", rx = "4", fill = "#23373b"),
  tags$g(
    fill = "none",
    stroke = "#fff",
    `stroke-width` = "1.5",
    `stroke-linejoin` = "round",
    tags$rect(x = "9", y = "8", width = "9", height = "11", rx = "1"),
    tags$path(d = "M 6 15 V 6 A 1 1 0 0 1 7 5 H 14")
  )
)
clipboard <- xaringanExtra::use_clipboard(button_text = as.character(copy_icon))
knitr::knit_meta_add(htmltools::findDependencies(clipboard))

add_footer <- function(lecture_file) {
  deck_file <- basename(knitr::current_input())
  lecture_number <- as.integer(sub("^_?([0-9]+).*", "\\1", deck_file))
  lecture_page <- sub("\\.qmd$", ".html", lecture_file)
  tags$div(class = "my-footer", tags$span(
    tags$a(
      href = paste0("https://bss-bi.github.io/ds/", lecture_page),
      target = "_blank",
      paste0("Slides for Lecture L", lecture_number)
    )
  ))
}
