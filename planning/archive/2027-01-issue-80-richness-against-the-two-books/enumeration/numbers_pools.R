# Which pool holds each number the richness file writes to three or more decimals outside a code span: its rows
# and the pattern's of the five recovery CSVs, research/recovery_range.csv, research/recovery_range_theirs.csv.
# A file named in the entry's `csvs_own` is kept only if some number of the finished file is in it and in no
# other pool (the plan's decision 3).
#
# usage, from the package root:  Rscript --vanilla planning/active/enumeration/numbers_pools.R
csvs <- c("recovery.csv", "recovery_flags.csv", "recovery_gof.csv", "recovery_starts.csv", "recovery_states.csv")
cells <- function(f, models = NULL) {
  d <- utils::read.csv(file.path("research", f), stringsAsFactors = FALSE)
  if (!is.null(models)) d <- d[d$model %in% models, , drop = FALSE]
  v <- unlist(d[vapply(d, is.numeric, logical(1))], use.names = FALSE)
  v[is.finite(v)]
}
base <- unlist(lapply(csvs, cells, models = c("richness", "occupancy")))
range_v <- cells("recovery_range.csv")
theirs_v <- cells("recovery_range_theirs.csv")
md <- readLines("research/bayesian_alignment_richness.md")
md <- md[seq_len(which(md == "## The pages read") - 1)]
txt <- paste(gsub("`[^`]*`", " ", md), collapse = " ")
nums <- unique(regmatches(txt, gregexpr("(?<![0-9A-Za-z.#])[-+]?[0-9]+[.][0-9]{3,}(?![0-9])", txt, perl = TRUE))[[1]])
held <- function(n, v) {
  digits <- nchar(sub("^[^.]*[.]", "", n))
  any(abs(round(abs(v), digits) - as.numeric(n)) < 1e-9)
}
out <- data.frame(number = nums, base = vapply(nums, held, logical(1), v = base),
                  range = vapply(nums, held, logical(1), v = range_v),
                  theirs = vapply(nums, held, logical(1), v = theirs_v), row.names = NULL)
print(out)
cat("only in recovery_range.csv:", paste(out$number[out$range & !out$base & !out$theirs], collapse = ", "), "\n")
cat("only in recovery_range_theirs.csv:", paste(out$number[out$theirs & !out$base & !out$range], collapse = ", "), "\n")
cat("in no pool:", paste(out$number[!out$base & !out$range & !out$theirs], collapse = ", "), "\n")
