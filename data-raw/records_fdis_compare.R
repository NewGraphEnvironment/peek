# pk_records_fdis() on knowledge's per-pass files, against the owner's own pass tables, on the
# Elk River watershed group (peek#26). The owner built its passes from the raw provincial export
# (`fish-detection/scripts/fdis_passes.R` at 9f3efd3); knowledge now publishes them, and peek
# reads what knowledge wrote. The two should describe the same passes and the same catch, and
# where they do not, the difference is counted and named here.
#
# Usage, from the package root, with the code committed:
#   FDIS_DIR=<dir with knowledge's fdis_passes.csv, fdis_pass_catch.csv, fdis_sites.csv> \
#   CODES=<knowledge's data/fdis_species_codes.csv> \
#   OWNER_TABLES_DIR=<the owner's fish-detection/data/fdis, holding passes.parquet and pass_catch.parquet> \
#   Rscript data-raw/records_fdis_compare.R 2>&1 |
#     tee data-raw/logs/records_fdis_compare/<yyyymmdd>_i26_records_fdis_compare_elkr.txt
#
# The reader is run twice: with knowledge's code table as it is, and with the owner's overlay
# for the two species that table did not hide (owner, 2026-11-24: the overlay goes to
# knowledge's table, not to peek), so the effect of that decision is counted. The table holds
# the overlay from knowledge 0.22.0, so on it the two runs should agree.
#
# It stops, writing nothing more, on an input it cannot read, and ends with an error on a
# difference it has no cause for. The causes it knows, each counted where it is found:
#   - a visit knowledge's newer placement (its v3 set) puts outside the group, where the v2 set
#     the owner read put it inside: its passes and catch are the owner's alone in this cut;
#   - an area one unit in its last binary digit from the owner's: both are length times width,
#     knowledge writes that double as 17 significant digits, and R's own reading of such text
#     (`as.numeric()`, used by `read.csv()` and the reader) can land one unit off;
#   - a width recorded as 0: knowledge keeps it, with an area of 0, and the owner made it missing;
#   - a pass in a visit whose catch is unknown: the owner calls it `unknown`, the reader writes the
#     no-taxon `NA` row it writes for no record, which says the same thing.

pkgload::load_all(quiet = TRUE)
suppressPackageStartupMessages(library(dplyr))
dir_fdis <- Sys.getenv("FDIS_DIR")
path_codes <- Sys.getenv("CODES")
dir_owner <- Sys.getenv("OWNER_TABLES_DIR")
group <- "ELKR"
f <- c(
  passes = file.path(dir_fdis, "fdis_passes.csv"), pass_catch = file.path(dir_fdis, "fdis_pass_catch.csv"),
  sites = file.path(dir_fdis, "fdis_sites.csv"), codes = path_codes,
  owner_passes = file.path(dir_owner, "passes.parquet"),
  owner_catch   = file.path(dir_owner, "pass_catch.parquet")
)
absent <- f[!nzchar(f) | !file.exists(f)]
if (length(absent)) stop("no file at: ", paste(names(absent), absent, sep = " = ", collapse = "; "))

cat("records_fdis_compare", format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"), "\n")
cat("peek at", system("git rev-parse --short HEAD", intern = TRUE),
    if (length(system("git status --porcelain --untracked-files=no", intern = TRUE))) "(uncommitted changes)",
    "; knowledge", as.character(utils::packageVersion("knowledge")), "\n\n")
for (i in seq_along(f)) cat(sprintf("%-15s sha256 %s  %s\n", names(f)[i], as.character(openssl::sha256(file(f[[i]]))),
                                    basename(f[[i]])))

# ---- knowledge's files, whole: the reader refuses none of them -------------------------------
t0 <- Sys.time()
all <- pk_records_fdis(f[["passes"]], f[["pass_catch"]], f[["sites"]], f[["codes"]], survey = "fdis")
cat("\nreader, every kept pass in the province:", nrow(all), "rows,", length(unique(all$KEY)), "passes in",
    length(unique(all$visit)), "visits at", length(unique(all$site)), "sites,",
    round(as.numeric(difftime(Sys.time(), t0, units = "secs")), 1), "s\n")
blank_all <- is.na(all$taxon)
cat("  no-taxon rows: 0", sum(blank_all & all$detected %in% 0), "; NA", sum(blank_all & is.na(all$detected)),
    " | caught rows", sum(all$detected %in% 1), "(count unknown on", sum(all$detected %in% 1 & is.na(all$count)), ")",
    " | rows for a species a code hid", sum(!is.na(all$taxon) & is.na(all$detected)), "\n")
cat("  visits that are their own site (no usable point):", length(unique(all$visit[all$site == all$visit])),
    "; passes with no date:", sum(is.na(all$start[!duplicated(all$KEY)])),
    "; with no effort:", sum(is.na(all$effort[!duplicated(all$KEY)])), "\n")
rm(all)

# ---- knowledge's files, cut to the group ------------------------------------------------------
rd <- function(p) utils::read.csv(p, colClasses = "character", na.strings = "")
sites <- rd(f[["sites"]])
keep <- sites$site_visit[sites$watershed_group_code %in% group]
cut <- function(x) x[x$site_visit %in% keep, ]
dir_cut <- tempfile("fdis_cut")
dir.create(dir_cut)
cut_path <- function(nm) file.path(dir_cut, basename(f[[nm]]))
for (nm in c("passes", "pass_catch", "sites")) {
  utils::write.csv(cut(rd(f[[nm]])), cut_path(nm), row.names = FALSE, na = "")
}

# The owner's overlay (fish-detection/scripts/fdis_functions.R, fdis_overlay at 9f3efd3)
codes <- rd(f[["codes"]])
overlay <- data.frame(code = c("SP", "AF", "WF", "TR", "SLV"), add = c("EB;MW", "EB;MW", "MW", "EB", "EB"))
stopifnot(all(overlay$code %in% codes$code))
codes_over <- codes
i <- match(overlay$code, codes_over$code)
old <- ifelse(is.na(codes_over$blocks_absence_of[i]), "", codes_over$blocks_absence_of[i])
codes_over$blocks_absence_of[i] <- ifelse(nzchar(old), paste(old, overlay$add, sep = ";"), overlay$add)
path_over <- file.path(dir_cut, "codes_overlay.csv")
utils::write.csv(codes_over, path_over, row.names = FALSE, na = "")

unexplained <- character()
explain <- function(n, what) if (n > 0) unexplained <<- c(unexplained, paste(n, what))

read <- function(codes_path) {
  pk_records_fdis(cut_path("passes"), cut_path("pass_catch"), cut_path("sites"), codes_path, survey = "fdis")
}
t0 <- Sys.time()
x <- read(f[["codes"]])
cat("\nreader, knowledge's code table:", nrow(x), "rows,", length(unique(x$KEY)), "passes in",
    length(unique(x$visit)), "visits,", round(as.numeric(difftime(Sys.time(), t0, units = "secs")), 1), "s\n")
xo <- read(path_over)
cat("reader, with the owner's overlay:", nrow(xo), "rows\n")

# ---- the owner's tables, cut to the group -------------------------------------------------------
pp <- as.data.frame(arrow::read_parquet(f[["owner_passes"]]))
pp <- pp[pp$watershed_group_code %in% group, ]
pcat <- as.data.frame(arrow::read_parquet(f[["owner_catch"]]))
pcat <- pcat[pcat$KEY %in% pp$KEY, ]
cat("the owner's tables:", nrow(pp), "passes in", length(unique(pp$site_visit)), "visits\n")

# ---- 1. the passes ----------------------------------------------------------------------------
cat("\n== 1. passes\n")
u <- x[!duplicated(x$KEY), ]
only_peek <- setdiff(u$KEY, pp$KEY)
only_owner <- setdiff(pp$KEY, u$KEY)
cat("passes only in the reader:", length(only_peek), " only in the owner's tables:", length(only_owner), "\n")
if (length(only_peek)) print(head(only_peek, 10))
explain(length(only_peek), "passes only in the reader")
moved <- pp$site_visit[pp$KEY %in% only_owner]
placed <- sites$watershed_group_code[match(moved, sites$site_visit)]
cat("  of the owner's, in a visit knowledge's newer placement puts outside", group, ":",
    sum(moved %in% sites$site_visit & !placed %in% group), "\n")
if (length(only_owner)) {
  print(data.frame(KEY = only_owner, visit = moved, group_now = placed))
}
explain(sum(!(moved %in% sites$site_visit & !placed %in% group)), "passes only in the owner's tables, still in the group")
both <- intersect(u$KEY, pp$KEY)
a <- u[match(both, u$KEY), ]
b <- pp[match(both, pp$KEY), ]
differ <- function(name, ours, theirs) {
  d <- !(ours == theirs | (is.na(ours) & is.na(theirs)))
  d[is.na(d)] <- TRUE
  cat(sprintf("  %-15s %5d of %d differ\n", name, sum(d), length(d)))
  invisible(which(d))
}
d_rep <- differ("replicate", a$replicate, as.character(b$pass_index))
d_visit <- differ("visit", a$visit, b$site_visit)
owner_site <- ifelse(is.na(b$site_id), b$site_visit, b$site_id)
d_site <- differ("site", a$site, owner_site)
d_date <- differ("date", format(a$start, "%Y-%m-%d"), ifelse(b$flag_junk_date, NA, b$date))
d_eff <- differ("fishing time", a$effort, b$fishing_time_s)
d_len <- differ("fished length", a$fished_length_m, b$fished_length_m)
d_area <- differ("area", a$area_m2, b$area_m2)
# one unit in the last place of the owner's value, measured, not a tolerance standing in for it
ulp <- 2^(floor(log2(abs(b$area_m2))) - 52)
last_digit <- !is.na(a$area_m2) & !is.na(b$area_m2) & b$area_m2 != 0 & abs(a$area_m2 - b$area_m2) == ulp
zero_width <- a$fished_width_m %in% 0 & is.na(b$fished_width_m)
cat("    of them one unit in the last binary digit:", sum(last_digit[d_area]), "; a width of 0:",
    sum(zero_width[d_area]), "\n")
d_area <- d_area[!last_digit[d_area] & !zero_width[d_area]]
said <- c(d_rep = "replicate", d_visit = "visit", d_site = "site", d_date = "date", d_eff = "fishing time",
          d_len = "fished length", d_area = "area")
for (d in names(said)) explain(length(get(d)), paste("passes whose", said[[d]], "differs"))
if (length(d_site)) print(data.frame(KEY = a$KEY, ours = a$site, theirs = owner_site)[head(d_site, 10), ])
if (length(d_date)) print(data.frame(KEY = a$KEY, ours = a$start, theirs = b$date)[head(d_date, 10), ])
if (length(d_eff)) print(data.frame(KEY = a$KEY, ours = a$effort, theirs = b$fishing_time_s)[head(d_eff, 10), ])
if (length(d_len)) {
  print(data.frame(KEY = a$KEY, ours = a$fished_length_m, theirs = b$fished_length_m)[head(d_len, 10), ])
}
if (length(d_area)) print(data.frame(KEY = a$KEY, ours = a$area_m2, theirs = b$area_m2)[head(d_area, 10), ])

# ---- 2. what a pass with no fish says ---------------------------------------------------------
cat("\n== 2. passes with no fish\n")
blank <- x[is.na(x$taxon), ]
ours_status <- ifelse(u$KEY %in% blank$KEY[blank$detected %in% 0], "nfc",
                      ifelse(u$KEY %in% blank$KEY[is.na(blank$detected)], "no_record", "fish"))
theirs_status <- pp$pass_status[match(u$KEY, pp$KEY)]
print(table(reader = ours_status, owner = theirs_status, useNA = "ifany"))
# a pass only one side holds is counted in section 1; here only the passes both hold
held <- !is.na(theirs_status)
agree <- held & (ours_status == theirs_status | (ours_status == "no_record" & theirs_status == "unknown"))
explain(sum(held & !agree), "passes whose status differs")

# ---- 3. the catch -----------------------------------------------------------------------------
cat("\n== 3. catch by pass and code\n")
ours_catch <- x[x$detected %in% 1, c("KEY", "taxon", "count")]
theirs_catch <- pcat[pcat$caught, c("KEY", "species_code", "n_caught")]
names(theirs_catch) <- c("KEY", "taxon", "count")
m <- merge(ours_catch, theirs_catch, by = c("KEY", "taxon"), all = TRUE, suffixes = c("_ours", "_theirs"))
m$cause <- ifelse(is.na(m$count_ours) & !paste(m$KEY, m$taxon) %in% paste(ours_catch$KEY, ours_catch$taxon),
                  "only in the owner's tables",
                  ifelse(!paste(m$KEY, m$taxon) %in% paste(theirs_catch$KEY, theirs_catch$taxon), "only in the reader",
                         ifelse((is.na(m$count_ours) & is.na(m$count_theirs)) |
                                  (!is.na(m$count_ours) & !is.na(m$count_theirs) & m$count_ours == m$count_theirs),
                                "same", "count differs")))
print(table(m$cause))
if (any(m$cause != "same")) print(head(m[m$cause != "same", ], 20))
explain(sum(m$cause != "same" & !(m$cause == "only in the owner's tables" & m$KEY %in% only_owner)),
        "catch rows that differ on a pass both hold")

# ---- 4. species a code hid --------------------------------------------------------------------
cat("\n== 4. rows for a species a code hid\n")
hidden <- function(y) {
  h <- y[!is.na(y$taxon) & is.na(y$detected), c("KEY", "taxon")]
  paste(h$KEY, h$taxon)
}
h_k <- hidden(x)
h_o <- hidden(xo)
cat("with knowledge's table:", length(h_k), " with the overlay:", length(h_o), "\n")
extra <- sub(".* ", "", setdiff(h_o, h_k))
cat("added by the overlay, by species:\n")
print(table(extra))
explain(sum(!h_k %in% h_o), "rows hidden with knowledge's table and not with the overlay")
explain(sum(!extra %in% c("EB", "MW")), "rows the overlay adds for a species other than EB and MW")

# The owner's own reading of the four species its report used (fdis_detect(), with the overlay),
# run on the owner's catch: the same rules, on its inputs
sp <- c("WCT", "BT", "EB", "MW")
caught <- pcat[pcat$caught, ]
units <- data.frame(site_visit = pp$KEY, watershed_group_code = pp$watershed_group_code, year = pp$year,
                    catch_status = ifelse(pp$pass_status %in% c("fish", "nfc"), "fish", "unknown"))
fish0 <- data.frame(site_visit = character(), species_code = character(), length_mm = numeric())
breaks0 <- data.frame(species_group = character(), size_class = character(), length_min_mm = numeric(),
                      length_max_mm = numeric())
det <- as.data.frame(knowledge::knw_fdis_species(
  units, data.frame(site_visit = caught$KEY, species_code = caught$species_code, n_caught = caught$n_caught,
                    n_measured = caught$n_measured), fish0, codes_over, breaks0, species = sp
))
theirs_hidden <- paste(det$site_visit, det$species_code)[det$status == "blocked"]
ours_hidden <- h_o[sub(".* ", "", h_o) %in% sp]
cat("the four species, blocked: reader with overlay", length(ours_hidden), "; the owner's tables", length(theirs_hidden),
    "; only in the reader", length(setdiff(ours_hidden, theirs_hidden)), "; only in the owner's tables",
    length(setdiff(theirs_hidden, ours_hidden)), "\n")
print(table(status = det$status, species = det$species_code))
# The owner's rows on a pass the reader's cut does not hold are counted with that pass, above
theirs_kept <- theirs_hidden[!sub(" .*", "", theirs_hidden) %in% only_owner]
explain(length(setdiff(ours_hidden, theirs_hidden)) + length(setdiff(theirs_kept, ours_hidden)),
        "rows for the four species hidden on one side only")

# ---- 5. a removal history from the group ------------------------------------------------------
cat("\n== 5. into a removal history\n")
# passes are numbered across a visit's methods, so a visit is chosen by its count of method-1 passes,
# not by holding a pass numbered 3: some visits record each pass under its own method number
one <- x[!duplicated(x$KEY) & x$method_number %in% 1, ]
n_method1 <- table(one$visit)
third <- names(n_method1)[n_method1 >= 3]
spread <- tapply(x$method_number[!duplicated(x$KEY)], x$visit[!duplicated(x$KEY)],
                 function(m) length(m) >= 3 && !anyNA(m) && !anyDuplicated(m))
cat("site visits with three or more passes, each under its own method number:", sum(spread), "\n")
multi <- x[x$visit %in% third & x$method_number %in% 1, ]
h <- pk_history_build(multi, taxon = "BT", visit = "replicate", count = TRUE)
cat("site visits with three or more passes of method 1:", nrow(h), "; with a BT catch known on its first three:",
    sum(stats::complete.cases(h[, 1:3])), "\n")

cat("\n== differences with no cause:", if (length(unexplained)) "" else "none", "\n")
if (length(unexplained)) {
  cat(paste0("  ", unexplained, "\n"), sep = "")
  stop("differences with no cause; see above")
}
