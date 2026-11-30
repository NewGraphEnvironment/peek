# The references of the articles under vignettes/, written to a .bib beside each so an article
# builds with no network and no reference manager (pkgdown in CI).
#
# Usage, from the package root, after any change to an article's citations:
#   ZOTERO_API_KEY=<key> Rscript data-raw/vignette_bib.R
#
# THE KEYS ARE THE LIBRARY'S. Every `@key` in an article is the citation key of an item in the
# NewGraphEnvironment Zotero group library (Better BibTeX's, kept in the item's own citation key
# field), so a title or a name is mended once, in the library, and the articles read the
# mended entry. A key that names a package DESCRIPTION names is that package's own first
# citation() entry. Every other key must be a `work` of research/references_sources.csv, the
# record's one list of the works the articles cite, which also holds the library item that key
# names (`item`) and its DOI. The library is read through the Zotero Web API, so this runs on
# any machine with the key, with no Zotero open (peek#73, owner, 2026-11-24, at peek#67's gate;
# it had asked Crossref by DOI until then).
#
# A key in none of those stops the run by name, and so does a work with no library item, a
# library item whose citation key, or DOI where it has one, is not the record's, and an item the library did not
# return. The article checks, when it builds, that every key it cites is in its .bib, so a
# citation added since this script last ran stops the build and is not printed as "(key?)".
#
# A run rewrites every article's .bib or none (#62). Every key of every article is read first, and
# an unknown one stops the run before any request. The library is then asked once, whatever the
# number of articles citing a work, in batches of 50 items (the API's limit). The files are written
# only once every entry has come back, each beside its target and then moved over it. A move that fails
# partway is the one way left to a half-rewritten set, and the run then names the files it did not move.
#
# What an entry keeps is what a reader of the reference list needs: authors, title, journal or
# publisher, year, volume, number, pages, edition, place and the DOI (the URL only where there is no DOI).
# The library's abstract, keywords, month and local file paths are left out. The title is
# braced whole, so the reference style does not recase a name in it. A name whose family part ends in a
# suffix ("O'Connell Jr.") is written as BibTeX reads a suffix, "O'Connell, Jr., Allan F.".

articles <- c(
  "vignettes/occupancy.Rmd", "vignettes/multiscale.Rmd", "vignettes/removal.Rmd", "vignettes/overlap.Rmd",
  "vignettes/richness.Rmd", "vignettes/wildlife-insights.Rmd"
)
sources_path <- file.path("research", "references_sources.csv")
group <- "4733734"   # the NewGraphEnvironment group library
batch <- 50L         # items the Web API returns for one itemKey list

# every @key in an article's prose, read by the package's own reader, which the article uses
# when it builds to check itself against the .bib this script writes
pkgload::load_all(quiet = TRUE)
keys_cited <- function(rmd) get("cited_keys", asNamespace("peek"))(readLines(rmd, warn = FALSE))

# a field the library gave, with a text in it: a field the item type does not have is absent from the JSON
has <- function(x) !is.null(x) && length(x) == 1L && !is.na(x) && nzchar(x)

bib_field <- function(name, value) {
  if (is.null(value) || !length(value) || is.na(value) || !nzchar(value)) return(NULL)
  # an ampersand is escaped, as BibTeX reads it ("Computational Statistics \\& Data Analysis")
  sprintf("  %s = {%s},", name, gsub("(?<!\\\\)&", "\\\\&", value, perl = TRUE))
}

suffix <- "(Jr|Sr|II|III|IV)\\.?"
# one creator as BibTeX reads a name: "Family, Given", or "Family, Suffix, Given" where the library keeps
# the suffix in the family name
bib_name <- function(last, first) {
  if (grepl(paste0("^.+[[:space:]]", suffix, "$"), last)) {
    family <- sub(paste0("[[:space:]]", suffix, "$"), "", last)
    return(paste0(family, ", ", sub(paste0("^.*[[:space:]](", suffix, ")$"), "\\1", last), ", ", first))
  }
  paste0(last, ", ", first)
}

# one library item (the parsed JSON of the Web API) as a BibTeX entry under `key`
bib_item <- function(key, d) {
  authors <- Filter(function(a) identical(a[["creatorType"]], "author"), d[["creators"]])
  authors <- vapply(authors, function(a) {
    if (!is.null(a[["name"]])) a[["name"]] else bib_name(a[["lastName"]], a[["firstName"]])
  }, "")
  year <- sub("^.*?([0-9]{4}).*$", "\\1", d[["date"]], perl = TRUE)
  if (!grepl("^[0-9]{4}$", year)) stop(key, ": the library's date \"", d[["date"]], "\" has no four-digit year")
  book <- identical(d[["itemType"]], "book")
  doi <- d[["DOI"]]
  has_doi <- has(doi)
  lines <- c(
    sprintf("@%s{%s,", if (book) "book" else "article", key),
    bib_field("author", paste(authors, collapse = " and ")),
    bib_field("title", paste0("{", gsub("\\s+", " ", d[["title"]]), "}")),
    bib_field("journal", if (!book) d[["publicationTitle"]]),
    bib_field("publisher", if (book && has(d[["publisher"]])) paste0("{", d[["publisher"]], "}")),
    bib_field("address", if (book) d[["place"]]),
    bib_field("edition", if (book) d[["edition"]]),
    bib_field("year", year),
    bib_field("volume", d[["volume"]]),
    bib_field("number", d[["issue"]]),
    bib_field("pages", gsub("[–—-]", "--", d[["pages"]])),
    if (has_doi) bib_field("doi", doi) else bib_field("url", d[["url"]]),
    "}"
  )
  paste(lines, collapse = "\n")
}

# the library's items by item key, in batches, as parsed JSON keyed by item key
library_items <- function(items, token) {
  got <- list()
  for (chunk in split(items, ceiling(seq_along(items) / batch))) {
    url <- sprintf("https://api.zotero.org/groups/%s/items?itemKey=%s&format=json&limit=%d",
                   group, paste(chunk, collapse = ","), batch)
    h <- curl::new_handle(useragent = "vignette-bib/2.0")
    curl::handle_setheaders(h, `Zotero-API-Key` = token, `Zotero-API-Version` = "3")
    res <- curl::curl_fetch_memory(url, handle = h)
    if (res$status_code != 200) stop("the library answered ", res$status_code, "; no file was written")
    for (it in jsonlite::fromJSON(rawToChar(res$content), simplifyVector = FALSE)) got[[it$key]] <- it$data
  }
  got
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
# the rule tests/testthat/test-references.R reads too; every other key must be a work of the record.
sources <- utils::read.csv(sources_path, colClasses = "character", na.strings = character(), check.names = FALSE)
dcf <- read.dcf("DESCRIPTION", fields = c("Package", "Imports", "Suggests"))
packages <- trimws(sub("\\(.*$", "", unlist(strsplit(dcf[!is.na(dcf)], ","))))
cited <- lapply(stats::setNames(articles, articles), function(rmd) {
  keys <- keys_cited(rmd)
  if (!length(keys)) stop("no citation in ", rmd)
  is_pkg <- keys %in% packages
  unknown <- setdiff(keys[!is_pkg], sources$work)
  if (length(unknown)) {
    stop(rmd, " cites ", paste(unknown, collapse = ", "), ", which is neither a package DESCRIPTION names nor a ",
         "work of ", sources_path)
  }
  missing <- keys[is_pkg & !vapply(keys, function(k) nzchar(system.file(package = k)), logical(1))]
  if (length(missing)) stop(rmd, " cites ", paste(missing, collapse = ", "), ", which is not installed")
  list(pkg = keys[is_pkg], lit = keys[!is_pkg])
})
lit <- unique(unlist(lapply(cited, `[[`, "lit"), use.names = FALSE))
pkg <- unique(unlist(lapply(cited, `[[`, "pkg"), use.names = FALSE))
no_item <- lit[!nzchar(sources$item[match(lit, sources$work)])]
if (length(no_item)) {
  stop(paste(no_item, collapse = ", "), " is cited and has no library item in ", sources_path,
       ": it is not in the group library")
}
token <- Sys.getenv("ZOTERO_API_KEY")
if (!nzchar(token)) stop("ZOTERO_API_KEY is not set: the library is read through the Zotero Web API")

# ---- every entry, the library asked once; nothing is written until all have come back
item_of <- stats::setNames(sources$item, sources$work)[lit]
items <- library_items(unname(item_of), token)
lit_entries <- vapply(stats::setNames(lit, lit), function(k) {
  d <- items[[item_of[[k]]]]
  if (is.null(d)) stop(k, ": the library returned no item ", item_of[[k]])
  if (!identical(d[["citationKey"]], k)) {
    stop(k, ": the library's item ", item_of[[k]], " has the citation key \"", d[["citationKey"]], "\"")
  }
  doi <- sources$doi[match(k, sources$work)]
  # a book the library holds with no DOI (Bayesian Data Analysis) is not asked for one
  if (has(d[["DOI"]]) && !identical(tolower(d[["DOI"]]), tolower(doi))) {
    stop(k, ": the library's DOI \"", d[["DOI"]], "\" is not the record's \"", doi, "\"")
  }
  bib_item(k, d)
}, "")
entries <- c(vapply(stats::setNames(pkg, pkg), bib_package, ""), lit_entries)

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
           "literature from the Zotero group library; do not edit"),
    "", paste0(entries[sort(keys, method = "radix")], "\n")
  ), tmp[i])
}, error = on_stop)
moved <- file.rename(tmp, out)
if (!all(moved)) stop("could not move into place: ", paste(out[!moved], collapse = ", "), "; see git status")
for (i in seq_along(articles)) {
  keys <- unlist(cited[[articles[i]]], use.names = FALSE)
  message(sprintf("%s: %d entries (%s)", out[i], length(keys), paste(keys, collapse = ", ")))
}
