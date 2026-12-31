# Regression checks for the student template and presenter-note generator.
# Run from the repository root: Rscript scripts/test-lecture-templates.R
#
# No slide code is executed. Construct small, isolated repositories in temporary
# directories, then assert the generated Markdown, migration behaviour and
# image paths. This makes deliberate incomplete chunks safe to test.
source("scripts/generate-lecture-templates.R")

# Legacy xaringan fixtures: test both extraction and compatibility paths while
# xaringan decks remain in the repository.
local({
  root <- tempfile("lecture-template-test-")
  dir.create(file.path(root, "slides"), recursive = TRUE)
  dir.create(file.path(root, "book"))
  on.exit(unlink(root, recursive = TRUE))
  # Simulate nested chapters, an unpublished lecture and an appendix to test
  # selection by the book's actual chapter configuration.
  config <- file.path(root, "book/_quarto.yml")
  writeLines(c("book:", "  chapters:", "    - part: Introduction",
               "      chapters:", "        - 01.qmd", "        # - 08.qmd",
               "  appendices:", "    - 09.qmd"), config)
  writeLines("## Your turn - Unlisted", file.path(root, "slides/08-slides.Rmd"))
  writeLines("## Your turn - Appendix", file.path(root, "slides/09-slides.Rmd"))
  writeLines("[course]: https://bss-bi.github.io/ds/", file.path(root, "book/_links.md"))
  file.copy("book/img/logo.png", file.path(root, "slides/logo.png"))
  source <- file.path(root, "slides/01-slides.Rmd")
  # Include slide separators and notes markers inside literal examples;
  # annotations on ordinary slides; incremental slides; timers; and both
  # Quarto and legacy knitr chunk options.
  writeLines(c(
    "---", "title: Test deck", "output:", "  xaringan::moon_reader:",
    "    nature:", "      countIncrementalSlides: false", "---",
    "layout: true", "Footer", "---",
    "## Not selected", ".your-turn[", "Do not copy this box.", "]", "---",
    "## Ordinary slide", "Ordinary slide content.", "???", "Teaching reminder.", "---",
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
    "| A | B |", "|---|---|", "| 1 | 2 |", "???", "  "
  ), source)
  # Test migration from both earlier handout names, while verifying that
  # a similarly named handwritten file is not deleted.
  legacy <- file.path(root, "slides", "01-slides-solution.qmd")
  writeLines(c(lecture_document_header(legacy), "Old generated solution."), legacy)
  old_notes <- file.path(root, "slides", "01-slides-notes.qmd")
  old_header <- lecture_document_header(old_notes)
  old_header[old_header == "    toc: false"] <- "    toc: true"
  writeLines(c(old_header, "Old generated notes."), old_notes)
  old_html <- sub("\\.qmd$", ".html", old_notes)
  writeLines("Old rendered notes.", old_html)
  handwritten <- file.path(root, "slides", "03-slides-notes.qmd")
  writeLines("Hand-written notes.", handwritten)
  files <- generate_lecture_templates(root)
  stopifnot(length(files) == 1L, basename(files) == "01-template.qmd")
  notes_dir <- file.path(root, "book", "slides-notes")
  notes <- file.path(notes_dir, "01-slides-notes.qmd")
  notes_config <- file.path(notes_dir, "_quarto.yml")
  config_parsed <- yaml::read_yaml(notes_config)
  stopifnot(
    identical(config_parsed$project$type, "default"),
    identical(config_parsed$project$render, "*-slides-notes*.qmd"),
    identical(config_parsed$format$html$css, "slides-notes.css"),
    !file.exists(old_notes), !file.exists(old_html),
    identical(readLines(handwritten), "Hand-written notes.")
  )
  notes_text <- readLines(notes)
  text <- readLines(files)
  # Explicitly marked executable teaching examples preserve their eval
  # settings and restore literal inline code for students.
  example <- convert_lecture_slide(c(
    "<!-- lecture-template: executable examples -->",
    "```r", "#| echo: false", "#| eval: true", "actual_orders <- 110", "```",
    "Difference: `{r} actual_orders - 100`."
  ), source, root)
  # Validate the student/instructor separation, links, code conversion,
  # displayed slide numbers, and exclusion of slide-only presentation markup.
  stopifnot(
    identical(example, c("```{r}", "#| echo: false", "#| eval: true",
                         "actual_orders <- 110", "```", "Difference: `{r} actual_orders - 100`.")),
    identical(text[grepl("^## Your turn", text)],
              c("## Your turn - First question", "## Your turn - Second question")),
    !any(grepl("SECRET SOLUTION|Only run in the solution|Legacy evaluation option|Do not copy|countdown|Not a slide heading|Teaching reminder", text)),
    any(grepl("https://bss-bi.github.io/ds/01.html", text, fixed = TRUE)),
    any(grepl("data:image/png;base64,", text, fixed = TRUE)),
    "[course]: https://bss-bi.github.io/ds/" %in% text,
    "Keep this question." %in% text,
    "Keep this question." %in% notes_text,
    "![Logo](../../slides/logo.png)" %in% notes_text,
    sum(grepl("^:{4,} \\{\\.slide-preview\\}$", notes_text)) == 2L,
    "::: {.question}" %in% notes_text,
    !any(grepl("\\.slide-preview|\\.question", text)),
    !any(grepl("data:image/png;base64,", notes_text, fixed = TRUE)),
    !any(grepl("callout-note|Generated from slides|### Your answer|Write your code here", c(text, notes_text))),
    identical(text[match("<!--", text) + 1L],
              "Save this file in your course project and replace the author above with your name."),
    "-->" %in% text,
    "#| label: \"incomplete\"" %in% text,
    "#| echo: true" %in% text,
    !"#| eval: true" %in% text,
    "x <-" %in% text,
    "| 1 | 2 |" %in% text,
    all(c("---", "???") %in% text),
    'title: "Lecture 1 - Presenter notes"' %in% notes_text,
    "    toc: false" %in% notes_text,
    "    toc: true" %in% text,
    identical(notes_text[grepl("^## ", notes_text)],
              c("## Ordinary slide (Slide 3)", "## Your turn - First question (Slide 5)")),
    all(c("Ordinary slide content.", "Teaching reminder.", "SECRET SOLUTION") %in% notes_text),
    all(notes_text[match(c('cat("Only run in the solution")',
                           'cat("Legacy evaluation option")'), notes_text) - 1L] == "#| eval: true"),
    !any(grepl("Guiding solution pending|Second question|countdown|Do not copy", notes_text)),
    sum(notes_text == "### Guiding solution and presenter notes") == 2L,
    !file.exists(legacy),
    !"### Your answer" %in% notes_text
  )
  # Count incremented views only when configured, and keep direct notes once.
  numbered <- presenter_note_slides(c(
    "---", "output:", "  xaringan::moon_reader:", "    seal: false", "---",
    "## Incremental", "???", "First note", "--", "More content", "???", "Second note",
    "---", "count: false", "# Uncounted slide", "???", "Uncounted note",
    "---", "No heading", "???", "Untitled note"
  ))
  stopifnot(
    identical(vapply(numbered, `[[`, integer(1), "number"), c(1L, 2L, 2L, 3L)),
    identical(numbered[[2]]$notes, "Second note"),
    "## Incremental" %in% numbered[[2]]$body,
    all(c("# Uncounted slide (Slide 2)", "## Guiding solution and presenter notes") %in%
          convert_presenter_slide(numbered[[3]], source, root)),
    "## Slide 3" %in% convert_presenter_slide(numbered[[4]], source, root)
  )
  uncounted <- presenter_note_slides(c(
    "---", "output:", "  xaringan::moon_reader:", "    nature:",
    "      countIncrementalSlides: false", "---",
    "## Incremental", "???", "First note", "--", "More content", "???", "Second note"
  ))
  stopifnot(length(uncounted) == 1L, uncounted[[1]]$number == 2L,
            identical(uncounted[[1]]$notes, c("First note", "Second note")),
            "More content" %in% uncounted[[1]]$body)
  # A second generation must produce byte-identical output without rewriting it.
  # The manually maintained stylesheet must never be regenerated.
  notes_css <- file.path(notes_dir, "slides-notes.css")
  writeLines(".slide-preview { color: black; }", notes_css)
  previous_time <- file.info(c(files, notes, notes_config, notes_css))$mtime
  generate_lecture_templates(root)
  stopifnot(identical(readLines(files), text), identical(readLines(notes), notes_text),
            identical(readLines(notes_css), ".slide-preview { color: black; }"),
            identical(file.info(c(files, notes, notes_config, notes_css))$mtime, previous_time))
  # Registering lectures includes them even before any slide deck exists.
  writeLines(c("book:", "  chapters:", "    - 01.qmd", "    - 02.qmd", "    - 08.qmd"), config)
  registered <- generate_lecture_templates(root)
  starter <- file.path(dirname(files), "02-template.qmd")
  starter_text <- readLines(starter)
  stopifnot(
    setequal(basename(registered), c("01-template.qmd", "02-template.qmd", "08-template.qmd")),
    identical(head(starter_text, length(lecture_document_header(starter))),
              lecture_document_header(starter)),
    !any(grepl("^## Your turn", starter_text)),
    !file.exists(file.path(notes_dir, "02-slides-notes.qmd"))
  )
  writeLines(c("book:", "  chapters:", "    - 01.qmd"), config)
  stopifnot(identical(generate_lecture_templates(root), files),
            !file.exists(starter),
            !file.exists(file.path(dirname(files), "08-template.qmd")))
  # A lecture without interactions retains its starter and any presenter notes.
  writeLines(c("## Ordinary slide", "???", "Teaching reminder."), source)
  stopifnot(identical(generate_lecture_templates(root), files), file.exists(notes),
            !any(grepl("^## Your turn", readLines(files))))
  blank_text <- readLines(files)
  # Removing the notes must remove the obsolete generated file.
  notes_html <- sub("\\.qmd$", ".html", notes)
  writeLines("Rendered notes.", notes_html)
  writeLines("## Ordinary slide", source)
  stopifnot(identical(generate_lecture_templates(root), files),
            identical(readLines(files), blank_text), !file.exists(notes), !file.exists(notes_html))
  # Removing and recreating the deck retains and then populates the starter.
  unlink(source)
  stopifnot(identical(generate_lecture_templates(root), files),
            identical(readLines(files), blank_text), !file.exists(notes))
  writeLines("## Your turn - New", source)
  stopifnot(identical(generate_lecture_templates(root), files),
            "## Your turn - New" %in% readLines(files), !file.exists(notes))
  # Never overwrite a hand-written file that happens to use the target name.
  generated_text <- readLines(files)
  writeLines("Student answers", files)
  error <- tryCatch(generate_lecture_templates(root), error = identity)
  stopifnot(inherits(error, "error"), readLines(files) == "Student answers")
  writeLines(generated_text, files)
  writeLines(c("## Ordinary slide", "???", "Teaching reminder."), source)
  writeLines("Private notes", notes)
  error <- tryCatch(generate_lecture_templates(root), error = identity)
  stopifnot(inherits(error, "error"),
            grepl(normalizePath(notes), conditionMessage(error), fixed = TRUE),
            readLines(notes) == "Private notes")
})

# RevealJS uses headings rather than remark's separators and private notes divs.
# Test the private notes parser and coexistence with a legacy xaringan deck.
local({
  root <- tempfile("reveal-template-test-")
  dir.create(file.path(root, "book", "img"), recursive = TRUE)
  dir.create(file.path(root, "book", "slides"))
  dir.create(file.path(root, "slides"))
  on.exit(unlink(root, recursive = TRUE))
  writeLines(c("book:", "  chapters:", "    - 01.qmd", "    - 02.qmd"),
             file.path(root, "book", "_quarto.yml"))
  writeLines("[course]: https://bss-bi.github.io/ds/", file.path(root, "book", "_links.md"))
  file.copy("book/img/logo.png", file.path(root, "book", "img", "logo.png"))
  writeLines(c("project:", "  type: default", "format:", "  revealjs:",
               "    slide-level: 2"), file.path(root, "book", "slides", "_quarto.yml"))
  reveal <- file.path(root, "book", "slides", "01-slides-uk.qmd")
  # Include nested columns, an annotated ordinary slide, literal code that
  # resembles Markdown markup, and blank notes that must not create a handout
  # section.
  writeLines(c(
    "---", "title: A RevealJS deck", "---",
    "```{r}", "#| include: false", "x <- 1", "```",
    "## Ordinary slide", ":::: {.columns}", "::: {.column width=\"50%\"}",
    "![Logo](img/logo.png)", ":::", "::::", "::: {.private}", "Teaching reminder.", ":::",
    "## Your turn - Quarto example", "<!-- lecture-template: executable examples -->",
    "```r", "#| eval: true", "x <- 1", "```",
    "Value: <code>&#96;{r} x&#96;</code>.",
    "::: {.question}", "Explain the output.", ":::",
    ":::: {.private}", "::: {.question}", "SECRET SOLUTION", ":::", "```text", "## Not a slide", ":::", "```", "::::",
    "---", "## Your turn - Another question", "```text", "::: {.private}", "```", "::: {.private}", " ", ":::"
  ), reveal)
  writeLines(c("## Your turn - Legacy", "???", "Legacy notes"),
             file.path(root, "slides", "02-slides.Rmd"))
  danish <- sub("-uk.qmd", "-dk.qmd", reveal, fixed = TRUE)
  dk_lines <- sub("Teaching reminder.", "Husk dette.", readLines(reveal), fixed = TRUE)
  dk_lines <- sub("Your turn", "Din tur", dk_lines, fixed = TRUE)
  writeLines(dk_lines, danish)
  templates <- generate_lecture_templates(root)
  stopifnot(setequal(basename(templates), c("01-template.qmd", "02-template.qmd")))
  student <- readLines(templates[basename(templates) == "01-template.qmd"])
  notes_dir <- file.path(root, "book", "slides-notes")
  notes <- readLines(file.path(notes_dir, "01-slides-notes-uk.qmd"))
  dk <- readLines(file.path(notes_dir, "01-slides-notes-dk.qmd"))
  stopifnot(
    "lang: en-GB" %in% notes, "lang: da" %in% dk,
    'title: "Forelæsning 1 - Undervisernoter"' %in% dk,
    "Husk dette." %in% dk, !"Husk dette." %in% notes,
    "## Din tur - Quarto example (Slide 3)" %in% dk,
    !any(grepl("^## Din tur", student)),
    sum(dk == "### Vejledende løsning og undervisernoter") == 2L
  )
  # Both source formats must produce templates; only the instructor document
  # should contain notes, with the original slide title and displayed number.
  stopifnot(
    identical(student[grepl("^## Your turn", student)],
              c("## Your turn - Quarto example", "## Your turn - Another question")),
    all(c("Value: `{r} x`.", "Explain the output.", "#| eval: true") %in% student),
    !any(grepl("SECRET SOLUTION|Teaching reminder|\\.question|\\.slide-preview", student)),
    sum(student == "::: {.private}") == 1L,
    all(c("## Ordinary slide (Slide 2)", "## Your turn - Quarto example (Slide 3)",
          "![Logo](../img/logo.png)", "SECRET SOLUTION", "Teaching reminder.") %in% notes),
    !any(grepl("Another question", notes)),
    # Retain nested static layout divs inside the preview and ensure the
    # outer fence is longer than the existing columns fence.
    all(c("::::: {.slide-preview}", ":::: {.columns}",
          '::: {.column width="50%"}', "::: {.question}") %in% notes),
    sum(grepl("^:{4,} \\{\\.slide-preview\\}$", notes)) == 2L,
    !any(grepl("\\.columns|\\.column", student)),
    sum(notes == "### Guiding solution and presenter notes") == 2L
  )
  stopifnot(file.exists(file.path(notes_dir, "02-slides-notes.qmd")))
  # The Danish-only fallback still recognises the translated interaction.
  unlink(reveal)
  generate_lecture_templates(root)
  stopifnot(any(grepl("^## Din tur", readLines(file.path(root, "ds-package",
    "inst", "lectures", "01-template.qmd")))))
  # Handouts can be generated without any image copies. The Quarto hook then
  # stages the same canonical files for interactive and batch rendering.
  stopifnot(!dir.exists(file.path(root, "book", "slides", "img")))
  source("scripts/prepare-slide-assets.R", local = TRUE)
  assets <- prepare_reveal_assets(root)
  stopifnot(identical(unname(tools::md5sum(assets)),
                      unname(tools::md5sum(file.path(root, "book", "img", "logo.png")))))
})

message("Lecture template extraction checks passed.")
