# data-raw/bayesian_alignment_check-model.R
# ---------------------------------------------------------------------------
# The body of data-raw/bayesian_alignment_check.R: one model's research file held to its books and to the code.
# That script sources this once for each model it runs, after putting where this reads them the settings that
# model's entry assigns, the file to read as `md_path`, and the one model as `models`. This reads that script's
# other globals too: the constants it sets above its entries, `reviews` and `pattern_model` for what a model
# beside the pattern is held to in the pattern's entry and file, and `say()`, `bad()` and the page reader. So it
# is not run on its own, and the count of failures and the log are that script's. Four of an entry's settings
# are read only where the entry assigns them: `pattern`, `csvs_own`, and, for the walk of constants, `constants`
# and `constants_excused`.
# ---------------------------------------------------------------------------
# The quote half is kept as it was written in the script it was copied from (that script's header says which),
# so a later diff against its source stays readable. The functions it calls are data-raw/pages_read.R's.
md <- readLines(md_path, warn = FALSE, encoding = "UTF-8")
# nolint start: semicolon_linter, quotes_linter, object_usage_linter.
# ---- quotes
# the file as one string, line breaks as spaces, so a quote wrapped across lines is one match; `line_at` maps a
# position back to its line
txt <- paste(md, collapse = " ")
ends <- cumsum(nchar(md) + 1L)
line_at <- function(pos) findInterval(pos - 1L, c(0L, ends))
sp_rx <- "[\\s\\x{00A0}]"   # a space, a no-break space included, which PCRE's \\s alone does not match
# the citation opens "(" or, in pandoc's form, "[@", and closes to match (checked below)
rx <- paste0('"([^"]+)"', sp_rx, '*(\\(|\\[@)([A-Za-z0-9_]+),', sp_rx, '*pp?\\.', sp_rx, '*([0-9]+)(?:', sp_rx,
             '*[-\u2013]', sp_rx, '*([0-9]+))?(\\)|\\])')
sm <- gregexpr(rx, txt, perl = TRUE)[[1]]
strict <- if (sm[1] > 0) data.frame(start = as.integer(sm), end = as.integer(sm) + attr(sm, "match.length") - 1L,
                                    p_start = attr(sm, "capture.start")[, 1] - 1L,
                                    p_end = attr(sm, "capture.start")[, 1] + attr(sm, "capture.length")[, 1]) else
  data.frame(start = integer(), end = integer(), p_start = integer(), p_end = integer())
# each checked passage blanked out with its two quote marks, character for character; its citation stays, so a quote
# that leans on that citation without being checked still meets it below
masked <- txt
for (k in seq_len(nrow(strict))) {
  substr(masked, strict$p_start[k], strict$p_end[k]) <- strrep(" ", strict$p_end[k] - strict$p_start[k] + 1L)
}
# inline code is code, not a quotation: its quote marks (`bs = "re"`) are blanked too, with letters, so an apostrophe
# after it (`link`'s) still follows a word
cm <- gregexpr("`[^`]*`", masked)[[1]]
for (k in seq_along(cm)) if (cm[k] > 0) substr(masked, cm[k], cm[k] + attr(cm, "match.length")[k] - 1L) <-
  strrep("x", attr(cm, "match.length")[k])
# a straight single quote counts where it opens a word (`'like this`), never after a letter or digit: an apostrophe
# (`BDA3's`, `folds'`, `*k*'s`) is not a quote mark. Marks are found once over the whole text, so a window's edge
# cannot cut an apostrophe from the letter before it
mark_rx <- "[\"\u201C\u201D\u2018]|(?<![[:alnum:]*_])'(?=[[:alnum:]])"
marks <- gregexpr(mark_rx, masked, perl = TRUE)[[1]]
marks <- if (marks[1] > 0) as.integer(marks) else integer()
pg <- gregexpr(paste0("\\b(pp?|pg|pages?)\\.?", sp_rx, "*[0-9]|\\[@"), masked, perl = TRUE)[[1]]
for (st in if (pg[1] > 0) as.integer(pg) else integer()) {
  hit <- marks[abs(marks - st) <= near]
  if (length(hit)) {
    bad("line ", line_at(st), ": a quote mark within ", near,
        " characters of a page citation, outside the checked form ",
        "(\"...\" (<citekey>, p. N)), at: ", substr(masked, max(1L, hit[1] - 30L), hit[1] + 30L))
  }
}
ms <- regmatches(txt, list(sm))[[1]]
for (k in seq_along(ms)) {
  i <- line_at(strict$start[k])
  m <- regmatches(ms[k], regexec(rx, ms[k], perl = TRUE))[[1]]
  if ((m[3] == "(") != (m[7] == ")")) {
    bad("line ", i, ": the citation opens with ", m[3], " and closes with ", m[7])
    next
  }
  key <- m[4]
  p1 <- as.integer(m[5])
  p2 <- if (nzchar(m[6])) as.integer(m[6]) else p1
  if (!key %in% names(books)) {
    bad("line ", i, ": ", key, " is not a book this check holds")
    next
  }
  if (p2 < p1 || p2 > p1 + 1L) {
    bad("line ", i, ": pages ", p1, "-", p2, " are not one page or two running on")
    next
  }
  pgs <- lapply(seq(p1, p2), function(p) page_text(key, p))
  folio <- all(vapply(pgs, `[[`, logical(1), "folio"))
  hay <- page_tokens(unlist(lapply(pgs, `[[`, "txt")))
  frags <- lapply(strsplit(clean(m[2]), "\u2026|\\.\\.\\.")[[1]], tokens)
  frags <- frags[lengths(frags) > 0L]
  empty <- !length(frags)
  short <- any(lengths(frags) < frag_min)
  found <- !empty && any(vapply(hay, function(h) {
    at <- 1L
    for (f in frags) {
      j <- seq_at(f, h, at)
      if (is.na(j)) return(FALSE)
      at <- j + length(f)
    }
    TRUE
  }, logical(1)))
  ok <- found && folio && !short
  why <- c(if (!folio) "the page's head or foot does not carry its number",
           if (empty) "the passage has no word in it",
           if (short) paste0("a fragment under ", frag_min, " words"),
           if (!found && !empty) "passage not on the page")
  if (ok) say("ok   line ", i, " ", key, " p. ", p1, if (p2 != p1) paste0("-", p2))
  else bad("line ", i, " ", key, " p. ", p1, if (p2 != p1) paste0("-", p2), ": ", paste(why, collapse = "; "))
}
say("quotes: ", length(ms), " checked in ", md_path)
# nolint end
if (length(ms) != n_quotes) {
  bad(length(ms), " quotes checked where ", n_quotes, " are expected: a quote left the checked form, or one was ",
      "added without changing `n_quotes`")
}

# ---- the text the page and number checks read
# Everything above "## The pages read". That section comes last and holds only its two lists, so nothing can be
# cited or measured below it unread. A blockquote's marker is dropped, so a quote wrapped across lines reads on.
# Inline code is blanked line by line: with letters for the page check (a code span is never a citation), with
# spaces for the number check (a number standing directly after a code span is still seen). A line with an odd
# number of backticks, or a fenced block, would hide what follows it, so each is a failure.
sp2 <- "[\\s\\p{Z}]"   # any space, the narrow and no-break ones included
read_at <- which(md == "## The pages read")
if (length(read_at) != 1L) {
  bad("the heading \"## The pages read\" appears ", length(read_at), " times, not once")
  read_at <- length(md) + 1L
}
below <- if (read_at[1] <= length(md)) md[-seq_len(read_at[1])] else character()
list_rx <- paste0("^- (", paste(book_names, collapse = "|"), "): [0-9, ]+$")
stray <- below[nzchar(trimws(below)) & !grepl(list_rx, below) & grepl("[0-9]|^#", below)]
for (x in stray) {
  bad("under \"## The pages read\" a line is neither a list of pages nor free of numbers and headings, so no check ",
      "would read it: ", substr(x, 1L, 60L))
}
lines_above <- md[seq_len(read_at[1] - 1L)]
if (any(grepl("^\\s*```", lines_above))) bad("a fenced code block: the page and number checks cannot read around one")
ticks <- lengths(regmatches(lines_above, gregexpr("`", lines_above, fixed = TRUE)))
for (i in which(ticks %% 2L == 1L & !grepl("^\\s*```", lines_above))) {
  bad("line ", i, " has an odd number of backticks: a code span that runs past its line hides what follows it")
}
lines_above <- sub("^\\s*(>\\s?)+", "", lines_above)
blank_code <- function(x, with) {
  hit <- gregexpr("`[^`]*`", x)[[1]]
  for (k in seq_along(hit)) {
    n_code <- attr(hit, "match.length")[k]
    if (hit[k] > 0) substr(x, hit[k], hit[k] + n_code - 1L) <- strrep(with, n_code)
  }
  x
}
body <- paste(vapply(lines_above, blank_code, "", with = "x", USE.NAMES = FALSE), collapse = " ")
body_n <- paste(vapply(lines_above, blank_code, "", with = " ", USE.NAMES = FALSE), collapse = " ")
# the words of a checked quotation are the book's, not the file's: a page or a number inside one is not a citation
# or a measurement of ours, so each checked passage is blanked (its citation, after it, stays)
for (k in seq_len(nrow(strict))) {
  passage <- substr(txt, strict$p_start[k] + 1L, strict$p_end[k] - 1L)
  body <- gsub(passage, strrep(" ", nchar(passage)), body, fixed = TRUE)
  body_n <- gsub(passage, strrep(" ", nchar(passage)), body_n, fixed = TRUE)
}

# ---- pages
# One form is read: one page after "p." or one range after "pp.", with its book: the checked form's citekey, or
# "Rethinking ch. 2, p. 44" / "BDA3 ch. 4, pp. 90-91". Anything else that looks like a page (a list, "page 44", no
# dot, a capital, another dash, more numbers after the citation) fails, so that it is rewritten in the one form.
# That narrows what can go unread and cannot close it: a page number written in words, or apart from any "p.",
# is seen by nothing here. The page must be one the PDF has, in the chapter named where the page's running head
# gives one, and the pages cited must be the pages listed as read.
cite_rx <- paste0("(?:\\(([A-Za-z0-9_]+),", sp2, "*|(Rethinking|BDA3) ch\\. ([0-9]+), )?\\b(pp?\\.)", sp2,
                  "*([0-9]{1,4})(?:", sp2, "*[-–]", sp2, "*([0-9]{1,4}))?")
cm_all <- gregexpr(cite_rx, body, perl = TRUE)[[1]]
strict_at <- if (cm_all[1] > 0) attr(cm_all, "capture.start")[, 4] else integer()
strict_end <- if (cm_all[1] > 0) as.integer(cm_all) + attr(cm_all, "match.length") else integer()
wide <- gregexpr(paste0("(?i)\\b(pp?|pg|pages?)\\.?", sp2, "*[0-9]"), body, perl = TRUE)[[1]]
for (w in if (wide[1] > 0) as.integer(wide) else integer()) {
  if (!w %in% strict_at) {
    bad("a page is cited in a form this check does not read, at: ", substr(body, max(1L, w - 30L), w + 20L))
  }
}
more_rx <- paste0("^", sp2, "*(?:[0-9]|[\\p{Pd}\u2212/]", sp2, "*[0-9]|ff\\b|(?:,|;|and|or|to|&|also|through)", sp2,
                  "*(?:also", sp2, "+)?[0-9])")
for (e in strict_end) {
  if (grepl(more_rx, substr(body, e, e + 24L), perl = TRUE)) {
    bad("more follows a page citation than one page or range: give each page its own citation, at: ",
        substr(body, max(1L, e - 40L), e + 16L))
  }
}
# the chapter a page is in, from its running head, or NA where the head gives none (a chapter's first page)
page_chapter <- function(key, p) {
  x <- tryCatch(page_text(key, p)$txt, error = function(e) character())   # nolint: object_usage_linter.
  x <- trimws(grep("electronic edition", x[nzchar(trimws(x))], value = TRUE, invert = TRUE))
  # a section head ("4.4. FREQUENCY ..."), a chapter head after the folio ("84   4. ASYMPTOTICS ..."), or a
  # chapter's first page ("Chapter 13"; "2       Small Worlds ...")
  head_rx <- c("^([0-9]+)\\.[0-9]+\\.", "^[0-9]+\\s+([0-9]+)\\.\\s+[A-Z]", "^Chapter ([0-9]+)$",
               "^([0-9]+)\\s{3,}[A-Z][a-z]")
  for (rx in head_rx) {
    hit <- regmatches(utils::head(x, 2), regexec(rx, utils::head(x, 2)))
    hit <- hit[lengths(hit) > 0L]
    if (length(hit)) return(as.integer(hit[[1]][2]))
  }
  NA_integer_
}
n_read <- if (cm_all[1] > 0) length(cm_all) else 0L
if (n_read != n_pages) {
  bad(n_read, " page citations read where ", n_pages, " are expected: a citation is written in a form the check ",
      "does not read, or one was added or removed without changing `n_pages`")
}
cited <- stats::setNames(vector("list", length(books)), names(books))
chapters_held <- 0L
chapters_named <- 0L
for (m in regmatches(body, list(cm_all))[[1]]) {
  g <- regmatches(m, regexec(cite_rx, m, perl = TRUE))[[1]]
  key <- if (nzchar(g[2])) g[2] else if (nzchar(g[3])) names(book_names)[match(g[3], book_names)] else NA_character_
  if (is.na(key) || !key %in% names(books)) {
    bad("a page citation names no book and chapter this check holds: ", m)
    next
  }
  p1 <- as.integer(g[6])
  p2 <- if (nzchar(g[7])) as.integer(g[7]) else p1
  if (p2 < p1 || p2 > p1 + 20L || (g[5] == "p." && p2 != p1) || (g[5] == "pp." && p2 == p1)) {
    bad("not one page after p. or one range after pp.: ", m)
    next
  }
  if (nzchar(g[4])) {
    chapters_named <- chapters_named + 1L
    for (p in seq(p1, p2)) {
      ch <- page_chapter(key, p)
      if (!is.na(ch)) chapters_held <- chapters_held + 1L
      if (!is.na(ch) && ch != as.integer(g[4])) {
        bad(g[3], " p. ", p, " is in chapter ", ch, ", not chapter ", g[4])
      }
    }
  }
  cited[[key]] <- union(cited[[key]], seq(p1, p2))
}
for (key in names(books)) {
  name <- book_names[[key]]
  if (!length(cited[[key]])) bad("no page of ", name, " is cited: the page check read nothing")
  for (p in sort(cited[[key]])) {
    ok <- tryCatch(page_text(key, p)$folio, error = function(e) FALSE)
    if (!ok) bad(name, " p. ", p, " is cited and the PDF has no page carrying that number")
  }
  line <- grep(paste0("^- ", name, ": "), below, value = TRUE)
  rest <- if (length(line) == 1L) sub("^[^:]*:", "", line) else ""
  listed <- as.integer(regmatches(rest, gregexpr("[0-9]+", rest))[[1]])
  if (length(line) != 1L) bad("The pages read: ", length(line), " lines for ", name, ", not one")
  for (p in setdiff(cited[[key]], listed)) bad("The pages read: ", name, " p. ", p, " is cited and not listed")
  for (p in setdiff(listed, cited[[key]])) bad("The pages read: ", name, " p. ", p, " is listed and cited nowhere")
  say("pages: ", name, " ", length(cited[[key]]), " cited, ", length(listed), " listed")
}
if (chapters_named > 0L && chapters_held == 0L) {
  bad("no page's running head gave a chapter, so no chapter named in a citation was held")
}
say("pages: ", n_read, " citations read; the chapter of ", chapters_held, " pages held to the running head")

# ---- numbers
# A number written to three or more decimals is a measurement. It must be a value some numeric cell of the logged
# run's CSVs rounds to, at the precision written, with the sign written (a number with no sign is held to
# magnitudes), or be one of `numbers_other`. This catches a mistyped or invented number. It does not hold a number
# to the design and quantity its sentence names: the pool is every cell of five files, in the rows of this model
# and of the pattern's, beside which a model is read, with every cell of each file the model's entry names in
# `csvs_own`, and the review re-reads those.
csvs <- c("recovery.csv", "recovery_flags.csv", "recovery_gof.csv", "recovery_starts.csv", "recovery_states.csv")
csv_values <- unlist(lapply(csvs, function(f) {
  d <- utils::read.csv(file.path("research", f), stringsAsFactors = FALSE)
  d <- d[d$model %in% c(models, pattern_model), , drop = FALSE]
  unlist(d[vapply(d, is.numeric, logical(1))], use.names = FALSE)
}))
# A run of a model's own may be logged in a file with no `model` column (overlap's interval run, #56). The
# model's entry names each such file in `csvs_own`, and it is read whole into this model's pool and no
# other's. A file that has a `model` column is refused: read whole, it would bring every model's rows in.
own_csvs <- if (exists("csvs_own", inherits = FALSE)) csvs_own else character()
for (f in own_csvs) {
  path <- file.path("research", f)
  # a name alone, of a CSV file that is there: a path is refused, since one could name a file outside research/
  named <- !is.na(f) && basename(f) == f && grepl("\\.csv$", f)
  if (!named || !file.exists(path)) {
    bad("`csvs_own` names ", f, ", which is not the name alone of a CSV file under research/")
    next
  }
  d <- utils::read.csv(path, stringsAsFactors = FALSE)
  if ("model" %in% names(d)) {
    bad("`csvs_own` names ", f, ", which has a `model` column: the check reads such a file by model, not whole")
    next
  }
  csv_values <- c(csv_values, unlist(d[vapply(d, is.numeric, logical(1))], use.names = FALSE))
}
csv_values <- csv_values[is.finite(csv_values)]
num_rx <- "(?<![0-9A-Za-z.#])[-+−]?[0-9]+\\.[0-9]{3,}(?![0-9])"
nums <- unique(regmatches(body_n, gregexpr(num_rx, body_n, perl = TRUE))[[1]])
for (n in nums) {
  digits <- nchar(sub("^[^.]*\\.", "", n))
  v <- suppressWarnings(as.numeric(sub("−", "-", n, fixed = TRUE)))
  if (is.na(v)) {
    bad("the number ", n, " could not be read")
    next
  }
  signed <- grepl("^[-+−]", n)
  have <- round(if (signed) csv_values else abs(csv_values), digits)
  if (!any(abs(have - v) < 1e-9) && !n %in% numbers_other) bad("the number ", n, " is in no recovery CSV")
}
if (!length(nums)) bad("no number to three or more decimals was found: the number check read nothing")
say("numbers: ", length(nums), " written to three or more decimals")

# ---- coverage
# the lines under one `##` heading, up to the next
section <- function(heading, md = get("md", envir = globalenv())) {
  h <- which(md == paste("##", heading))
  if (length(h) != 1L) {
    bad("no single section \"## ", heading, "\": it is there ", length(h), " times")   # nolint: object_usage_linter.
    return(character())
  }
  nxt <- grep("^## ", md)
  end <- c(nxt[nxt > h], length(md) + 1L)[1] - 1L
  if (end > h) md[seq.int(h + 1L, end)] else character()
}
# the table rows of a section, as cells, the header and separator rows left out
table_rows <- function(heading, md = get("md", envir = globalenv())) {
  r <- grep("^\\|", section(heading, md), value = TRUE)
  r <- r[!grepl("^\\|[\\s:|-]+\\|?\\s*$", r, perl = TRUE)]
  lapply(r[-1], function(x) trimws(strsplit(sub("^\\|", "", sub("\\|\\s*$", "", x)), "|", fixed = TRUE)[[1]]))
}
unbacktick <- function(x) sub("^`([^`]+)`$", "\\1", x)

rows <- table_rows("The choices")
cells <- lengths(rows)
ids <- vapply(rows, function(x) unbacktick(x[1]), character(1))
for (j in which(cells != 4L)) bad("The choices: ", ids[j], " has ", cells[j], " cells, not 4 (a | inside a cell?)")
vd <- vapply(rows, function(x) gsub("\\*", "", tolower(x[length(x)])), character(1))
text <- vapply(rows, function(x) if (length(x) >= 3L) x[3] else "", character(1))
for (k in setdiff(names(choices), ids)) bad("The choices: no row for ", k)
for (k in unique(ids[duplicated(ids)])) bad("The choices: ", k, " has more than one row")
for (k in setdiff(ids, names(choices))) bad("The choices: ", k, " is not a choice this check holds")
for (j in which(!vd %in% verdicts)) bad("The choices: ", ids[j], "'s last cell is not one verdict")
# a page inside a code span is no citation, so it is taken out before a row is asked whether it cites one
page_rx <- paste0("(Rethinking|BDA3) ch\\. [0-9]+, pp?\\. [0-9]+|\\((", paste(names(books), collapse = "|"),
                  "), pp?\\. [0-9]+")
for (j in which(vd %in% needs_page & !grepl(page_rx, gsub("`[^`]*`", "", text)))) {
  bad("The choices: ", ids[j], " is ", vd[j], " and cites no page")
}
# The pattern's rows, for a model read beside it: the pattern's own file, whatever stands in for this model's.
# A model may make one of the pattern's choices again in its own code and give the row the pattern's name; its
# entry lists those names in `pattern`, and the list is held both ways, so a row cannot take a pattern's name
# unsaid, and a name the pattern has since dropped or changed fails here. For the pattern itself these are its
# own rows and there is nothing to list.
pattern_ids <- ids
pattern_text <- text
if (models != pattern_model) {
  pattern_entry <- reviews[[pattern_model]]
  pattern_md <- readLines(get("file", envir = pattern_entry), warn = FALSE, encoding = "UTF-8")
  pattern_rows <- table_rows("The choices", pattern_md)
  pattern_ids <- vapply(pattern_rows, function(x) unbacktick(x[1]), character(1))
  pattern_text <- vapply(pattern_rows, function(x) if (length(x) >= 3L) x[3] else "", character(1))
  pattern_choices <- names(get("choices", envir = pattern_entry))
  reused <- if (exists("pattern", inherits = FALSE)) pattern else character()
  for (k in setdiff(reused, pattern_choices)) bad("`pattern` lists ", k, ", which is not a choice of the pattern's")
  for (k in setdiff(reused, names(choices))) bad("`pattern` lists ", k, ", which is not a choice of this model's")
  for (k in setdiff(intersect(names(choices), pattern_choices), reused)) {
    bad("the choice ", k, " has the name of a choice of the pattern's, and `pattern` does not list it")
  }
}
say("The choices: ", length(rows), " rows for ", length(choices), "; ",
    paste(names(table(vd)), table(vd), sep = " ", collapse = ", "))
# every anchor of a choice is one whole line of its file, as written apart from its indent, and is there once; the
# row cites the line of the first. A whole line, so a line whose value changed, or one kept only in a comment, is
# no longer the anchor.
for (k in names(choices)) {
  src <- trimws(readLines(choices[[k]][1], warn = FALSE))
  at <- vapply(choices[[k]][-1], function(a) {
    hit <- which(src == a)
    if (length(hit) != 1L) {
      bad("choice ", k, ": an anchor is a whole line of ", choices[[k]][1], " ", length(hit), " times, not once: ", a)
      return(NA_integer_)
    }
    hit
  }, integer(1))
  j <- match(k, ids)
  if (is.na(j) || is.na(at[1])) next
  w <- regmatches(rows[[j]][2], regexec("^`?([^`:]+):([0-9]+)`?$", rows[[j]][2]))[[1]]
  if (!length(w)) {
    bad("choice ", k, ": its second cell is not `file:line`")
  } else if (w[2] != choices[[k]][1] || as.integer(w[3]) != at[1]) {
    bad("choice ", k, ": cites ", w[2], ":", w[3], " but its anchor is at ", choices[[k]][1], ":", at[1])
  }
}
# code under R/, comments left out
code_lines <- function(file) {
  x <- readLines(file, warn = FALSE)
  x[!grepl("^\\s*#", x)]
}
# The package is loaded here, once: what follows asks it which files are a model's and what its settings are.
pkg <- unname(read.dcf("DESCRIPTION", fields = "Package")[1, 1])
ns <- tryCatch({
  suppressMessages(pkgload::load_all(".", quiet = TRUE))
  asNamespace(pkg)
}, error = function(e) NULL)
model_files <- character()
if (!is.null(ns)) {
  listed <- get0("recovery_sources", envir = ns)
  for (m in setdiff(models, names(listed))) {
    bad("`models` names ", m, ", which the package's `recovery_sources` does not list")
  }
  model_files <- unique(unlist(listed[intersect(models, names(listed))]))
}
r_files <- intersect(list.files("R", pattern = "\\.R$", full.names = TRUE), model_files)
# a row about something the code does not do: a tripwire, not a proof. The lines of this model's source files
# under R/ (not the logged-run script, which the package also lists as a source), the ones every model shares
# among them, that hold one of the row's words are counted, and the count is the one the row was written
# against, so a new line with one of those words fails here until the row is read again. Code that does the thing
# in other words is not seen.
lines_with <- function(files, rx) {
  unlist(lapply(files, function(f) {
    x <- code_lines(f)
    x <- trimws(x[grepl(rx, x, perl = TRUE, ignore.case = TRUE)])
    if (length(x)) paste0(f, ": ", x) else character()
  }))
}
for (k in names(mentions)) {
  hit <- lines_with(r_files, mentions[[k]][1])
  if (length(hit) != as.integer(mentions[[k]][2])) {
    bad("choice ", k, ": ", length(hit), " lines of this model's code match /", mentions[[k]][1],
        "/, where its row was written against ", mentions[[k]][2],
        if (length(hit)) paste0(": ", paste(hit, collapse = " ;; ")))
  }
  if (!k %in% names(choices)) bad("`mentions` names ", k, ", which is not a choice")
}
# A tripwire of the pattern's that a model beside it does not carry is on a row only the pattern's file has, and
# was counted over the pattern's files. A line with its words in a file that is this model's and not the
# pattern's would be counted by neither (peek#69, round 1 of its review: a use of c-hat in multi-scale's fit
# passed). So it is counted here, and there must be none: the pattern's row was not written against such a line.
if (models != pattern_model && !is.null(ns)) {
  pattern_mentions <- get("mentions", envir = reviews[[pattern_model]])
  own_files <- setdiff(r_files, unlist(listed[intersect(pattern_model, names(listed))]))
  # A tripwire this model carries under one of the pattern's names is counted by the model's own entry, over
  # all its files, so the count here leaves it out. That is sound only while the two entries hold the same
  # words for it: a word added to the pattern's copy alone would be looked for in no file of this model's own
  # (round 2 of the same review planted one, and it passed).
  for (k in intersect(names(pattern_mentions), names(mentions))) {
    if (!identical(pattern_mentions[[k]][1], mentions[[k]][1])) {
      bad("the tripwire ", k, " looks for /", mentions[[k]][1], "/ in this model's entry and for /",
          pattern_mentions[[k]][1], "/ in the pattern's: one row's words, written twice, that differ")
    }
  }
  for (k in setdiff(names(pattern_mentions), names(mentions))) {
    hit <- lines_with(own_files, pattern_mentions[[k]][1])
    if (length(hit)) {
      bad("the pattern's choice ", k, ": ", length(hit), " lines of this model's own files match /",
          pattern_mentions[[k]][1], "/, and its row was written against none of them: ",
          paste(hit, collapse = " ;; "))
    }
  }
}
# a row about every one of several lines: each line holding the first text holds the second
for (k in names(every)) {
  x <- code_lines(every[[k]][1])
  has <- grepl(every[[k]][2], x, fixed = TRUE)
  if (!any(has)) bad("choice ", k, ": no line of ", every[[k]][1], " holds ", every[[k]][2])
  miss <- has & !grepl(every[[k]][3], x, fixed = TRUE)
  if (any(miss)) {
    bad("choice ", k, ": a line holds ", every[[k]][2], " without ", every[[k]][3], ": ", trimws(x[miss][1]))
  }
}

# ---- the constants: what a model's files set at their top level, each line that holds a value cited by a row
# A constant is a top-level `name <- value` whose value is not a `function`. The files walked are the model's
# files under R/: all of them for the pattern, and for a model beside it those that are not also the pattern's,
# since a choice made in a file every model shares is read once, in the pattern's file. Each file is parsed and a
# constant's lines are read by token. A line of comments alone, or of closing brackets and commas alone, is not
# counted. A line only OPENS when, its comments aside, its tokens are at most one name, an assignment, one call to
# `c`, `list`, `local` or `data.frame`, and opening brackets; such a line is passed, and the log counts those no
# row cites. Every other line HOLDS A VALUE, a line that wraps its values in another function among them, and
# must be an anchor of a row of this entry; or, where it is a whole line of its file more than once and so can
# be no anchor, be held by an item of the entry's `constants`, `c(<row>, <file>, <constant>, <line>)`, one item to
# one line; or be a line of a constant the entry's `constants_excused` names, `c(<file>, <constant>, <reason>)`,
# which the log prints. A top-level expression that is not `name <- value`, a bare `NULL` or a bare string fails:
# `=`, `assign()` and an element set again are each a way to make a constant that this walk would not read.
walk_openers <- c("c", "list", "local", "data.frame")
walk_key <- function(...) paste(..., sep = "\r")
# the constants of one file: a row for each counted line, and the first line of each expression not read. A file
# the walk reads must parse (the package loaded from it); one only an item names may be no R file at all
walk_file <- function(f, strict = TRUE) {
  out <- list(lines = data.frame(id = integer(), constant = character(), line = integer(), text = character(),
                                 opens = logical()), unread = integer())
  if (is.na(f) || !file.exists(f)) return(out)
  ex <- if (strict) parse(f, keep.source = TRUE) else tryCatch(parse(f, keep.source = TRUE), error = function(e) NULL)
  if (!length(ex)) return(out)
  tokens_all <- utils::getParseData(ex)
  tokens_all <- tokens_all[tokens_all$terminal & tokens_all$token != "COMMENT", ]
  refs <- attr(ex, "srcref")
  src <- trimws(readLines(f, warn = FALSE))
  for (i in seq_along(ex)) {
    e <- ex[[i]]
    if (is.null(e) || is.character(e)) next
    if (!is.call(e) || !identical(e[[1]], as.name("<-")) || !is.name(e[[2]])) {
      out$unread <- c(out$unread, refs[[i]][1])
      next
    }
    if (is.call(e[[3]]) && identical(e[[3]][[1]], as.name("function"))) next
    for (ln in seq(refs[[i]][1], refs[[i]][3])) {
      # a token is on each line it spans, so a string over several lines holds a value on every one of them
      tok <- tokens_all[tokens_all$line1 <= ln & tokens_all$line2 >= ln, ]
      if (!nrow(tok) || all(tok$token %in% c("')'", "'}'", "','", "']'"))) next
      called <- tok$text[tok$token == "SYMBOL_FUNCTION_CALL"]
      other <- setdiff(tok$token, c("SYMBOL", "SYMBOL_SUB", "SYMBOL_FUNCTION_CALL", "LEFT_ASSIGN", "EQ_SUB",
                                    "EQ_ASSIGN", "'('", "'{'"))
      opens <- !length(other) && sum(tok$token %in% c("SYMBOL", "SYMBOL_SUB")) <= 1L && length(called) == 1L &&
        called %in% walk_openers
      out$lines <- rbind(out$lines, data.frame(id = i, constant = as.character(e[[2]]), line = ln, text = src[ln],
                                               opens = opens))
    }
  }
  out
}
walk_files <- character()
if (!is.null(ns)) {
  walk_sources <- get0("recovery_sources", envir = ns)
  walk_files <- r_files
  if (models != pattern_model) {
    walk_files <- setdiff(r_files, unlist(walk_sources[intersect(pattern_model, names(walk_sources))]))
  }
}
if (!length(walk_files)) {
  bad("the walk of constants read no file: the package did not load, or lists no file under R/ that the walk ",
      "reads for this model")
} else {
  walked <- NULL
  for (f in walk_files) {
    w <- walk_file(f)
    for (ln in w$unread) {
      bad("the walk of constants cannot read a top-level expression, at ", f, ":", ln,
          ": it is not `name <- value`, a bare `NULL` or a bare string")
    }
    if (nrow(w$lines)) walked <- rbind(walked, cbind(file = f, w$lines))
  }
  anchor_keys <- unlist(lapply(choices, function(x) walk_key(x[1], x[-1])))
  # the items of `constants`: each holds one line of a constant that is a whole line of its file more than once
  item_keys <- character()
  for (item in if (exists("constants", inherits = FALSE)) constants else list()) {
    item <- as.character(item)[1:4]
    if (is.na(item[1]) || !item[1] %in% names(choices)) {
      bad("`constants` holds a line for the row ", item[1], ", which is not a choice")
      next
    }
    if (is.na(item[2]) || item[2] != choices[[item[1]]][1]) {
      bad("`constants` holds a line of ", item[2], " for the row ", item[1], ", whose file is ",
          choices[[item[1]]][1])
      next
    }
    of_file <- walk_file(item[2], strict = FALSE)$lines
    if (!item[3] %in% of_file$constant) {
      bad("`constants` names ", item[3], ", which ", item[2], " does not set as a constant at its top level")
      next
    }
    if (!item[4] %in% of_file$text[of_file$constant == item[3] & !of_file$opens]) {
      bad("`constants` holds for ", item[3], " a line that is no line of it that holds a value: ", item[4])
      next
    }
    if (sum(trimws(readLines(item[2], warn = FALSE)) == item[4]) == 1L) {
      bad("`constants` holds a line that is a whole line of ", item[2], " once, which an anchor holds: ", item[4])
      next
    }
    n_items <- sum(item_keys == walk_key(item[2], item[3], item[4])) + 1L
    n_lines <- sum(of_file$constant == item[3] & !of_file$opens & of_file$text == item[4])
    if (n_items > n_lines) {
      bad("`constants` holds ", n_items, " items for a line that ", item[3], " has ", n_lines, " times: ", item[4])
      next
    }
    item_keys <- c(item_keys, walk_key(item[2], item[3], item[4]))
  }
  # the items of `constants_excused`: a whole constant, by name, that no row is asked for
  excused_keys <- character()
  for (item in if (exists("constants_excused", inherits = FALSE)) constants_excused else list()) {
    item <- as.character(item)[1:3]
    of_file <- walk_file(item[1], strict = FALSE)$lines
    if (is.na(item[2]) || !item[2] %in% of_file$constant) {
      bad("`constants_excused` names ", item[2], ", which ", item[1], " does not set as a constant at its top level")
      next
    }
    its <- of_file$text[of_file$constant == item[2] & !of_file$opens]
    cited <- its[walk_key(item[1], its) %in% anchor_keys | walk_key(item[1], item[2], its) %in% item_keys]
    if (length(cited)) bad("`constants_excused` names ", item[2], ", and a row cites a line of it: ", cited[1])
    if (is.na(item[3]) || !nzchar(trimws(item[3]))) {
      bad("`constants_excused` gives no reason for ", item[2], " of ", item[1])
    } else {
      say("constants: excused by name, ", item[2], " of ", item[1], ": ", item[3])
    }
    excused_keys <- c(excused_keys, walk_key(item[1], item[2]))
  }
  n_anchor <- 0L
  n_named <- 0L
  n_open <- 0L
  n_open_uncited <- 0L
  used <- character()
  for (j in seq_len(NROW(walked))) {
    if (walk_key(walked$file[j], walked$constant[j]) %in% excused_keys) next
    by_anchor <- walk_key(walked$file[j], walked$text[j]) %in% anchor_keys
    by_name <- walk_key(walked$file[j], walked$constant[j], walked$text[j])
    if (walked$opens[j]) {
      n_open <- n_open + 1L
      if (!by_anchor) n_open_uncited <- n_open_uncited + 1L
    } else if (by_anchor) {
      n_anchor <- n_anchor + 1L
    } else if (sum(used == by_name) < sum(item_keys == by_name)) {
      used <- c(used, by_name)
      n_named <- n_named + 1L
    } else {
      bad("a constant's line is cited by no row: ", walked$file[j], ":", walked$line[j], " [", walked$constant[j],
          "] ", walked$text[j])
    }
  }
  set <- unique(data.frame(file = walked$file, id = walked$id, constant = walked$constant))
  say("constants: ", nrow(set), " set at the top level of ", length(walk_files), " files, ",
      sum(walk_key(set$file, set$constant) %in% excused_keys), " of them excused by name; of the rest, ",
      n_anchor + n_named, " lines that hold a value are cited by a row (", n_anchor, " an anchor, ", n_named,
      " held by name) and ", n_open, " lines only open, ", n_open_uncited,
      " of them cited by no row, which is passed: a row covers the lines that hold a value")
}

# ---- the denominator: settings asked of the package itself, each owned by a row that holds its value
# The package is loaded and asked, since no reading of its source finds every way a default or a check can be
# written. For each model in `models`, a setting is: every default, `NULL` aside, of every exported function
# defined in one of the model's files (a plain number is compared as a number, any other default as its text in
# backticks); every element of `recovery_bar` and of the model's `recovery_rule_<model>`, which must exist; and
# the name of every check a fit comes back with (`tiny_fit` fits one small survey a model) or the logged run
# recorded for the model. A row "holds" a value when the value is in its text: that the sentence around it is
# right is the review's to read.
settings <- list()
if (is.null(ns)) {
  bad("the package could not be loaded, so its settings were not read")
} else {
  exported <- getNamespaceExports(ns)
  for (nm in sort(exported)) {
    f <- get(nm, envir = ns)
    if (!is.function(f)) next
    # Out of scope only when it is defined in a file under R/ that is not one of the models'. An export whose
    # file cannot be told (no source kept, or built from text) stays in scope, so it cannot slip out unowned. One
    # made by a function defined in another file is read as that file's: a limit, stated in the header.
    src <- utils::getSrcFilename(f, full.names = TRUE)
    src <- if (length(src) == 1L) file.path("R", basename(src)) else NA_character_
    if (!is.na(src) && file.exists(src) && !src %in% model_files) next
    fm <- formals(f)
    for (a in names(fm)) {
      if (identical(fm[[a]], quote(expr = )) || is.null(fm[[a]])) next
      d <- fm[[a]]
      if (!is.numeric(d)) d <- paste0("`", paste(deparse(d), collapse = ""), "`")
      settings[[paste0(nm, "(", a, ")")]] <- d
    }
  }
  for (nm in setdiff(c("recovery_bar", paste0("recovery_rule_", models)), ls(ns, all.names = TRUE))) {
    bad("the package has no `", nm, "`, so a model's rule was not read as settings")
  }
  for (nm in intersect(c("recovery_bar", paste0("recovery_rule_", models)), ls(ns, all.names = TRUE))) {
    v <- get(nm, envir = ns)
    if (is.null(names(v)) || !all(nzchar(names(v)))) {
      bad(nm, " has an element with no name, so its values were not read as settings")
      next
    }
    for (a in names(v)) settings[[paste0(nm, "[", a, "]")]] <- v[[a]]
  }
  check_names <- character()
  for (model in models) {
    if (!model %in% names(tiny_fit)) {
      bad("the model ", model, " has no entry in `tiny_fit`, so the names of its checks were not read")
      next
    }
    got <- tryCatch(tiny_fit[[model]](ns)$diagnostics$check, error = function(e) NULL)
    if (is.null(got)) bad("the small fit of ", model, " failed, so the names of its checks were not read")
    check_names <- c(check_names, got)
  }
  flags_csv <- utils::read.csv(file.path("research", "recovery_flags.csv"), stringsAsFactors = FALSE)
  if (!all(c("model", "check") %in% names(flags_csv))) {
    bad("research/recovery_flags.csv has no `model` or no `check` column, so the logged run's checks were not read")
  }
  flag_checks <- sub(": .*$", "", flags_csv$check[flags_csv$model %in% models])
  for (k in setdiff(unique(c(check_names, flag_checks)), "any")) settings[[paste0("check: ", k)]] <- paste0("`", k, "`")
}
# A setting is owned by a row of this model's file, or, written `pattern:<name>`, by a row of the pattern's file:
# for one made in a file every model shares, which the pattern's row already holds. Whether a setting owned that
# way is one a shared file makes is the review's to read; the check holds the value to the row named.
for (k in names(settings)) {
  own <- if (k %in% names(owners)) owners[[k]] else NA_character_
  if (is.na(own)) {
    bad("the code has the setting ", k, " (", format(settings[[k]]), ") and no row owns it")
    next
  }
  theirs <- startsWith(own, "pattern:")
  own <- sub("^pattern:", "", own)
  j <- match(own, if (theirs) pattern_ids else ids)
  if (is.na(j)) {
    if (theirs) {
      bad("the setting ", k, " is owned by the pattern's row ", own, ", and the pattern's file has no such row")
    } else {
      bad("the setting ", k, " is owned by ", own, ", which has no row")
    }
    next
  }
  held_by <- if (theirs) pattern_text[j] else text[j]
  want <- settings[[k]]
  if (is.character(want)) {
    found <- grepl(want, held_by, fixed = TRUE)   # a check's name or a default's text, in backticks
  } else {
    # numbers as written, a thousands separator read as part of its number ("1,000" is 1000, not 1 and 0)
    said <- regmatches(held_by, gregexpr("[0-9]+(?:,[0-9]{3})*(?:\\.[0-9]+)?(?:e-?[0-9]+)?", held_by, perl = TRUE))[[1]]
    found <- any(abs(suppressWarnings(as.numeric(gsub(",", "", said))) - want) < 1e-12, na.rm = TRUE)
  }
  if (!found && theirs) {
    bad("the setting ", k, " is ", format(want), " in the code, and the pattern's row ", own, " does not hold it")
  } else if (!found) {
    bad("the setting ", k, " is ", format(want), " in the code, and its row ", own, " does not hold it")
  }
}
for (k in setdiff(names(owners), names(settings))) {
  bad("`owners` names the setting ", k, ", which the code no longer has")
}
say("settings: ", length(settings), " asked of the package, each owned by a row")

# a "should change" names its issue as "Issue #N", is listed by its id under "What should change" in a list item
# that names the same issue, and nothing else is listed there. A list item is its lines together, since it wraps.
change <- unique(ids[vd == "should change"])
change_lines <- section("What should change")
change_items <- strsplit(paste(change_lines, collapse = "\n"), "\n(?=- )|\n\\s*\n", perl = TRUE)[[1]]
change_items <- gsub("\\s+", " ", change_items)
for (k in change) {
  n <- regmatches(text[match(k, ids)], regexec("Issue #([0-9]+)(?![0-9])", text[match(k, ids)], perl = TRUE))[[1]]
  if (!length(n)) {
    bad("The choices: ", k, " should change and names no issue (Issue #N)")
    next
  }
  on <- grep(paste0("`", k, "`"), change_items, fixed = TRUE, value = TRUE)
  if (length(on) && !any(grepl(paste0("(?<![A-Za-z0-9/])#", n[2], "(?![0-9])"), on, perl = TRUE))) {
    bad("What should change: the item naming ", k, " does not name its issue, #", n[2])
  }
}
listed <- unlist(regmatches(change_lines, gregexpr("`[a-z_]+`", change_lines)))
listed <- intersect(unbacktick(unique(listed)), names(choices))
for (k in setdiff(change, listed)) bad("What should change: no mention of ", k, ", whose verdict is should change")
for (k in setdiff(listed, change)) bad("What should change: names ", k, ", whose verdict is not should change")
say("What should change: ", length(change), " rows, ", length(listed), " named")
