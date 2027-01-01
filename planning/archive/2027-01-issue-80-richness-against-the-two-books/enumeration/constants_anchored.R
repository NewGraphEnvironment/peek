# Is every line that holds a value, of every constant the estimate's own files set at their top level, a line a
# row of richness's entry cites? Copied from the read of activity overlap (its archive, enumeration/) and changed
# for richness's three files, its entry, and the one line excused before the run (the plan's decision 10).
#
# usage, from the package root:  Rscript --vanilla planning/active/enumeration/constants_anchored.R
#
# The set is taken by construction: each of richness's own three files under R/ is parsed, and every top-level
# assignment whose right side is not a function is a constant, with the lines it runs over. A line holds a value
# unless it only opens or closes a call (`x <- list(` is the constant's first line and is counted; a line of
# brackets, braces and commas alone is not). The anchors are read from the entry in the check's settings file,
# between its markers. `recovery_rule_richness` is a setting the check asks the package for, and is listed apart.
files <- c("R/pk_fit_richness.R", "R/pk_sim_richness.R", "R/recovery-richness.R")
# The one line that cannot be an anchor, named before the run: `list(` opens the list of spreads at line 20 of
# R/recovery-richness.R, and is a whole line of that file five times, where the check takes an anchor only where
# it is there once. It holds no value of its own, and the lines it opens are each cited.
excused <- "R/recovery-richness.R:20 list("
# SETTINGS=<path> reads another copy of the settings file: how this script is shown red, on a copy with an
# anchor of a constant taken out
settings <- readLines(Sys.getenv("SETTINGS", "data-raw/bayesian_alignment_check.R"))
entry <- settings[(which(settings == "# entry: richness") + 1):(which(settings == "# end entry: richness") - 1)]
block <- entry[(which(entry == "  choices <- list(") + 1):(which(entry == "  # nolint end") - 2)]
choices <- eval(parse(text = c("list(", block, ")")))
anchors <- unlist(lapply(choices, function(x) paste(x[1], x[-1], sep = "\r")))
missing <- character()
n_const <- 0L
n_lines <- 0L
for (f in files) {
  src <- readLines(f)
  exprs <- parse(f, keep.source = TRUE)
  refs <- attr(exprs, "srcref")
  for (i in seq_along(exprs)) {
    e <- exprs[[i]]
    if (!is.call(e) || !identical(e[[1]], as.name("<-")) || !is.name(e[[2]])) next
    if (is.call(e[[3]]) && identical(e[[3]][[1]], as.name("function"))) next
    n_const <- n_const + 1L
    span <- refs[[i]][1]:refs[[i]][3]
    lines <- trimws(src[span])
    holds <- !grepl("^[][(){},]*$", lines) & !grepl("^#", lines)
    n_lines <- n_lines + sum(holds)
    cited <- paste(f, lines, sep = "\r") %in% anchors
    cat(sprintf("%-28s %s lines %d to %d: %d hold a value, %d of them cited%s\n", as.character(e[[2]]), f,
                min(span), max(span), sum(holds), sum(holds & cited),
                if (as.character(e[[2]]) == "recovery_rule_richness") " (a setting the check asks for)" else ""))
    missing <- c(missing, sprintf("%s:%d %s", f, span[holds & !cited], lines[holds & !cited]))
  }
}
cat(n_const, "constants;", n_lines, "lines that hold a value;", length(missing), "not cited\n")
if (!excused %in% missing) {
  cat("the line excused is not among the lines not cited: read the excuse again\n")
  quit(status = 1)
}
unexcused <- setdiff(missing, excused)
cat("excused, since it is a whole line of its file five times:", excused, "\n")
if (length(unexcused)) {
  cat(unexcused, sep = "\n")
  quit(status = 1)
}
