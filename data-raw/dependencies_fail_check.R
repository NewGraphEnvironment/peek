# Make each read in data-raw/dependencies_measure.R fail for real, and hold the checks' model of
# a failed read to what the script then wrote (peek#7).
#
#   Rscript data-raw/dependencies_fail_check.R
#
# Needs the network: it runs the measuring script eleven times on three candidates, about five
# minutes in all, into temporary directories. Nothing under research/ is touched.
#
# For each read it compares, column by column, the row the script wrote with the row
# `read_failures` in dependencies_rule.R predicts from an untouched run (a read with no entry
# there is predicted to change none of the rule's inputs), prints what the rule and the tables
# make of it, and stops on any difference. dependencies_rule_check.R feeds the same model to the
# rule offline, so the two together say: a read that fails is never taken for a pass.

source("data-raw/dependencies_rule.R")

# On CRAN with a recent release and a repo; on CRAN with an old release and a repo; our own.
pkgs <- c("chk", "activity", "crate")
# The name each read goes by in the measuring script's try_read() calls.
reads <- c(
  repo = "^repo ", DESCRIPTION = "^DESCRIPTION of ", commits = "^commits of ", tree = "^tree of ",
  releases = "^releases of ", tags = "^tags of ", issues = "^issues of ", coverage = "^coverage of ",
  "r-universe" = "^r-universe for ", downloads = "^downloads of "
)
stopifnot(all(names(read_failures) %in% names(reads)))

measure <- function(fail) {
  dir <- tempfile("dependencies_fail_")
  env <- c(DEPENDENCIES_ONLY = paste(pkgs, collapse = ","), DEPENDENCIES_OUT = dir, DEPENDENCIES_FAIL = fail)
  status <- system2("Rscript", "data-raw/dependencies_measure.R",
                    env = paste0(names(env), "=", shQuote(env)), stdout = FALSE, stderr = FALSE)
  if (status != 0) stop("the measuring script stopped with status ", status, " when '", fail, "' failed")
  log <- readLines(list.files(file.path(dir, "data-raw/logs/dependencies_measure"), full.names = TRUE))
  tab <- utils::read.csv(file.path(dir, "research/dependencies.csv"), na.strings = "", stringsAsFactors = FALSE)
  stopifnot(setequal(tab$package, pkgs))
  list(tab = tab[match(pkgs, tab$package), ], forced = sum(grepl("made to fail", log)), dir = dir)
}
text <- function(x) if (is.null(x) || length(x) == 0 || is.na(x)) "" else as.character(x)
cells <- function(dir) {
  out <- system2("python3", c("data-raw/dependencies_tables.py", "--rows"),
                 env = paste0("DEPENDENCIES_CSV=", shQuote(file.path(dir, "research/dependencies.csv"))),
                 stdout = TRUE)
  out[startsWith(out, "|")]
}

base <- measure("")
stopifnot(base$forced == 0)
as_of <- as.Date(base$tab$measured_on[1])
cat("untouched run of", paste(pkgs, collapse = ", "), "\n")
cat(paste0("  ", cells(base$dir)), sep = "\n")

wrong <- character(0)
for (name in names(reads)) {
  got <- measure(reads[[name]])
  cat("\n", name, ": made to fail ", got$forced, " time(s)\n", sep = "")
  if (got$forced == 0) wrong <- c(wrong, paste(name, "never failed: the pattern matches no read"))
  model <- if (is.null(read_failures[[name]])) identity else read_failures[[name]]
  for (i in seq_along(pkgs)) {
    predicted <- model(as.list(base$tab[i, , drop = FALSE]))
    differ <- rule_inputs[vapply(rule_inputs, function(col) {
      text(predicted[[col]]) != text(got$tab[[col]][i])
    }, logical(1))]
    res <- rule_apply(predicted, as_of)
    same_rule <- res$out == text(got$tab$rule_out[i]) && res$untested == text(got$tab$rule_untested[i])
    if (length(differ) || !same_rule) {
      wrong <- c(wrong, sprintf("%s, %s: %s", name, pkgs[i],
                                if (length(differ)) paste("inputs differ:", paste(differ, collapse = ", "))
                                else "the rule's answer differs"))
    }
    cat(sprintf("  %-9s ruled out by: %s | untested: %s\n", pkgs[i],
                if (nzchar(res$out)) res$out else "nothing",
                if (nzchar(res$untested)) res$untested else "nothing"))
  }
  cat(paste0("  ", cells(got$dir)), sep = "\n")
}
if (length(wrong)) stop("the model of a failed read is not what the script writes: ", paste(wrong, collapse = "; "))
cat("\nfail check passed: ", length(reads), " reads, each failed for real on ", length(pkgs),
    " candidates, each row as modelled\n", sep = "")
