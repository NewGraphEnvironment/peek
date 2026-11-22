# How far the overlap estimator's mean sits from the truth as its kernel is made sharper, and
# the smoothing and the detections floor that follow from it (peek#13, decision 16).
#
# Usage, from the package root, with the code committed:
#   Rscript data-raw/overlap_smoothing.R 2>&1 |
#     tee data-raw/logs/overlap_smoothing/<yyyymmdd>_i<N>_overlap_smoothing_bias.txt
#
# Ridout and Linkie's (2009) estimator 4, with the kernel's concentration at Taylor's rule
# (c = 1), is the overlap package's (the same number where that package reads the densities at
# each detection, and within its grid's error past 140 detections) on the activity package's
# density, and misses peek's bar: its mean runs high in the middle of the range. The paper found the best c rises with the number of detections.
# So c is set here, by a rule written before this script was first run
# (`recovery_smoothing_choose()`, R/recovery-overlap.R), on surveys that were fixed then too
# (`recovery_smoothing_overlap`): ten patterns of activity, all 45 pairs, 100, 200 and 400
# detections of each species, 1,000 surveys a pair and size from one seed, and the same
# surveys estimated at every c.
#
# It prints, for each size and c, the pair in range whose mean estimate is furthest from its
# truth (`worst`, with that pair's Monte Carlo standard error), then what the rule chooses, and
# whether the package's `overlap_smooth` and the floor of `recovery_rule_overlap` are that.
#
# Writes research/recovery_smoothing.csv (a row a pair, size and c: truth, mean, bias, mcse)
# and inst/vignette-data/smoothing_overlap.rds for the article and the tests: that table, the
# table of the worst pair, the choice, the facts of the run, the bar, the commit, date and
# machine, and a digest of the model's sources and of this script as it is running
# (`recovery_code_digest()`), which tests/testthat/test-recovery-bundle.R holds it to. Run it
# again after a change to either.
#
# It loads the source tree, not the installed package, and refuses to run with uncommitted or
# untracked changes under R/ or data/, to DESCRIPTION, NAMESPACE or this script, so the commit
# it records is the code that ran.

this <- file.path("data-raw", "overlap_smoothing.R")
depends <- c("R", "DESCRIPTION", "NAMESPACE", "data", this)
dirty <- system2("git", c("status", "--porcelain", "--untracked-files=all", "--", depends), stdout = TRUE)
if (length(attr(dirty, "status")) || length(dirty)) {
  stop("commit the changes to ", paste(depends, collapse = ", "), " first: the run records the commit it was made at")
}
commit <- system2("git", c("rev-parse", "HEAD"), stdout = TRUE)
if (length(attr(commit, "status")) || length(commit) != 1) stop("git rev-parse HEAD failed")
pkgload::load_all(quiet = TRUE, helpers = FALSE)
ns <- asNamespace("peek")
# (Rscript writes a space in the path as "~+~")
running <- gsub("~+~", " ", sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)), fixed = TRUE)
if (length(running) != 1) stop("run this script with Rscript, so it can read its own code")
digest <- get("recovery_code_digest", ns)("overlap", script = running)
stamp <- function() format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
started <- stamp()
facts <- get("recovery_smoothing_overlap", ns)
bar <- get("recovery_bar", ns)
machine <- get("recovery_machine", ns)()
overlap_basis <- get("overlap_basis", ns)
overlap_estimate <- get("overlap_estimate", ns)

cat("overlap_smoothing\nstarted", started, "\ncommit", commit, "\ncode digest", digest,
    "\nreps", facts$reps, "seed", facts$seed, "\n")
cat(R.version.string, "\n")
for (k in names(machine)) cat(k, machine[[k]], "\n")
cat("bar: |bias| <=", bar[["bias"]], "; a cell is inside where its worst pair's |bias| + 2 MCSE is at or below it\n")

pairs <- utils::combn(names(facts$patterns), 2, simplify = FALSE)
truth <- vapply(pairs, function(k) {
  attr(peek::pk_sim_overlap(2, 2, facts$patterns[[k[1]]], facts$patterns[[k[2]]]), "truth")$overlap
}, numeric(1))
in_range <- truth >= facts$range[1] & truth <= facts$range[2]
cat(length(pairs), "pairs,", sum(in_range), "with a true overlap from", facts$range[1], "to", facts$range[2], "\n")

# One size: every pair's surveys, each estimated at every c from one set of cosines and sines.
set.seed(facts$seed)
rows <- do.call(rbind, lapply(facts$sizes, function(size) {
  t0 <- Sys.time()
  even <- rep(1 / size, size)
  out <- do.call(rbind, lapply(seq_along(pairs), function(i) {
    a <- facts$patterns[[pairs[[i]][1]]]
    b <- facts$patterns[[pairs[[i]][2]]]
    est <- vapply(seq_len(facts$reps), function(r) {
      y <- peek::pk_sim_overlap(size, size, a, b)
      basis <- overlap_basis(y$a, y$b, 3L)
      vapply(facts$smooth, function(smooth) overlap_estimate(basis, even, even, "delta4", smooth = smooth), numeric(1))
    }, numeric(length(facts$smooth)))
    data.frame(
      a = pairs[[i]][1], b = pairs[[i]][2], truth = truth[i], in_range = in_range[i], size = size,
      smooth = facts$smooth, mean = rowMeans(est), bias = rowMeans(est) - truth[i],
      mcse = apply(est, 1, stats::sd) / sqrt(facts$reps)
    )
  }))
  cat(sprintf("size %d: %.0f s\n", size, as.numeric(difftime(Sys.time(), t0, units = "secs"))))
  out
}))
rownames(rows) <- NULL
stopifnot(nrow(rows) == length(pairs) * length(facts$sizes) * length(facts$smooth), !anyNA(rows))

# The worst pair in range, for each size and c.
cells <- unique(rows[c("size", "smooth")])
worst <- do.call(rbind, lapply(seq_len(nrow(cells)), function(j) {
  x <- rows[rows$size == cells$size[j] & rows$smooth == cells$smooth[j] & rows$in_range, ]
  top <- x[which.max(abs(x$bias)), ]
  data.frame(
    size = top$size, smooth = top$smooth, worst = abs(top$bias), mcse = top$mcse, bias = top$bias,
    pair = paste(top$a, "x", top$b), truth = top$truth, low = min(x$bias), high = max(x$bias)
  )
}))
worst$inside <- worst$worst + 2 * worst$mcse <= bar[["bias"]]
cat("\nthe pair in range furthest from its truth, by detections of each species and c\n")
shown <- worst
num <- vapply(shown, is.double, logical(1))
shown[num] <- lapply(shown[num], round, 4)
print(shown, row.names = FALSE)

# The pairs outside the range, which choose nothing: how far the mean is from the truth there.
out_of <- rows[!rows$in_range, ]
cat("\noutside the range, the bias runs from", round(min(out_of$bias), 4), "to", round(max(out_of$bias), 4),
    "over", sum(!in_range), "pairs\n")

choice <- get("recovery_smoothing_choose", ns)(worst)
if (is.null(choice)) {
  cat("\nNO CHOICE: no c is inside at any size and every larger one. The table goes to the owner.\n")
} else {
  cat(sprintf(
    "\nCHOICE: c = %s, from %d detections of each species (worst pair %.4f, MCSE %.4f, %.1f MCSE inside the bar)\n",
    format(choice$smooth), choice$floor, choice$worst, choice$mcse, (bar[["bias"]] - choice$worst) / choice$mcse
  ))
  others <- choice$scores[choice$scores$smooth != choice$smooth, ]
  if (nrow(others)) {
    near <- others[which.min(others$worst), ]
    # in the unit the rule ties in: twice the larger of the two Monte Carlo standard errors
    unit <- max(near$mcse, choice$mcse)
    cat(sprintf(
      "of %d values of c inside the bar from the floor up; the next, c = %s, has a worst pair %.4f, %.2f MCSE past the tie line\n",
      nrow(choice$scores), format(near$smooth), near$worst, (near$worst - choice$worst - 2 * unit) / unit
    ))
  } else {
    cat("no other value of c is inside the bar from the floor up\n")
  }
  set <- get("overlap_smooth", ns)[["delta4"]]
  cat("the package's c for estimator 4 is", format(set),
      if (identical(set, choice$smooth)) "(the choice)" else "(NOT the choice)", "\n")
  rule <- get0("recovery_rule_overlap", ns)
  if (is.null(rule)) {
    cat("the package has no rule for a standard design yet\n")
  } else {
    same <- identical(as.numeric(rule[["detections"]]), as.numeric(choice$floor))
    cat("the rule's detections floor is", rule[["detections"]], if (same) "(the choice)" else "(NOT the choice)", "\n")
  }
}

round_cols <- function(x, digits = 5) {
  num <- vapply(x, is.double, logical(1))
  x[num] <- lapply(x[num], round, digits)
  x
}
csv <- file.path("research", "recovery_smoothing.csv")
utils::write.csv(round_cols(rows), csv, row.names = FALSE, na = "")
cat("wrote", csv, "\n")
bundle <- list(
  pairs = rows, worst = worst, choice = choice, facts = facts, bar = bar,
  built = list(commit = commit, date = started, reps = facts$reps, seed = facts$seed, r = R.version.string,
               machine = machine),
  digest = digest
)
bundle_path <- file.path("inst", "vignette-data", "smoothing_overlap.rds")
saveRDS(bundle, bundle_path, version = 2)
cat("wrote", bundle_path, "\nfinished", stamp(), "\n")
