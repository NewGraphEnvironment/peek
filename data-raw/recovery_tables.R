# Rewrite the tables in the recovery notes (every research/recovery*.md that holds a marker)
# from the CSVs data-raw/recovery_run.R wrote, so no number in a marked table is typed. Every
# table is made before any file is written, so a stop leaves every file as it was.
#
# Usage, from the package root, after a recovery run:
#   Rscript data-raw/recovery_tables.R
#
# A table sits between `<!-- table: <model> <which> -->` and `<!-- end table -->`, where
# <which> is built, list, designs, flags, gof, starts, states, penalised, penalised_boundary,
# penalised_bootstrap, sensitivity, smoothing, interval, range or range_theirs. A marker for a
# model with no rows stops the script, and so does one that stands in two places, a table with
# no end marker, and no marker at all. `built` is
# the one table not read from a CSV: it is the commit, date and machine of the logged run, as the model's bundle records
# them. A bundle that does not name its machine stops the script, and so does one that is not
# of the run the six CSVs of the logged run are of (peek#35). The flags table
# lists every check some fits failed, and every check no fit ran, as "not run". `penalised` and
# `penalised_boundary` read research/recovery_penalised.csv, written by
# data-raw/recovery_run-penalised.R (peek#23); `penalised_bootstrap` reads it beside
# research/recovery_penalised_bootstrap.csv (peek#31), and `sensitivity` reads
# research/recovery_sensitivity.csv (peek#33), both written by that script too.
# `smoothing` and `interval` read research/recovery_smoothing.csv and recovery_interval.csv,
# written by data-raw/overlap_smoothing.R and overlap_interval.R (peek#13), each held to the
# bundle its run wrote; `range` and `range_theirs` read research/recovery_range.csv and
# recovery_range_theirs.csv, written by data-raw/richness_range.R (peek#14), held the same way.
# The prose is not rewritten: read it against the tables after a new run.

marker <- "^<!-- table: [a-z_]+ [a-z_]+ -->$"
paths <- list.files("research", pattern = "^recovery.*[.]md$", full.names = TRUE)
docs <- lapply(stats::setNames(paths, paths), readLines)
docs <- docs[vapply(docs, function(doc) any(grepl(marker, doc)), logical(1))]
if (!length(docs)) stop("no table marker in research/recovery*.md")
marked <- unlist(lapply(docs, function(doc) grep(marker, doc, value = TRUE)), use.names = FALSE)
if (anyDuplicated(marked)) {
  twice <- marked[duplicated(marked)][1]
  held <- names(docs)[vapply(docs, function(doc) twice %in% doc, logical(1))]
  stop(twice, " stands in two places: ", paste(held, collapse = " and "))
}
# an empty field is a value a row does not have, in a column of text as in one of numbers
csv <- function(name) {
  utils::read.csv(
    file.path("research", name), check.names = FALSE, stringsAsFactors = FALSE, na.strings = c("NA", "")
  )
}
sources <- list(
  list = csv("recovery_designs.csv"), designs = csv("recovery.csv"), flags = csv("recovery_flags.csv"),
  gof = csv("recovery_gof.csv"), starts = csv("recovery_starts.csv"), penalised = csv("recovery_penalised.csv"),
  states = csv("recovery_states.csv"), smoothing = csv("recovery_smoothing.csv"),
  interval = csv("recovery_interval.csv"), range = csv("recovery_range.csv"),
  range_theirs = csv("recovery_range_theirs.csv"), penalised_bootstrap = csv("recovery_penalised_bootstrap.csv"),
  sensitivity = csv("recovery_sensitivity.csv")
)
# A CSV of a run of its own and that run's bundle are of one run: the same rows, to the five
# decimals the CSV keeps.
same_rows <- function(recorded, x, what) {
  same <- identical(dim(recorded), dim(x)) && identical(names(recorded), names(x)) &&
    all(vapply(names(x), function(k) {
      u <- x[[k]]
      v <- recorded[[k]]
      if (is.numeric(u) && is.numeric(v)) all(abs(round(u, 5) - v) < 1e-9) else identical(as.character(u), as.character(v))
    }, logical(1)))
  if (!same) stop("research/", what, " and its bundle are not of one run")
  invisible(TRUE)
}
signed <- function(x) ifelse(is.na(x), "", sprintf("%+.3f", x))
share <- function(x) ifelse(is.na(x), "", sprintf("%.3f", x))
# a check no fit ran has no share in the CSV (it is written empty): it is not a share of 0
share_or_not_run <- function(x) ifelse(is.na(x), "not run", sprintf("%.3f", x))
md_table <- function(x) {
  c(
    paste0("| ", paste(names(x), collapse = " | "), " |"),
    paste0("|", paste(rep("---", ncol(x)), collapse = "|"), "|"),
    apply(x, 1, function(r) paste0("| ", paste(r, collapse = " | "), " |"))
  )
}

# The penalised run's rows for a model, split by fit: "ML", then each prior's sd, weakest
# first, every one in the same design and quantity order.
penalised_fits <- function(model) {
  x <- sources$penalised[sources$penalised$model == model, ]
  if (!nrow(x)) return(list(fits = list(ML = x)))
  sds <- sort(unique(x$prior_sd[x$fit == "penalised"]), decreasing = TRUE)
  fits <- c(list(ML = x[x$fit == "ml", ]), lapply(sds, function(s) x[x$fit == "penalised" & x$prior_sd %in% s, ]))
  names(fits) <- c("ML", paste("sd", vapply(sds, format, character(1))))
  key <- function(f) paste(f$design, f$parameter)
  if (!all(vapply(fits, function(f) identical(key(f), key(fits[[1]])), logical(1)))) {
    stop("the penalised fits of ", model, " do not hold the same designs and quantities")
  }
  list(fits = fits)
}

tables <- list(
  # Where a model's tables came from. A hard design's third decimals are that machine's.
  built = function(model) {
    bundle <- readRDS(file.path("inst", "vignette-data", paste0("recovery_", model, ".rds")))
    b <- bundle$built
    if (!is.character(b$machine) || is.null(names(b$machine))) {
      stop("the bundle of ", model, " does not say which machine made it: run data-raw/recovery_run.R again")
    }
    # This table is of the bundle and the others of the CSVs the same run wrote: each of
    # those files is held to the bundle here, so the machine named made the numbers beside it.
    one_run <- function(x, recorded) {
      recorded <- recorded[recorded$model == model, , drop = FALSE]
      # a table the model's run does not make (removal has no states and no starts) has no rows
      if (is.null(x)) return(nrow(recorded) == 0)
      # A CSV holds every model's columns (peek#11): one this model has no value for is blank
      # in its rows, and is not in its bundle.
      others <- setdiff(names(recorded), names(x))
      if (!all(names(x) %in% names(recorded)) || !all(is.na(unlist(recorded[others])))) return(FALSE)
      recorded <- recorded[names(x)]
      identical(dim(x), dim(recorded)) && identical(names(x), names(recorded)) &&
        all(vapply(names(x), function(k) {
          u <- x[[k]]
          v <- recorded[[k]]
          if (is.numeric(u) && is.numeric(v)) {
            all((is.na(u) & is.na(v)) | (!is.na(u) & !is.na(v) & abs(round(u, 5) - v) < 1e-9))
          } else {
            identical(as.character(u), as.character(v))
          }
        }, logical(1)))
    }
    described <- sources$list[sources$list$model == model, ]
    held <- c(
      recovery.csv = one_run(bundle$summary, sources$designs),
      recovery_flags.csv = one_run(bundle$flags, sources$flags),
      recovery_gof.csv = one_run(bundle$gof, sources$gof),
      recovery_starts.csv = one_run(bundle$starts, sources$starts),
      recovery_states.csv = one_run(bundle$states, sources$states),
      recovery_designs.csv = identical(described$design, names(bundle$descriptions)) &&
        identical(described$description, unname(bundle$descriptions))
    )
    # every file read above is held, or is another run's: a file added to `sources` is a stop here
    unheld <- setdiff(
      names(sources),
      c("list", "designs", "flags", "gof", "starts", "states", "penalised", "smoothing", "interval", "range",
        "range_theirs", "penalised_bootstrap", "sensitivity")
    )
    if (length(unheld)) stop("no rule holds ", paste(unheld, collapse = ", "), " to the bundle of ", model)
    if (!all(held)) {
      stop("the bundle of ", model, " and research/", paste(names(held)[!held], collapse = ", "), " are not of one run")
    }
    data.frame(
      `the logged run` = c("commit", "date", "surveys a design", "seed", "R", "unmarked", "iNEXT", names(b$machine)),
      value = c(paste0("`", substr(b$commit, 1, 7), "`"), b$date, b$reps, b$seed, b$r, b$unmarked, b$inext,
                ifelse(is.na(b$machine), "not known", unname(b$machine))),
      check.names = FALSE
    )
  },
  list = function(model) {
    x <- sources$list[sources$list$model == model, ]
    data.frame(design = paste0("`", x$design, "`"), kind = x$kind, `what survey it is` = x$description,
               check.names = FALSE)
  },
  designs = function(model) {
    x <- sources$designs[sources$designs$model == model, ]
    flagged <- sources$flags[sources$flags$model == model & sources$flags$check == "any", ]
    each <- sources$flags[sources$flags$model == model & sources$flags$check != "any", ]
    checks_run <- vapply(x$design, function(d) {
      s <- each$share[each$design == d]
      sprintf("%d of %d", sum(!is.na(s)), length(s))
    }, "", USE.NAMES = FALSE)
    out <- data.frame(
      design = paste0("`", x$design, "`"), kind = x$kind, quantity = x$parameter, truth = sprintf("%.3f", x$truth),
      bias = signed(x$bias), `MC error` = sprintf("%.3f", x$mcse),
      # an estimate reported with no interval (peek#14) has none to cover: it is held to its bias alone
      coverage = ifelse(!is.na(x$scale) & x$scale == "point", "no interval", share(x$coverage)),
      `meets the bar` = ifelse(x$meets_bar, "yes", "no"),
      `fits with a failed check` = share(flagged$share[match(x$design, flagged$design)]),
      `checks run` = checks_run,
      `bias among the rest` = signed(x$bias_rest),
      `coverage among the rest` = ifelse(!is.na(x$scale) & x$scale == "point", "no interval", share(x$coverage_rest)),
      check.names = FALSE
    )
    # a count (removal's abundance) is held to its bias as a share of its truth: a model with
    # one has that share beside the bias, and its MC error as the same share (peek#12)
    counted <- !is.na(x$scale) & x$scale == "count"
    if (any(counted)) {
      out$`bias / truth` <- ifelse(counted, signed(x$bias / x$truth), "")
      out$`its MC error` <- ifelse(counted, sprintf("%.3f", x$mcse / x$truth), "")
      out <- out[c(1:6, ncol(out) - 1, ncol(out), 7:(ncol(out) - 2))]
    }
    out
  },
  flags = function(model) {
    x <- sources$flags[sources$flags$model == model & sources$flags$check != "any", ]
    designs <- unique(x$design)
    failed <- x[!is.na(x$share) & x$share > 0, ]
    not_run <- x[is.na(x$share), ]
    # a check that no design ran is one row, not one a design
    everywhere <- vapply(split(not_run$design, not_run$check), function(d) setequal(d, designs), logical(1))
    not_run <- rbind(
      not_run[!not_run$check %in% names(everywhere)[everywhere], ],
      if (any(everywhere)) data.frame(model = model, design = NA, check = names(everywhere)[everywhere], share = NA,
                                      ran = 0L)[names(not_run)]
    )
    x <- rbind(failed, not_run)
    data.frame(design = ifelse(is.na(x$design), "every design", paste0("`", x$design, "`")), check = x$check,
               `share of fits` = share_or_not_run(x$share), check.names = FALSE)
  },
  # A scenario is described by the columns its model fills: how many of each unit, then each
  # probability, then what is in no other column.
  gof = function(model) {
    x <- sources$gof[sources$gof$model == model, ]
    filled <- names(x)[vapply(x, function(v) !all(is.na(v)), logical(1))]
    counts <- intersect(c("sites", "visits", "samples", "replicates", "passes"), filled)
    values <- intersect(c("N", "psi", "theta", "p", "p_sites"), filled)
    numbers <- vapply(seq_len(nrow(x)), function(i) {
      paste(c(paste(unlist(x[i, counts]), counts), paste(values, unlist(x[i, values]))), collapse = ", ")
    }, "")
    redrawn <- if ("turnover" %in% filled) {
      ifelse(x$turnover > 0, paste0(", state redrawn with probability ", x$turnover), "")
    } else {
      ""
    }
    out <- data.frame(scenario = paste0(x$what, ": ", numbers, redrawn),
                      surveys = x$datasets, `the check ran on` = x$ran, `simulated surveys each` = x$nsim,
                      `rejected at 0.05` = share_or_not_run(x$rejected),
                      `median p` = ifelse(is.na(x$median_p), "", sprintf("%.2f", x$median_p)), check.names = FALSE)
    # a model with more than one statistic names each row's (removal's gof and gof_sites, #109)
    if ("check" %in% names(x) && length(unique(x$check)) > 1) {
      out <- cbind(out["scenario"], check = paste0("`", x$check, "`"), out[-1])
    }
    out
  },
  starts = function(model) {
    x <- sources$starts[sources$starts$model == model, ]
    data.frame(design = paste0("`", x$design, "`"), surveys = x$surveys,
               `kept from the data's start` = share(x$kept_from_data), check.names = FALSE)
  },
  # The probability that a unit with no detection is in the state the model sums out (peek#20).
  states = function(model) {
    x <- sources$states[sources$states$model == model, ]
    out <- data.frame(
      design = paste0("`", x$design, "`"), kind = x$kind, state = x$state, truth = sprintf("%.3f", x$truth),
      bias = signed(x$bias), `MC error` = sprintf("%.3f", x$mcse), coverage = share(x$coverage),
      calibration = signed(x$calibration), `its MC error` = sprintf("%.3f", x$calibration_mcse),
      `with no interval` = share(x$blank), `meets the rule` = ifelse(x$meets_rule, "yes", "no"), check.names = FALSE
    )
    # a model with one unseen state has no need to name it on every row
    if (length(unique(x$state)) == 1) out$state <- NULL
    out
  },
  # Bias and coverage of each quantity, unpenalised and at each penalty, weakest first.
  penalised = function(model) {
    x <- penalised_fits(model)
    rows <- x$fits[[1]]
    out <- data.frame(design = paste0("`", rows$design, "`"), kind = rows$kind, quantity = rows$parameter,
                      truth = sprintf("%.3f", rows$truth), check.names = FALSE)
    for (k in names(x$fits)) out[[paste0("bias, ", k)]] <- signed(x$fits[[k]]$bias)
    for (k in names(x$fits)) out[[paste0("coverage, ", k)]] <- share(x$fits[[k]]$coverage)
    out
  },
  # The smoothing run (peek#13): for each number of detections and each c, the pair of patterns
  # in range whose mean estimate is furthest from its truth, and whether the cell is inside the
  # bar by two Monte Carlo errors.
  smoothing = function(model) {
    bundle <- readRDS(file.path("inst", "vignette-data", paste0("smoothing_", model, ".rds")))
    x <- sources$smoothing
    same_rows(x, bundle$pairs, "recovery_smoothing.csv")
    cells <- unique(x[c("size", "smooth")])
    do.call(rbind, lapply(seq_len(nrow(cells)), function(j) {
      rows <- x[x$size == cells$size[j] & x$smooth == cells$smooth[j] & x$in_range, ]
      top <- rows[which.max(abs(rows$bias)), ]
      data.frame(
        `detections of each` = top$size, c = format(top$smooth), `the pair furthest from its truth` =
          paste0("`", top$a, "` and `", top$b, "`"),
        truth = sprintf("%.3f", top$truth), bias = signed(top$bias), `MC error` = sprintf("%.4f", top$mcse),
        `inside the bar` = if (abs(top$bias) + 2 * top$mcse <= bundle$bar[["bias"]]) "yes" else "no",
        `lowest bias in range` = signed(min(rows$bias)), `highest` = signed(max(rows$bias)), check.names = FALSE
      )
    }))
  },
  # The interval run (peek#13): the coverage of each of three intervals on each standard design,
  # and on one design at the resamples a fit draws by default.
  interval = function(model) {
    bundle <- readRDS(file.path("inst", "vignette-data", paste0("interval_", model, ".rds")))
    x <- sources$interval
    same_rows(x, rbind(bundle$table, bundle$check), "recovery_interval.csv")
    data.frame(
      design = paste0("`", x$design, "`"), resamples = x$resamples, interval = x$interval, coverage = share(x$coverage),
      `MC error` = sprintf("%.4f", x$mcse), `mean width` = sprintf("%.3f", x$width), surveys = x$reps,
      check.names = FALSE
    )
  },
  # The range run (peek#14): for each spread and number of units, how far richness's mean is
  # from the truth as a share of it, how often its interval holds the truth, how far the
  # coverage estimate's mean is from the surveys' own, and whether the cell is inside the bar on
  # all three by two Monte Carlo errors.
  range = function(model) {
    bundle <- readRDS(file.path("inst", "vignette-data", paste0("range_", model, ".rds")))
    x <- sources$range
    same_rows(x, bundle$cells, "recovery_range.csv")
    data.frame(
      spread = paste0("`", x$spread, "`"), units = x$size, species = x$species,
      `observed` = sprintf("%.1f", x$observed), `mean estimate` = sprintf("%.2f", x$mean),
      `off, as a share of the truth` = sprintf("%.4f", x$off), `MC error` = sprintf("%.4f", x$off_mcse),
      `interval holds the truth` = share(x$cover), `its MC error` = sprintf("%.4f", x$cover_mcse),
      `iNEXT's own interval holds it` = share(x$cover_inext),
      `coverage estimate off by` = sprintf("%.4f", x$gap), `inside` = ifelse(x$inside, "yes", "no"),
      `fits failing the coverage check` = share(x$flag_coverage),
      `fits failing seen_twice` = share(x$flag_seen_twice),
      check.names = FALSE
    )
  },
  # The range run's second measurement (peek#14): how often the interval iNEXT gives for the
  # sample coverage holds a survey's own coverage, and the coverage such surveys are expected to
  # have. A fit reports neither.
  range_theirs = function(model) {
    bundle <- readRDS(file.path("inst", "vignette-data", paste0("range_", model, ".rds")))
    x <- sources$range_theirs
    same_rows(x, bundle$theirs, "recovery_range_theirs.csv")
    data.frame(
      spread = paste0("`", x$spread, "`"), units = x$size, surveys = x$reps, resamples = x$resamples,
      `holds the survey's own coverage` = share(x$holds_own), `MC error` = sprintf("%.4f", x$holds_own_mcse),
      `holds the coverage expected` = share(x$holds_expected), `its MC error` = sprintf("%.4f", x$holds_expected_mcse),
      `mean width` = sprintf("%.4f", x$width), check.names = FALSE
    )
  },
  # Coverage of each quantity at each penalty with the Hessian's interval and the bootstrap's
  # (peek#31), beside maximum likelihood's. The two runs' penalised fits are the same fits, so
  # their means are held equal wherever no bootstrap covariance failed to invert (which drops a
  # start, and so can change the fit kept).
  penalised_bootstrap = function(model) {
    x <- penalised_fits(model)
    b <- sources$penalised_bootstrap[sources$penalised_bootstrap$model == model &
                                       sources$penalised_bootstrap$fit == "penalised", ]
    rows <- x$fits[[1]]
    out <- data.frame(design = paste0("`", rows$design, "`"), kind = rows$kind, quantity = rows$parameter,
                      truth = sprintf("%.3f", rows$truth), `coverage, ML` = share(rows$coverage), check.names = FALSE)
    for (k in names(x$fits)[-1]) {
      h <- x$fits[[k]]
      s <- as.numeric(sub("^sd ", "", k))
      bk <- b[b$prior_sd %in% s, ]
      if (!identical(paste(bk$design, bk$parameter), paste(h$design, h$parameter))) {
        stop("the bootstrap run of ", model, " at ", k, " does not hold the Hessian run's designs and quantities")
      }
      kept <- bk$not_inverted == 0
      if (any(abs(bk$mean[kept] - h$mean[kept]) > 1e-9)) {
        stop("the bootstrap run of ", model, " at ", k, " does not hold the Hessian run's fits")
      }
      out[[paste0("Hessian, ", k)]] <- share(h$coverage)
      out[[paste0("bootstrap, ", k)]] <- share(bk$coverage)
    }
    out
  },
  # How far a refit at one scale moves each design's surveys (peek#33), and the rule's parts.
  sensitivity = function(model) {
    x <- sources$sensitivity[sources$sensitivity$model == model, ]
    # a design the rule does not read has an empty `rule`, which the reader takes as NA
    x$rule[is.na(x$rule)] <- ""
    part <- ifelse(x$rule == "a", ifelse(x$holds_a, "a: yes", "a: no"),
                   ifelse(x$rule == "b", ifelse(x$holds_b, "b: yes", "b: no"), ""))
    margin <- ifelse(x$rule == "a", sprintf("%.1f", x$margin_a),
                     ifelse(x$rule == "b", paste0(sprintf("%.1f", x$margin_b_share), ", ",
                                                  ifelse(is.na(x$margin_b_ratio), "none",
                                                         sprintf("%.1f", x$margin_b_ratio))), ""))
    data.frame(
      design = paste0("`", x$design, "`"), kind = x$kind, `median move` = sprintf("%.4f", x$move_median),
      `90%` = sprintf("%.4f", x$move_q90), `99%` = sprintf("%.4f", x$move_q99),
      flagged = share(x$share), `flagged surveys also at the boundary` = x$flagged_boundary,
      `flagged, of those not at the boundary` = share(x$share_free),
      `mean error in psi, flagged` = ifelse(is.na(x$mae_flagged), "", sprintf("%.3f", x$mae_flagged)),
      `not flagged` = ifelse(is.na(x$mae_rest), "", sprintf("%.3f", x$mae_rest)),
      ratio = ifelse(is.na(x$ratio), "", sprintf("%.2f", x$ratio)), `rule's part` = part,
      `margin (MC errors)` = margin, check.names = FALSE
    )
  },
  # The share of fits with occupancy, or detection, within 0.01 of 0 or 1, by design.
  penalised_boundary = function(model) {
    x <- penalised_fits(model)
    first <- !duplicated(x$fits[[1]]$design)
    out <- data.frame(design = paste0("`", x$fits[[1]]$design[first], "`"), check.names = FALSE)
    for (k in names(x$fits)) out[[paste0("psi, ", k)]] <- share(x$fits[[k]]$boundary_psi[first])
    for (k in names(x$fits)) out[[paste0("p, ", k)]] <- share(x$fits[[k]]$boundary_p[first])
    out
  }
)

rewrite <- function(path, doc) {
  starts_at <- grep(marker, doc)
  out <- character()
  at <- 1
  for (i in starts_at) {
    end <- which(doc == "<!-- end table -->")
    end <- end[end > i][1]
    # an end marker past the next table's start is that table's, not this one's
    if (is.na(end) || any(starts_at > i & starts_at < end)) {
      stop("the table at line ", i, " of ", path, " has no end marker")
    }
    parts <- strsplit(sub("^<!-- table: (.*) -->$", "\\1", doc[i]), " ")[[1]]
    if (!parts[2] %in% names(tables)) stop("unknown table '", parts[2], "' at line ", i, " of ", path)
    x <- tables[[parts[2]]](parts[1])
    if (!nrow(x)) stop("no rows for ", doc[i])
    out <- c(out, doc[at:i], md_table(x))
    at <- end
  }
  c(out, doc[at:length(doc)])
}

rewritten <- Map(rewrite, names(docs), docs)
for (path in names(rewritten)) writeLines(rewritten[[path]], path)
cat("rewrote", length(marked), "tables in", length(rewritten), "files\n")
