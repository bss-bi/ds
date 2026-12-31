# Generate student lecture templates and instructor handouts from slide sources.
# Run from the repository root with Rscript scripts/generate-lecture-templates.R
# or source this file and call generate_lecture_templates(). The book and
# RevealJS pre-render hooks also call it. Read Markdown as text instead of
# rendering or executing it: student examples may deliberately be incomplete.
#
# Source decks are authoritative. Student templates go into the course package;
# presenter notes go into the ignored book/slides-notes/ HTML project.

# Recognise documents produced by earlier versions of this generator so they
# can be updated or removed without treating handwritten documents as generated.
legacy_template_marker <- "<!-- Generated from slides by scripts/generate-lecture-templates.R. Do not edit. -->"

#' Locate both Quarto RevealJS and legacy xaringan lecture decks.
#'
#' Only numbered decks are considered; draft decks beginning with an underscore
#' and generated handouts are excluded. Both formats may coexist, but a deck
#' cannot have two source files with the same base name.
#' @param root Repository root.
#' @return Full paths in lecture order.
lecture_deck_sources <- function(root) {
  sources <- c(
    list.files(file.path(root, "book", "slides"), "^[0-9]{2}-slides-(uk|dk)\\.qmd$",
               full.names = TRUE),
    list.files(file.path(root, "slides"), "^[0-9]{2}([_-].+)?-slides\\.Rmd$",
               full.names = TRUE)
  )
  if (anyDuplicated(tools::file_path_sans_ext(basename(sources)))) {
    stop("A lecture deck has both a Quarto and an R Markdown source.")
  }
  sources[order(basename(sources))]
}

#' Split a legacy xaringan deck into slide bodies and presenter notes.
#'
#' remark slide separators and the notes marker are recognised only outside
#' fenced code blocks. The YAML header is removed, but original line numbers
#' are preserved for diagnostics.
#' @param lines Character vector of R Markdown source lines, including YAML.
#' @param split_incremental Logical. Treat incremental separators (`--`) as
#'   distinct fragments when calculating displayed slide numbers.
#' @return List of blocks containing `body`, `notes`, `start` (original line
#'   number) and `continued` (incremental-fragment flag).
split_lecture_slides <- function(lines, split_incremental = FALSE) {
  offset <- 0L
  if (length(lines) && trimws(lines[1]) == "---") {
    end <- which(trimws(lines[-1]) == "---")[1] + 1L
    if (is.na(end)) stop("Unclosed slide YAML header.")
    offset <- end
    lines <- lines[-seq_len(end)]
  }
  slides <- list()
  slide <- character()
  fence <- NULL
  notes <- character()
  in_notes <- FALSE
  continued <- FALSE
  start <- offset + 1L
  # A sentinel flushes the last slide even when it has no closing separator.
  lines <- c(lines, "---")
  for (i in seq_along(lines)) {
    line <- lines[i]
    trimmed <- trimws(line)
    if (is.null(fence) && (trimmed == "---" ||
                          (split_incremental && trimmed == "--"))) {
      slides[[length(slides) + 1L]] <- list(
        body = slide, notes = notes, start = start, continued = continued
      )
      slide <- character()
      notes <- character()
      in_notes <- FALSE
      continued <- trimmed == "--"
      start <- offset + i + 1L
      next
    }
    if (is.null(fence) && trimmed == "???" && !in_notes) {
      in_notes <- TRUE
      next
    }
    if (in_notes) {
      notes <- c(notes, line)
    } else {
      slide <- c(slide, line)
    }
    # Keep literal delimiters inside code examples from affecting slide parsing.
    if (grepl("^(`{3,}|~{3,})", trimmed)) {
      marker <- regmatches(trimmed, regexpr("^(`{3,}|~{3,})", trimmed))
      if (is.null(fence)) {
        fence <- marker
      } else if (substr(marker, 1, 1) == substr(fence, 1, 1) &&
                 nchar(marker) >= nchar(fence) && trimmed == marker) {
        fence <- NULL
      }
    }
  }
  if (!is.null(fence)) stop("Unclosed code fence in slide source.")
  slides
}

#' Split a flat RevealJS deck into slides and its private notes divs.
#'
#' Slide headings use the configured slide level. Explicit horizontal rules
#' also start a slide; nested divs, literal code and hidden setup before the
#' first slide are handled separately. Deck-level options override project
#' options, including the presence of the title slide.
#' @param lines Source lines including YAML.
#' @param project_options Shared RevealJS format options.
#' @return List of blocks containing `body`, `notes`, `start` (source line)
#'   and `number` (displayed slide number).
split_reveal_slides <- function(lines, project_options = list()) {
  header <- list()
  offset <- 0L
  if (length(lines) && trimws(lines[1]) == "---") {
    offset <- which(trimws(lines[-1]) == "---")[1] + 1L
    if (is.na(offset)) stop("Unclosed slide YAML header.")
    header <- yaml::yaml.load(paste(lines[seq_len(offset - 2L) + 1L],
                                   collapse = "\n"), eval.expr = FALSE)
    lines <- lines[-seq_len(offset)]
  }
  options <- if (is.list(header$format)) header$format$revealjs else list()
  if (!is.list(options)) options <- list()
  options <- modifyList(project_options, options)
  level <- if (is.null(options$`slide-level`)) 2L else options$`slide-level`
  number <- if (is.null(header$title) || identical(options$`title-slide`, FALSE)) 0L else 1L
  heading_pattern <- paste0("^#{1,", level, "}[[:space:]]+")
  slides <- list()
  current <- NULL
  fence <- NULL
  divs <- character()
  # Ignore empty blocks introduced by adjacent separators or blank lines.
  has_content <- function(slide) {
    !is.null(slide) && any(nzchar(trimws(c(slide$body, slide$notes))))
  }
  for (i in seq_along(lines)) {
    line <- lines[i]
    trimmed <- trimws(line)
    if (is.null(fence) && !length(divs) &&
        (grepl(heading_pattern, trimmed) || trimmed == "---")) {
      if (has_content(current)) {
        number <- number + 1L
        current$number <- number
        slides[[length(slides) + 1L]] <- current
      }
      current <- list(body = character(), notes = character(), start = offset + i)
      if (trimmed == "---") next
    }
    # Track literal code separately, so headings and div markers in examples
    # are not mistaken for actual slide boundaries or speaker notes.
    marker <- regmatches(trimmed, regexpr("^(`{3,}|~{3,})", trimmed))
    if (length(marker)) {
      if (is.null(fence)) {
        fence <- marker
      } else if (trimmed == marker && startsWith(marker, substr(fence, 1, 1)) &&
                 nchar(marker) >= nchar(fence)) {
        fence <- NULL
      }
    } else if (is.null(fence) && grepl("^:{3,}[[:space:]]+", trimmed)) {
      # Use a stack to distinguish private notes from nested layout divs.
      notes_div <- grepl("^:{3,}[[:space:]]+\\{?\\.private([[:space:]}]|$)", trimmed)
      divs <- c(divs, if (notes_div) "notes" else "body")
      if (notes_div) next
    } else if (is.null(fence) && length(divs) && grepl("^:{3,}$", trimmed)) {
      closing <- tail(divs, 1L)
      divs <- head(divs, -1L)
      if (closing == "notes") next
    }
    if (is.null(current)) next # Hidden setup before the first slide.
    if ("notes" %in% divs) {
      current$notes <- c(current$notes, line)
    } else {
      current$body <- c(current$body, line)
    }
  }
  if (!is.null(fence) || length(divs)) stop("Unclosed code or div fence in RevealJS source.")
  if (has_content(current)) {
    current$number <- number + 1L
    slides[[length(slides) + 1L]] <- current
  }
  slides
}

#' Read the xaringan options that affect displayed slide numbers.
#'
#' Evaluate no expressions in the YAML; use default options when the deck
#' has no explicit moon_reader configuration.
#' @param lines R Markdown source lines, including the YAML header.
#' @return A list of moon_reader options (or an empty list for defaults).
lecture_slide_options <- function(lines) {
  if (!length(lines) || trimws(lines[1]) != "---") return(list())
  end <- which(trimws(lines[-1]) == "---")[1] + 1L
  if (is.na(end)) stop("Unclosed slide YAML header.")
  header <- yaml::yaml.load(paste(lines[seq_len(end - 2L) + 1L], collapse = "\n"),
                            eval.expr = FALSE)
  if (!is.list(header$output)) return(list())
  options <- header$output[["xaringan::moon_reader"]]
  if (is.list(options)) options else list()
}

#' Read a remark slide property, ignoring lines inside code fences.
#' @param body Slide source lines.
#' @param property Name of the remark property.
#' @return The property's value, or NA if not specified.
lecture_slide_property <- function(body, property) {
  fence <- NULL
  for (line in trimws(body)) {
    if (grepl("^(`{3,}|~{3,})", line)) {
      marker <- regmatches(line, regexpr("^(`{3,}|~{3,})", line))
      if (is.null(fence)) {
        fence <- marker
      } else if (line == marker && startsWith(marker, substr(fence, 1, 1)) &&
                 nchar(marker) >= nchar(fence)) {
        fence <- NULL
      }
    } else if (is.null(fence) && startsWith(line, paste0(property, ":"))) {
      return(trimws(sub("^[^:]+:", "", line)))
    }
  }
  NA_character_
}

#' Collect explicitly annotated slides in their displayed order.
#'
#' This legacy xaringan path accounts for the automatic title slide, remark
#' layout slides, uncounted slides and incremental views. Blank notes are
#' omitted; notes from uncounted increments are grouped with their slide.
#' @param lines R Markdown source lines.
#' @return A list of slide bodies, notes and displayed slide numbers.
presenter_note_slides <- function(lines) {
  options <- lecture_slide_options(lines)
  # moon_reader adds a title slide by default. remark excludes layout slides
  # and increments with count: false from its displayed numbering.
  number <- if (identical(options$seal, FALSE)) 0L else 1L
  count_incremental <- !identical(options$nature$countIncrementalSlides, FALSE)
  fragments <- split_lecture_slides(lines, split_incremental = TRUE)
  result <- list()
  current <- NULL
  body <- character()
  for (fragment in fragments) {
    if (!fragment$continued) {
      body <- character()
    }
    if (identical(lecture_slide_property(fragment$body, "layout"), "true")) next
    count <- lecture_slide_property(fragment$body, "count")
    if ((!is.na(count) && count != "false") ||
        (is.na(count) && (!fragment$continued || count_incremental))) {
      number <- number + 1L
    }
    body <- c(body, fragment$body)
    displayed_number <- max(1L, number)
    # Uncounted increments belong to the same numbered slide. Retain the
    # complete cumulative body but do not duplicate inherited speaker notes.
    if (!is.null(current) && (!fragment$continued || current$number != displayed_number)) {
      if (any(nzchar(trimws(current$notes)))) result[[length(result) + 1L]] <- current
      current <- NULL
    }
    if (is.null(current)) {
      current <- list(body = body, notes = character(), number = displayed_number)
    } else {
      current$body <- body
    }
    current$notes <- c(current$notes, fragment$notes)
  }
  if (!is.null(current) && any(nzchar(trimws(current$notes)))) {
    result[[length(result) + 1L]] <- current
  }
  result
}

#' Resolve slide links and images for generated documents.
#'
#' External URLs and fragment links are preserved. Student templates embed
#' local images as data URIs so downloaded files are portable. Presenter notes
#' instead link to original images relative to book/slides-notes/; the HTML
#' render embeds those images. Other relative links target the published
#' course website rather than the repository's source directories.
#' @param url Link or image destination from the source Markdown.
#' @param source Absolute path to the originating slide deck.
#' @param root Absolute repository root.
#' @param image Logical. Whether the destination is a Markdown image.
#' @param embed_images Logical. Whether local images should become data URIs.
#' @return The resolved destination as a character string.
lecture_url <- function(url, source, root, image = FALSE, embed_images = TRUE) {
  if (grepl("^([[:alpha:]][[:alnum:]+.-]*:|//|#)", url)) return(url)
  reveal <- dirname(source) == file.path(root, "book", "slides")
  if (image) {
    # RevealJS sources refer to generated img/ copies during rendering; handouts
    # must work even before the pre-render hook has staged those copies.
    if (reveal && startsWith(url, "img/")) {
      path <- file.path(root, "book", utils::URLdecode(url))
      handout_url <- file.path("..", url)
    } else {
      path <- file.path(dirname(source), utils::URLdecode(url))
      handout_url <- if (reveal) {
        file.path("..", "slides", url)
      } else {
        file.path("..", "..", "slides", url)
      }
    }
    if (!file.exists(path)) stop("Missing slide image: ", path)
    # Notes use local paths to the source assets rather than embedding
    # multi-megabyte data URIs in the source. Quarto embeds them in the HTML.
    if (!embed_images) return(handout_url)
    return(knitr::image_uri(path))
  }
  # Both source formats are published under the same slides/ URL. Resolve
  # parent-directory segments without allowing a link outside the course site.
  relative <- if (startsWith(url, "/")) "" else substring(dirname(source), nchar(root) + 2L)
  if (relative == "book/slides") relative <- "slides"
  parts <- character()
  for (part in strsplit(paste(relative, url, sep = "/"), "/", fixed = TRUE)[[1]]) {
    if (part == "..") {
      if (!length(parts)) stop("Link leaves the course website: ", url)
      parts <- head(parts, -1L)
    } else if (!part %in% c("", ".")) {
      parts <- c(parts, part)
    }
  }
  paste0("https://bss-bi.github.io/ds/", paste(parts, collapse = "/"))
}

#' Rewrite inline Markdown links and images in one line of a slide.
#'
#' Matched destinations are replaced from right to left so changes in URL
#' length cannot invalidate the positions of earlier matches.
#' @param line A Markdown source line outside a fenced code block.
#' @param source Absolute path to the originating slide deck.
#' @param root Repository root.
#' @param embed_images Logical. Whether to embed images as data URIs.
#' @return A Markdown line with matching destinations rewritten.
convert_lecture_links <- function(line, source, root, embed_images = TRUE) {
  pattern <- "!?\\[[^]\\n]*\\]\\(([^[:space:]()]+)([[:space:]]+\"[^\"]*\")?\\)"
  matches <- gregexpr(pattern, line, perl = TRUE)[[1]]
  if (matches[1] < 0L) return(line)
  lengths <- attr(matches, "match.length")
  for (i in rev(seq_along(matches))) {
    link <- substr(line, matches[i], matches[i] + lengths[i] - 1L)
    url <- sub(pattern, "\\1", link, perl = TRUE)
    replacement <- lecture_url(url, source, root, startsWith(link, "!"), embed_images)
    link <- sub(url, replacement, link, fixed = TRUE)
    line <- paste0(substr(line, 1L, matches[i] - 1L), link,
                   substring(line, matches[i] + lengths[i]))
  }
  line
}

#' Convert a fenced R chunk to Quarto syntax without running its code.
#'
#' Slide-only countdown timers are removed. Legacy knitr header options are
#' translated into YAML comments; named, non-literal options are rejected
#' rather than evaluated. Student chunks are unevaluated unless their slide
#' explicitly opts into executable examples.
#' @param chunk Lines of a complete fenced code block.
#' @param keep_eval Logical. Preserve the chunk's evaluation settings.
#' @return Converted code fence lines, unchanged non-R code, or an empty
#'   character vector for a timer-only chunk.
convert_lecture_chunk <- function(chunk, keep_eval = FALSE) {
  header <- trimws(chunk[1])
  if (!grepl("^(`{3,}|~{3,})\\{r([ ,}]|$)", header)) return(chunk)
  marker <- regmatches(header, regexpr("^(`{3,}|~{3,})", header))
  body <- chunk[-c(1L, length(chunk))]
  code <- body[!grepl("^\\s*#\\|", body)]
  # Parsing does not execute code. Incomplete interactions may fail to parse;
  # retain them, but identify valid standalone countdown calls for removal.
  expressions <- tryCatch(parse(text = code), error = function(e) NULL)
  is_timer <- function(expr) {
    is.call(expr) && (identical(expr[[1]], as.name("countdown")) ||
      identical(expr[[1]], quote(countdown::countdown)))
  }
  timers <- vapply(as.list(expressions), is_timer, logical(1))
  if (any(timers)) {
    if (length(timers) != 1L) stop("Put countdowns in their own slide chunk.")
    return(character())
  }
  options <- sub("^(`{3,}|~{3,})\\{r\\s*,?\\s*", "", header)
  options <- sub("\\}\\s*$", "", options)
  if (keep_eval && !nzchar(options)) return(chunk)

  yaml <- character()
  if (nzchar(options)) {
    # Parse a synthetic alist() call only to inspect its argument expressions,
    # not to evaluate them. JSON scalars provide valid YAML-safe values.
    parsed <- tryCatch(as.list(parse(text = paste0("alist(", options, ")"))[[1]])[-1],
                       error = function(e) stop("Cannot parse slide chunk options: ", options))
    keys <- names(parsed)
    if (is.null(keys)) keys <- rep("", length(parsed))
    option_names <- c(fig.width = "fig-width", fig.height = "fig-height",
                      fig.cap = "fig-cap", fig.path = "fig-path",
                      out.width = "out-width", out.height = "out-height")
    for (i in seq_along(parsed)) {
      key <- keys[i]
      value <- parsed[[i]]
      if (!nzchar(key) && i == 1L) {
        key <- "label"
        value <- as.character(value)
      }
      if (key == "eval" && (!keep_eval || any(grepl("^\\s*#\\|\\s*eval\\s*:", body)))) next
      if (!nzchar(key) || !is.atomic(value) || length(value) != 1L) {
        stop("Use #| YAML options for non-literal chunk options: ", options)
      }
      if (key %in% names(option_names)) key <- unname(option_names[key])
      yaml <- c(yaml, paste0("#| ", key, ": ", jsonlite::toJSON(value, auto_unbox = TRUE)))
    }
  }
  # Keep student-facing code unevaluated until students are ready to run it.
  if (!keep_eval) {
    body <- body[!grepl("^\\s*#\\|\\s*eval\\s*:", body)]
    yaml <- c("#| eval: false", yaml)
  }
  c(paste0(marker, "{r}"), yaml, body, tail(chunk, 1L))
}

#' Convert slide content into linear Quarto Markdown for a handout.
#'
#' Strip presenter-only metadata and flatten RevealJS columns and legacy
#' xaringan wrappers by default. Preserve static layout classes for the
#' instructor's slide preview when requested, but never activate animation or
#' fragment visibility. Legacy alert wrappers become warning callouts.
#' Links and R chunks are converted independently and literal
#' code blocks are handled as units so their contents are not mistaken for
#' markup. Unsupported local HTML images or inline R produce a clear error.
#' @param slide Character vector of slide body or presenter-note lines.
#' @param source Absolute path to the originating slide deck.
#' @param root Repository root.
#' @param keep_eval Logical. Preserve explicit chunk evaluation settings.
#' @param embed_images Logical. Whether to embed local images as data URIs.
#' @param preserve_layout Logical. Retain static slide layout classes (columns,
#'   question boxes and typography) for the instructor's styled preview.
#' @return A character vector of standalone Quarto Markdown lines.
convert_lecture_slide <- function(slide, source, root, keep_eval = FALSE,
                                  embed_images = TRUE, preserve_layout = FALSE) {
  example_marker <- "<!-- lecture-template: executable examples -->"
  executable_examples <- example_marker %in% trimws(slide)
  slide <- slide[trimws(slide) != example_marker]
  result <- character()
  # Keep separate stacks because xaringan brackets and RevealJS fenced divs
  # use different markup but may contain nested content.
  wrappers <- character()
  reveal_divs <- logical()
  i <- 1L
  while (i <= length(slide)) {
    line <- slide[i]
    trimmed <- trimws(line)
    if (grepl("^(`{3,}|~{3,})", trimmed)) {
      marker <- regmatches(trimmed, regexpr("^(`{3,}|~{3,})", trimmed))
      end <- i + 1L
      while (end <= length(slide) && !grepl(
        paste0("^\\s*", substr(marker, 1, 1), "{", nchar(marker), ",}\\s*$"), slide[end])) {
        end <- end + 1L
      }
      if (end > length(slide)) stop("Unclosed code fence in selected slide.")
      chunk <- slide[i:end]
      if (executable_examples && trimmed == paste0(marker, "r")) {
        # Show literal code in slides and run it as a Quarto chunk.
        chunk[1] <- paste0(marker, "{r}")
      }
      result <- c(result, convert_lecture_chunk(chunk, keep_eval = keep_eval || executable_examples))
      i <- end + 1L
      next
    }
    if (trimmed == "--" || grepl("^(class|name|layout|template|count|background-image):", trimmed)) {
      i <- i + 1L
      next
    }
    if (grepl("^:{3,}[[:space:]]+", trimmed)) {
      # Flatten purely presentational RevealJS divs in student templates and
      # notes text. Keep static classes inside an instructor slide preview.
      is_layout <- grepl("\\.(columns|column|question|font90|incremental|nonincremental|fragment)([[:space:]}]|$)", trimmed)
      static_layout <- grepl("\\.(columns|column|question|font90)([[:space:]}]|$)", trimmed)
      drop_div <- is_layout && !(preserve_layout && static_layout)
      reveal_divs <- c(reveal_divs, drop_div)
      if (!drop_div) result <- c(result, line)
    } else if (length(reveal_divs) && grepl("^:{3,}$", trimmed)) {
      if (!tail(reveal_divs, 1L)) result <- c(result, line)
      reveal_divs <- head(reveal_divs, -1L)
    } else if (grepl("^\\.[[:alnum:]_.-]+\\[\\s*$", trimmed)) {
      classes <- strsplit(sub("\\[$", "", trimmed), ".", fixed = TRUE)[[1]]
      callout <- if ("alert" %in% classes) ".callout-warning" else ""
      if (preserve_layout && !nzchar(callout) && "question" %in% classes) {
        callout <- ".question"
      }
      # Use a distinct fence length for each nesting level.
      fence <- paste(rep(":", 3L + length(wrappers)), collapse = "")
      wrappers <- c(wrappers, if (nzchar(callout)) fence else "")
      result <- c(result, if (nzchar(callout)) paste0(fence, " {", callout, "}") else "")
    } else if (trimmed == "]" && length(wrappers)) {
      close <- tail(wrappers, 1L)
      result <- c(result, close)
      wrappers <- head(wrappers, -1L)
    } else {
      if (executable_examples) {
        # Encode literal backticks in a teaching slide so knitr does not run
        # the displayed inline expression. Restore it in the student document.
        line <- gsub("<code>&#96;(\\{r\\}[^<]+)&#96;</code>", "`\\1`", line)
      }
      if (grepl("^\\.[[:alnum:]_.-]+\\[", trimmed)) {
        stop("Put xaringan wrapper openings on their own lines: ", source)
      }
      if (grepl('<img[^>]+src=["\u0027](?![[:alpha:]][[:alnum:]+.-]*:|//)', line, perl = TRUE)) {
        stop("Use Markdown syntax for local images in selected slides: ", source)
      }
      if (grepl("`r[[:space:]]", line)) {
        stop("Replace inline R with student-facing text in selected slides: ", source)
      }
      result <- c(result, convert_lecture_links(line, source, root, embed_images))
    }
    i <- i + 1L
  }
  if (length(wrappers)) stop("Unclosed xaringan wrapper in selected slide: ", source)
  if (length(reveal_divs)) stop("Unclosed RevealJS div in selected slide: ", source)
  result
}

#' Find the first actual Markdown heading in a slide block.
#'
#' Heading-like text inside a fenced example does not count as a slide title.
#' @param block Character vector of slide source lines.
#' @param position Logical. Return the line index rather than heading text.
#' @return Trimmed heading text (empty string if absent), or its integer index
#'   (NA if absent), according to `position`.
first_slide_heading <- function(block, position = FALSE) {
  fence <- NULL
  for (i in seq_along(block)) {
    line <- trimws(block[i])
    if (grepl("^(`{3,}|~{3,})", line)) {
      marker <- regmatches(line, regexpr("^(`{3,}|~{3,})", line))
      if (is.null(fence)) {
        fence <- marker
      } else if (line == marker && startsWith(marker, substr(fence, 1, 1)) &&
                 nchar(marker) >= nchar(fence)) fence <- NULL
    } else if (is.null(fence) && grepl("^#{1,6}[[:space:]]+", line)) {
      return(if (position) i else line)
    }
  }
  if (position) NA_integer_ else ""
}

#' Convert a numbered slide and its presenter notes into a Quarto section.
#'
#' Keep the original numbered heading outside the static slide preview for
#' the table of contents. Wrap the remaining slide content in a styled div,
#' preserving layout classes without RevealJS navigation. Keep notes below
#' the preview as normal document text. For untitled slides, supply a numbered
#' heading.
#' @param slide A numbered slide returned by presenter_note_slides() or
#'   split_reveal_slides().
#' @param source Path to the source Quarto or R Markdown deck.
#' @param root Repository root.
#' @return Quarto Markdown lines.
convert_presenter_slide <- function(slide, source, root) {
  body <- slide$body
  position <- first_slide_heading(body, position = TRUE)
  if (is.na(position)) {
    heading <- paste0("## Slide ", slide$number)
    level <- 2L
  } else {
    heading <- paste0(trimws(body[position]), " (Slide ", slide$number, ")")
    level <- nchar(sub("^(#+).*", "\\1", heading))
    body <- body[-position]
  }
  preview <- convert_lecture_slide(body, source, root, embed_images = FALSE,
                                   preserve_layout = TRUE)
  # Use a longer outer fence than any nested layout or callout div so Pandoc
  # can distinguish its closing marker from the preview's closing marker.
  fence_lengths <- attr(regexpr("^:{3,}", trimws(preview)), "match.length")
  fence <- strrep(":", max(c(3L, fence_lengths)) + 1L)
  label <- if (endsWith(source, "-dk.qmd")) {
    "Vejledende løsning og undervisernoter"
  } else {
    "Guiding solution and presenter notes"
  }
  note_heading <- paste(strrep("#", min(level + 1L, 6L)), label)
  content <- c(heading, "", paste0(fence, " {.slide-preview}"), "",
               preview, "", fence, "", note_heading, "",
               convert_lecture_slide(slide$notes, source, root, keep_eval = TRUE,
                                     embed_images = FALSE), "")
  # Single trailing spaces have no Markdown meaning; preserve double spaces
  # for deliberate Markdown hard line breaks.
  sub("(?<![[:blank:]])[[:blank:]]$", "", content, perl = TRUE)
}

#' Identify the lecture numbers currently listed in the Quarto book.
#'
#' Follow nested chapter groups under book.chapters and ignore appendices.
#' Only numbered .qmd filenames are treated as lectures.
#' @param root Repository root.
#' @return Unique two-digit lecture numbers in the book's chapter order.
book_lecture_numbers <- function(root) {
  config <- yaml::read_yaml(file.path(root, "book", "_quarto.yml"), eval.expr = FALSE)
  # A chapter entry is either a file path or a group with nested chapters.
  chapter_files <- function(entries) {
    unlist(lapply(entries, function(entry) {
      if (is.character(entry)) return(entry)
      c(entry$part, chapter_files(entry$chapters))
    }), use.names = FALSE)
  }
  files <- basename(as.character(chapter_files(config$book$chapters)))
  numbered <- grep("^[0-9]{2}([_-].+)?\\.qmd$", files, value = TRUE)
  unique(substr(numbered, 1L, 2L))
}

#' Construct the YAML header for a generated lecture document.
#'
#' The file naming convention distinguishes student templates, presenter notes
#' and older guiding-solution documents. HTML files embed their resources and
#' do not execute R chunks by default; explicit per-chunk options may override
#' this. The legacy header is retained to recognise old generated documents.
#' @param target Destination path, including the numbered filename.
#' @return Character vector containing YAML and the following blank line.
lecture_document_header <- function(target) {
  number <- as.integer(substr(basename(target), 1L, 2L))
  # Recognise the previous generated header so migration can safely remove it.
  legacy_solution <- endsWith(target, "-slides-solution.qmd")
  presenter_notes <- grepl("-slides-notes(-(uk|dk))?[.]qmd$", target)
  student_template <- !legacy_solution && !presenter_notes
  title <- paste0('title: "Lecture ', number,
                  if (legacy_solution) " - Guiding solutions",
                  if (presenter_notes) " - Presenter notes", '"')
  language <- NULL
  if (endsWith(target, "-dk.qmd")) {
    title <- sprintf('title: "Forelæsning %d - Undervisernoter"', number)
    language <- "lang: da"
  } else if (endsWith(target, "-uk.qmd")) {
    language <- "lang: en-GB"
  }
  c("---", title, language, if (student_template) 'author: "Your name"',
    "format:", "  html:", if (presenter_notes) "    toc: false" else "    toc: true",
    "    toc-depth: 2", "    embed-resources: true",
    "execute:", if (student_template) "  echo: true", "  eval: false", "---", "")
}

#' Check whether a document has the generator's exact header or legacy marker.
#'
#' Use this check before overwriting or deleting a file with a generated name.
#' It identifies the generated document convention, not subsequent edits to
#' its body.
#' @param content Existing document lines.
#' @param target Path of the existing document.
#' @return Logical indicating whether the generator recognises the document.
is_generated_lecture_document <- function(content, target) {
  header <- lecture_document_header(target)
  # Recognise older presenter notes with the table of contents enabled.
  previous_header <- header
  if (grepl("-slides-notes(-(uk|dk))?[.]qmd$", target)) {
    previous_header[previous_header == "    toc: false"] <- "    toc: true"
  }
  legacy_template_marker %in% content ||
    identical(head(content, length(header)), header) ||
    identical(head(content, length(previous_header)), previous_header)
}

#' Write a generated document only when its contents have changed.
#'
#' Add the appropriate YAML and any referenced definitions from book/_links.md.
#' Refuse to overwrite files that the generator does not recognise and avoid
#' rewriting unchanged files, which would otherwise trigger preview watchers.
#' @param content Body of the generated document as Markdown lines.
#' @param target Path to the generated document.
#' @param root Repository root.
#' @return Invisibly NULL; writes the document as a side effect if required.
write_lecture_document <- function(content, target, root) {
  content <- c(lecture_document_header(target), content)
  # Include only link definitions that occur in the extracted content.
  definitions <- readLines(file.path(root, "book", "_links.md"), warn = FALSE, encoding = "UTF-8")
  for (definition in definitions[grepl("^\\[[^]]+\\]:", definitions)]) {
    id <- sub("^\\[([^]]+)\\]:.*", "\\1", definition)
    if (any(grepl(paste0("[", tolower(id), "]"), tolower(content), fixed = TRUE))) {
      url <- sub("^\\[[^]]+\\]:[[:space:]]*([^[:space:]]+).*", "\\1", definition)
      definition <- sub(url, lecture_url(url, file.path(root, "slides", "source.Rmd"), root),
                        definition, fixed = TRUE)
      content <- c(content, definition)
    }
  }
  previous <- if (file.exists(target)) readLines(target, warn = FALSE, encoding = "UTF-8")
  if (!is.null(previous) && !is_generated_lecture_document(previous, target)) {
    stop("Refusing to overwrite a hand-written document: ", target)
  }
  if (!identical(previous, content)) writeLines(enc2utf8(content), target, useBytes = TRUE)
}

#' Create the local HTML project for generated presenter notes.
#'
#' The project configuration references slides-notes.css, the manually
#' maintained stylesheet in the notes directory. It does not modify that
#' stylesheet.
#' @param root Repository root.
#' @return Path to the generated notes directory.
prepare_presenter_notes_project <- function(root) {
  notes_dir <- file.path(root, "book", "slides-notes")
  dir.create(notes_dir, recursive = TRUE, showWarnings = FALSE)
  config <- file.path(notes_dir, "_quarto.yml")
  # Without an independent project, Quarto treats these handouts as chapters
  # of the surrounding book rather than standalone HTML documents.
  content <- c(
    "# Generated by scripts/generate-lecture-templates.R. Do not edit.",
    "project:",
    "  type: default",
    "  render:",
    '    - "*-slides-notes*.qmd"',
    "format:",
    "  html:",
    "    css: slides-notes.css"
  )
  previous <- if (file.exists(config)) readLines(config, warn = FALSE)
  if (!identical(previous, content)) writeLines(content, config)
  notes_dir
}

#' Generate student lecture templates and presenter notes for registered lectures.
#'
#' For each lecture registered in the book, create a student template in
#' ds-package/inst/lectures/, even when no slides exist yet. Copy any "Your turn"
#' interactions into the template without presenter notes.
#' Include every slide with non-empty annotations in book/slides-notes/ with
#' its displayed number and notes. Recognised, obsolete generated files are
#' removed, including handouts in the previous slides/ location.
#' @param root Repository root (defaults to the root found by here).
#' @return Invisibly, the paths of the generated student templates. Presenter
#'   notes and their Quarto configuration are written as side effects.
generate_lecture_templates <- function(root = here::here()) {
  root <- normalizePath(root, winslash = "/", mustWork = TRUE)
  lecture_numbers <- book_lecture_numbers(root)
  sources <- lecture_deck_sources(root)
  sources <- sources[substr(basename(sources), 1L, 2L) %in% lecture_numbers]
  output_dir <- file.path(root, "ds-package", "inst", "lectures")
  dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)
  notes_dir <- prepare_presenter_notes_project(root)
  lectures <- list()
  presenter_notes <- list()
  counts <- list()
  # Group extracted content by lecture number, even when a lecture has decks
  # with additional filename qualifiers.
  for (source in sources) {
    lines <- readLines(source, warn = FALSE, encoding = "UTF-8")
    number <- substr(basename(source), 1L, 2L)
    is_reveal <- endsWith(source, ".qmd")
    if (is_reveal) {
      config <- yaml::read_yaml(file.path(dirname(source), "_quarto.yml"), eval.expr = FALSE)
      options <- config$format$revealjs
      if (!is.list(options)) options <- list()
      blocks <- split_reveal_slides(lines, project_options = options)
    } else {
      blocks <- split_lecture_slides(lines)
    }
    # Keep one shared lecture template. Prefer English when both decks exist.
    suffix <- if (is_reveal) sub("^[0-9]{2}-slides", "", tools::file_path_sans_ext(basename(source))) else ""
    key <- paste0(number, "-slides-notes", suffix)
    if (is_reveal) {
      counts[[number]] <- c(counts[[number]], length(blocks))
    }
    duplicate_interactions <- suffix == "-dk" &&
      file.exists(sub("-dk[.]qmd$", "-uk.qmd", source))
    interaction_blocks <- if (duplicate_interactions) list() else blocks
    for (block in interaction_blocks) {
      heading <- first_slide_heading(block$body)
      if (!grepl("^#{1,6}[[:space:]]+(Your turn|Din tur)\\b", heading, ignore.case = TRUE)) next
      interaction <- convert_lecture_slide(block$body, source, root)
      lectures[[number]] <- c(lectures[[number]], interaction, "")
      # Report incomplete teaching material without preventing students from
      # receiving interactions that do not yet have a guiding solution.
      if (!any(nzchar(trimws(block$notes)))) {
        heading_line <- block$start + match(heading, trimws(block$body)) - 1L
        message(basename(source), ":", heading_line, " Missing guiding solution for ", heading)
      }
    }
    # Notes are selected independently of student interactions, so an ordinary
    # slide with presenter notes is included even without a Your turn heading.
    notes <- if (is_reveal) {
      Filter(function(block) any(nzchar(trimws(block$notes))), blocks)
    } else {
      presenter_note_slides(lines)
    }
    for (slide in notes) {
      presenter_notes[[key]] <- c(presenter_notes[[key]],
        convert_presenter_slide(slide, source, root))
    }
  }
  for (number in names(counts)) {
    if (length(unique(counts[[number]])) > 1L) {
      warning("Different slide counts across languages for lecture ", number)
    }
  }
  generated <- character()
  generated_notes <- character()
  # Student files are distributed via the package and book downloads; the
  # instructor handouts are written separately to the ignored notes project.
  for (number in lecture_numbers) {
    content <- c("<!--",
      "Save this file in your course project and replace the author above with your name.",
      "Write your answers below each Your turn interaction. Use **Render** in RStudio",
      "to create an HTML document. Run code interactively while working; change",
      "`eval: false` to `eval: true` in a chunk when it is ready to run during rendering.",
      "-->", "",
      lectures[[number]])
    target <- file.path(output_dir, paste0(number, "-template.qmd"))
    last_line <- max(which(nzchar(trimws(content))))
    write_lecture_document(content[seq_len(last_line)], target, root)
    generated <- c(generated, target)
  }
  for (key in names(presenter_notes)) {
    target <- file.path(notes_dir, paste0(key, ".qmd"))
    write_lecture_document(presenter_notes[[key]], target, root)
    generated_notes <- c(generated_notes, target)
  }
  existing <- c(
    list.files(output_dir, "^[0-9]{2}-template\\.qmd$", full.names = TRUE),
    list.files(notes_dir, "^[0-9]{2}-slides-notes(-(uk|dk))?[.]qmd$", full.names = TRUE),
    # Migrate old generated handouts without deleting hand-written files.
    list.files(file.path(root, "slides"), "^[0-9]{2}-slides-(notes|solution)(-(uk|dk))?[.]qmd$", full.names = TRUE)
  )
  # Clean up only recognised generated documents and their rendered handouts;
  # hand-written files with similar names must survive this migration.
  for (stale in setdiff(existing, c(generated, generated_notes))) {
    if (is_generated_lecture_document(readLines(stale, warn = FALSE), stale)) {
      unlink(stale)
      if (grepl("-slides-(notes|solution)(-(uk|dk))?[.]qmd$", stale)) {
        unlink(sub("\\.qmd$", ".html", stale))
      }
    }
  }
  message("Generated ", length(generated), " lecture template(s) for registered lectures.")
  message("Generated ", length(generated_notes), " presenter notes file(s) in book/slides-notes/.")
  invisible(generated)
}

# When sourced, expose the functions without generating or deleting files.
# Direct execution (including a Quarto hook) locates the root and runs them.
if (sys.nframe() == 0L) {
  here::i_am("scripts/generate-lecture-templates.R")
  generate_lecture_templates()
}
