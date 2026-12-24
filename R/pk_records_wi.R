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
#' `deployment_id`. `start` and `end` are the deployment's dates as written, read as UTC; an end
#' written at midnight (`00:00:00`) is a date, so the deployment runs to the last second of that
#' date. `effort` is `end` minus `start`, in days.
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
#' @section What is dropped, and counted:
#' A detection that cannot be placed in a deployment is dropped, and the checks count it: an
#' image whose deployment is not in `deployments.csv`, one with no timestamp, one not blank
#' that names no taxon and no label, and one timed before its deployment's start or after its
#' end. Set-up shots taken before a camera's recorded start are most of the last.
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
#' the reader has not seen before. Whether a named
#' place lies inside its country or a protected area is not checked: that needs a boundary
#' file.
#'
#' `attr(x, "deployments")` holds one row per deployment, with its `site`, `placename`,
#' `longitude`, `latitude`, `fuzzed`, `camera_id`, `feature_type`, `event_name` (the bundle's
#' name for a round of deployments, such as a year) and `start` and `end`, for covariates and
#' for grouping visits: [pk_history_units()] makes a place in one round a unit, by the event
#' name joined to the records by `visit`. A fuzzed deployment's coordinates are not where it was.
#'
#' Both attributes are read from the result as it comes back: taking columns from the table,
#' or running [pk_records_check()] on it, drops them.
#'
#' @section Fixes:
#' `fixes` corrects the bundle before it is read, one row per change, each with its reason:
#' `deployment_id`, `field`, `from`, `to` and `reason`. `field` is `start_date`, `end_date`,
#' `placename`, `longitude`, `latitude` or `feature_type`, and the deployment's value is set to
#' `to`, once `from` is checked against the bundle's own text (a place name as trimmed), so a fix
#' stops rather than land on a bundle that has changed under it; or `drop`, which removes the
#' deployment and its images (a deployment uploaded twice), with `from` and `to` empty. An
#' `accept` row is counted and changes nothing. Other columns are ignored, so pass only the
#' bundle's own rows.
#'
#' @param dir The directory of the bundle, as unzipped.
#' @param survey The name of the dataset, written in `survey`. One string.
#' @param fixes Corrections to the bundle: a data frame, the path to a CSV, or `NULL`, the
#'   default, for none. See the section above.
#' @param model_only What to do with detections only Wildlife Insights' model identified:
#'   `"keep"`, the default, or `"drop"`. See the section above.
#'
#' @return A detection-record table (see [pk_records_check()], which it passes), with the
#'   attributes `checks` and `deployments` described above.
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
pk_records_wi <- function(dir, survey, fixes = NULL, model_only = c("keep", "drop")) {
  chk::chk_string(dir)
  if (!dir.exists(dir)) wi_abort("`dir` names no directory: ", dir, ".")
  chk::chk_string(survey)
  if (missing(model_only)) model_only <- "keep"
  chk::chk_string(model_only)
  chk::chk_subset(model_only, c("keep", "drop"))
  fixes <- wi_fixes_read(fixes)
  b <- wi_bundle_read(dir)
  b <- wi_fixes_apply(b, fixes)
  b$deployments <- wi_deployments_type(b$deployments)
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
  b$deployments <- dep

  img <- b$images
  rec <- list()
  # an image of a deployment the bundle lacks has no unit, blank or not: each is counted
  orphan <- !img$deployment_id %in% dep$deployment_id
  rec$orphan <- sum(orphan)
  det <- img[!orphan & img$is_blank == 0L, , drop = FALSE]
  no_ts <- is.na(det$timestamp)
  rec$no_timestamp <- sum(no_ts)
  det <- det[!no_ts, , drop = FALSE]
  det$taxon <- ifelse(!is.na(det$genus) & !is.na(det$species), paste(det$genus, det$species), det$common_name)
  no_name <- is.na(det$taxon)
  rec$no_name <- sum(no_name)
  det <- det[!no_name, , drop = FALSE]
  k <- match(det$deployment_id, dep$deployment_id)
  outside <- det$timestamp < dep$start[k] | det$timestamp > dep$end[k]
  rec$outside <- sum(outside)
  det <- det[!outside, , drop = FALSE]
  # last, so every count above is the same either way; before the merge, so a person's row of
  # the same second keeps its own count
  model <- model_only == "drop" & det$identified_by %in% wi_model_identifier
  rec$model_only <- sum(model)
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
    count = rows$count, stringsAsFactors = FALSE
  )
  x <- x[order(k, x$time, x$taxon, method = "radix", na.last = TRUE), , drop = FALSE]
  x <- pk_records_check(x)
  attr(x, "checks") <- wi_checks(b, rec)
  attr(x, "deployments") <- data.frame(
    deployment_id = dep$deployment_id, site = dep$site, placename = dep$placename, longitude = dep$longitude,
    latitude = dep$latitude, fuzzed = dep$fuzzed, camera_id = dep$camera_id, feature_type = dep$feature_type,
    event_name = dep$event_name, start = dep$start, end = dep$end, stringsAsFactors = FALSE
  )
  x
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
  usable <- function(v) !is.na(v) & !wi_strip(v) %in% c("", "NA")
  key <- ifelse(usable(det$image_id), paste0("id:", det$image_id),
                ifelse(usable(det$filename), paste0("file:", det$filename), paste0("row:", seq_len(nrow(det)))))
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
