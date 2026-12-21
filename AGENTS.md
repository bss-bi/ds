# Repository instructions

This repository contains the Data Science course for Aarhus BSS and its local
R data package, `ds`. 

Files may contain instructions using [AI ... ] syntax.

## R

- Format code using tidyverse style.
- Use snake_case.
- Use `here` package to locate files.
- Read datasets from the local `ds` package. 
- Explain the purpose of your code and any choices that would be difficult for 
  another reader to infer. Document functions using roxygen2. 

## Quarto

- Put chunk options using yaml style, e.g. #| label: fig-scatter or #| eval: false.

## Course notes

- Course notes are given in the `book` folder using `bookdown`.
- Put shared chapter helpers in `book/setup.R`. Each executable chapter must load
  its own setup and work in a fresh R session.
- The root `DESCRIPTION` declares book build dependencies. The installable course
  package has its own `ds-package/DESCRIPTION`.
- A Quarto markdown file is created for each lecture. 
  - First section is "Learning goals".
  - Next a section "What to do before the lecture"
  - The last subsection in "What to do before class" is "Files needed for the lecture" with links to the lecture slides and quarto files.
  - Last section is the exercises.
- Use Quarto references: `sec-` identifiers for sections and `fig-`/`tbl-` labels
  for figures and tables. Keep cross-chapter links valid when renaming identifiers.
  - Use `sec-mod-` for top-level section references and `sec-` for lower-level 
    section references (here we drop the `mod` prefix). That is, if we use 
    `sec-mod-intro` at top-level, lower-level references will start with `sec-intro`.
- Use collapsible warning callouts for hints and solutions:

  ```markdown
  ::: {.callout-warning collapse="true" title="Solution"}
  Explanation and, when needed, an R code chunk.
  :::
  ```

  Set `title="Hint"` for hints. 
- Keep incomplete exercise code and intentionally interactive examples
  unevaluated with `eval: false`. Do not suppress errors globally
  to make a build succeed.
- Use emph for e.g. *File > New Project > New Directory > New Project* and not bold.
  
## Package, data and dependencies

- Store course data in `ds-package/inst/extdata` and load CSV files explicitly with
  `readr::read_csv(system.file("extdata", "file.csv", package = "ds"))`.
- Document dataset sources and format changes in both
  `ds-package/DATA-SOURCES.md` and `ds-package/inst/DATA-SOURCES.md`. Preserve
  bundled license notices.
- For new rendering dependencies, update the root `DESCRIPTION`, install them in
  the project environment and run `renv::snapshot()`.
- Keep the local `ds` package excluded from the renv snapshot. The build installs
  the current `ds-package/` checkout before rendering.
- Use roxygen2 for documenting package functions and datasets. 

## Validation

Run commands from the repository root unless stated otherwise.

- For executable content or build changes, run `Rscript scripts/render-book.R`.
  The result is `book/_book/index.html`.
- For focused chapter changes, render that chapter first; use a full build when
  changing shared setup, configuration, dependencies or cross-chapter references.
- Inspect affected output for missing images, broken links, unresolved references
  and working hint/solution callouts. Preserve intended code execution behaviour.
- After package changes, install it and verify affected dataset imports. For
  package code or metadata changes, build `ds-package` with `R CMD build`, then
  run `R CMD check --no-manual` on the resulting archive in a temporary directory.
- Documentation-only edits need link/path checks and `git diff --check`; a full
  book rebuild is unnecessary.

## Publishing and generated files

- `.github/workflows/render_book.yml` restores renv, installs the local package,
  renders the book and publishes it to `gh-pages` on pushes to `main`.
- Keep local and CI builds on the same dependency definitions. When changing the
  R version, keep the workflow and `renv.lock` aligned.
- After a requested push, check the workflow result and fix build failures before
  reporting publication as successful.
- Keep `book/_book/`, `book/.quarto/`, knitr caches, generated figures and package
  build/check artifacts out of commits on `main`.
- Preserve unrelated user edits and untracked files.

## Lecture slides

- Use Quarto RevealJS for new lecture decks, saved as `book/slides/NN-slides-uk.qmd`.
  Keep slide images directly in `book/img/` (no subfolders) and use
  `book/slides/reveal.scss` for shared RevealJS styling. `book/slides/_quarto.yml`
  is a separate Quarto project so the RStudio Render button works. Its pre-render
  hook stages image copies in `book/slides/img/` and regenerates the student
  templates and presenter notes. Quarto writes to
  `book/slides/_output/`; keep both generated directories out of commits. Legacy xaringan decks
  still use `slides/setup.R` and `slides/slides.css`.
- Read shared link definitions directly from `book/_links.md`;
- `Rscript scripts/render-slides.R` installs the local package and renders the
  decks and index, staging slides temporarily and publishing them
  under `book/_book/slides/`. `Rscript scripts/render-book.R` builds both book and slides.
- Only check slide layout when translating slides into Danish, and only
  inspect the Danish deck. For other changes, validate rendering, links and
  functionality. Rebuild all decks after shared changes.
- The build generates `ds-package/inst/lectures/NN-template.qmd` for every
  lecture listed under `book.chapters` in `book/_quarto.yml`, even before slides
  are available. It includes "Your turn" slide interactions, retaining the
  headings and omitting presenter notes. Edit the slides and commit the updated
  generated templates. To regenerate without rendering, run
  `Rscript scripts/generate-lecture-templates.R`. Students copy
  the result to `lectures/01.qmd` with `ds::get_lecture(1)` or download it from the book.
  Put guiding solutions and presenter notes in `::: {.notes}` blocks on
  RevealJS slides (after `???` on legacy xaringan slides).
  The generator includes every slide with non-empty presenter notes in
  `book/slides-notes/NN-slides-notes-{uk,dk}.qmd`, retaining the slide content and adding its
  displayed slide number and a "Guiding solution and presenter notes" heading.
  The slide content is wrapped in a static `.slide-preview` div with RevealJS-like
  styling from the manually maintained `book/slides-notes/slides-notes.css`;
  preserve static layout classes without loading RevealJS JavaScript.
  The generator also creates an independent HTML Quarto project there so
  notes can be rendered in RStudio. Track the stylesheet only; keep all
  generated files in `book/slides-notes/` ignored by Git and exclude the
  entire directory from website publication.
  The website downloads and the package contain the student templates. The rendered slides
  still include the presenter notes. Add a timer to the slides using `countdown(...)`

### Translating slides to Danish

- Copy `book/slides/NN-slides-uk.qmd` to `NN-slides-dk.qmd`. Set `lang: da`
  and update the path in `here::i_am()`. Use `lang: en-GB` for English.
- Translate explanations, headings, alternative text and presenter notes,
  including guiding solutions. Translate all slide interactions, including
  “Your turn” headings (use “Din tur”) and questions. Keep the book exercises
  in English. Preserve code, code comments and links. The English deck is the
  source of the shared student template when both languages exist.
- Keep the same slide order and shared assets. Generate one student template
  and separate QMD and HTML presenter notes for each language. Omit PDFs.
- Run `Rscript scripts/render-book.R`. Check the book links. Inspect only the
  rendered Danish deck at 1280 × 720 for text overflow, clipped images and overlap
  with the footer or logo. Correct any issues and check the slides again.
