# Building the course book

Open `ds.Rproj`, then restore the R environment once:

```r
renv::restore()
```

From the repository root, install the local data package and compile all chapters and slide decks:

```r
source("scripts/render-book.R")
```

Or run `Rscript scripts/render-book.R` in a terminal. The script uses Quarto from
PATH or QUARTO_PATH, and can find the macOS RStudio bundle. Install Quarto from
https://quarto.org/docs/get-started/ if it is unavailable.

Open `book/_book/index.html` to view the result. After the initial build, use
`quarto::quarto_preview("book")` while editing. Run the build script again after
changing datasets or package templates, so the installed `ds` package is current.

## Data package

Course data live in `ds-package/inst/extdata`. Import a dataset with:

```r
companies <- readr::read_csv(
  system.file("extdata", "companies.csv", package = "ds")
)
```

See `ds-package/DATA-SOURCES.md` for provenance. CSV imports do not preserve
factor classes from R objects; convert columns to factors when an example needs
them. `persons.csv` deliberately retains its original encoding for the encoding
exercise. The coronavirus example uses a fixed compressed CSV snapshot and
measures recent periods relative to the last observation in that snapshot.

The local package is installed from source on every build. It is intentionally
excluded from renv's snapshot because GitHub Actions installs the current checkout
rather than restoring an external copy. R dependencies are declared in the root
DESCRIPTION; after adding one, install it and run `renv::snapshot()`.

## Migration scope

The introduction and chapters 07 through 14 were imported from the TFA book.
Learning-path diagrams and Google Sheets sections, exercises and helpers were
excluded. Hints and solutions use the same collapsible warning callouts as the RL
book. Each chapter sources its own setup and can execute in a fresh R session.

The original course descriptions, external resources and R Markdown teaching
material are retained, with Data Science book metadata and DS package references.
References to omitted TFA chapters link to the original published course.
The original acknowledgements and content license are retained in the introduction.
The DS Exercise template is now a standalone Quarto document, created with
`ds::use_exercise()` or downloaded from the website. The old R Markdown template
and its RStudio menu registration have been removed.

## Lecture and exercise templates

Lecture templates are generated from the slide sources. Add a heading starting
with `Your turn` (for example `## Your turn - Compare two campaigns`) to each
slide to include. Only the first heading of a slide selects it; a `.your-turn[...]`
box alone does not. Keep student-facing content before `???`; presenter notes,
including solutions, are excluded. Write xaringan wrappers on their own lines.

Run `Rscript scripts/generate-lecture-templates.R` to generate the tracked package
files, such as `ds-package/inst/lectures/01-template.qmd`. Edit the slides, never
these generated files, and commit updated templates so GitHub package installs
include the latest content. Decks with the same two-digit lecture number are
combined in filename order. Decks without matching slides produce no template.

The generator preserves Your turn headings, questions, tables and code, converts
question boxes to Quarto callouts, removes countdown chunks and reveal markers,
and adds Your answer sections. Code starts unevaluated. Keep countdowns in their
own chunks and use YAML chunk options for expressions. Local Markdown images
are embedded in the QMD; relative navigation links target the course website.
Inline R must be replaced with student-facing text in selected slides. Selected
code must work without the slide setup; use course data from the ds package.

The full book build and standalone slide build regenerate templates before
installing the local package. Quarto's pre-render hook also regenerates them for
direct book renders/previews. A direct book preview refreshes website downloads;
reinstall ds to refresh an already installed package. The hooks in
`scripts/publish-lecture-templates.R` stage `inst/lectures/NN-template.qmd` and
`inst/templates/exercise.qmd` in ignored `book/downloads/`, then publish them to
`book/_book/downloads/`. The package and website use the same generated files.

Students use `ds::use_lecture(1)` to create `01-template.qmd`, or download that
same file from the lecture page. Existing student files are never overwritten.
Add download links for future lectures using the matching `NN-template.qmd`
filename. The QMD download links use raw HTML to prevent chapter-link rewriting.
Run `Rscript scripts/test-lecture-templates.R` to check the extraction rules.

The general exercise source is `ds-package/inst/templates/exercise.qmd`.
`ds::use_exercise()` copies it to `exercise.qmd`, or accepts a custom filename such
as `ds::use_exercise("exercise-2.qmd")`. Existing files are preserved. The install
appendix includes its download link and package-update instructions, shared in
`book/_exercise-template.qmd`. Update this source template to change both the
package copy and the website download.

## GitHub Actions

`.github/workflows/render_book.yml` restores renv, installs the local package,
compiles the book and slides and publishes the rendered output to the gh-pages branch.
It runs on pushes to main and can also be started manually. Build errors stop
publishing. Generated HTML, figures and caches are not committed on main.

## Slide sources and builds

The introductory deck is `slides/01-slides.Rmd`. Decks are `.Rmd` files using
`xaringan::moon_reader`. The build and index discover numbered decks such as
`01-slides.Rmd`, `01-a-intro-slides.Rmd` and `07_r-install-slides.Rmd`.
Files beginning with `_` are excluded; there is no fixed deck count.
Edit `slides/setup.Rmd` for shared R setup
and footer links, and `slides/slides.css` for styling. Use
`add_footer("01.qmd")` to show a single Lecture link to `../01.html` in the book.
The argument is the lecture's source filename relative to `book/`; it must be
included in the book configuration for the HTML page to be published.
Footer links are relative to the published `book/_book/slides/` directory.
The build
reuses `book/_links.md`, the current `book/img/logo.png` and `book/img/process.png`.
Keep file copying and publishing in the build scripts. The hotel-booking example
uses `hotels.csv` from the local `ds` package.

The full build script renders the book first and then the slides. To rebuild
only the slides, run `Rscript scripts/render-slides.R` from the repository root.
That standalone command also reinstalls the local course package. When sourcing
this script interactively, call `render_slides()` after installing the package.

Slides render from staged copies in the ignored `slides/_output/` directory.
The script copies finished HTML, styles, runtime libraries and images to
`book/_book/slides/`; the slide index is `book/_book/slides/index.html`.
Book-only preview/render commands do not rebuild the slide decks: run the slide
script afterwards if necessary. Build the book once before using the slide
footers' local Lecture links.

For live editing, save the source deck and run this from the repository root:

```r
xaringan::inf_mr(
  moon = "slides/01-slides.Rmd",
  cast_from = ".",
  quiet = TRUE
)
```

From the `slides/` directory, use `moon = "01-slides.Rmd"` instead.
All decks establish the project root with `here::i_am()` and resolve shared
setup, links and image paths with `here::here()`. The shared setup reads
`book/_links.md` directly, both for source previews and
staged builds. Do not maintain a separate `slides/links.md` copy.
It calls `scripts/prepare-slide-assets.R` to refresh ignored local copies of the
logo and process diagram for direct previews. The build uses the same helper
for `_output/`. Unchanged assets are not recopied, avoiding
preview rebuild loops. Edit the original book assets rather than these copies.
`slide_image_path()` selects images in the rendering directory using `here`.
`slide_figure_path()` makes figure output paths relative to that directory,
keeping generated HTML portable. CSS, JavaScript and navigation URLs remain
relative web URLs.
The explicit `moon` argument avoids previewing an unsaved or staged editor tab.

Each deck executes independently. Preserve intentionally unevaluated exercises
and presenter notes (`???` in xaringan). Source images and animated GIFs stay
tracked; generated plots, HTML, libraries and staged sources stay under ignored
output directories. Do not copy the old compiled HTML or libs from TFA.

The remark.js runtime is bundled in `slides/assets/remark.min.js` (retrieved
2026-12-10 from https://remarkjs.com/downloads/remark-latest.min.js); its MIT license
is beside it. Fonts use the source deck's Google Fonts stylesheets with local
fallbacks. No Google Sheets access is needed to build or present the slides.

Live Statistics Denmark API exercises are shown without execution during book
builds; students can run them interactively when the service is available.

## Appendices and approved learning goals

Appendices are separate `book/99_*.qmd` chapters, registered under `book.appendices`
in `_quarto.yml`. Source filenames retain the original TFA appendix letters:
A–D and F–H. The original VBA appendix E is excluded; Quarto numbers the seven
remaining appendices consecutively in the rendered book.

`99_f_learning-goals.qmd` reproduces the purpose and the 13 academic objectives
from `admin/course-desc/Data Science F27 (A)_godkendt.docx`, using its final
revision view (insertions included, deletions excluded). The source document is
unchanged and is not copied into the published book. Goal numbers 1–4 cover
knowledge, 5–9 cover skills and 10–13 cover competences. Each has a stable
`sec-lg-N` anchor for chapter links. Keep the official wording and category order
when updating the course goals; revise chapter mappings when the goals change.

Each executable appendix loads the shared setup. The colophon reads package
versions from the project lockfile and installed environment, rather than scanning
neighbouring projects or writing a generated bibliography during rendering.

Book code uses snake_case for course-defined R names. Put Quarto chunk options on `#|` YAML lines, using lower-case booleans and hyphenated option keys. Preserve package API names and rename imported columns in the analysis without modifying bundled source data. See `book/99_d_coding-convention.qmd` for examples.
