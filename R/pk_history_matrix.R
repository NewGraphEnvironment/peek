#' Build the species by units matrix that richness is estimated from
#'
#' Turns a table of detection records into the matrix [pk_fit_richness()] takes: one row per
#' taxon and one column per unit, 1 where the unit detected the taxon and 0 where it was
#' surveyed and did not. A unit is a site for as long as it was surveyed.
#'
#' @section What a unit is:
#' Each `site` of the table is one unit, with all its visits and replicates read together: a
#' taxon found on any of them was found there. The estimate takes units as independent, and
#' repeat visits to one site are not: a species absent from the site is missed on every one of
#' them, so counting each visit as a unit makes a survey look larger than it is.
#'
#' To have another unit, make it the table's `site` first, with [pk_history_units()]:
#' \itemize{
#'   \item `by`, a column that names a round of the survey: a site in one round, such as one
#'     year.
#'   \item `cuts`, days of the year: a site in one season.
#'   \item `by = "visit"`: each visit a unit of its own, which are then not independent. It
#'     must be the first step, since `pk_history_units()` takes a table once: a visit within a
#'     season cannot be made a unit this way.
#' }
#' Units of several rounds or seasons at one site are repeat looks at it too.
#'
#' A site visited more often, or for longer, is a unit with more effort and detects more. The
#' matrix does not say which those are, and how unequal effort moves the estimate has not been
#' measured.
#'
#' @section Which taxa are rows:
#' The table holds each taxon as its source wrote it, so nothing here can tell a species from a
#' genus, a code that stands for a group, or the label of a set-up picture. List what the table
#' names with `unique(x$taxon)` and leave out what is not a species. A genus given beside one of
#' its own species may count one animal twice. Two names used for one species count it twice too:
#' make them one first, with [pk_records_pool()].
#'
#' A name in no row of the table gets a row of zeros and a warning, since a misspelt name and a
#' species never seen look the same. It adds nothing to the estimate.
#'
#' @section Cells that are not known:
#' A cell is 1 if any of the site's survey units detected the taxon; otherwise it is unknown if
#' any of them cannot say (see "What a cell holds" in [pk_history_build()]), and otherwise 0. The
#' estimate has no place for an unknown cell, so a table that gives one is refused, and the
#' message counts the sites and says which taxa. There are two ways on:
#' \itemize{
#'   \item Leave the taxon out of `taxa`, where few taxa are unknown.
#'   \item `drop_unknown = TRUE` leaves out every site with an unknown cell, with a warning that
#'     counts them. Those sites may differ from the rest: a site where a fish could not be
#'     identified had a fish.
#' }
#'
#' @param x A data frame of detection records from one survey: see [pk_records_check()], which
#'   is run first.
#' @param taxa The taxa to have as rows, as the table writes them: one string or more. A name
#'   given twice is one row.
#' @param drop_unknown `TRUE` leaves out the sites with an unknown cell; `FALSE`, the default,
#'   stops where there is one. See "Cells that are not known".
#'
#' @return An integer matrix of 0 and 1, with one row per taxon, in the order of `taxa`, and one
#'   column per site, in the text order of the sites' names. A site that detected none of `taxa`
#'   is a column of zeros. A table with no rows gives no columns.
#'
#' @seealso [pk_fit_richness()], [pk_history_units()], [pk_history_build()] for one taxon's
#'   history, [pk_records_pool()], [pk_records_check()]
#' @export
#' @examples
#' # the example camera survey: seven places. Its labels include one that is not an animal
#' x <- pk_records_wi(system.file("extdata", "wi_example", package = "peek"), survey = "example")
#' taxa <- setdiff(unique(x$taxon), c(NA, "Setup_Pickup"))
#' pk_history_matrix(x, taxa)
#'
#' # each visit a unit, which the estimate would wrongly take as independent
#' dim(pk_history_matrix(pk_history_units(x, by = "visit"), taxa))
#'
#' # a simulated survey of 20 species at 40 camera stations, written out as records: a row for
#' # each detection, and one with no taxon for a station that detected nothing
#' set.seed(1)
#' y <- pk_sim_richness(n_species = 20, n_site = 40, p = c(rep(0.4, 5), rep(0.03, 15)))
#' seen <- which(y == 1, arr.ind = TRUE)
#' empty <- which(colSums(y) == 0)
#' no_time <- as.POSIXct(NA, tz = "UTC")
#' records <- data.frame(
#'   survey = "simulated", site = sprintf("station %02d", c(seen[, 2], empty)), visit = "1",
#'   replicate = NA_character_, start = no_time, end = no_time, effort = NA_real_,
#'   effort_unit = NA_character_, time = no_time,
#'   taxon = c(sprintf("species %02d", seen[, 1]), rep(NA, length(empty))),
#'   detected = rep(c(1L, 0L), c(nrow(seen), length(empty))), count = NA_real_
#' )
#' m <- pk_history_matrix(records, taxa = sort(unique(records$taxon)))
#' dim(m) # a species never detected is in no record, so it has no row
#'
#' if (requireNamespace("iNEXT", quietly = TRUE) && utils::packageVersion("iNEXT") >= "3.0.0") {
#'   pk_fit_richness(m)$estimates
#' }
pk_history_matrix <- function(x, taxa, drop_unknown = FALSE) {
  taxa <- matrix_taxa(taxa)
  chk::chk_flag(drop_unknown)
  x <- pk_records_check(x)
  if (!nrow(x)) return(matrix(integer(), length(taxa), 0L, dimnames = list(taxa, NULL)))
  history_one_survey(x)
  ui <- records_unit_key(x)
  site <- x$site[!duplicated(ui)]
  sites <- history_sorted(site)
  one <- rep("all", length(site))
  cells <- vapply(taxa, function(taxon) {
    as.vector(history_fill(site, one, history_state(x, ui, taxon)$state, sites, "all"))
  }, integer(length(sites)))
  out <- matrix(cells, length(taxa), length(sites), byrow = TRUE, dimnames = list(taxa, sites))

  # a name the table never holds has no unit that could not assess it, only units that could
  # not say of anything, so a misspelt one would refuse the table: it is a row of zeros
  unseen <- !taxa %in% x$taxon
  if (any(unseen)) {
    warning(
      "No row of `x` names the taxon ", paste0("\"", taxa[unseen], "\"", collapse = ", "),
      ", so its row holds no detection.", call. = FALSE
    )
    out[unseen, ] <- 0L
  }

  unknown <- is.na(out)
  gone <- colSums(unknown) > 0
  if (!any(gone)) return(out)
  if (!drop_unknown) {
    n <- rowSums(unknown)
    chk::abort_chk(
      "`x` cannot say whether a taxon was detected at ", sum(gone), " of ", length(sites), " sites: ",
      paste0("\"", records_text(taxa[n > 0]), "\" at ", n[n > 0], collapse = ", "), ". Leave the taxon out of ",
      "`taxa`, or leave those sites out with `drop_unknown = TRUE`.", tidy = FALSE
    )
  }
  if (all(gone)) {
    chk::abort_chk("Every site has a taxon it cannot say was detected, so with `drop_unknown = TRUE` no site is left.")
  }
  warning(
    sum(gone), " of ", length(sites), " sites left out, where a taxon may or may not have been detected.", call. = FALSE
  )
  out[, !gone, drop = FALSE]
}

# The taxa asked for, checked: each name once, in the order given. `match()` holds a name's
# Latin-1 and UTF-8 spellings as one in every locale, and so does `unique()`.
matrix_taxa <- function(taxa) {
  chk::chk_character(taxa)
  chk::chk_not_empty(taxa)
  chk::chk_not_any_na(taxa)
  # bytes that are not valid text in this locale are a name, not white space, and warn
  if (any(suppressWarnings(grepl("^[\\h\\v]*$", taxa, perl = TRUE)))) {
    chk::abort_chk("`taxa` has a name that is empty or white space alone.")
  }
  unique(as.character(taxa))
}
