# A Wald interval taken on the logit scale and returned on the probability scale, with the
# standard error moved across by the delta method. Every fit's intervals come from here, so
# the level is applied in one place. A standard error that is not finite gives an estimate
# with no interval.
wald_logit <- function(eta, se_eta, level) {
  z <- stats::qnorm(1 - (1 - level) / 2)
  est <- stats::plogis(eta)
  ok <- is.finite(se_eta)
  se_eta[!ok] <- NA_real_
  data.frame(
    estimate = est,
    se = se_eta * est * (1 - est),
    lower = stats::plogis(eta - z * se_eta),
    upper = stats::plogis(eta + z * se_eta)
  )
}

# The columns of an estimate's row that measure its precision. A parameter flagged at a
# boundary reports none of them (`boundary_flagged()`).
interval_cols <- c("se", "lower", "upper")

# Rows of estimates with those columns emptied: every row, or the rows `which` is TRUE for.
# However many rows there are, none included.
no_interval <- function(rows, which = rep(TRUE, nrow(rows))) {
  for (k in interval_cols) rows[[k]][which] <- NA_real_
  rows
}

# For fitted values on the logit scale, the ratio the boundary check reads: a fitted logit over
# its standard error, for each value within `distance` of 0 or 1, and `NA` for the rest. A
# value that is not a finite number, or has no standard error, is read with a ratio of 0. The
# check on a fit and `predict()` both read it here, so a row is judged one way.
fitted_ratio <- function(eta, se_eta, distance) {
  lost <- !is.finite(eta)
  near <- lost | pmin(stats::plogis(eta), stats::plogis(-eta)) < distance
  z <- abs(eta) / se_eta
  z[is.na(z) | lost] <- 0
  z[!near] <- NA_real_
  z
}

# The same interval left on the link scale, for the coefficient table.
wald_link <- function(eta, se_eta, level) {
  z <- stats::qnorm(1 - (1 - level) / 2)
  se_eta[!is.finite(se_eta)] <- NA_real_
  data.frame(estimate = eta, se = se_eta, lower = eta - z * se_eta, upper = eta + z * se_eta)
}

# A one-sided formula, or an error that names the argument.
check_formula <- function(x, x_name) {
  if (!inherits(x, "formula") || length(x) != 2L) {
    chk::abort_chk("`", x_name, "` must be a one-sided formula, such as `~ 1` or `~ elev`.")
  }
  invisible(x)
}

# Two things a formula can ask for that a design matrix cannot hold. Each would otherwise fit,
# as a different model from the one written. Every fit that takes a formula calls this on each
# (peek#44).
check_terms <- function(formula, name) {
  if (!is.null(attr(stats::terms(formula), "offset"))) {
    chk::abort_chk("The formula for `", name, "` has an offset, which is not supported.")
  }
  if (any(c("|", "||") %in% all.names(formula))) {
    chk::abort_chk(
      "The formula for `", name, "` has a `|`. Random effects are not fitted; for a logical \"or\", ",
      "make the covariate before the fit."
    )
  }
  invisible(formula)
}

# The design matrix of one part of a model, with what `predict()` needs to rebuild it for new
# values. `data` has one row per row of the design. Missing values pass through as `NA` rows,
# so the caller decides which rows may be missing.
design_build <- function(formula, data) {
  mf <- stats::model.frame(formula, data, na.action = stats::na.pass)
  tt <- stats::terms(mf)
  list(
    x = stats::model.matrix(tt, mf),
    terms = tt,
    xlev = stats::.getXlevels(tt, mf),
    formula = formula
  )
}

# Say which package a wrapped fit needs, when it is not installed, or is older than the
# `version` the fit's calls need: an older one passes "is it installed" and then stops inside
# itself, on an argument it does not have.
check_backend <- function(package, version = NULL) {
  if (!requireNamespace(package, quietly = TRUE)) {
    chk::abort_chk(
      "This fit needs the ", package, " package, which is not installed. ",
      "Install it with `pak::pak(\"", package, "\")`."
    )
  }
  if (!is.null(version) && utils::packageVersion(package) < version) {
    chk::abort_chk(
      "This fit needs ", package, " ", version, " or later, and ", as.character(utils::packageVersion(package)),
      " is installed. Update it with `pak::pak(\"", package, "\")`."
    )
  }
  invisible(package)
}

# Every citation key in an R Markdown article. In its prose: `[@key]`, `[@a; @b]`, a narrative
# `@key`, `[see @key, p. 3]`, inline code and the YAML header left out. In a code chunk and on a
# chunk's header line, where a caption (`fig.cap`, `caption =`) is a string pandoc renders as
# prose (peek#76), exactly this is read: on each line by itself, the text from each `"` or `'`
# to the next of the same kind, or to the line's end where there is none. Line by line, so the
# references test can read an article one line at a time. What follows from that, and is the
# whole of what it reads in a chunk:
#   - a key in a string that opens and closes on one line is read, a caption's or any other's;
#   - a key on a later line of a string that runs over lines is not;
#   - text after a quote that pairs with none on its line is read, an apostrophe in a comment
#     or the closing quote of a string that ran over lines included;
#   - no other text in a chunk is read, so a key built in code or read from a bundle is not.
# The third reads more than captions, which asks for a .bib entry or a row the key does not
# need: no article had such a key when this was written. The article checks these against its
# .bib when it builds, and `data-raw/vignette_bib.R` writes the .bib from them, so both read the
# article the same way.
cited_keys <- function(lines) {
  fence <- cumsum(grepl("^```", lines)) %% 2 == 1 | grepl("^```", lines)
  dashes <- which(lines == "---")
  yaml <- if (length(dashes) >= 2 && dashes[1] == 1) seq_along(lines) <= dashes[2] else rep(FALSE, length(lines))
  prose <- gsub("`[^`]*`", "", lines[!fence & !yaml])
  code <- lines[fence & !yaml]
  strings <- unlist(regmatches(code, gregexpr("\"[^\"]*\"?|'[^']*'?", code)))
  pattern <- "(?<![[:alnum:]_])@[[:alnum:]][[:alnum:]_:.-]*[[:alnum:]]"
  text <- c(prose, strings)
  keys <- unlist(regmatches(text, gregexpr(pattern, text, perl = TRUE)))
  sort(unique(sub("^@", "", keys)), method = "radix")
}

# The form of a design the search is made on, by the multi-scale fit (peek#40) and the
# occupancy fit (peek#85). Columns that move together, as a covariate far from zero and its
# square do, leave a search short of the top, though the model is the same whatever basis its
# columns are written in: in the multi-scale fit with a Hessian too ill-conditioned for a
# standard error, in the occupancy fit mostly with every check passing. So a design of two or
# more columns is searched on Q * sqrt(n) of its QR decomposition over the `rows` with data, n
# of them: columns that are orthogonal, each with a mean square of 1. `r` is what is left of
# the decomposition, with the design as written equal to the form times `r`: a coefficient
# vector b of the form is solve(r, b) of the design as written.
#
# The scale is chosen for the Hessian check, whose limit is one number: on this form an
# intercept is the column of ones it was (the first row of `r` starts with 1, and its diagonal
# is positive), so a Hessian's eigenvalues are on the scale they have for a fit with no
# covariate, and the start taken from the data, a value on each intercept and zero elsewhere,
# is the same point on the form as on the design.
#
# A design of one column is searched as it is, so a fit with no covariate is the fit it was,
# to the last bit. So is a design whose columns are linearly dependent: it has no such form,
# and the fit fails the checks it failed before. `r` is then NULL.
design_search <- function(x, rows) {
  as_is <- list(x = x, r = NULL)
  if (ncol(x) < 2L) return(as_is)
  q <- qr(x[rows, , drop = FALSE])
  if (q$rank < ncol(x)) return(as_is)
  n <- sum(rows)
  r <- qr.R(q) / sqrt(n)
  flip <- ifelse(diag(r) < 0, -1, 1)
  form <- x
  form[rows, ] <- t(t(qr.Q(q)) * flip) * sqrt(n)
  list(x = form, r = unname(r * flip))
}
