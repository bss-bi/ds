# Extract "Your turn" slides and their notes without executing slide code.
legacy_template_marker <- "<!-- Generated from slides by scripts/generate-lecture-templates.R. Do not edit. -->"

split_lecture_slides <- function(lines) {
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
  start <- offset + 1L
  lines <- c(lines, "---")
  for (i in seq_along(lines)) {
    line <- lines[i]
    trimmed <- trimws(line)
    if (is.null(fence) && trimmed == "---") {
      slides[[length(slides) + 1L]] <- list(body = slide, notes = notes, start = start)
      slide <- character()
      notes <- character()
      in_notes <- FALSE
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

lecture_url <- function(url, source, root, image = FALSE) {
  if (grepl("^([[:alpha:]][[:alnum:]+.-]*:|//|#)", url)) return(url)
  if (image) {
    path <- file.path(dirname(source), utils::URLdecode(url))
    if (!file.exists(path)) stop("Missing slide image: ", path)
    return(knitr::image_uri(path))
  }
  relative <- if (startsWith(url, "/")) "" else substring(dirname(source), nchar(root) + 2L)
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

convert_lecture_links <- function(line, source, root) {
  pattern <- "!?\\[[^]\\n]*\\]\\(([^[:space:]()]+)([[:space:]]+\"[^\"]*\")?\\)"
  matches <- gregexpr(pattern, line, perl = TRUE)[[1]]
  if (matches[1] < 0L) return(line)
  lengths <- attr(matches, "match.length")
  for (i in rev(seq_along(matches))) {
    link <- substr(line, matches[i], matches[i] + lengths[i] - 1L)
    url <- sub(pattern, "\\1", link, perl = TRUE)
    replacement <- lecture_url(url, source, root, startsWith(link, "!"))
    link <- sub(url, replacement, link, fixed = TRUE)
    line <- paste0(substr(line, 1L, matches[i] - 1L), link,
                   substring(line, matches[i] + lengths[i]))
  }
  line
}

convert_lecture_chunk <- function(chunk, keep_eval = FALSE) {
  header <- trimws(chunk[1])
  if (!grepl("^(`{3,}|~{3,})\\{r([ ,}]|$)", header)) return(chunk)
  marker <- regmatches(header, regexpr("^(`{3,}|~{3,})", header))
  body <- chunk[-c(1L, length(chunk))]
  code <- body[!grepl("^\\s*#\\|", body)]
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

convert_lecture_slide <- function(slide, source, root, keep_eval = FALSE) {
  example_marker <- "<!-- lecture-template: executable examples -->"
  executable_examples <- example_marker %in% trimws(slide)
  slide <- slide[trimws(slide) != example_marker]
  result <- character()
  wrappers <- character()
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
        # Show literal code in xaringan and run it as a Quarto chunk.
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
    if (grepl("^\\.[[:alnum:]_.-]+\\[\\s*$", trimmed)) {
      classes <- strsplit(sub("\\[$", "", trimmed), ".", fixed = TRUE)[[1]]
      callout <- if ("alert" %in% classes) ".callout-warning" else ""
      # Use a distinct fence length for each nesting level.
      fence <- paste(rep(":", 3L + length(wrappers)), collapse = "")
      wrappers <- c(wrappers, if (nzchar(callout)) fence else "")
      result <- c(result, if (nzchar(callout)) paste0(fence, " {", callout, "}") else "")
    } else if (trimmed == "]" && length(wrappers)) {
      close <- tail(wrappers, 1L)
      result <- c(result, close)
      wrappers <- head(wrappers, -1L)
    } else {
      if (grepl("^\\.[[:alnum:]_.-]+\\[", trimmed)) {
        stop("Put xaringan wrapper openings on their own lines: ", source)
      }
      if (grepl('<img[^>]+src=["\u0027](?![[:alpha:]][[:alnum:]+.-]*:|//)', line, perl = TRUE)) {
        stop("Use Markdown syntax for local images in selected slides: ", source)
      }
      if (grepl("`r[[:space:]]", line)) {
        stop("Replace inline R with student-facing text in selected slides: ", source)
      }
      result <- c(result, convert_lecture_links(line, source, root))
    }
    i <- i + 1L
  }
  if (length(wrappers)) stop("Unclosed xaringan wrapper in selected slide: ", source)
  result
}

first_slide_heading <- function(block) {
  fence <- NULL
  for (line in trimws(block)) {
    if (grepl("^(`{3,}|~{3,})", line)) {
      marker <- regmatches(line, regexpr("^(`{3,}|~{3,})", line))
      if (is.null(fence)) {
        fence <- marker
      } else if (line == marker && startsWith(marker, substr(fence, 1, 1)) &&
                 nchar(marker) >= nchar(fence)) fence <- NULL
    } else if (is.null(fence) && grepl("^#{1,6}[[:space:]]+", line)) return(line)
  }
  ""
}

book_lecture_numbers <- function(root) {
  config <- yaml::read_yaml(file.path(root, "book", "_quarto.yml"), eval.expr = FALSE)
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

lecture_document_header <- function(target) {
  number <- as.integer(substr(basename(target), 1L, 2L))
  solution <- endsWith(target, "-slides-solution.qmd")
  title <- paste0('title: "Lecture ', number, if (solution) " - Guiding solutions", '"')
  c("---", title, if (!solution) 'author: "Your name"',
    "format:", "  html:", "    toc: true", "    toc-depth: 2", "    embed-resources: true",
    "execute:", if (!solution) "  echo: true", "  eval: false", "---", "")
}

is_generated_lecture_document <- function(content, target) {
  header <- lecture_document_header(target)
  legacy_template_marker %in% content || identical(head(content, length(header)), header)
}

write_lecture_document <- function(content, target, root) {
  content <- c(lecture_document_header(target), content)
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

generate_lecture_templates <- function(root = here::here()) {
  root <- normalizePath(root, winslash = "/", mustWork = TRUE)
  sources <- sort(list.files(file.path(root, "slides"),
    pattern = "^[0-9]{2}([_-].+)?-slides\\.Rmd$", full.names = TRUE))
  sources <- sources[substr(basename(sources), 1L, 2L) %in% book_lecture_numbers(root)]
  output_dir <- file.path(root, "ds-package", "inst", "lectures")
  dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)
  lectures <- list()
  solutions <- list()
  for (source in sources) {
    blocks <- split_lecture_slides(readLines(source, warn = FALSE, encoding = "UTF-8"))
    for (block in blocks) {
      heading <- first_slide_heading(block$body)
      if (!grepl("^#{1,6}[[:space:]]+Your turn\\b", heading, ignore.case = TRUE)) next
      number <- substr(basename(source), 1L, 2L)
      task <- convert_lecture_slide(block$body, source, root)
      lectures[[number]] <- c(lectures[[number]], task, "")
      guidance <- convert_lecture_slide(block$notes, source, root, keep_eval = TRUE)
      if (!any(nzchar(trimws(guidance)))) {
        heading_line <- block$start + match(heading, trimws(block$body)) - 1L
        message(basename(source), ":", heading_line, " Missing guiding solution for ", heading)
        guidance <- "*Guiding solution pending.*"
      }
      solutions[[number]] <- c(solutions[[number]], task, "",
                               "### Guiding solution", "", guidance, "")
    }
  }
  generated <- character()
  generated_solutions <- character()
  for (number in names(lectures)) {
    content <- c("<!--",
      "Save this file in your course project and replace the author above with your name.",
      "Write your answers below each Your turn section. Use **Render** in RStudio",
      "to create an HTML document. Run code interactively while working; change",
      "`eval: false` to `eval: true` in a chunk when it is ready to run during rendering.",
      "-->", "",
      lectures[[number]])
    target <- file.path(output_dir, paste0(number, "-template.qmd"))
    write_lecture_document(content, target, root)
    generated <- c(generated, target)

    target <- file.path(root, "slides", paste0(number, "-slides-solution.qmd"))
    write_lecture_document(solutions[[number]], target, root)
    generated_solutions <- c(generated_solutions, target)
  }
  existing <- c(list.files(output_dir, "^[0-9]{2}-template\\.qmd$", full.names = TRUE),
                list.files(file.path(root, "slides"), "^[0-9]{2}-slides-solution\\.qmd$", full.names = TRUE))
  for (stale in setdiff(existing, c(generated, generated_solutions))) {
    if (is_generated_lecture_document(readLines(stale, warn = FALSE), stale)) unlink(stale)
  }
  message("Generated ", length(generated), " lecture template(s) from Your turn slides.")
  message("Generated ", length(generated_solutions), " lecture solution file(s) in slides/.")
  invisible(generated)
}

if (sys.nframe() == 0L) {
  here::i_am("scripts/generate-lecture-templates.R")
  generate_lecture_templates()
}
