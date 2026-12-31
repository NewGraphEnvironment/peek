# Is every line that holds a value, of every constant the estimator's own files set at their top level, a line a
# row of overlap's entry cites?
#
# usage, from the package root:  Rscript --vanilla <this script>
#
# The set is taken by construction: each of overlap's own three files under R/ is parsed, and every top-level
# assignment whose right side is not a function is a constant, with the lines it runs over. A line holds a value
# unless it only opens or closes a call (`x <- list(` is the constant's first line and is counted; a line of
# brackets, braces and commas alone is not). The anchors are read from the entry in the check's settings file,
# between its markers. `recovery_rule_overlap` is a setting the check asks the package for, and is listed apart.
files <- c("R/pk_fit_overlap.R", "R/pk_sim_overlap.R", "R/recovery-overlap.R")
# SETTINGS=<path> reads another copy of the settings file: how this script was shown red, on the commit before
# the lines were cited
settings <- readLines(Sys.getenv("SETTINGS", "data-raw/bayesian_alignment_check.R"))
entry <- settings[(which(settings == "# entry: overlap") + 1):(which(settings == "# end entry: overlap") - 1)]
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
                if (as.character(e[[2]]) == "recovery_rule_overlap") " (a setting the check asks for)" else ""))
    missing <- c(missing, sprintf("%s:%d %s", f, span[holds & !cited], lines[holds & !cited]))
  }
}
cat(n_const, "constants;", n_lines, "lines that hold a value;", length(missing), "not cited\n")
if (length(missing)) { cat(missing, sep = "\n"); quit(status = 1) }
