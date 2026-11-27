# The references of the articles under vignettes/, written to a .bib beside each so an article
# builds with no network and no reference manager (pkgdown in CI).
#
# Usage, from the package root, after any change to an article's citations:
#   Rscript data-raw/vignette_bib.R
#
# The keys are the article's: every `@key` in its text. A key that names a package DESCRIPTION
# names is that package's own first citation() entry. Every other key must be in `literature` below,
# with its DOI, and its entry is written from Crossref's record of that DOI. A key in neither
# stops the script. The article checks, when it builds, that every key it cites is in its
# .bib, so a citation added since this script last ran stops the build and is not printed as
# "(key?)".
#
# A run rewrites every article's .bib or none (#62). Every key of every article is read first,
# and an unknown one stops the run before any request. Each DOI is then asked of Crossref once,
# whatever the number of articles citing it; a 429 is asked again after the wait Crossref names,
# `tries` times in all, and any other refusal stops the run. The files are written only once
# every entry has come back, each beside its target and then moved over it. A move that fails partway is
# the one way left to a half-rewritten set, and the run then names the files it did not move.
#
# The literature is taken from Crossref by DOI, not from the Zotero group library. The detection
# literature has been filed there since 2026-11-17 (NewGraphEnvironment/knowledge#216), and reading
# it from the library, as knowledge's `data-raw/vignette_bib.R` does, with the keys becoming the
# library's, is peek#73 (owner, 2026-11-24, at peek#67's gate).

literature <- c(
  mackenzie2002EstimatingSite = "10.1890/0012-9658(2002)083[2248:ESORWD]2.0.CO;2",
  mackenzie2004AssessingFit = "10.1198/108571104X3361",
  mackenzie2005DesigningOccupancy = "10.1111/j.1365-2664.2005.01098.x",
  rota2009OccupancyEstimation = "10.1111/j.1365-2664.2009.01734.x",
  guilleraarroita2010DesignOccupancy = "10.1111/j.2041-210X.2010.00017.x",
  morris2019UsingSimulation = "10.1002/sim.8086",
  kellner2023UnmarkedPackage = "10.1111/2041-210X.14123",
  nichols2008MultiscaleOccupancy = "10.1111/j.1365-2664.2008.01509.x",
  schmidt2013SiteOccupancy = "10.1111/2041-210X.12052",
  royle2004GeneralizedEstimators = "10.32800/abc.2004.27.0375",
  dorazio2005ImprovingRemovalbased = "10.1111/j.1541-0420.2005.00360.x",
  hedger2013ImprovingAbundance = "10.1016/j.fishres.2012.09.015",
  peterson2004EvaluationMultipass = "10.1577/03-044",
  chao1987EstimatingPopulation = "10.2307/2531532",
  ridout2009EstimatingOverlap = "10.1198/jabes.2009.08038",
  taylor2008AutomaticBandwidth = "10.1016/j.csda.2007.11.003",
  gelman2013BayesianData = "10.1201/b16018",
  colwell2012ModelsEstimators = "10.1093/jpe/rtr044",
  chao2014RarefactionExtrapolation = "10.1890/13-0133.1",
  hsieh2016INEXTPackage = "10.1111/2041-210X.12613"
)
articles <- c(
  "vignettes/occupancy.Rmd", "vignettes/multiscale.Rmd", "vignettes/removal.Rmd", "vignettes/overlap.Rmd",
  "vignettes/richness.Rmd", "vignettes/wildlife-insights.Rmd"
)
# What Crossref returns that its paper does not print, each named once: the entry's key, the
# field, the text as this script would otherwise write it and the text written. Crossref sets
# each tag of a title on lines of its own, a whole word ("environmental\n <scp>DNA</scp>\n
# presence") or a word's first letter ("(\n <scp>H</scp>\n ill numbers)"), and the two cannot be
# told apart by their shape: a one-letter tag is also how a title sets a symbol. So a title
# that comes back broken is a row here, as a name is, and as the pages of Chao (1987) are, which Crossref
# gives as the first page alone where the paper's head prints 783-791. A row whose `from` is not in the field
# stops the run: Crossref has changed its record, and the row goes or is rewritten.
fixes <- data.frame(
  key = c("mackenzie2002EstimatingSite", "mackenzie2005DesigningOccupancy", "hsieh2016INEXTPackage",
          "chao1987EstimatingPopulation"),
  field = c("author", "author", "title", "pages"),
  from = c("Andrew Royle, J.", "Mackenzie, Darryl I.", "( H ill numbers)", "783"),
  to = c("Royle, J. Andrew", "MacKenzie, Darryl I.", "(Hill numbers)", "783--791")
)
tries <- 5L   # requests made of one DOI before a 429 that persists stops the run

# every @key the package's own reader returns from an article (its prose, and in a chunk what the
# comment above `cited_keys()` says, which takes in a caption, peek#76), the reader the article
# uses when it builds to check itself against the .bib this script writes
pkgload::load_all(quiet = TRUE)
keys_cited <- function(rmd) get("cited_keys", asNamespace("peek"))(readLines(rmd, warn = FALSE))

bib_field <- function(name, value) {
  if (is.null(value) || !length(value) || is.na(value) || !nzchar(value)) return(NULL)
  sprintf("  %s = {%s},", name, value)
}

# One field of one entry, with the rows of `fixes` that name it applied. A row applies where its `from` is in
# the field. Where its `to` holds its `from` ("783" to "783--791") that test would still pass on a record
# Crossref had since corrected, and write the range twice, so such a row applies only where the field is
# its `from` and nothing more. A field Crossref does not return is the empty string here, which no row fits.
fixed <- function(key, field, value) {
  for (i in which(fixes$key == key & fixes$field == field)) {
    whole <- grepl(fixes$from[i], fixes$to[i], fixed = TRUE)
    applies <- if (whole) identical(value, fixes$from[i]) else grepl(fixes$from[i], value, fixed = TRUE)
    if (!applies) {
      stop(key, ": the fix of its ", field, " no longer applies. `fixes` expects \"", fixes$from[i], "\"",
           if (whole) " as the whole field", " and the field is now \"", value, "\"")
    }
    value <- sub(fixes$from[i], fixes$to[i], value, fixed = TRUE)
  }
  value
}

# Crossref's record of one DOI. A 429 is asked again after the wait its Retry-After header names
# (10 s more each try where it names none), and stops the run when the last try is refused too.
crossref_get <- function(key, doi) {
  url <- paste0("https://api.crossref.org/works/", utils::URLencode(doi, reserved = TRUE))
  for (i in seq_len(tries)) {
    h <- curl::new_handle(useragent = "vignette-bib/1.0")
    res <- curl::curl_fetch_memory(gsub("%2F", "/", url, fixed = TRUE), handle = h)
    if (res$status_code != 429 || i == tries) break
    wait <- suppressWarnings(as.numeric(curl::parse_headers_list(res$headers)[["retry-after"]]))
    if (!length(wait) || is.na(wait)) wait <- 10 * i
    message(sprintf("%s: Crossref answered 429; asking again in %g s (%d of %d)", key, wait, i + 1L, tries))
    Sys.sleep(wait)
  }
  if (res$status_code != 200) stop(key, ": Crossref answered ", res$status_code, " for ", doi, "; no file was written")
  jsonlite::fromJSON(rawToChar(res$content), simplifyVector = FALSE)$message
}

bib_crossref <- function(key, doi, m) {
  authors <- vapply(m[["author"]], function(a) paste0(a[["family"]], ", ", a[["given"]]), "")
  # Crossref lists some works with an author whose names are both empty (Royle 2004)
  authors <- authors[nzchar(trimws(sub(",", "", authors, fixed = TRUE)))]
  title <- gsub("\\s+", " ", gsub("<[^>]+>", "", m[["title"]][[1]]))
  # Crossref holds some titles and names in capitals
  if (identical(title, toupper(title))) title <- tools::toTitleCase(tolower(title))
  authors <- vapply(authors, function(a) if (identical(a, toupper(a))) tools::toTitleCase(tolower(a)) else a, "")
  # and some as their papers do not print them: `fixes`, applied after the rules above
  title <- fixed(key, "title", title)
  authors <- fixed(key, "author", paste(authors, collapse = " and "))
  year <- m[["issued"]][["date-parts"]][[1]][[1]]
  # a book has a publisher and no journal (Bayesian Data Analysis, cited by the overlap article)
  book <- m[["type"]] %in% c("book", "monograph", "edited-book", "reference-book")
  # the dash doubled first, so a row of `fixes` for the pages is written as the .bib prints them
  pages <- fixed(key, "pages", sub("-", "--", if (is.null(m[["page"]])) "" else m[["page"]], fixed = TRUE))
  lines <- c(
    sprintf("@%s{%s,", if (book) "book" else "article", key),
    bib_field("author", authors),
    bib_field("title", paste0("{", title, "}")),
    # Crossref writes an ampersand in a journal's name as an HTML entity
    bib_field("journal", if (length(m[["container-title"]])) {
      gsub("&amp;", "\\&", m[["container-title"]][[1]], fixed = TRUE)
    }),
    # in braces, so "Chapman and Hall" is one publisher and not two names
    bib_field("publisher", if (book) paste0("{", m[["publisher"]], "}")),
    bib_field("year", as.character(year)),
    # `[[`, not `$`: `m$issue` would answer with `issued` for a work that has no issue
    bib_field("volume", m[["volume"]]),
    bib_field("number", m[["issue"]]),
    bib_field("pages", pages),
    sprintf("  doi = {%s}", doi),
    "}"
  )
  paste(lines, collapse = "\n")
}

# a package, from its own first citation() entry: keyed by its name, with the installed
# version and note dropped so the committed file does not change with each install
bib_package <- function(key) {
  e <- utils::toBibtex(utils::citation(key)[[1]])
  e <- unlist(strsplit(paste(e, collapse = "\n"), "\n(?=  [a-z]+ = |\\})", perl = TRUE))
  e <- gsub("\\s*\\n\\s*", " ", e)
  e[1] <- sub("^@([A-Za-z]+)\\{[^,]*,", paste0("@\\1{", key, ","), e[1])
  e <- e[!grepl("^\\s*(version|note) = ", e)]
  # the package's name keeps its case in the reference list
  e <- sub(paste0("^(\\s*title = \\{)", key, ": "), paste0("\\1{", key, "}: "), e)
  paste(c(sub(",?$", ",", e[-c(1, length(e))]) |> (\(x) c(e[1], x))(), e[length(e)]), collapse = "\n")
}

# ---- every article's keys, read before any request
# A key is a package's own citation where DESCRIPTION names the package (itself, an import or a suggestion),
# the rule tests/testthat/test-references.R reads too; every other key must be in `literature`.
dcf <- read.dcf("DESCRIPTION", fields = c("Package", "Imports", "Suggests"))
packages <- trimws(sub("\\(.*$", "", unlist(strsplit(dcf[!is.na(dcf)], ","))))
cited <- lapply(stats::setNames(articles, articles), function(rmd) {
  keys <- keys_cited(rmd)
  if (!length(keys)) stop("no citation in ", rmd)
  is_pkg <- keys %in% packages
  unknown <- setdiff(keys[!is_pkg], names(literature))
  if (length(unknown)) {
    stop(rmd, " cites ", paste(unknown, collapse = ", "), ", which is neither a package DESCRIPTION names nor in ",
         "`literature`")
  }
  missing <- keys[is_pkg & !vapply(keys, function(k) nzchar(system.file(package = k)), logical(1))]
  if (length(missing)) stop(rmd, " cites ", paste(missing, collapse = ", "), ", which is not installed")
  list(pkg = keys[is_pkg], lit = keys[!is_pkg])
})
lit <- unique(unlist(lapply(cited, `[[`, "lit"), use.names = FALSE))
pkg <- unique(unlist(lapply(cited, `[[`, "pkg"), use.names = FALSE))
if (anyDuplicated(fixes[c("key", "field", "from")])) stop("`fixes` names one text of one field twice")
stray <- setdiff(fixes$key, lit)
if (length(stray)) stop("`fixes` names ", paste(stray, collapse = ", "), ", which no article cites: take its row out")
if (!all(fixes$field %in% c("title", "author", "pages"))) {
  stop("`fixes` mends a title, an author or the pages, no other field")
}

# ---- every entry, each DOI asked once; nothing is written until all have come back
entries <- c(
  vapply(stats::setNames(pkg, pkg), bib_package, ""),
  vapply(stats::setNames(lit, lit), function(k) bib_crossref(k, literature[[k]], crossref_get(k, literature[[k]])), "")
)

# ---- the files: each written beside its target, then all moved over theirs
out <- sub("\\.Rmd$", ".bib", articles)
tmp <- paste0(out, ".tmp")
on_stop <- function(e) {
  unlink(tmp)
  stop(conditionMessage(e), "; no .bib was changed", call. = FALSE)
}
tryCatch(for (i in seq_along(articles)) {
  keys <- unlist(cited[[articles[i]]], use.names = FALSE)
  writeLines(c(
    paste0("% written by data-raw/vignette_bib.R for ", articles[i], ": packages from their citation(), ",
           "literature from Crossref by DOI; do not edit"),
    "", paste0(entries[sort(keys, method = "radix")], "\n")
  ), tmp[i])
}, error = on_stop)
moved <- file.rename(tmp, out)
if (!all(moved)) stop("could not move into place: ", paste(out[!moved], collapse = ", "), "; see git status")
for (i in seq_along(articles)) {
  keys <- unlist(cited[[articles[i]]], use.names = FALSE)
  message(sprintf("%s: %d entries (%s)", out[i], length(keys), paste(keys, collapse = ", ")))
}
