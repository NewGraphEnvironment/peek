#' Read a Wildlife Insights bundle into detection records
#'
#' Reads the public download of a Wildlife Insights camera-trap project (its `projects.csv`,
#' `cameras.csv`, `deployments.csv` and `images.csv`) and returns the detection-record table:
#' one survey unit per camera deployment, and one row for each taxon it detected at each
#' second. The checks the bundle needs before a fit, none of which needs the network, come
#' back with it.
#'
#' @section What a row is:
#' A deployment is a visit, named by its `deployment_id`, and its site is its place name,
#' trimmed of surrounding spaces. A camera swapped at one place is two visits at one site. A
#' deployment with no place name, as every fuzzed deployment is (Wildlife Insights hides the
#' place of one that recorded a threatened species), is its own site, named by its
#' `deployment_id`. `start` and `end` are the deployment's dates as written, on the cameras'
#' clock, and moved to UTC where an offset is given; an end written at midnight (`00:00:00`) is a
#' date, so the deployment runs to the last second of that date on the camera's clock. `effort`
#' is `end` minus `start`, in days. `utc_offset` is the hours the camera's clock was ahead of
#' UTC, `NA` where not given (see the next section).
#'
#' Every image that is not blank is a detection of its taxon at its `timestamp`: the genus and
#' species where both are given, and otherwise the label Wildlife Insights wrote
#' (`common_name`), so an animal identified only to its family, a person setting up the camera
#' (`Setup_Pickup`) or a vehicle are rows too, under their labels. Choose the taxon when you
#' build a history. An image is blank when its label is `Blank`, or `No CV Result` or
#' `CV Failed` (Wildlife Insights' model returned nothing). A species epithet written with its
#' genus's initial ("U. arctos" under *Ursus*) loses the initial. Names are otherwise kept as
#' written: a names file is joined by the caller.
#'
#' Rows naming one taxon at one second of a deployment, from a burst of images or from one
#' image written as several rows, are one row. Its `count` adds up `number_of_objects` over the
#' rows of each image, which are different animals, and keeps the largest total among the
#' images of that second, which show the same animals again. A count no row of the second gives
#' is `NA`.
#'
#' A deployment with no detection keeps one row with no taxon and `detected` 0.
#'
#' @section The cameras' clock:
#' A camera writes its own clock, set to some time zone, and a bundle does not say which. peek's
#' table holds instants in UTC, so `utc_offset` gives the hours each camera's clock was ahead of
#' UTC: negative west of Greenwich (-6 in Costa Rica), 0 for a camera set to UTC. It is the
#' offset of the clock as it was set, not the place's time zone on the day: a camera not changed
#' for daylight saving keeps one offset throughout. Give one number for every deployment, or a
#' numeric vector named by `deployment_id` with one for each (a deployment a fix drops may be
#' named), from -12 to 14.
#'
#' The move to UTC is the read's last step, after the end at midnight, the drops, the merge and
#' the checks, so each of them reads the camera's own dates. It moves `start`, `end` and `time`,
#' and `start` and `end` in `attr(x, "deployments")`, and leaves `effort` as it was. Each row
#' carries its deployment's offset in `utc_offset`.
#'
#' Left out, the times are the cameras' clocks, as written, and `utc_offset` is `NA`. A history
#' or a tally of effort can be built from them, but [pk_history_times()] stops on them, since
#' it reads each time as an instant in UTC and moves it by the site's longitude: a camera's own
#' clock would be moved twice. Either way the steps that cut time into days
#' ([pk_history_build()], [pk_history_units()], [pk_effort_tally()]) cut it at the cameras'
#' midnight, so the offset changes none of their days.
#'
#' @section What is dropped, and counted:
#' A detection that cannot be placed in a deployment is dropped, and the checks count it: an
#' image whose deployment is not in `deployments.csv`, one with no timestamp, one not blank
#' that names no taxon and no label, and one timed before its deployment's start or after its
#' end. Set-up shots taken before a camera's recorded start are most of the last.
#'
#' `attr(x, "dropped")` lists them, one row per row of `images.csv`, before the rows of one second
#' become one, with no rows where nothing was dropped: `deployment_id`, `image_id`, `filename`,
#' `time`, `taxon` (as the table's), `count` (the row's own `number_of_objects`), `utc_offset`, and
#'
#' - `reason`, the name of its check after `rec_`: `orphan` (its deployment is not in
#'   `deployments.csv`; blank pictures too), `no_timestamp`, `no_name`, `outside`, or `model_only`
#'   where `model_only = "drop"` (next section). A row with two reasons is under the first of these.
#' - `side` and `gap_days`, for an `outside` row: `before` its deployment's start or `after` its
#'   end, and how many days from it.
#'
#' `time` is moved to UTC as the table's is, but an `orphan`'s is as the camera wrote it, since its
#' deployment's offset is not known. The rows follow the deployments, then time, with the orphans
#' last. The pictures a `drop` or a `drop_files` fix leaves out are not listed.
#'
#' To put a picture back, correct what dropped it with a fix (its deployment's dates, or a clock
#' that reset: see "Fixes") and read the bundle again. A row added to the table by hand must meet
#' [pk_records_check()], which refuses a time outside its unit's `start` and `end` and two rows of
#' one taxon at one second.
#'
#' @section Identifications no person made:
#' Wildlife Insights' model names what it sees in a picture, and a person may then confirm or
#' change it. An image whose `identified_by` is `Computer vision` was named by the model alone.
#' With `model_only = "keep"`, the default, it is a detection like any other. With `"drop"` it is
#' left out, before the rows of one second become one, so a second a person also identified
#' keeps the person's taxon and count. The check `rec_model_only` counts the rows left out. The
#' camera was still out, so a deployment left with no detection keeps its row with no taxon: a
#' picture nobody reviewed is then read as nothing seen. Rows written by `Batch Upload`, and rows
#' with no `identified_by`, are kept: who identified them is not recorded. The check `id_model` counts the images of
#' an animal species the model alone named, whichever is chosen.
#'
#' @section What stops the read:
#' Only what would make the table wrong: a missing file; a file that is not clean CSV in UTF-8
#' (a line or a quoted field cut short, a stray quote, a record with more or fewer fields than
#' its header, a header that repeats a column, lines ended by a carriage return alone, a NUL
#' byte, text that is not UTF-8); image files split as
#' `images_0.csv`, `images_1.csv`, ... that do not share one header, skip a number, or sit
#' beside an `images.csv`; a column the reader reads that is missing; a filled date, number or
#' flag that does not parse, or a count that is not a whole number; an `is_blank` that
#' disagrees with the label; a `class` that is
#' neither a taxon nor one of the model's codes; a repeated `deployment_id`; no deployment at
#' all; a deployment with no start or end, or ending before it starts; a deployment with no
#' place name whose `deployment_id` is another deployment's place name; and a fix that does not
#' fit the bundle.
#'
#' @section The checks:
#' `attr(x, "checks")` is a table with one row per check: `id`, `group` (`read`,
#' `coordinates`, `time`, `effort`, `equipment`, `identifications`, `records`), `check`, `value`,
#' `verdict` (`pass`, `found` or `info`) and `n`, the count `value` states first. A `found` row
#' is worth reading before a fit: a place with two coordinates or two names on one point,
#' deployments that overlap at one place, a deployment with more than half its images outside
#' its dates (its clock set wrong?), images identified by the model alone, a label with no class
#' the reader has not seen before, no `utc_offset` given (`time_utc_offset`), and a deployment
#' whose offset is more than 4 hours from its longitude's, one hour for each 15 degrees, round
#' the clock (`time_offset_longitude`): no clock in the time zone database is set more than about
#' 3 hours from its place's, so such an offset may be given with its sign turned round, or be a
#' clock set to UTC far from Greenwich, which it also flags. A sign turned round whose offset
#' still lies within 4 hours of the longitude's is not seen.
#'
#' `time_shared_pictures` is `found` where two deployments hold a picture of one file name at one
#' second, by the times the cameras wrote: one camera's pictures filed under another as well,
#' which are then recorded at a place they were not taken at. It counts the pairs of deployments
#' and names the first five, with how many pictures each shares. Where part of a deployment is
#' another's, a `drop_files` fix leaves it out; where a whole deployment was uploaded twice, a
#' `drop` fix does (see "Fixes"). A file renamed when it was copied is not seen, nor is a picture
#' on a whole minute: cameras set to take one on the hour share names and times by chance, and some
#' cameras write no seconds.
#'
#' Whether a named
#' place lies inside its country or a protected area is not checked: that needs a boundary
#' file.
#'
#' `attr(x, "deployments")` holds one row per deployment, with its `site`, `placename`,
#' `longitude`, `latitude`, `fuzzed`, `camera_id`, `feature_type`, `event_name` (the bundle's
#' name for a round of deployments, such as a year), `start` and `end`, in UTC where an offset
#' was given, and `utc_offset`, for covariates and for grouping visits: [pk_history_units()]
#' makes a place in one round a unit, by the event name joined to the records by `visit`. A
#' fuzzed deployment's coordinates are not where it was.
#'
#' These two attributes and `dropped` (above) are read from the result as it comes back: taking
#' columns from the table, or running [pk_records_check()] on it, drops them.
#'
#' @section Fixes:
#' `fixes` corrects the bundle before it is read, one row per change, each with its reason:
#' `deployment_id`, `field`, `from`, `to` and `reason`. `field` is `start_date`, `end_date`,
#' `placename`, `longitude`, `latitude` or `feature_type`, and the deployment's value is set to
#' `to`, once `from` is checked against the bundle's own text (a place name as trimmed), so a fix
#' stops rather than land on a bundle that has changed under it; `timestamp`, which moves the
#' times of its pictures (below); `drop_files`, which leaves out a run of its pictures (below); or
#' `drop`, which removes the
#' deployment and its images (a deployment uploaded twice), with `from` and `to` empty. An
#' `accept` row is counted and changes nothing. Other columns are ignored, but for the two named
#' below, so pass only the bundle's own rows.
#'
#' A camera whose clock reset, as one can when its batteries are changed, writes times years from
#' the true ones, and its pictures are dropped as outside its deployment. A `timestamp` fix puts
#' them back: `from` is the time the camera wrote on one picture, `to` is that picture's true time,
#' and every picture of the deployment moves by the difference. Both are written
#' `YYYY-MM-DD HH:MM:SS`, on the camera's clock as `utc_offset` describes it, not in UTC. A `time`
#' in `attr(x, "dropped")` is what the camera wrote where the read was given no `utc_offset` and no
#' `timestamp` fix moved it; read with an offset, add `utc_offset` hours to it first.
#'
#' Where the clock reset part way through, two optional columns say which pictures move:
#' `window_from` and `window_to`, the first and last times to move, as the camera wrote them, both
#' included. An empty one is open, and both empty, or the columns left out, move the whole
#' deployment. A deployment may have several windows, each with its own fix. Every window is
#' matched on the times as written, before any is moved, so two resets to one date, whose
#' pictures carry the same times, cannot be told apart and move together.
#'
#' The read stops where a `timestamp` fix names a time no picture in its window has, where two
#' windows share a picture, where a window is given for another field, where the same deployment
#' is dropped, and where any picture it moves, a blank one too, falls on a date outside the
#' deployment's dates, as the other fixes leave them. A picture moved to a time on those dates but
#' before the start or after the end is dropped as `outside`, as any other is. The check
#' `read_fixes_timestamp` counts the pictures moved, and `read_fixes` the changes to a deployment.
#'
#' Pictures of one camera copied into another's folder before upload are in the bundle twice, once
#' at a place they were not taken at. A `drop_files` fix leaves them out of the deployment it names:
#' `from` and `to` are the first and last file names of the run, as `images.csv` writes them
#' (`filename`), both left out with every picture between them, blank or not. For one picture, give
#' its name twice. Give the names as text: a number does not keep a name's zeros or all its digits,
#' so the read stops on one (a CSV given by its path is read as text). Names are in the order of
#' their numbers, so `9.JPG` comes before `10.JPG`, and a run holds only names that differ from its
#' ends in nothing but their numbers. A video (`.MP4`) or a renamed copy (`IMG_0412 - Copy.JPG`)
#' between them stays, as does a picture with no file name, and one with a file name can have a fix
#' of its own: a deployment may have several. **A run takes every picture so numbered between its
#' ends**, the deployment's own too if any are there.
#'
#' The read stops where either name is not one of the deployment's pictures, where `from` comes
#' after `to`, where the two names differ in more than their numbers, where two runs share a
#' picture, where the runs hold all the deployment has or the same deployment is dropped (`drop` is
#' the fix for that), and where the names do not follow the order the pictures were taken in, by
#' the times the camera wrote. Where those times go back inside a run, because the clock reset or
#' the names started again, give one fix for each side of the step. Where one name stands at two
#' times, a name cannot say which picture is meant, and this fix cannot leave either out.
#'
#' Runs are left out before a `timestamp` fix moves any picture, so that fix must name a picture
#' that is left. The records are then those of a bundle that never held the run. The check
#' `read_fixes_files` counts the pictures left out; `read_rows`, `read_is_blank_filled`,
#' `read_padded_label`, `read_initial` and `read_labels_new` count the files as they were read, the
#' run's rows too.
#'
#' @param dir The directory of the bundle, as unzipped.
#' @param survey The name of the dataset, written in `survey`. One string.
#' @param fixes Corrections to the bundle: a data frame, the path to a CSV, or `NULL`, the
#'   default, for none. See "Fixes".
#' @param model_only What to do with detections only Wildlife Insights' model identified:
#'   `"keep"`, the default, or `"drop"`. See "Identifications no person made".
#' @param utc_offset The hours the cameras' clocks were ahead of UTC, negative west: one number,
#'   or a numeric vector named by `deployment_id`. `NULL`, the default, leaves the times on the
#'   cameras' clocks and marks them `NA`. See "The cameras' clock".
#'
#' @return A detection-record table (see [pk_records_check()], which it passes), with a column
#'   `utc_offset` after the table's own, and the attributes `checks`, `deployments` and `dropped`
#'   described above.
#'
#' @seealso [pk_records_check()], [pk_events_group()], [pk_history_build()]
#' @export
#' @examples
#' dir <- system.file("extdata", "wi_example", package = "peek")
#' x <- pk_records_wi(dir, survey = "example")
#' head(x)
#'
#' # what the bundle holds that is worth reading before a fit
#' checks <- attr(x, "checks")
#' checks[checks$verdict == "found", c("id", "value")]
#'
#' # the pictures the read dropped, and why
#' attr(x, "dropped")[c("deployment_id", "time", "taxon", "reason", "side", "gap_days")]
#'
#' # only what a person identified, or may have
#' reviewed <- pk_records_wi(dir, survey = "example", model_only = "drop")
#' sum(x$detected) - sum(reviewed$detected)
#'
#' # weeks of camera days as the visits, for one species
#' pk_history_build(x, taxon = "Odocoileus virginianus", visit = 7)
#'
#' # the round of the survey each deployment was in, joined by deployment, makes a unit of a
#' # place in one round with pk_history_units(); this bundle leaves its event names empty
#' dep <- attr(x, "deployments")
#' x$event_name <- dep$event_name[match(x$visit, dep$deployment_id)]
#' # units <- pk_history_units(x, by = "event_name")
#'
#' # the cameras were set to Costa Rica's clock, six hours behind UTC: read so, the times are
#' # instants in UTC, which times of day need
#' x <- pk_records_wi(dir, survey = "example", utc_offset = -6)
#' head(x[c("visit", "time", "utc_offset")])
pk_records_wi <- function(dir, survey, fixes = NULL, model_only = c("keep", "drop"), utc_offset = NULL) {
  chk::chk_string(dir)
  if (!dir.exists(dir)) wi_abort("`dir` names no directory: ", dir, ".")
  chk::chk_string(survey)
  if (missing(model_only)) model_only <- "keep"
  chk::chk_string(model_only)
  chk::chk_subset(model_only, c("keep", "drop"))
  fixes <- wi_fixes_read(fixes)
  b <- wi_bundle_read(dir)
  ids <- b$deployments$deployment_id
  b <- wi_fixes_apply(b, fixes)
  b$deployments <- wi_deployments_type(b$deployments)
  b <- wi_shift_apply(b, fixes)
  dep <- b$deployments
  if (!nrow(dep)) wi_abort("The bundle has no deployments (after its fixes), so no survey unit to read.")
  dep$site <- ifelse(is.na(dep$placename), dep$deployment_id, dep$placename)
  clash <- is.na(dep$placename) & dep$deployment_id %in% dep$placename
  if (any(clash)) {
    wi_abort(
      "Deployment ", dep$deployment_id[clash][1], " has no place name, so it is its own site, named by its id, ",
      "and another deployment's place name is that id: the two places would be one site."
    )
  }
  dep$utc_offset <- wi_offset_read(utc_offset, ids, dep$deployment_id)
  b$deployments <- dep

  img <- b$images
  # named before the first drop, so a dropped row says what it was; as text even with no
  # images, where ifelse() returns a logical
  img$taxon <- as.character(
    ifelse(!is.na(img$genus) & !is.na(img$species), paste(img$genus, img$species), img$common_name)
  )
  img$row <- seq_len(nrow(img))
  rec <- list()
  # the rows each step drops, by the reason: a row leaves at the first that applies
  lost <- list()
  # an image of a deployment the bundle lacks has no unit, blank or not: each is counted
  orphan <- !img$deployment_id %in% dep$deployment_id
  rec$orphan <- sum(orphan)
  lost$orphan <- img[orphan, , drop = FALSE]
  det <- img[!orphan & img$is_blank == 0L, , drop = FALSE]
  no_ts <- is.na(det$timestamp)
  rec$no_timestamp <- sum(no_ts)
  lost$no_timestamp <- det[no_ts, , drop = FALSE]
  det <- det[!no_ts, , drop = FALSE]
  no_name <- is.na(det$taxon)
  rec$no_name <- sum(no_name)
  lost$no_name <- det[no_name, , drop = FALSE]
  det <- det[!no_name, , drop = FALSE]
  k <- match(det$deployment_id, dep$deployment_id)
  outside <- det$timestamp < dep$start[k] | det$timestamp > dep$end[k]
  rec$outside <- sum(outside)
  lost$outside <- det[outside, , drop = FALSE]
  det <- det[!outside, , drop = FALSE]
  # last, so every count above is the same either way; before the merge, so a person's row of
  # the same second keeps its own count
  model <- model_only == "drop" & det$identified_by %in% wi_model_identifier
  rec$model_only <- sum(model)
  lost$model_only <- det[model, , drop = FALSE]
  det <- det[!model, , drop = FALSE]
  merged <- wi_second_merge(det)
  rec$merged <- nrow(det) - nrow(merged)

  k <- match(merged$deployment_id, dep$deployment_id)
  found <- data.frame(
    deployment_id = merged$deployment_id, time = merged$timestamp, taxon = merged$taxon,
    detected = rep(1L, nrow(merged)), count = merged$count, stringsAsFactors = FALSE
  )
  empty <- dep$deployment_id[!dep$deployment_id %in% found$deployment_id]
  rec$no_detection <- length(empty)
  none <- data.frame(
    deployment_id = empty, time = as.POSIXct(rep(NA_real_, length(empty)), tz = "UTC"),
    taxon = rep(NA_character_, length(empty)), detected = rep(0L, length(empty)),
    count = rep(NA_real_, length(empty)), stringsAsFactors = FALSE
  )
  rows <- rbind(found, none)
  k <- match(rows$deployment_id, dep$deployment_id)
  x <- data.frame(
    survey = rep(survey, nrow(rows)), site = dep$site[k], visit = rows$deployment_id,
    replicate = rep(NA_character_, nrow(rows)), start = dep$start[k], end = dep$end[k],
    effort = as.numeric(difftime(dep$end[k], dep$start[k], units = "days")),
    effort_unit = rep("day", nrow(rows)), time = rows$time, taxon = rows$taxon, detected = rows$detected,
    count = rows$count, utc_offset = dep$utc_offset[k], stringsAsFactors = FALSE
  )
  x <- x[order(k, x$time, x$taxon, method = "radix", na.last = TRUE), , drop = FALSE]
  x <- pk_records_check(x)
  checks <- wi_checks(b, rec)
  # the move to UTC is the last step, so the midnight end, the drops, the merge and the checks
  # each read the camera's own dates; a deployment with no offset keeps its clock's times
  shift <- function(v, h) v - ifelse(is.na(h), 0, h) * 3600
  x$start <- shift(x$start, x$utc_offset)
  x$end <- shift(x$end, x$utc_offset)
  x$time <- shift(x$time, x$utc_offset)
  attr(x, "checks") <- checks
  attr(x, "deployments") <- data.frame(
    deployment_id = dep$deployment_id, site = dep$site, placename = dep$placename, longitude = dep$longitude,
    latitude = dep$latitude, fuzzed = dep$fuzzed, camera_id = dep$camera_id, feature_type = dep$feature_type,
    event_name = dep$event_name, start = shift(dep$start, dep$utc_offset), end = shift(dep$end, dep$utc_offset),
    utc_offset = dep$utc_offset, stringsAsFactors = FALSE
  )
  dropped <- wi_dropped(lost, dep)
  dropped$time <- shift(dropped$time, dropped$utc_offset)
  attr(x, "dropped") <- dropped
  x
}

# The rows the read dropped (peek#126), one per row of the image table, from `lost`, the rows of
# each step under its reason: what the checks count, taken before the rows of one second are
# merged. An `outside` row says which end of its deployment it lies beyond and by how many days,
# on the camera's clock, as `time` is here. In the deployments' order, then by time, then as the
# bundle has them; the orphans, whose times are of no known clock, last and as the bundle has them.
wi_dropped <- function(lost, dep) {
  d <- do.call(rbind, unname(lost))
  reason <- rep(names(lost), vapply(lost, nrow, 1L))
  k <- match(d$deployment_id, dep$deployment_id)
  side <- rep(NA_character_, nrow(d))
  gap <- rep(NA_real_, nrow(d))
  days <- function(from, to) as.numeric(difftime(to, from, units = "days"))
  early <- reason == "outside" & d$timestamp < dep$start[k]
  late <- reason == "outside" & !early
  side[which(early)] <- "before"
  side[which(late)] <- "after"
  gap[which(early)] <- days(d$timestamp, dep$start[k])[which(early)]
  gap[which(late)] <- days(dep$end[k], d$timestamp)[which(late)]
  out <- data.frame(
    deployment_id = d$deployment_id, image_id = d$image_id, filename = d$filename, time = d$timestamp,
    taxon = d$taxon, count = d$number_of_objects, utc_offset = dep$utc_offset[k], reason = reason, side = side,
    gap_days = gap, stringsAsFactors = FALSE
  )
  at <- as.numeric(d$timestamp)
  at[is.na(k)] <- NA
  out <- out[order(k, at, d$row, method = "radix", na.last = TRUE), , drop = FALSE]
  rownames(out) <- NULL
  out
}

# One row per deployment, taxon and second: `count` sums `number_of_objects` over the rows of
# each image (different animals: its sex and age classes) and keeps the largest total among the images of the second
# (the same animals again), `NA` where no row gives one (owner, 2026-11-25, peek#25).
wi_second_merge <- function(det) {
  if (!nrow(det)) {
    return(data.frame(deployment_id = character(), timestamp = det$timestamp, taxon = character(),
                      count = numeric(), stringsAsFactors = FALSE))
  }
  sum_known <- function(v) if (all(is.na(v))) NA_real_ else sum(v, na.rm = TRUE)
  max_known <- function(v) if (all(is.na(v))) NA_real_ else max(v, na.rm = TRUE)
  t <- as.numeric(det$timestamp)
  second <- paste(det$deployment_id, det$taxon, format(t, scientific = FALSE), sep = "\002")
  # an image is its id, else its file (the bundles leave many ids empty), else its own row
  # (an id of spaces, or the text "NA" the reader keeps, is no id)
  key <- ifelse(wi_usable(det$image_id), paste0("id:", det$image_id),
                ifelse(wi_usable(det$filename), paste0("file:", det$filename), paste0("row:", seq_len(nrow(det)))))
  image <- paste(second, key, sep = "\002")
  per_image <- tapply(det$number_of_objects, image, sum_known)
  img_second <- second[match(names(per_image), image)]
  per_second <- tapply(as.numeric(per_image), img_second, max_known)
  first <- !duplicated(second)
  out <- data.frame(
    deployment_id = det$deployment_id[first], timestamp = det$timestamp[first], taxon = det$taxon[first],
    stringsAsFactors = FALSE
  )
  out$count <- as.numeric(per_second[second[first]])
  out
}
