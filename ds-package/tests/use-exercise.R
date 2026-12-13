library(ds)

expect_error <- function(expr, pattern) {
  error <- tryCatch(force(expr), error = identity)
  stopifnot(inherits(error, "error"), grepl(pattern, conditionMessage(error)))
}

local({
  exercise_dir <- tempfile("ds-exercise-")
  dir.create(exercise_dir)
  on.exit(unlink(exercise_dir, recursive = TRUE))
  previous_dir <- setwd(exercise_dir)
  on.exit(setwd(previous_dir), add = TRUE, after = FALSE)

  template <- system.file("templates", "exercise.qmd", package = "ds", mustWork = TRUE)
  template_bytes <- readBin(template, "raw", file.info(template)$size)
  result <- withVisible(use_exercise())
  stopifnot(
    !result$visible,
    identical(result$value, normalizePath("exercise.qmd", winslash = "/")),
    identical(readBin(result$value, "raw", file.info(result$value)$size), template_bytes)
  )

  writeLines("My answers", "exercise.qmd")
  expect_error(use_exercise(), "already exists")
  stopifnot(identical(readLines("exercise.qmd"), "My answers"))
  custom_file <- use_exercise("exercise 2.qmd")
  stopifnot(basename(custom_file) == "exercise 2.qmd")
  dir.create("answers")
  nested_file <- use_exercise(file.path(exercise_dir, "answers", "exercise-3.qmd"))
  stopifnot(file.exists(nested_file))
  dir.create("directory.qmd")
  expect_error(use_exercise("directory.qmd"), "already exists")
  expect_error(use_exercise("missing/exercise.qmd"), "directory must already exist")
  for (invalid in list(NULL, NA, 1, "", "exercise.Rmd", "exercise", c("a.qmd", "b.qmd"))) {
    expect_error(use_exercise(invalid), "single filename")
  }
  stopifnot(identical(readBin(template, "raw", file.info(template)$size), template_bytes))
  stopifnot(!dir.exists(system.file("rmarkdown", "templates", "exercise", package = "ds")))
})
