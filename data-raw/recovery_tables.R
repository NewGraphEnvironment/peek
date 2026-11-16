# Rewrite the tables in research/recovery.md from the CSVs data-raw/recovery_run.R wrote, so
# no number in a table there is typed.
#
# Usage, from the package root, after a recovery run:
#   Rscript data-raw/recovery_tables.R
#
# A table sits between `<!-- table: <model> <which> -->` and `<!-- end table -->`, where
# <which> is list, designs, flags, gof or starts. A marker for a model with no rows stops the script.
# The flags table lists every check some fits failed, and every check no fit ran, as "not run".
# The prose is not rewritten: read it against the tables after a new run.

path <- file.path("research", "recovery.md")
doc <- readLines(path)
csv <- function(name) {
  utils::read.csv(file.path("research", name), check.names = FALSE, stringsAsFactors = FALSE)
}
sources <- list(
  list = csv("recovery_designs.csv"), designs = csv("recovery.csv"), flags = csv("recovery_flags.csv"),
  gof = csv("recovery_gof.csv"), starts = csv("recovery_starts.csv")
)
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

tables <- list(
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
    data.frame(
      design = paste0("`", x$design, "`"), kind = x$kind, quantity = x$parameter, truth = sprintf("%.3f", x$truth),
      bias = signed(x$bias), `MC error` = sprintf("%.3f", x$mcse), coverage = share(x$coverage),
      `meets the bar` = ifelse(x$meets_bar, "yes", "no"),
      `fits with a failed check` = share(flagged$share[match(x$design, flagged$design)]),
      `checks run` = checks_run,
      `bias among the rest` = signed(x$bias_rest), `coverage among the rest` = share(x$coverage_rest),
      check.names = FALSE
    )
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
  gof = function(model) {
    x <- sources$gof[sources$gof$model == model, ]
    data.frame(scenario = paste0(x$what, ": ", x$sites, " sites, ", x$visits, " visits, psi ", x$psi, ", p ", x$p,
                                 ifelse(x$turnover > 0, paste0(", state redrawn with probability ", x$turnover), "")),
               surveys = x$datasets, `simulated surveys each` = x$nsim,
               `rejected at 0.05` = share(x$rejected), `median p` = sprintf("%.2f", x$median_p), check.names = FALSE)
  },
  starts = function(model) {
    x <- sources$starts[sources$starts$model == model, ]
    data.frame(design = paste0("`", x$design, "`"), surveys = x$surveys,
               `kept from the data's start` = share(x$kept_from_data), check.names = FALSE)
  }
)

starts_at <- grep("^<!-- table: [a-z_]+ [a-z]+ -->$", doc)
if (!length(starts_at)) stop("no table marker in ", path)
out <- character()
at <- 1
for (i in starts_at) {
  end <- which(doc == "<!-- end table -->")
  end <- end[end > i][1]
  if (is.na(end)) stop("the table at line ", i, " has no end marker")
  parts <- strsplit(sub("^<!-- table: (.*) -->$", "\\1", doc[i]), " ")[[1]]
  if (!parts[2] %in% names(tables)) stop("unknown table '", parts[2], "' at line ", i)
  x <- tables[[parts[2]]](parts[1])
  if (!nrow(x)) stop("no rows for ", doc[i])
  out <- c(out, doc[at:i], md_table(x))
  at <- end
}
out <- c(out, doc[at:length(doc)])
writeLines(out, path)
cat("rewrote", length(starts_at), "tables in", path, "\n")
