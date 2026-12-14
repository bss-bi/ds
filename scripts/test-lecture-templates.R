# Focused regression checks for slide extraction; no slide code is executed.
source("scripts/generate-lecture-templates.R")

local({
  root <- tempfile("lecture-template-test-")
  dir.create(file.path(root, "slides"), recursive = TRUE)
  dir.create(file.path(root, "book"))
  on.exit(unlink(root, recursive = TRUE))
  config <- file.path(root, "book/_quarto.yml")
  writeLines(c("book:", "  chapters:", "    - part: Introduction",
               "      chapters:", "        - 01.qmd", "        # - 08.qmd",
               "  appendices:", "    - 09.qmd"), config)
  writeLines("## Your turn - Unlisted", file.path(root, "slides/08-slides.Rmd"))
  writeLines("## Your turn - Appendix", file.path(root, "slides/09-slides.Rmd"))
  writeLines("[course]: https://bss-bi.github.io/ds/", file.path(root, "book/_links.md"))
  file.copy("book/img/logo.png", file.path(root, "slides/logo.png"))
  source <- file.path(root, "slides/01-slides.Rmd")
  writeLines(c(
    "---", "title: Test deck", "---",
    "## Not selected", ".your-turn[", "Do not copy this box.", "]", "---",
    "```markdown", "## Your turn - Not a slide heading", "---", "```", "---",
    "## Your turn - First question", ".question[", "Keep this question.",
    "[Notes](../01.html)", "[Course][course]", "![Logo](logo.png)", "]", "--",
    "```{r incomplete, echo=TRUE, eval=TRUE}", "x <-", "```",
    "```{r}", "countdown::countdown(minutes = 3)", "```",
    "```text", "---", "???", "```",
    "???", "SECRET SOLUTION", "",
    "```{r}", "#| eval: true", 'cat("Only run in the solution")', "```", "",
    "```{r, eval=TRUE}", 'cat("Legacy evaluation option")', "```", "---",
    "## Your turn - Second question", "Keep this table.",
    "| A | B |", "|---|---|", "| 1 | 2 |"
  ), source)
  files <- generate_lecture_templates(root)
  stopifnot(length(files) == 1L, basename(files) == "01-template.qmd")
  solution <- file.path(root, "slides", "01-slides-solution.qmd")
  solution_text <- readLines(solution)
  text <- readLines(files)
  example <- convert_lecture_slide(c(
    "<!-- lecture-template: executable examples -->",
    "```r", "#| echo: false", "#| eval: true", "actual_orders <- 110", "```",
    "Difference: `{r} actual_orders - 100`."
  ), source, root)
  stopifnot(
    identical(example, c("```{r}", "#| echo: false", "#| eval: true",
                         "actual_orders <- 110", "```", "Difference: `{r} actual_orders - 100`.")),
    identical(text[grepl("^## Your turn", text)],
              c("## Your turn - First question", "## Your turn - Second question")),
    !any(grepl("SECRET SOLUTION|Only run in the solution|Legacy evaluation option|Do not copy|countdown|Not a slide heading", text)),
    any(grepl("https://bss-bi.github.io/ds/01.html", text, fixed = TRUE)),
    any(grepl("data:image/png;base64,", text, fixed = TRUE)),
    "[course]: https://bss-bi.github.io/ds/" %in% text,
    "Keep this question." %in% text,
    "Keep this question." %in% solution_text,
    !any(grepl("callout-note|Generated from slides|### Your answer|Write your code here", c(text, solution_text))),
    identical(text[match("<!--", text) + 1L],
              "Save this file in your course project and replace the author above with your name."),
    "-->" %in% text,
    "#| label: \"incomplete\"" %in% text,
    "#| echo: true" %in% text,
    !"#| eval: true" %in% text,
    "x <-" %in% text,
    "| 1 | 2 |" %in% text,
    all(c("---", "???") %in% text),
    identical(solution_text[grepl("^## Your turn", solution_text)],
              text[grepl("^## Your turn", text)]),
    "SECRET SOLUTION" %in% solution_text,
    all(solution_text[match(c('cat("Only run in the solution")',
                              'cat("Legacy evaluation option")'), solution_text) - 1L] == "#| eval: true"),
    "*Guiding solution pending.*" %in% solution_text,
    sum(solution_text == "### Guiding solution") == 2L,
    !"### Your answer" %in% solution_text
  )
  # A second generation must produce byte-identical output without rewriting it.
  previous_time <- file.info(files)$mtime
  generate_lecture_templates(root)
  stopifnot(identical(readLines(files), text), identical(file.info(files)$mtime, previous_time))
  # Registering another lecture includes it until it is removed again.
  writeLines(c("book:", "  chapters:", "    - 01.qmd", "    - 08.qmd"), config)
  stopifnot(setequal(basename(generate_lecture_templates(root)),
                     c("01-template.qmd", "08-template.qmd")))
  writeLines(c("book:", "  chapters:", "    - 01.qmd"), config)
  stopifnot(identical(generate_lecture_templates(root), files),
            !file.exists(file.path(dirname(files), "08-template.qmd")))
  # Removing the qualifying headings must remove the obsolete generated file.
  writeLines("## Ordinary slide", source)
  stopifnot(length(generate_lecture_templates(root)) == 0L,
            !file.exists(files), !file.exists(solution))
  # Never overwrite a hand-written file that happens to use the target name.
  writeLines("## Your turn - New", source)
  writeLines("Student answers", files)
  error <- tryCatch(generate_lecture_templates(root), error = identity)
  stopifnot(inherits(error, "error"), readLines(files) == "Student answers")
})

message("Lecture template extraction checks passed.")
