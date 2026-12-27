# data-raw/runs_compare.R
# ---------------------------------------------------------------------------
# What logged runs moved (peek#91): each bundle of data-raw/runs_list.tsv in the working tree
# against the same bundle elsewhere.
#   Rscript data-raw/runs_compare.R <git ref or directory> [name ...]
# A ref reads each bundle there (`git show <ref>:inst/vignette-data/<bundle>.rds`); a directory
# reads <directory>/<bundle>.rds, for a bundle that is at no ref, as an evidence run's. Every
# run with a bundle by default, or the names given.
#
# For each bundle: identical but for `built` and `digest`, or the parts that differ. For a part
# that is a table, its rows are matched on a key: `design` (or `scenario`) where the table has
# it, and for the two multi-scale measurements and richness's two forms of a unit on what defines
# a row (`keys` below).
# A key column the older bundle lacks is taken from that bundle's `facts` where it holds one
# value. For each table: the keys new and gone, and for the keys in common whether every
# number is identical, and each numeric column that moved with its largest change, and which
# other columns differ. Then whether
# the machine is the same and the digest moved.
# ---------------------------------------------------------------------------
args <- commandArgs(TRUE)
if (!length(args)) stop("usage: Rscript data-raw/runs_compare.R <git ref or directory> [name ...]")
there <- args[1]
chosen <- args[-1]
runs <- utils::read.delim("data-raw/runs_list.tsv", colClasses = "character", na.strings = character(),
                          quote = "", comment.char = "")
runs <- runs[nzchar(runs$bundle), , drop = FALSE]
if (length(chosen)) {
  unknown <- setdiff(chosen, runs$name)
  if (length(unknown)) stop("no run with a bundle named ", paste(unknown, collapse = ", "))
  runs <- runs[runs$name %in% chosen, , drop = FALSE]
}
keys <- list(
  samples_multiscale = list(kinds = c("sites", "samples", "several", "theta", "psi", "p")),
  shared_multiscale = list(kinds = c("samples", "theta", "correlation", "carry")),
  units_richness = list(cells = c("design", "form"))
)

read_there <- function(bundle) {
  if (dir.exists(there)) {
    path <- file.path(there, paste0(bundle, ".rds"))
    return(if (file.exists(path)) readRDS(path) else NULL)
  }
  out <- tempfile(fileext = ".rds")
  status <- system2("git", c("show", paste0(there, ":inst/vignette-data/", bundle, ".rds")),
                    stdout = out, stderr = FALSE)
  if (!identical(as.integer(status), 0L)) return(NULL)
  readRDS(out)
}

num_change <- function(x, y) {
  # largest absolute change between two numeric columns, Inf where one is NA and the other not
  miss <- is.na(x) != is.na(y)
  if (any(miss)) return(Inf)
  d <- abs(x - y)
  if (all(is.na(d))) 0 else max(d, na.rm = TRUE)
}

fill_key <- function(label, x, key, facts) {
  for (k in setdiff(key, names(x))) {
    if (length(facts[[k]]) != 1) stop(label, ": a table has no ", k, " and its bundle's facts no one value of it")
    x[[k]] <- facts[[k]]
  }
  x
}

compare_table <- function(label, a, b, key, facts_a, facts_b) {
  a <- fill_key(label, a, key, facts_a)
  b <- fill_key(label, b, key, facts_b)
  ka <- do.call(paste, c(lapply(a[key], as.character), sep = " / "))
  kb <- do.call(paste, c(lapply(b[key], as.character), sep = " / "))
  gone <- setdiff(ka, kb)
  new <- setdiff(kb, ka)
  cat(sprintf("  %s: %d rows before, %d now; keyed on %s\n", label, nrow(a), nrow(b), paste(key, collapse = ", ")))
  if (length(new)) cat("    new:", paste(unique(new), collapse = "; "), "\n")
  if (length(gone)) cat("    gone:", paste(unique(gone), collapse = "; "), "\n")
  common <- intersect(unique(ka), unique(kb))
  cols <- setdiff(intersect(names(a), names(b)), key)
  numeric_cols <- cols[vapply(cols, function(k) is.numeric(a[[k]]) && is.numeric(b[[k]]), logical(1))]
  largest <- stats::setNames(numeric(length(numeric_cols)), numeric_cols)
  other <- character()
  uneven <- character()
  for (k in common) {
    x <- a[ka == k, , drop = FALSE]
    y <- b[kb == k, , drop = FALSE]
    if (nrow(x) != nrow(y)) {
      uneven <- c(uneven, k)
      next
    }
    for (col in numeric_cols) largest[[col]] <- max(largest[[col]], num_change(x[[col]], y[[col]]))
    for (col in setdiff(cols, numeric_cols)) if (!identical(x[[col]], y[[col]])) other <- union(other, col)
  }
  compared <- length(common) - length(uneven)
  cat(sprintf("    %d keys in common, %d compared: every number identical%s: %s\n", length(common), compared,
              if (length(uneven)) " among those compared" else "", compared > 0 && all(largest == 0)))
  moved <- largest[largest > 0]
  if (length(moved)) {
    cat("    numeric columns that moved, each with its largest change:",
        paste0(names(moved), " ", vapply(moved, format, "", digits = 3), collapse = "; "), "\n")
  }
  if (length(other)) cat("    other columns that differ:", paste(other, collapse = ", "), "\n")
  if (length(uneven)) cat("    keys with a different number of rows:", paste(uneven, collapse = "; "), "\n")
  only <- c(setdiff(names(a), names(b)), setdiff(names(b), names(a)))
  if (length(only)) {
    cat("    columns gone:", paste(setdiff(names(a), names(b)), collapse = ", "),
        "; columns new:", paste(setdiff(names(b), names(a)), collapse = ", "), "\n")
  }
}

compare_part <- function(label, a, b, bundle, facts_a, facts_b) {
  if (identical(a, b)) return(invisible())
  if (is.data.frame(a) && is.data.frame(b)) {
    part <- sub("^.*\\$", "", label)
    key <- keys[[bundle]][[part]]
    # a table with a row for each check names it (#109: removal's two goodness-of-fit rows). A
    # goodness-of-fit table before #109 had no `check` column and one row a scenario, its only
    # check's, `gof`: that side is given it, so each side's `gof` rows are compared
    if ("scenario" %in% names(a) && "scenario" %in% names(b)) {
      if ("check" %in% names(b) && !"check" %in% names(a)) a$check <- "gof"
      if ("check" %in% names(a) && !"check" %in% names(b)) b$check <- "gof"
    }
    if (is.null(key)) key <- intersect(c("design", "scenario", "check"), intersect(names(a), names(b)))
    if (length(key)) return(compare_table(label, a, b, key, facts_a, facts_b))
    cat(sprintf("  %s: differs, %d rows before and %d now, with no key to match them\n", label, nrow(a), nrow(b)))
    return(invisible())
  }
  if (is.list(a) && is.list(b) && !is.null(names(a)) && !is.null(names(b))) {
    for (n in union(names(a), names(b))) {
      if (!n %in% names(a)) cat(sprintf("  %s$%s: new\n", label, n))
      else if (!n %in% names(b)) cat(sprintf("  %s$%s: gone\n", label, n))
      else compare_part(paste0(label, "$", n), a[[n]], b[[n]], bundle, facts_a, facts_b)
    }
    return(invisible())
  }
  if (is.atomic(a) && is.atomic(b) && !is.null(names(a)) && identical(names(a), names(b)) && length(a) <= 20) {
    i <- !mapply(identical, unname(as.list(a)), unname(as.list(b)))
    cat(sprintf("  %s: %s\n", label, paste0(names(a)[i], " ", format(a[i]), " -> ", format(b[i]), collapse = "; ")))
    return(invisible())
  }
  short <- function(v) {
    if (is.atomic(v) && length(v) <= 6) return(paste(format(v), collapse = " "))
    paste0("<", class(v)[1], ", length ", length(v), ">")
  }
  cat(sprintf("  %s: %s -> %s\n", label, short(a), short(b)))
}

cat("against", there, "\n")
for (i in seq_len(nrow(runs))) {
  bundle <- runs$bundle[i]
  cat(sprintf("\n%s (%s)\n", bundle, runs$name[i]))
  now_path <- file.path("inst", "vignette-data", paste0(bundle, ".rds"))
  b <- if (file.exists(now_path)) readRDS(now_path) else NULL
  a <- read_there(bundle)
  if (is.null(a) || is.null(b)) {
    cat("  ", if (is.null(a)) "not there" else "not in the working tree", "\n")
    next
  }
  strip <- function(x) x[setdiff(names(x), c("built", "digest"))]
  if (identical(strip(a), strip(b))) {
    cat("  identical but for built and digest\n")
  } else {
    differ <- union(setdiff(names(strip(a)), names(strip(b))), setdiff(names(strip(b)), names(strip(a))))
    differ <- union(differ, Filter(function(n) n %in% names(b) && !identical(a[[n]], b[[n]]), names(strip(a))))
    cat("  parts that differ:", paste(differ, collapse = ", "), "\n")
    for (n in differ) {
      if (!n %in% names(a)) cat(sprintf("  %s: new\n", n))
      else if (!n %in% names(b)) cat(sprintf("  %s: gone\n", n))
      else compare_part(n, a[[n]], b[[n]], bundle, a$facts, b$facts)
    }
  }
  cat(sprintf("  machine the same: %s; digest moved: %s\n",
              identical(a$built$machine, b$built$machine), !identical(a$digest, b$digest)))
}
