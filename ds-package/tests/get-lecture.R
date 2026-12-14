library(ds)

expect_error <- function(expr, pattern) {
  error <- tryCatch(force(expr), error = identity)
  stopifnot(inherits(error, "error"), grepl(pattern, conditionMessage(error)))
}

local({
  lecture_dir <- tempfile("ds-lecture-")
  dir.create(lecture_dir)
  on.exit(unlink(lecture_dir, recursive = TRUE))

  result <- withVisible(get_lecture(1, path = lecture_dir))
  copied_file <- file.path(lecture_dir, "lectures", "01.qmd")
  template <- system.file("lectures", "01-template.qmd", package = "ds", mustWork = TRUE)
  stopifnot(
    !result$visible,
    identical(result$value, normalizePath(copied_file, winslash = "/")),
    identical(readBin(copied_file, "raw", file.info(copied_file)$size),
              readBin(template, "raw", file.info(template)$size))
  )

  writeLines("Student answers must be preserved.", copied_file)
  stopifnot(is.null(get_lecture(1, path = lecture_dir)))
  stopifnot(identical(readLines(copied_file), "Student answers must be preserved."))
  lecture_12 <- get_lecture(12, path = lecture_dir)
  stopifnot(
    identical(lecture_12, normalizePath(file.path(lecture_dir, "lectures", "12.qmd"), winslash = "/")),
    file.exists(lecture_12)
  )
  expect_error(get_lecture(1, path = file.path(lecture_dir, "missing")), "existing directory")
  for (invalid in list(NULL, NA, Inf, 0, -1, 1.5, "1", c(1, 2))) {
    expect_error(get_lecture(invalid, path = lecture_dir), "positive whole number")
  }

  unlink(copied_file)
  previous_dir <- setwd(lecture_dir)
  on.exit(setwd(previous_dir), add = TRUE, after = FALSE)
  stopifnot(file.exists(get_lecture(1)))
})
