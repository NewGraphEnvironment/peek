# knowledge's per-pass electrofishing files, written by hand to a temporary directory in the
# shapes knowledge writes them (`knw_fdis_passes()`, its `fdis_sites.csv`, its species-code
# table), so every rule of `pk_records_fdis()` has a case with a known answer.
#
# Seven site visits:
#   1_1_1  three passes of one method: BT caught on each (10, 5, 2), CT on pass 1 (hides WCT)
#   2_1_1  one pass, "no fish caught"
#   3_1_1  one pass with no catch record
#   4_1_1  two methods: method 1 hauls 1 and 2 catch DV, method 2 haul 1 catches DV and AF
#   5_1_1  no usable UTM point (flagged, with numbers present), no fishing time, an RB catch of
#          unknown size
#   6_1_1  a junk date, "no fish caught"
#   7_1_1  a pass recording a fish and "no fish caught" both, and an SLV caught
fdis_tables <- function() {
  passes <- data.frame(
    KEY = c("1_1_1_1_1", "1_1_1_1_2", "1_1_1_1_3", "2_1_1_1_1", "3_1_1_1_1",
            "4_1_1_1_1", "4_1_1_1_2", "4_1_1_2_1", "5_1_1_1_1", "6_1_1_1_1", "7_1_1_1_1"),
    site_visit = c("1_1_1", "1_1_1", "1_1_1", "2_1_1", "3_1_1", "4_1_1", "4_1_1", "4_1_1", "5_1_1",
                   "6_1_1", "7_1_1"),
    pass_index = c(1L, 2L, 3L, 1L, 1L, 1L, 2L, 3L, 1L, 1L, 1L),
    n_pass = c(3L, 3L, 3L, 1L, 1L, 3L, 3L, 3L, 1L, 1L, 1L),
    method_number = c(1L, 1L, 1L, 1L, 1L, 1L, 1L, 2L, 1L, 1L, 1L),
    haul_or_pass = c(1L, 2L, 3L, 1L, 1L, 1L, 2L, 1L, 1L, 1L, 1L),
    date = c("2010-08-01", "2010-08-01", "2010-08-01", "2011-07-15", "2011-07-16", "2012-09-02",
             "2012-09-02", "2012-09-03", "2013-08-20", "200-07-17", "2014-06-30"),
    fishing_time_s = c(600, 550, 500, 300, 250, 400, 380, 900, NA, 320, 700),
    fished_length_m = c(100, 100, 100, 50, NA, 80, 80, 80, 60, 40, 120),
    fished_width_m = c(5, 5, 5, 3, NA, 4, 4, 4, 2, 3, 6),
    area_m2 = c(500, 500, 500, 150, NA, 320, 320, 320, 120, 120, 720),
    flag_effort_sentinel = c(rep(FALSE, 8), TRUE, FALSE, FALSE),
    pass_status = c("fish", "fish", "fish", "nfc", "no_record", "fish", "fish", "fish", "fish", "nfc", "fish"),
    flag_nfc_conflict = c(rep(FALSE, 10), TRUE),
    stringsAsFactors = FALSE
  )
  pass_catch <- data.frame(
    KEY = c("1_1_1_1_1", "1_1_1_1_1", "1_1_1_1_2", "1_1_1_1_3", "4_1_1_1_1", "4_1_1_1_2", "4_1_1_2_1",
            "4_1_1_2_1", "5_1_1_1_1", "7_1_1_1_1"),
    site_visit = c("1_1_1", "1_1_1", "1_1_1", "1_1_1", "4_1_1", "4_1_1", "4_1_1", "4_1_1", "5_1_1", "7_1_1"),
    species_code = c("BT", "CT", "BT", "BT", "DV", "DV", "AF", "DV", "RB", "SLV"),
    n_counted = c(10, 1, 5, 2, 3, 1, 2, 4, NA, 1),
    n_measured = c(4L, 0L, 0L, 0L, 3L, 1L, 0L, 4L, 0L, 1L),
    n_caught = c(10, 1, 5, 2, 3, 1, 2, 4, NA, 1),
    flag_count_sentinel = c(rep(FALSE, 8), TRUE, FALSE),
    flag_counts_lt_measured = FALSE,
    stringsAsFactors = FALSE
  )
  sites <- data.frame(
    site_visit = c("1_1_1", "2_1_1", "3_1_1", "4_1_1", "5_1_1", "6_1_1", "7_1_1"),
    watershed_group_code = "ELKR",
    utm_zone = c("11", "11", "11", "11", "11", "11", "11"),
    utm_easting = c("600000", "600000", "601000", "602000", "603000", "604000", "605000"),
    utm_northing = c("5500000", "5500000", "5501000", "5502000", "5503000", "5504000", "5505000"),
    year = c("2010", "2011", "2011", "2012", "2013", "200", "2014"),
    catch_status = c("fish", "zero", "unknown", "fish", "fish", "zero", "fish"),
    flag_no_utm = c(FALSE, FALSE, FALSE, FALSE, TRUE, FALSE, FALSE),
    flag_junk_date = c(FALSE, FALSE, FALSE, FALSE, FALSE, TRUE, FALSE),
    stringsAsFactors = FALSE
  )
  codes <- data.frame(
    code = c("BT", "DV", "SLV", "WCT", "CT", "RB", "AF", "LSU", "NFC", "ANODON"),
    name = c("Bull Trout", "Dolly Varden", "Char, General", "Westslope Cutthroat Trout", "Cutthroat Trout",
             "Rainbow Trout", "All Fish", "Largescale Sucker", "No Fish Caught", "Floater Mussel"),
    catch_class = c(rep("fish", 8), "zero_catch", "not_fish"),
    species_group = c("char", "char", "char", NA, NA, NA, NA, NA, NA, NA),
    blocks_absence_of = c(NA, NA, NA, NA, "WCT", NA, "BT;RB;WCT;char", NA, NA, NA),
    stringsAsFactors = FALSE
  )
  list(passes = passes, pass_catch = pass_catch, sites = sites, codes = codes)
}

# The tables written as CSV, as knowledge writes them (missing as empty), into a fresh
# directory. Returns the four paths, named as `pk_records_fdis()` takes them.
fdis_files <- function(tables = fdis_tables(), dir = tempfile("fdis")) {
  dir.create(dir)
  names_on_disk <- c(passes = "fdis_passes.csv", pass_catch = "fdis_pass_catch.csv",
                     sites = "fdis_sites.csv", codes = "fdis_species_codes.csv")
  paths <- file.path(dir, names_on_disk[names(tables)])
  for (i in seq_along(tables)) utils::write.csv(tables[[i]], paths[i], row.names = FALSE, na = "")
  stats::setNames(as.list(paths), names(tables))
}

# The reader on hand-written files: `tables` edited by the caller, then read back.
read_fdis <- function(tables = fdis_tables(), ...) {
  f <- fdis_files(tables)
  pk_records_fdis(f$passes, f$pass_catch, f$sites, f$codes, survey = "fdis", ...)
}

# The rows of one pass, keyed by taxon ("" for the no-taxon row): detected and count.
pass_rows <- function(x, key) {
  r <- x[x$KEY == key, ]
  r <- r[order(r$taxon, method = "radix", na.last = FALSE), ]
  data.frame(taxon = ifelse(is.na(r$taxon), "", r$taxon), detected = r$detected, count = r$count,
             stringsAsFactors = FALSE, row.names = NULL)
}

# The rows of a pass that caught 2 of one char code and nothing else.
char_caught <- function(code) {
  either <- c("BT/DV", "DV/BT", "DVxBT")
  t <- fdis_tables()
  t$codes <- rbind(t$codes, data.frame(code = either, name = either, catch_class = "fish",
                                       species_group = "char", blocks_absence_of = NA))
  t$pass_catch$species_code[t$pass_catch$KEY == "1_1_1_1_3"] <- code
  pass_rows(read_fdis(t), "1_1_1_1_3")
}

# A sites x passes matrix of catches of one taxon written out as knowledge's files: one site
# visit per row, one pass per column, each at its own UTM point. A pass that caught none is
# "no fish caught". The answer the reader must give back is the matrix itself.
fdis_from_catches <- function(y, taxon = "BT") {
  t <- fdis_tables()
  n_site <- nrow(y)
  n_pass <- ncol(y)
  visit <- rep(sprintf("%d_1_1", seq_len(n_site)), each = n_pass)
  haul <- rep(seq_len(n_pass), n_site)
  key <- paste(visit, 1L, haul, sep = "_")
  caught <- as.vector(t(y))
  t$passes <- data.frame(
    KEY = key, site_visit = visit, pass_index = haul, n_pass = n_pass, method_number = 1L, haul_or_pass = haul,
    date = "2015-08-10", fishing_time_s = 300, fished_length_m = 50, fished_width_m = 4, area_m2 = 200,
    flag_effort_sentinel = FALSE, pass_status = ifelse(caught > 0, "fish", "nfc"), flag_nfc_conflict = FALSE,
    stringsAsFactors = FALSE
  )
  hit <- caught > 0
  t$pass_catch <- data.frame(
    KEY = key[hit], site_visit = visit[hit], species_code = rep(taxon, sum(hit)), n_counted = caught[hit],
    n_measured = rep(0L, sum(hit)), n_caught = caught[hit], flag_count_sentinel = rep(FALSE, sum(hit)),
    flag_counts_lt_measured = rep(FALSE, sum(hit)),
    stringsAsFactors = FALSE
  )
  t$sites <- data.frame(
    site_visit = sprintf("%d_1_1", seq_len(n_site)), watershed_group_code = "ELKR", utm_zone = "11",
    utm_easting = as.character(600000 + 100 * seq_len(n_site)), utm_northing = "5500000", year = "2015",
    catch_status = "fish", flag_no_utm = FALSE, flag_junk_date = FALSE, stringsAsFactors = FALSE
  )
  t
}
