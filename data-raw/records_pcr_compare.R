# The two PCR readers on two published eDNA surveys, against the arrays the scripts that fit them
# build from the same files (peek#27): tidewater goby (Zenodo 4952012), a workbook with a column for
# each PCR, and northern pike and three other fish (Zenodo 20931622), a CSV with a row for each.
#
# Usage, from the package root, with the code committed:
#   GOBY=<Hierarchical Occupancy Model Input Data.xls> PIKE=<pcr_data.csv> \
#   Rscript data-raw/records_pcr_compare.R 2>&1 |
#     tee data-raw/logs/records_pcr_compare/<yyyymmdd>_i27_records_pcr_compare_goby-pike.txt
#
# The scripts keep their arrays in memory, so each is rebuilt here by the script's own lines
# (`goby_occupancy.R` and `pike_occupancy.R` in the first-user repo at 3db8c14), which read the files without
# peek. The counts those scripts assert are asked of the readers' tables too. It stops on an input it
# cannot read, and ends with an error on any difference: none has a cause it knows.

pkgload::load_all(quiet = TRUE)
f <- c(goby = Sys.getenv("GOBY"), pike = Sys.getenv("PIKE"))
absent <- f[!nzchar(f) | !file.exists(f)]
if (length(absent)) stop("no file at: ", paste(names(absent), absent, sep = " = ", collapse = "; "))

cat("records_pcr_compare", format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"), "\n")
cat("peek at", system("git rev-parse --short HEAD", intern = TRUE),
    if (length(system("git status --porcelain --untracked-files=no", intern = TRUE))) "(uncommitted changes)",
    "; readxl", as.character(utils::packageVersion("readxl")), "\n\n")
for (k in names(f)) {
  cat(sprintf("%-5s sha256 %s  %s\n", k, as.character(openssl::sha256(file(f[[k]]))), basename(f[[k]])))
}

wrong <- character()
held <- function(what, got, want) {
  same <- isTRUE(all.equal(got, want, tolerance = 0))
  cat(sprintf("  %-66s %s%s\n", what, paste(format(got), collapse = " "),
              if (same) "" else paste0("  NOT ", paste(format(want), collapse = " "))))
  if (!same) wrong <<- c(wrong, what)
}
same <- function(what, ok) {
  cat(sprintf("  %-66s %s\n", what, if (isTRUE(ok)) "identical" else "DIFFERENT"))
  if (!isTRUE(ok)) wrong <<- c(wrong, what)
}

# ---- goby: one species, a column for each PCR ---------------------------------------------------
cat("\n== goby\n")
t0 <- Sys.time()
g <- pk_records_pcr_wide(f[["goby"]], survey = "goby", site = "site", visit = "Sample", result = paste0("pcr", 1:6),
                         species = "tidewater goby", sheet = "edna_p6")
cat("read in", round(as.numeric(difftime(Sys.time(), t0, units = "secs")), 1), "s\n")
sample <- paste(g$site, g$visit, sep = "\002")
n_pcr <- table(sample)
held("sites", length(unique(g$site)), 39L)
held("samples", length(n_pcr), 358L)
held("samples of 6 PCRs, and of 3", c(sum(n_pcr == 6), sum(n_pcr == 3)), c(356L, 2L))
held("PCRs, a row each", nrow(g), 2142L)
held("positive PCRs", sum(g$detected), 740L)
held("samples with a positive", sum(tapply(g$detected, sample, max)), 160)
held("sites with a positive", sum(tapply(g$detected, g$site, max)), 20)

# the script's own array: sites in the sheet's order, by sample number, by PCR
h <- as.data.frame(readxl::read_excel(f[["goby"]], sheet = "edna_p6", na = c("", ".", "NA")))
sites <- unique(h$site)
pcr <- as.matrix(h[, paste0("pcr", 1:6)])
theirs <- array(NA_integer_, c(length(sites), max(h$Sample), 6))
theirs[cbind(rep(match(h$site, sites), 6), rep(h$Sample, 6), rep(1:6, each = nrow(h)))] <- as.integer(pcr)

ours <- pk_history_build(g, taxon = "tidewater goby", replicate = TRUE)
held("history: sites, samples, PCRs", dim(ours), c(39L, 23L, 6L))
# the history put back by its labels, in the script's order
back <- array(NA_integer_, dim(theirs))
at <- which(!is.na(attr(ours, "replicates")), arr.ind = TRUE)
back[cbind(match(rownames(ours), sites)[at[, 1]], as.integer(attr(ours, "visits")[at[, 1:2]]),
           as.integer(attr(ours, "replicates")[at]))] <- ours[at]
same("history put back by its labels, against the script's array, by cell", identical(back, theirs))
cat("  cells moved by closing a gap:", sum(as.integer(attr(ours, "replicates")) != slice.index(ours, 3), na.rm = TRUE),
    "\n")
fit_ours <- pk_fit_multiscale(ours, nsim = 0)
fit_theirs <- pk_fit_multiscale(theirs, nsim = 0)
apart <- max(abs(as.matrix(fit_ours$estimates[-1]) - as.matrix(fit_theirs$estimates[-1])))
cat("  multi-scale fit of each, largest difference in an estimate, its se or interval:", format(apart, digits = 2),
    "; in the log-likelihood:", format(abs(fit_ours$loglik - fit_theirs$loglik), digits = 2), "\n")
same("the two fits, to 1e-8", apart < 1e-8 && abs(fit_ours$loglik - fit_theirs$loglik) < 1e-8)
print(fit_ours$estimates, row.names = FALSE, digits = 3)

# ---- pike: four species, a row for each PCR, the date as the sample -------------------------------
cat("\n== pike\n")
t0 <- Sys.time()
p <- pk_records_pcr_long(f[["pike"]], survey = "pike", site = "station", visit = "date", replicate = "triplicate",
                         result = "pcr", taxon = "species", date = "date")
cat("read in", round(as.numeric(difftime(Sys.time(), t0, units = "secs")), 1), "s\n")
ran <- p[!is.na(p$detected), ]
held("PCRs", nrow(ran), 2103L)
held("samples of a species", nrow(unique(ran[c("site", "visit", "taxon")])), 701L)
held("positive PCRs", sum(ran$detected), 958L)
held("stations, dates, species", c(length(unique(p$site)), length(unique(p$visit)), length(unique(p$taxon))),
     c(10L, 18L, 4L))
held("station-dates", nrow(unique(p[c("site", "visit")])), 179L)
held("PCRs of a station-date, whatever the species", nrow(unique(p[c("site", "visit", "replicate")])), 537L)
held("rows for a species not assayed", sum(is.na(p$detected)), 45L)
same("each date is its visit's", all(format(p$start, "%Y-%m-%d") == p$visit) && identical(p$start, p$end))

x <- utils::read.csv(f[["pike"]], colClasses = "character", fileEncoding = "UTF-8-BOM")
held("rows of the file, read without peek", nrow(x), 2103L)
x$pcr <- as.integer(x$pcr)
unassayed <- integer()
for (sp in sort(unique(x$species), method = "radix")) {
  # the script's own matrix: the species' station-dates by its three PCRs
  d <- x[x$species == sp, ]
  ss <- unique(paste(d$station, d$date))
  theirs <- matrix(NA_integer_, length(ss), 3, dimnames = list(ss, c("A", "B", "C")))
  theirs[cbind(match(paste(d$station, d$date), ss), match(d$triplicate, c("A", "B", "C")))] <- d$pcr
  ours <- pk_history_build(p, taxon = sp, visit = "replicate")
  none <- rowSums(!is.na(ours)) == 0
  unassayed[sp] <- sum(none)
  ours <- ours[!none, ]
  rownames(ours) <- sub(" / ", " ", rownames(ours), fixed = TRUE)
  same(paste0(sp, ": ", nrow(theirs), " station-dates by 3 PCRs"),
       setequal(rownames(ours), ss) && identical(ours[ss, ], theirs))
}
held("station-dates a species was not assayed at, by species", unname(unassayed), c(2L, 10L, 1L, 2L))

cat("\n== differences:", if (length(wrong)) "" else "none", "\n")
if (length(wrong)) {
  cat(paste0("  ", wrong, "\n"), sep = "")
  stop("differences; see above")
}
