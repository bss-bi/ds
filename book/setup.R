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

