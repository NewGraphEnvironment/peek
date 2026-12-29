# The checks a Wildlife Insights read returns (peek#25): what the bundle's values mean, as
# rows. None stops the read: each says what it measured (`value`, with its headline count in
# `n`) and a verdict, `pass`, `found` (something to read before a fit) or `info` (a
# measurement). The country and protected-area checks are left to the caller: they need a
# boundary file and a spatial library, which the reader does not.

wi_check_groups <- c("read", "coordinates", "time", "effort", "equipment", "identifications", "records")

# A count with thousands marked.
wi_f0 <- function(x) formatC(x, format = "d", big.mark = ",")

# The checks. `b` is the bundle as read, its fixes applied and its deployments typed; `rec`
# counts what the mapping dropped and merged.
wi_checks <- function(b, rec) {
  rows <- list()
  add <- function(id, group, check, value, verdict, n = NA_real_) {
    rows[[length(rows) + 1L]] <<- data.frame(
      id = id, group = group, check = check, value = as.character(value), verdict = verdict, n = as.numeric(n),
      stringsAsFactors = FALSE
    )
  }
  seen <- function(n) if (n > 0) "found" else "pass"
  dep <- b$deployments
  img <- b$images
  rd <- b$read

  ## What the reading did --------------------------------------------------------------------
  add("read_rows", "read", "rows: projects / cameras / deployments / images",
      paste(rd$rows, collapse = " / "), "info", rd$rows[["images"]])
  add("read_columns_new", "read", "columns the reader has not seen in a bundle before",
      if (length(rd$new)) paste(length(rd$new), "columns:", paste(rd$new, collapse = ", ")) else "none",
      seen(length(rd$new)), length(rd$new))
  add("read_projects", "read", "rows in projects.csv (a bundle is one project)",
      rd$rows[["projects"]], if (rd$rows[["projects"]] == 1) "pass" else "found", rd$rows[["projects"]])
  add("read_padded_label", "read", "identification values with surrounding spaces, trimmed",
      rd$padded, seen(rd$padded), rd$padded)
  add("read_padded_placename", "read", "place names with surrounding spaces, trimmed",
      rd$padded_placename, seen(rd$padded_placename), rd$padded_placename)
  add("read_initial", "read", "epithets written with the genus initial (\"U. arctos\"), the initial removed",
      rd$initial, seen(rd$initial), rd$initial)
  add("read_is_blank_filled", "read", "images whose is_blank the bundle fills (it must agree with the label)",
      paste(rd$is_blank_given, "of", rd$rows[["images"]]), "info", rd$is_blank_given)
  add("read_is_blank", "read", "images blank by their label (Blank, No CV Result, CV Failed)",
      paste(sum(img$is_blank), "of", nrow(img)), "info", sum(img$is_blank))
  add("read_labels_new", "read", "labels with no class the reader has not seen before",
      if (length(rd$labels_new)) paste(wi_f0(rd$labels_new_rows), "images:", paste(rd$labels_new, collapse = ", ")) else
        "none",
      seen(length(rd$labels_new)), length(rd$labels_new))
  add("read_fuzzed", "read", "deployments fuzzed (their place hidden); not recorded either way",
      paste(sum(dep$fuzzed %in% TRUE), "of", nrow(dep), "; not recorded:", sum(is.na(dep$fuzzed))),
      if (any(is.na(dep$fuzzed))) "found" else "info", sum(dep$fuzzed %in% TRUE))
  nameless <- is.na(dep$placename)
  add("read_no_placename", "read", "deployments with no place name, each its own site",
      paste(sum(nameless), "of", nrow(dep), "; of them fuzzed:", sum(nameless & dep$fuzzed %in% TRUE)), "info",
      sum(nameless))
  add("read_fixes", "read", "fixes that changed or dropped a deployment", b$fixes$changed, "info", b$fixes$changed)
  add("read_fixes_timestamp", "read", "pictures whose time a fix moved, their camera's clock having been wrong",
      paste(wi_f0(b$fixes$moved), "pictures, in", b$fixes$moved_in, "deployments"), "info", b$fixes$moved)
  add("read_fixes_files", "read", "pictures a fix left out, a run of files filed under the wrong deployment",
      paste(wi_f0(b$fixes$files), "pictures,", wi_f0(b$fixes$files_rows), "rows, in", b$fixes$files_in, "deployments"),
      "info", b$fixes$files)
  add("read_fixes_accept", "read", "fixes that accept another tool's check, changing nothing here",
      b$fixes$accept, "info", b$fixes$accept)

  ## Coordinates -----------------------------------------------------------------------------
  # a named place: not fuzzed, with a place name; its coordinates are checked where it has both
  named <- dep$fuzzed %in% FALSE & !is.na(dep$placename)
  located <- named & !is.na(dep$longitude) & !is.na(dep$latitude)
  unplaced <- dep$deployment_id[named & !located]
  add("coord_missing", "coordinates", "deployments at a named place with no longitude or latitude",
      paste0(length(unplaced), " of ", sum(named),
             if (length(unplaced)) paste0(": ", paste(utils::head(unplaced, 5), collapse = ", ")) else ""),
      seen(length(unplaced)), length(unplaced))
  n <- dep[located, , drop = FALSE]
  key <- paste(format(n$longitude, digits = 15), format(n$latitude, digits = 15))
  pts <- tapply(key, n$placename, function(x) length(unique(x)))
  moved <- names(pts)[pts > 1]
  add("coord_one_point", "coordinates", "named places with more than one coordinate across their deployments",
      if (length(moved)) paste(length(moved), "places:", paste(utils::head(moved, 5), collapse = ", ")) else
        paste(0, "of", length(pts), "places"),
      seen(length(moved)), length(moved))
  per_pt <- tapply(n$placename, key, function(x) length(unique(x)))
  shared <- names(per_pt)[per_pt > 1]
  shared_names <- vapply(shared, function(k) paste(unique(n$placename[key == k]), collapse = " = "), "")
  add("coord_shared_point", "coordinates", "points that carry more than one place name",
      if (length(shared)) paste(length(shared), "points:", paste(shared_names, collapse = "; ")) else "none",
      seen(length(shared)), length(shared))
  first <- !duplicated(n$placename)
  places <- data.frame(
    placename = n$placename[first], longitude = n$longitude[first], latitude = n$latitude[first],
    lon_text = n$lon_text[first], lat_text = n$lat_text[first], stringsAsFactors = FALSE
  )
  dec <- function(x) ifelse(grepl(".", x, fixed = TRUE), nchar(sub("^[^.]*[.]", "", x)), 0L)
  places$decimals <- pmin(dec(places$lon_text), dec(places$lat_text))
  r_lon <- wi_dms_res(places$lon_text)
  r_lat <- wi_dms_res(places$lat_text)
  places$dms <- ifelse(is.na(r_lon) | is.na(r_lat), NA_real_, pmin(r_lon, r_lat))
  places$deployments <- as.integer(table(n$placename)[places$placename])
  places$cameras <- as.integer(tapply(n$camera_id, n$placename, function(x) {
    length(unique(stats::na.omit(x)))
  })[places$placename])
  tab <- table(places$decimals)
  add("coord_decimals", "coordinates", "decimals in the coordinate text (the fewer of the two), per named place",
      if (nrow(places)) paste(names(tab), "decimals:", tab, collapse = "; ") else "no named place", "info")
  n1 <- sum(places$dms %in% 1)
  n01 <- sum(places$dms %in% 0.1)
  add("coord_dms", "coordinates", "named places whose coordinates convert exactly from degrees, minutes and seconds",
      paste(n1, "at whole arc-seconds (about 31 m),", n01, "at tenths (about 3 m), of", nrow(places)),
      if (n1) "found" else "info", n1)
  design <- places$cameras > 1 & places$deployments > 1 & !places$placename %in% moved
  add("coord_design_point", "coordinates", "named places that changed camera while keeping one coordinate",
      paste(sum(design), "of", nrow(places)), seen(sum(design)), sum(design))
  if (nrow(places) > 1) {
    dm <- outer(seq_len(nrow(places)), seq_len(nrow(places)), function(i, j) {
      wi_haversine(places$longitude[i], places$latitude[i], places$longitude[j], places$latitude[j])
    })
    diag(dm) <- NA
    nn <- round(apply(dm, 1, min, na.rm = TRUE))
    q <- stats::quantile(nn, c(0, 0.5, 1), names = FALSE)
    add("coord_spacing", "coordinates", "metres to the nearest named place, fewest / median / most",
        paste(wi_f0(round(q)), collapse = " / "), "info", stats::median(nn))
    close <- which(dm < 100, arr.ind = TRUE)
    close <- close[close[, 1] < close[, 2], , drop = FALSE]
    add("coord_close_pairs", "coordinates", "pairs of named places closer than 100 m",
        if (nrow(close)) paste(nrow(close), "pairs:", paste(
          places$placename[close[, 1]], places$placename[close[, 2]], paste0(round(dm[close]), " m"),
          sep = " / ", collapse = "; "
        )) else "none",
        seen(nrow(close)), nrow(close))
  } else {
    add("coord_spacing", "coordinates", "metres to the nearest named place, fewest / median / most",
        "fewer than two named places: no spacing", "info")
    add("coord_close_pairs", "coordinates", "pairs of named places closer than 100 m",
        "fewer than two named places", "pass", 0)
  }

  ## Time ------------------------------------------------------------------------------------
  no_ts <- is.na(img$timestamp)
  add("time_no_timestamp", "time", "images with no timestamp, which cannot be placed in a deployment",
      paste(wi_f0(sum(no_ts)), "images, in", length(unique(img$deployment_id[no_ts])), "deployments"),
      seen(sum(no_ts)), sum(no_ts))
  have <- !no_ts & img$deployment_id %in% dep$deployment_id
  k <- match(img$deployment_id[have], dep$deployment_id)
  ts <- img$timestamp[have]
  st <- dep$start[k]
  en <- dep$end[k]
  td <- as.Date(ts, tz = "UTC")
  sd <- as.Date(st, tz = "UTC")
  ed <- as.Date(en, tz = "UTC")
  off_date <- td < sd | td > ed
  off_time <- !off_date & (ts < st | ts > en)
  did <- img$deployment_id[have]
  add("time_outside_dates", "time", "images on a date outside their deployment's start and end dates",
      paste(wi_f0(sum(off_date)), "of", wi_f0(length(td)), "images, in", length(unique(did[off_date])), "deployments"),
      seen(sum(off_date)), sum(off_date))
  add("time_outside_times", "time", "images on a deployment's date but before its start time or after its end time",
      paste(wi_f0(sum(off_time)), "images, in", length(unique(did[off_time])), "deployments"),
      seen(sum(off_time)), sum(off_time))
  share <- if (length(did)) tapply(off_date, did, mean) else numeric()
  clock <- names(share)[share > 0.5]
  add("time_clock", "time", "deployments with more than half their images on outside dates (a clock set wrong?)",
      paste0(length(clock), if (length(clock)) paste0(": ", paste(utils::head(clock, 5), collapse = ", ")) else ""),
      seen(length(clock)), length(clock))
  off <- ifelse(td < sd, as.numeric(sd - td), ifelse(td > ed, as.numeric(td - ed), 0))
  most <- if (any(off_date)) max(off[off_date]) else 0
  add("time_max_offset", "time", "the farthest an image sits outside its deployment's dates (days)", most, "info", most)
  span <- if (nrow(dep)) range(as.integer(format(c(dep$start, dep$end), "%Y", tz = "UTC"))) else c(NA, NA)
  yr <- as.integer(format(ts, "%Y", tz = "UTC"))
  bad_yr <- !is.na(yr) & (yr < span[1] | yr > span[2])
  add("time_years", "time", paste0("images whose year is outside the deployments' years (", span[1], "-", span[2], ")"),
      paste(wi_f0(sum(bad_yr)), "images"), seen(sum(bad_yr)), sum(bad_yr))
  pairs <- wi_shared_pairs(img, dep$deployment_id)
  add("time_shared_pictures", "time",
      paste("pairs of deployments that hold a picture of one file name at one second (filed twice?);",
            "a file renamed when copied, or timed on a whole minute, is not seen"),
      if (nrow(pairs)) paste(wi_f0(nrow(pairs)), "pairs:", paste0(
        utils::head(pairs$first, 5), " / ", utils::head(pairs$second, 5), " (", wi_f0(utils::head(pairs$pictures, 5)),
        " pictures)", collapse = ", "
      )) else "none",
      seen(nrow(pairs)), nrow(pairs))

  # the cameras' offset from UTC (peek#121): given or not, and whether it fits each longitude,
  # where the sun is 1 hour from UTC for each 15 degrees. No clock is set more than about 3
  # hours from its place's sun (the time zone database's places, 2026), so more than 4, round
  # the clock, is a clock set otherwise or an offset with its sign turned round. A sign turned
  # round that still lies within 4 hours of the longitude's is not seen
  given <- !is.na(dep$utc_offset)
  add("time_utc_offset", "time", "deployments given the cameras' offset from UTC (hours)",
      if (any(given)) paste0(sum(given), " of ", nrow(dep), ": ",
                             paste(sort(unique(dep$utc_offset[given])), collapse = ", ")) else
        "none: the times are the cameras' clocks, not UTC",
      if (any(given)) "info" else "found", sum(given))
  judged <- given & !is.na(dep$longitude)
  far <- judged & abs(((dep$utc_offset - dep$longitude / 15) + 12) %% 24 - 12) > 4
  add("time_offset_longitude", "time", "deployments whose offset is more than 4 hours from longitude / 15",
      if (!any(judged)) "no offset with a longitude to judge" else
        paste0(sum(far), " of ", sum(judged),
               if (any(far)) paste0(": ", paste(utils::head(dep$deployment_id[far], 5), collapse = ", ")) else ""),
      if (!any(judged)) "info" else seen(sum(far)), sum(far))

  ## Effort ----------------------------------------------------------------------------------
  at_place <- dep[named, , drop = FALSE]
  o <- at_place[order(at_place$placename, at_place$start, method = "radix"), , drop = FALSE]
  ov <- logical(nrow(o))
  handover <- 0L
  o_sd <- as.Date(o$start, tz = "UTC")
  o_ed <- as.Date(o$end, tz = "UTC")
  # every pair at a place, by date: one deployment ending on the date the next starts shares
  # only that date, a handover, not an overlap
  for (p in unique(o$placename)) {
    i <- which(o$placename == p)
    if (length(i) < 2) next
    hit <- outer(o_sd[i], o_ed[i], "<") & t(outer(o_sd[i], o_ed[i], "<"))
    diag(hit) <- FALSE
    ov[i] <- rowSums(hit) > 0
    same_day <- outer(o_ed[i], o_sd[i], "==") & outer(o$end[i], o$start[i], ">")
    diag(same_day) <- FALSE
    handover <- handover + sum(same_day)
  }
  ov_places <- unique(o$placename[ov])
  add("effort_overlap", "effort", "deployments that overlap another at the same named place, by date",
      if (any(ov)) paste(sum(ov), "deployments at", length(ov_places), "places:",
                         paste(utils::head(ov_places, 5), collapse = ", ")) else "none",
      seen(sum(ov)), sum(ov))
  add("effort_handover", "effort", "camera swaps whose two deployments share the handover date",
      paste(handover, "pairs"), "info", handover)
  nxt <- c(o$placename[-1] == o$placename[-nrow(o)], FALSE)
  gap <- if (nrow(o) > 1) {
    as.numeric(difftime(o$start[-1], o$end[-nrow(o)], units = "days"))[nxt[-nrow(o)]]
  } else {
    numeric()
  }
  add("effort_gaps", "effort",
      "days between one deployment's end and the next at the same place, fewest / median / most",
      if (length(gap)) paste(paste(round(stats::quantile(gap, c(0, 0.5, 1), names = FALSE)), collapse = " / "),
                             "over", length(gap), "gaps") else "no place has two deployments",
      "info", length(gap))
  od <- as.Date(dep$start, tz = "UTC") == as.Date(dep$end, tz = "UTC")
  add("effort_one_date", "effort", "deployments that start and end on one date",
      paste(sum(od), "deployments"), seen(sum(od)), sum(od))
  # a camera that failed or lost its card still has days of effort, read as days with no animal
  no_img <- !dep$deployment_id %in% img$deployment_id
  add("effort_no_images", "effort", "deployments with no picture at all",
      paste0(sum(no_img), " of ", nrow(dep),
             if (any(no_img)) paste0(": ", paste(utils::head(dep$deployment_id[no_img], 5), collapse = ", ")) else ""),
      seen(sum(no_img)), sum(no_img))

  ## Equipment -------------------------------------------------------------------------------
  cams <- tapply(dep$camera_id[named], dep$placename[named], function(x) length(unique(stats::na.omit(x))))
  add("equip_cameras", "equipment", "named places with more than one camera over their deployments",
      paste(sum(cams > 1), "of", length(cams)), "info", sum(cams > 1))
  cam <- b$cameras
  models <- sort(unique(stats::na.omit(cam$model)), method = "radix")
  add("equip_model", "equipment", "cameras with a model recorded",
      paste0(sum(!is.na(cam$model)), " of ", nrow(cam),
             if (length(models)) paste0(": ", paste(models, collapse = ", ")) else ""),
      if (all(!is.na(cam$model))) "pass" else "found", sum(!is.na(cam$model)))

  ## Identifications -------------------------------------------------------------------------
  i2 <- img[!no_ts, , drop = FALSE]
  animal <- !is.na(i2$class) & !i2$class %in% wi_blank_labels & !is.na(i2$species) & !i2$species %in% "sapiens"
  model <- animal & i2$identified_by %in% wi_model_identifier
  batch <- animal & i2$identified_by %in% "Batch Upload"
  add("id_model", "identifications", "images of an animal species identified by Wildlife Insights' model alone",
      paste(wi_f0(sum(model)), "of", wi_f0(sum(animal))), seen(sum(model)), sum(model))
  add("id_batch", "identifications",
      "images of an animal species written by \"Batch Upload\" (who identified them is not recorded)",
      paste(wi_f0(sum(batch)), "of", wi_f0(sum(animal))), "info", sum(batch))

  ## What the mapping dropped and merged -----------------------------------------------------
  add("rec_orphan", "records", "images of a deployment deployments.csv lacks, dropped",
      rec$orphan, seen(rec$orphan), rec$orphan)
  add("rec_no_timestamp", "records", "detections with no timestamp, dropped", rec$no_timestamp,
      seen(rec$no_timestamp), rec$no_timestamp)
  add("rec_no_name", "records", "images not blank that name no taxon and no label, dropped", rec$no_name,
      seen(rec$no_name), rec$no_name)
  add("rec_outside", "records", "detections outside their deployment's start and end, dropped", rec$outside,
      seen(rec$outside), rec$outside)
  add("rec_model_only", "records",
      "detections only Wildlife Insights' model identified, dropped (none unless `model_only = \"drop\"`)",
      rec$model_only, "info", rec$model_only)
  add("rec_merged", "records", "detections of a taxon in a second the deployment already has, merged into it",
      rec$merged, "info", rec$merged)
  add("rec_midnight_end", "records", "deployments whose end, written at midnight, is read as the end of that date",
      paste(sum(dep$midnight_end), "of", nrow(dep)), "info", sum(dep$midnight_end))
  add("rec_no_detection", "records", "deployments with no detection, kept as one no-taxon row",
      rec$no_detection, "info", rec$no_detection)

  out <- do.call(rbind, rows)
  out <- out[order(match(out$group, wi_check_groups)), , drop = FALSE]
  rownames(out) <- NULL
  out
}
