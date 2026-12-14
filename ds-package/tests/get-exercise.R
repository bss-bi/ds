library(ds)

local({
  project <- tempfile("ds-exercise-")
  dir.create(project)
  previous_dir <- setwd(project)
  on.exit({
    setwd(previous_dir)
    unlink(project, recursive = TRUE)
  })

  destination <- file.path("exercises", "ex-3-4-6.qmd")
  result <- withVisible(get_exercise(number = "3.4.6"))
  stopifnot(
    !result$visible,
    identical(result$value, normalizePath(destination, winslash = "/", mustWork = TRUE)),
    'title: "Exercise 3.4.6 - Title"' %in% readLines(destination)
  )

  writeLines("My answers", destination)
  stopifnot(is.null(get_exercise("3.4.6")), identical(readLines(destination), "My answers"))
  placeholder <- get_exercise()
  stopifnot(
    basename(placeholder) == "ex-n-n-n.qmd",
    'title: "Exercise n.n.n - Title"' %in% readLines(placeholder),
    basename(get_exercise("03.04.06")) == "ex-03-04-06.qmd"
  )
  for (invalid in list("3..4", "3-4-6", "../3", 3.4, NA_character_, NULL)) {
    error <- tryCatch(get_exercise(number = invalid), error = identity)
    stopifnot(inherits(error, "error"))
  }
})
