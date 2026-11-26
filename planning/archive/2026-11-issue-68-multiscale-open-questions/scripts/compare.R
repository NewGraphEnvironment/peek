# What the logged runs of peek#68 moved: each bundle as rebuilt against the bundle before.
before <- commandArgs(TRUE)[1]
now <- "inst/vignette-data"
strip <- function(b) { b$built <- NULL; b$digest <- NULL; b }
for (f in c("recovery_occupancy", "recovery_removal", "recovery_overlap", "recovery_richness", "smoothing_overlap",
            "interval_overlap", "range_richness")) {
  a <- readRDS(file.path(before, paste0(f, ".rds"))); b <- readRDS(file.path(now, paste0(f, ".rds")))
  same <- identical(strip(a), strip(b))
  cat(sprintf("%-20s identical but for commit, date and digest: %s", f, same))
  if (!same) cat("  differs in:", paste(names(a)[!mapply(identical, strip(a)[names(strip(a))], strip(b)[names(strip(a))])], collapse = ", "))
  cat("; machine the same:", identical(a$built$machine, b$built$machine), "; digest moved:", !identical(a$digest, b$digest), "\n")
}
a <- readRDS(file.path(before, "recovery_multiscale.rds")); b <- readRDS(file.path(now, "recovery_multiscale.rds"))
cat("\nmulti-scale: parts of the bundle that differ:", paste(setdiff(names(a)[!mapply(identical, a[names(a)], b[names(a)])], c("built", "digest")), collapse = ", "), "\n")
num <- function(x) x[vapply(x, is.numeric, logical(1))]
for (part in c("summary", "flags", "states", "starts")) {
  if (is.null(a[[part]])) next
  x <- a[[part]]; y <- b[[part]]
  if (!identical(x$design, y$design)) {
    cat("  ", part, ": designs before", paste(x$design, collapse = ", "), "; now", paste(y$design, collapse = ", "), "\n")
    both <- intersect(x$design, y$design)
    x <- x[x$design %in% both, ]; y <- y[y$design %in% both, ]
  }
  for (d in unique(x$design)) {
    i <- x$design == d
    cat(sprintf("  %-8s %-20s numbers identical: %s%s\n", part, d, identical(num(x[i, ]), num(y[i, ])),
                if ("kind" %in% names(x) && !identical(x$kind[i], y$kind[i])) paste0("; kind ", x$kind[i][1], " -> ", y$kind[i][1]) else ""))
  }
}
x <- a$summary; y <- b$summary; i <- x$design == "theta_covariate"
cat("  theta_covariate, largest change in any number of its summary:", format(max(abs(as.matrix(num(x[i, ])) - as.matrix(num(y[i, ]))), na.rm = TRUE)), "\n")
x <- a$states; y <- b$states; i <- x$design == "theta_covariate"
cat("  theta_covariate, largest change in any number of its states:", format(max(abs(as.matrix(num(x[i, ])) - as.matrix(num(y[i, ]))), na.rm = TRUE)), "\n")
cat("  gof identical:", identical(a$gof, b$gof), "; fingerprint identical:", identical(a$fingerprint, b$fingerprint), "; rule:", paste(names(b$rule), b$rule, collapse = " "), "\n")
a <- readRDS(file.path(before, "samples_multiscale.rds")); b <- readRDS(file.path(now, "samples_multiscale.rds"))
old <- a$kinds; new <- b$kinds[b$kinds$line == "table", ]
common <- setdiff(intersect(names(old), names(new)), c("in_rule", "margin"))
cat("\nsamples: the 12 kinds of the table, columns in common but in_rule and margin, identical:", identical(old[common], `rownames<-`(new[common], NULL)), "\n")
cat("  margin identical:", identical(old$margin, new$margin), "; largest change", format(max(abs(old$margin - new$margin))), "\n")
cat("  in_rule before:", paste(old$in_rule, collapse = " "), "\n  in_rule now:   ", paste(new$in_rule, collapse = " "), "\n")
cat("  floor:", b$floor$choice$floor, "qualified", b$floor$choice$qualified, "; context", b$floor$context$floor, "qualified", b$floor$context$qualified, "\n")
