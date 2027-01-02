# Which lines of the constants a model's files set at their top level does no row cite?
# Written for the plan of #198 from the script of the same name in #80's archive
# (planning/archive/2027-01-issue-80-richness-against-the-two-books/enumeration/constants_anchored.R),
# which reads richness alone. This one reads each of the five entries, and the files every model shares
# against the pattern's entry. It is the count the plan's table was made from, and Phase 1 runs it again.
#
# usage, from the package root:  Rscript --vanilla planning/active/enumeration/constants_count.R
#
# A constant is a top-level `name <- value` whose value is not a `function`. Its lines are read by token
# (`getParseData()`), comments aside and a token on each line it spans: a line of comments alone, or of closing
# brackets and commas alone, is not counted; a line OPENS when its tokens are at most one name, an assignment,
# one call to `c`, `list`, `local` or `data.frame`, and opening brackets; every other line HOLDS A VALUE. It is
# the rule of the walk in data-raw/bayesian_alignment_check-model.R, kept in step with it. The anchors are read from each entry of the check's
# settings file, between its markers. It reads and prints; it writes nothing.
settings <- readLines("data-raw/bayesian_alignment_check.R")
anchors_of <- function(m) {
  entry <- settings[(which(settings == paste0("# entry: ", m)) + 1):(which(settings == paste0("# end entry: ", m)) - 1)]
  block <- entry[(which(entry == "  choices <- list(") + 1):(which(entry == "  # nolint end") - 2)]
  choices <- eval(parse(text = c("list(", block, ")")))
  unlist(lapply(choices, function(x) paste(x[1], x[-1], sep = "\r")))
}
models <- c("occupancy", "multiscale", "removal", "overlap", "richness")
own <- function(m) sprintf(c("R/pk_fit_%s.R", "R/pk_sim_%s.R", "R/recovery-%s.R"), m)
shared <- c("R/utils.R", "R/fit-object.R", "R/pk_diag_convergence.R", "R/pk_diag_boundary.R", "R/pk_diag_sample.R",
            "R/pk_diag_gof.R", "R/recovery.R")
openers <- c("c", "list", "local", "data.frame")
walk <- function(files, anchors) {
  out <- NULL
  for (f in files) {
    src <- trimws(readLines(f))
    ex <- parse(f, keep.source = TRUE)
    pd <- utils::getParseData(ex)
    pd <- pd[pd$terminal & pd$token != "COMMENT", ]
    refs <- attr(ex, "srcref")
    for (i in seq_along(ex)) {
      e <- ex[[i]]
      if (!is.call(e)) next   # a bare NULL or string
      if (!identical(e[[1]], as.name("<-")) || !is.name(e[[2]])) {
        cat("NOT READ:", f, "line", refs[[i]][1], "\n")
        next
      }
      if (is.call(e[[3]]) && identical(e[[3]][[1]], as.name("function"))) next
      for (ln in refs[[i]][1]:refs[[i]][3]) {
        t <- pd[pd$line1 <= ln & pd$line2 >= ln, ]
        if (!nrow(t) || all(t$token %in% c("')'", "'}'", "','", "']'"))) next
        fn <- t$text[t$token == "SYMBOL_FUNCTION_CALL"]
        rest <- t[!t$token %in% c("SYMBOL", "SYMBOL_SUB", "SYMBOL_FUNCTION_CALL", "LEFT_ASSIGN", "EQ_SUB",
                                   "EQ_ASSIGN", "'('", "'{'"), ]
        opens <- !nrow(rest) && sum(t$token %in% c("SYMBOL", "SYMBOL_SUB")) <= 1 && length(fn) == 1 &&
          fn %in% openers
        out <- rbind(out, data.frame(file = f, constant = as.character(e[[2]]), line = ln, text = src[ln],
                                     opens = opens, cited = paste(f, src[ln], sep = "\r") %in% anchors,
                                     times = sum(src == src[ln])))
      }
    }
  }
  out
}
report <- function(label, x) {
  cat(sprintf("== %s: %d constants; %d lines hold a value, %d of them cited by no row; %d lines only open, %d of them cited by no row\n",
              label, length(unique(paste(x$file, x$constant))), sum(!x$opens), sum(!x$opens & !x$cited),
              sum(x$opens), sum(x$opens & !x$cited)))
  u <- x[!x$cited, ]
  for (k in seq_len(nrow(u))) {
    cat(sprintf("   %s:%d [%s] %s%s  %s\n", u$file[k], u$line[k], u$constant[k], if (u$opens[k]) "opens" else "value",
                if (u$times[k] > 1) sprintf(", a whole line %d times", u$times[k]) else "", substr(u$text[k], 1, 90)))
  }
}
for (m in models) report(m, walk(own(m), anchors_of(m)))
report("the files every model shares, against the pattern's rows", walk(shared, anchors_of(models[1])))
