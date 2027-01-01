# pk_records_wi() on Wildlife Insights bundles written by hand (helper-wi.R): every rule of the
# reader has a case whose answer is written below, not computed.

utc <- function(x) as.POSIXct(x, tz = "UTC", format = "%Y-%m-%d %H:%M:%S")

test_that("each deployment says what it detected, once a second, and nothing more", {
  x <- read_wi()
  got <- x[c("site", "visit", "time", "taxon", "detected", "count")]
  want <- data.frame(
    site = c("P1", "P1", "P1", "P2", "d3", "P1"),
    visit = c("d1", "d1", "d1", "d2", "d3", "d4"),
    time = utc(c("2020-01-05 10:00:00", "2020-01-06 12:00:00", "2020-01-08 08:30:00", "2020-01-20 15:00:00",
                 "2020-02-03 22:00:00", NA)),
    # the tapir burst keeps its larger image; the deer image's two rows are two animals
    taxon = c("Tapirus bairdii", "Odocoileus virginianus", "Setup_Pickup", "Puma concolor", "Panthera onca", NA),
    detected = c(1L, 1L, 1L, 1L, 1L, 0L),
    count = c(2, 2, 1, 1, 1, NA),
    stringsAsFactors = FALSE
  )
  expect_identical(got, want)
  expect_identical(unique(x$survey), "wi")
  expect_true(all(is.na(x$replicate)))
})

test_that("the table is a detection-record table, in the table's columns and the cameras' offset", {
  x <- read_wi()
  expect_identical(names(x), c(peek:::records_columns$name, "utc_offset"))
  expect_identical(pk_records_check(x), wi_plain(x))
  expect_s3_class(x, "data.frame")
})

test_that("an end written at midnight is a date; a real time is kept", {
  x <- read_wi()
  one <- x[!duplicated(x$visit), ]
  expect_identical(one$start, utc(c("2020-01-01 08:00:00", "2020-01-01 00:00:00", "2020-02-01 00:00:00",
                                    "2020-02-01 00:00:00")))
  expect_identical(one$end, utc(c("2020-01-31 17:00:00", "2020-01-20 23:59:59", "2020-02-10 23:59:59",
                                  "2020-02-28 23:59:59")))
  # in seconds: the last second of a date written at midnight is in the deployment
  expect_identical(round(one$effort * 86400), c(2624400, 1727999, 863999, 2419199))
  expect_identical(unique(x$effort_unit), "day")
  expect_identical(wi_check(x, "rec_midnight_end")$n, 3)
})

test_that("what has no place in a deployment is dropped, and counted", {
  x <- read_wi()
  # the person before d1's start time, and the puma five days after d2's end date
  expect_identical(wi_check(x, "rec_outside")$n, 2)
  expect_false(any(x$taxon %in% "Homo sapiens"))
  expect_identical(sum(x$taxon %in% "Puma concolor"), 1L)
  # the image of a deployment the bundle lacks, and the picture with no time
  expect_identical(wi_check(x, "rec_orphan")$n, 1)
  expect_identical(wi_check(x, "rec_no_timestamp")$n, 1)
  expect_identical(wi_check(x, "rec_merged")$n, 2)
  expect_false("dx" %in% x$visit)
  # a deployment left with nothing it detected keeps one no-taxon row that says 0
  expect_identical(wi_check(x, "rec_no_detection")$n, 1)
})

test_that("an image that names nothing is dropped and counted, never a detection with no taxon", {
  x <- read_wi(function(x) {
    i <- 3:4
    x$images[i, c("class", "genus", "species", "common_name", "wi_taxon_id")] <- NA
    x
  })
  expect_false(any(x$detected %in% 1 & is.na(x$taxon)))
  expect_identical(wi_check(x, "rec_no_name")$n, 2)
  expect_false("Odocoileus virginianus" %in% x$taxon)
})

test_that("the count of one second: summed within an image, the largest across images", {
  x <- read_wi(function(x) {
    # a third tapir image in the same second, written as two rows of 2 and 2
    extra <- x$images[c(1, 1), ]
    extra$image_id <- "i1b"
    extra$number_of_objects <- c("2", "2")
    x$images <- rbind(x$images, extra)
    x
  })
  expect_identical(x$count[x$taxon %in% "Tapirus bairdii"], 4)
  # a count known on no row of the second is not known
  y <- read_wi(function(x) {
    x$images$number_of_objects[1:2] <- NA
    x
  })
  expect_identical(y$count[y$taxon %in% "Tapirus bairdii"], NA_real_)
  # one image's count unknown, another's known: the known one
  z <- read_wi(function(x) {
    x$images$number_of_objects[2] <- NA
    x
  })
  expect_identical(z$count[z$taxon %in% "Tapirus bairdii"], 1)
})

test_that("a deployment with no place name is its own site, named by its deployment", {
  x <- read_wi()
  expect_identical(unique(x$site[x$visit == "d3"]), "d3")
  # a place name that collides with such a deployment would join two places
  expect_error(
    read_wi(function(x) {
      x$deployments$placename[2] <- "d3"
      x
    }),
    "Deployment d3 has no place name.*would be one site"
  )
})

test_that("names are trimmed, and a genus initial is removed and counted", {
  x <- read_wi(function(x) {
    x$deployments$placename[1] <- "P1\t"
    x$images$species[9] <- "C. concolor"
    x$images$genus[1] <- " Tapirus "
    x$images$species[3:4] <- "O. virginianus"
    x
  })
  expect_identical(unique(x$site[x$visit == "d1"]), "P1")
  expect_true("Odocoileus virginianus" %in% x$taxon)
  expect_false("Odocoileus O. virginianus" %in% x$taxon)
  expect_true("Tapirus bairdii" %in% x$taxon)
  # an initial that is not the genus's is the source's own text
  expect_true("Puma C. concolor" %in% x$taxon)
  expect_identical(wi_check(x, "read_initial")$n, 2)
  expect_identical(wi_check(x, "read_padded_placename")$n, 1)
  expect_identical(wi_check(x, "read_padded_label")$n, 1)
})

test_that("is_blank follows the label, and a filled one must agree", {
  ok <- read_wi(function(x) {
    x$images$is_blank <- ifelse(x$images$common_name %in% c("Blank", "No CV Result", "CV Failed"), "1", "0")
    x
  })
  expect_identical(wi_plain(ok), wi_plain(read_wi()))
  expect_error(read_wi(function(x) {
    x$images$is_blank[5] <- "0"
    x
  }), "is_blank disagrees with common_name in 1 rows")
  expect_error(read_wi(function(x) {
    x$images$is_blank[1] <- "yes"
    x
  }), "is_blank holds values other than 0 and 1")
  # CV Failed is a blank too
  y <- read_wi(function(x) {
    x$images[1:2, c("class", "common_name")] <- "CV Failed"
    x$images[1:2, c("genus", "species", "wi_taxon_id")] <- NA
    x
  })
  expect_false("Tapirus bairdii" %in% y$taxon)
})

test_that("the read stops where the table it would return would be wrong", {
  stops <- function(edit, pattern, ...) expect_error(read_wi(edit, ...), pattern)
  stops(function(x) {
    x$deployments$placename <- NULL
    x
  }, "lacks columns the reader reads: deployments.csv: placename")
  stops(function(x) {
    x$images$timestamp[1] <- "2020-13-45 25:00:00"
    x
  }, "images timestamp: 1 values do not parse")
  stops(function(x) {
    x$deployments$start_date[1] <- "2020-01-01"
    x
  }, "deployments start_date: 1 values do not parse")
  stops(function(x) {
    x$images$timestamp[1] <- "2020-01-05 10:00:00junk"
    x
  }, "images timestamp: 1 values do not parse")
  stops(function(x) {
    x$deployments$longitude[1] <- "84.0W"
    x
  }, "deployments longitude: 1 values do not parse")
  stops(function(x) {
    x$deployments$latitude[1] <- "Inf"
    x
  }, "deployments latitude: 1 values do not parse")
  stops(function(x) {
    x$images$number_of_objects[1] <- "two"
    x
  }, "images number_of_objects: 1 values do not parse")
  stops(function(x) {
    x$images$class[1] <- "CV Timeout"
    x
  }, "neither a taxon nor a known code: CV Timeout")
  stops(function(x) {
    x$deployments$fuzzed[1] <- "yes"
    x
  }, "deployments fuzzed: values other than true and false: yes")
  stops(function(x) {
    x$deployments$deployment_id[2] <- "d1"
    x
  }, "repeats a deployment_id: d1")
  stops(function(x) {
    x$deployments$end_date[1] <- NA
    x
  }, "deployments with no start or end, for example d1")
  stops(function(x) {
    x$deployments$end_date[1] <- "2019-12-31 00:00:00"
    x
  }, "ending before they start, for example d1")
})

test_that("flags are read in either case", {
  x <- read_wi(function(x) {
    x$deployments$fuzzed <- toupper(x$deployments$fuzzed)
    x
  })
  expect_identical(x, read_wi())
})

test_that("a column the reader does not know is reported, not stopped on", {
  x <- read_wi(function(x) {
    x$images$new_col <- "a"
    x
  })
  expect_identical(wi_check(x, "read_columns_new")$verdict, "found")
  expect_match(wi_check(x, "read_columns_new")$value, "new_col")
  expect_identical(wi_check(read_wi(), "read_columns_new")$verdict, "pass")
  # and the records are the same
  expect_identical(wi_plain(x), wi_plain(read_wi()))
})

test_that("a split image table reads as the same bundle joined", {
  awkward <- function(x) {
    n <- c('No "End" image, from camera pickup.', "NA", "  padded  ", "two\nlines")
    x$images$individual_animal_notes[seq_along(n)] <- n
    x
  }
  expect_identical(read_wi(awkward, split = 3L), read_wi(awkward))
  stops <- function(after, pattern) expect_error(read_wi(split = 2L, after = after), pattern)
  stops(function(d) file.copy(file.path(d, "images_0.csv"), file.path(d, "images.csv")),
        "both images.csv and images_<n>.csv")
  stops(function(d) {
    f <- file.path(d, "images_1.csv")
    l <- readLines(f)
    l[1] <- sub("license", "licence", l[1])
    writeLines(l, f)
  }, "do not share one header")
  stops(function(d) file.rename(file.path(d, "images_1.csv"), file.path(d, "images_2.csv")),
        "numbered 0, 2, not 0 to 1")
  stops(function(d) file.remove(file.path(d, c("images_0.csv", "images_1.csv"))), "no images.csv and no images_<n>.csv")
  expect_error(read_wi(after = function(d) file.remove(file.path(d, "cameras.csv"))), "has no cameras.csv")
})

test_that("the image text is read as written: quotes, a literal NA, spaces", {
  x <- wi_tables()
  x$images$individual_animal_notes[1:3] <- c('No "End" image', "NA", "  padded  ")
  d <- wi_write(x)
  got <- peek:::wi_csv_read(file.path(d, "images.csv"))
  expect_identical(got$individual_animal_notes[1:3], c('No "End" image', "NA", "  padded  "))
  expect_true(is.na(got$individual_animal_notes[4]))
})

test_that("a table that opens with a byte-order mark reads as one without, its header quoted or not", {
  d <- wi_write(wi_tables())
  f <- file.path(d, "cameras.csv")
  bytes <- readBin(f, "raw", file.size(f))
  text <- rawToChar(bytes)
  bare <- sub("^\"?([a-z_]+)\"?,", "\\1,", text)
  quoted <- sub("^([a-z_]+),", "\"\\1\",", bare)
  want <- peek:::wi_csv_read(f)
  for (v in c(bare, quoted)) {
    writeBin(c(as.raw(c(0xef, 0xbb, 0xbf)), charToRaw(v)), f)
    expect_identical(peek:::wi_csv_read(f), want)
  }
})

test_that("fixes change the deployments, drop what they name, and stop on a bundle that moved", {
  base <- read_wi()
  fx <- wi_fixes(
    c("d1", "end_date", "2020-01-31 17:00:00", "2020-01-04 17:00:00", "a reason"),
    c("d3", "drop", "", "", "a reason"),
    c("", "accept", "coord_in_country", "P1", "a reason")
  )
  x <- read_wi(fixes = fx)
  expect_identical(unique(x$end[x$visit == "d1"]), utc("2020-01-04 17:00:00"))
  # its detections after the new end are outside it now
  expect_false(any(x$taxon %in% "Setup_Pickup"))
  expect_false("d3" %in% x$visit)
  expect_identical(wi_check(x, "read_fixes")$n, 2)
  expect_identical(wi_check(x, "read_fixes_accept")$n, 1)
  # a path to the same file reads the same
  f <- tempfile(fileext = ".csv")
  utils::write.csv(fx, f, row.names = FALSE)
  expect_identical(read_wi(fixes = f), x)
  # a placename fix moves the deployment to another site; a coordinate fix moves its point
  y <- read_wi(fixes = wi_fixes(
    c("d4", "placename", "P1", "P4", "r"), c("d4", "latitude", "10.4", "10.5", "r")
  ))
  expect_identical(unique(y$site[y$visit == "d4"]), "P4")
  dep <- attr(y, "deployments")
  expect_identical(dep$latitude[dep$deployment_id == "d4"], 10.5)
  stops <- function(fixes, pattern) expect_error(read_wi(fixes = fixes), pattern)
  stops(wi_fixes(c("d1", "end_date", "1999-01-01 00:00:00", "x", "r")), "not '1999-01-01 00:00:00' as the fix says")
  stops(wi_fixes(c("nope", "placename", "a", "b", "r")), "a deployment the bundle lacks: nope")
  stops(wi_fixes(c("d1", "placename", "P1", "b", " ")), "a fix with no reason")
  stops(wi_fixes(c("d1", "camera_id", "c1", "b", "r")), "cannot fix: camera_id")
  stops(wi_fixes(c("d1", "placename", "P1", "b", "r"), c("d1", "placename", "b", "c", "r")),
        "changes one field of one deployment twice")
  stops(wi_fixes(c("d1", "drop", "x", "", "r")), "drops d1 with a from or a to")
  stops(wi_fixes(c("d1", "latitude", "10.4", "north", "r")), "`fixes` latitude: 1 values do not parse")
  stops(data.frame(deployment_id = "d1", field = "drop"), "must have the columns")
  expect_identical(wi_plain(read_wi(fixes = fx[0, ])), wi_plain(base))
})

test_that("the deployments come back beside the records, with their place and camera", {
  dep <- attr(read_wi(), "deployments")
  expect_identical(dep$deployment_id, c("d1", "d2", "d3", "d4"))
  expect_identical(dep$site, c("P1", "P2", "d3", "P1"))
  expect_identical(dep$longitude, c(-84.01, -84.02, -84, -84.01))
  expect_identical(dep$fuzzed, c(FALSE, FALSE, TRUE, FALSE))
  expect_identical(dep$camera_id, c("c1", "c2", "c3", "c2"))
  expect_identical(dep$feature_type, c("Trail game", "Road dirt", "None", "Trail game"))
})

test_that("the checks are a table of rows, one verdict each, and none stops the read", {
  ch <- attr(read_wi(), "checks")
  expect_identical(names(ch), c("id", "group", "check", "value", "verdict", "n"))
  expect_false(anyDuplicated(ch$id) > 0)
  expect_true(all(ch$verdict %in% c("pass", "found", "info")))
  expect_true(all(ch$group %in% c("read", "coordinates", "time", "effort", "equipment", "identifications",
                                  "records")))
  expect_type(ch$n, "double")
})

test_that("the coordinate checks find places that move, share a point or sit close", {
  base <- read_wi()
  expect_identical(wi_check(base, "coord_one_point")$verdict, "pass")
  moved <- read_wi(function(x) {
    x$deployments$latitude[4] <- "10.5"
    x
  })
  expect_identical(wi_check(moved, "coord_one_point")$verdict, "found")
  expect_identical(wi_check(moved, "coord_one_point")$n, 1)
  shared <- read_wi(function(x) {
    x$deployments[2, c("longitude", "latitude")] <- c("-84.01", "10.4")
    x
  })
  expect_identical(wi_check(shared, "coord_shared_point")$verdict, "found")
  close <- read_wi(function(x) {
    x$deployments[2, c("longitude", "latitude")] <- c("-84.01", "10.4004")
    x
  })
  expect_identical(wi_check(close, "coord_close_pairs")$n, 1)
  # 0.0004 degrees of latitude is about 44 m
  expect_match(wi_check(close, "coord_close_pairs")$value, "44 m")
  expect_identical(wi_check(base, "coord_close_pairs")$n, 0)
  # the fuzzed deployment is not a named place
  expect_identical(wi_check(base, "coord_spacing")$n, round(peek:::wi_haversine(-84.01, 10.4, -84.02, 10.41)))
})

test_that("degrees-minutes-seconds resolutions are recognised from the text", {
  res <- peek:::wi_dms_res
  expect_identical(res(c("8.91111111", "-82.8628333", "10.4223097", "8.9")), c(1, 0.1, NA, NA))
  expect_identical(res(c("10.42528", "10.425278", "10.4252778", "10.42527778")), c(1, 1, 1, 1))
  expect_true(is.na(res("8.91234")))
})

test_that("the time checks count rows outside their deployment's dates and times", {
  x <- read_wi()
  # the puma five days after d2's end date; the person half an hour before d1's start time
  expect_identical(wi_check(x, "time_outside_dates")$n, 1)
  expect_identical(wi_check(x, "time_outside_times")$n, 1)
  expect_identical(wi_check(x, "time_max_offset")$n, 5)
  expect_identical(wi_check(x, "time_no_timestamp")$n, 1)
  clock <- read_wi(function(x) {
    i <- x$images$deployment_id == "d2"
    x$images$timestamp[i] <- sub("^2020", "2018", x$images$timestamp[i])
    x
  })
  expect_identical(wi_check(clock, "time_clock")$n, 1)
  expect_identical(wi_check(clock, "time_years")$n, 3)
})

test_that("the effort checks find overlaps, handovers, one-date deployments and silent cameras", {
  base <- read_wi()
  expect_identical(wi_check(base, "effort_overlap")$verdict, "pass")
  over <- read_wi(function(x) {
    x$deployments$start_date[4] <- "2020-01-20 00:00:00"
    x
  })
  expect_identical(wi_check(over, "effort_overlap")$verdict, "found")
  expect_identical(wi_check(over, "effort_overlap")$n, 2)
  # one deployment ends on the date the next starts: a handover, not an overlap
  hand <- read_wi(function(x) {
    x$deployments$start_date[4] <- "2020-01-31 00:00:00"
    x
  })
  expect_identical(wi_check(hand, "effort_overlap")$verdict, "pass")
  expect_identical(wi_check(hand, "effort_handover")$n, 1)
  one <- read_wi(function(x) {
    x$deployments$end_date[3] <- "2020-02-01 00:00:00"
    x$images$timestamp[12] <- "2020-02-01 22:00:00"
    x
  })
  expect_identical(wi_check(one, "effort_one_date")$n, 1)
  silent <- read_wi(function(x) {
    x$images <- x$images[x$images$deployment_id != "d3", ]
    x
  })
  expect_identical(wi_check(silent, "effort_no_images")$n, 1)
  # a picture with no time is still a picture
  expect_identical(wi_check(base, "effort_no_images")$n, 0)
})

test_that("the equipment and identification checks count what the bundle says", {
  x <- read_wi()
  expect_identical(wi_check(x, "equip_model")$n, 2)
  expect_identical(wi_check(x, "equip_cameras")$n, 1)
  # model-only identifications of an animal species: the bundle has none
  expect_identical(wi_check(x, "id_model")$n, 0)
  y <- read_wi(function(x) {
    x$images$identified_by[1:3] <- "Computer vision"
    x
  })
  expect_identical(wi_check(y, "id_model")$n, 3)
})

test_that("detections only the model identified are kept, or left out before the merge", {
  # one second of d1's tapirs: a person's row (count 1) and the model's (count 2); the model
  # alone names d1's deer (one image, two rows) and d3's jaguar, its one detection
  edit <- function(x) {
    x$images$identified_by[x$images$image_id %in% c("i2", "i3", "i11")] <- c("Computer vision ")
    x
  }
  kept <- read_wi(edit)
  expect_identical(wi_plain(kept), wi_plain(read_wi()))
  expect_identical(wi_check(kept, "rec_model_only")$n, 0)
  d <- wi_write(edit(wi_tables()))
  expect_identical(wi_plain(pk_records_wi(d, "wi")), wi_plain(kept))
  x <- read_wi(edit, model_only = "drop")
  expect_identical(wi_check(x, "rec_model_only")$n, 4)
  # the person's row alone, with its own count
  expect_identical(kept$count[kept$taxon %in% "Tapirus bairdii"], 2)
  expect_identical(x$count[x$taxon %in% "Tapirus bairdii"], 1)
  expect_false(any(x$taxon %in% c("Odocoileus virginianus", "Panthera onca")))
  # the camera was out: its unit stays, with nothing detected
  expect_identical(x$detected[x$visit == "d3"], 0L)
  expect_identical(unique(x$visit), unique(kept$visit))
  expect_identical(x$effort[!duplicated(x$visit)], kept$effort[!duplicated(kept$visit)])
  expect_identical(pk_records_check(x), wi_plain(x))
  # every other count of what was dropped, and of the bundle, is the same either way
  other <- !attr(x, "checks")$id %in% c("rec_model_only", "rec_merged", "rec_no_detection")
  expect_identical(attr(x, "checks")[other, ], attr(kept, "checks")[other, ])
  expect_identical(wi_check(x, "id_model")$n, 4)
  expect_identical(attr(x, "deployments"), attr(kept, "deployments"))
})

test_that("who identified it not recorded is not the model alone", {
  edit <- function(x) {
    x$images$identified_by[1:4] <- c("Batch Upload", "Batch Upload", NA, NA)
    x
  }
  x <- read_wi(edit, model_only = "drop")
  expect_identical(wi_plain(x), wi_plain(read_wi(edit)))
  expect_identical(wi_check(x, "rec_model_only")$n, 0)
  expect_true(all(c("Tapirus bairdii", "Odocoileus virginianus") %in% x$taxon))
})

test_that("a bundle with no images, or only blanks, keeps a no-taxon row for each deployment", {
  none <- read_wi(function(x) {
    x$images <- x$images[0, ]
    x
  })
  expect_identical(nrow(none), 4L)
  expect_true(all(none$detected == 0 & is.na(none$taxon)))
  expect_identical(pk_records_check(none), wi_plain(none))
  expect_identical(wi_check(none, "effort_no_images")$n, 4)
  blank <- read_wi(function(x) {
    x$images$common_name <- "Blank"
    x$images[c("class", "genus", "species")] <- NA
    x$images$wi_taxon_id <- "f1856211-cfb7-4a5b-9158-c0f72fd09ee6"
    x
  })
  expect_identical(nrow(blank), 4L)
  expect_true(all(blank$detected == 0))
})

test_that("arguments are checked", {
  d <- wi_write()
  expect_error(pk_records_wi(file.path(d, "nope"), "wi"), "names no directory")
  expect_error(pk_records_wi(d, c("a", "b")), "survey")
  expect_error(pk_records_wi(d, "wi", fixes = 3), "fixes")
  expect_error(pk_records_wi(d, "wi", model_only = "none"), "model_only")
  expect_error(pk_records_wi(d, "wi", model_only = c("keep", "drop")), "model_only")
  expect_error(pk_records_wi(d, "wi", model_only = TRUE), "model_only")
  expect_error(pk_records_wi(d, "wi", fixes = file.path(d, "nofile.csv")), "nofile")
})

test_that("the example bundle reads into a detection-record table", {
  d <- system.file("extdata", "wi_example", package = "peek")
  expect_true(nzchar(d))
  x <- pk_records_wi(d, survey = "example")
  expect_identical(pk_records_check(x), wi_plain(x))
  expect_gt(sum(x$detected == 1), 0)
})

test_that("a label with no class the reader has not seen is a taxon under its name, and reported", {
  x <- read_wi(function(x) {
    x$images$common_name[7] <- "Drone"
    x$images$wi_taxon_id[7] <- "00000000-0000-0000-0000-000000000000"
    x
  })
  expect_true("Drone" %in% x$taxon)
  expect_identical(wi_check(x, "read_labels_new")$verdict, "found")
  expect_match(wi_check(x, "read_labels_new")$value, "Drone")
  expect_identical(wi_check(read_wi(), "read_labels_new")$verdict, "pass")
})

test_that("an image is its file where the bundle leaves its id empty", {
  # the two tapir pictures of one second with no id: two files, the larger kept, not their sum
  x <- read_wi(function(x) {
    x$images$image_id[1:2] <- NA
    x$images$filename[1:2] <- c("a.JPG", "b.JPG")
    x$images$image_id[3:4] <- NA
    x$images$filename[3:4] <- "c.JPG"
    x
  })
  expect_identical(x$count[x$taxon %in% "Tapirus bairdii"], 2)
  # one file written as two rows: two animals
  expect_identical(x$count[x$taxon %in% "Odocoileus virginianus"], 2)
  # with neither, each row is its own picture
  y <- read_wi(function(x) {
    x$images$image_id[1:2] <- NA
    x$images$filename[1:2] <- NA
    x
  })
  expect_identical(y$count[y$taxon %in% "Tapirus bairdii"], 2)
})

test_that("a detection on a deployment's first or last second is in it", {
  x <- read_wi(function(x) {
    x$images$timestamp[1:2] <- "2020-01-01 08:00:00"
    x$images$timestamp[9] <- "2020-01-20 23:59:59"
    x
  })
  expect_true(utc("2020-01-01 08:00:00") %in% x$time[x$taxon %in% "Tapirus bairdii"])
  expect_true(utc("2020-01-20 23:59:59") %in% x$time[x$taxon %in% "Puma concolor"])
  expect_identical(wi_check(x, "rec_outside")$n, 2)
})

test_that("a deployment whose every detection is dropped keeps its no-taxon row", {
  x <- read_wi(function(x) {
    x$images$timestamp[12] <- "2020-03-01 00:00:00"
    x
  })
  expect_identical(x$detected[x$visit == "d3"], 0L)
  expect_true(is.na(x$taxon[x$visit == "d3"]))
})

test_that("the deployments carry the bundle's event name", {
  dep <- attr(read_wi(function(x) {
    x$deployments$event_name <- c("2020", "2020", "2020", "2021")
    x
  }), "deployments")
  expect_identical(dep$event_name, c("2020", "2020", "2020", "2021"))
})

test_that("a label or place name of spaces alone is no name", {
  x <- read_wi(function(x) {
    # the setup shot's label, and the tapir's genus and species, written as spaces
    x$images$common_name[7] <- "   "
    x$images[1:2, c("genus", "species", "common_name")] <- " "
    x
  })
  expect_false(any(x$taxon %in% c("", " ")))
  expect_identical(wi_check(x, "rec_no_name")$n, 3)
  y <- read_wi(function(x) {
    x$deployments$placename[2] <- "  "
    x
  })
  expect_identical(unique(y$site[y$visit == "d2"]), "d2")
  # a place name fixed to nothing is no place name
  z <- read_wi(fixes = wi_fixes(c("d2", "placename", "P2", "", "r")))
  expect_identical(unique(z$site[z$visit == "d2"]), "d2")
})

test_that("a fuzzed flag not recorded is reported, and the checks still run", {
  x <- read_wi(function(x) {
    x$deployments$fuzzed[2] <- NA
    x
  })
  expect_identical(wi_check(x, "read_fuzzed")$verdict, "found")
  expect_match(wi_check(x, "read_fuzzed")$value, "not recorded: 1")
  expect_identical(unique(x$site[x$visit == "d2"]), "P2")
})

test_that("a named place with no coordinates is reported, and the spacing reads the others", {
  x <- read_wi(function(x) {
    x$deployments[2, c("longitude", "latitude")] <- NA
    x
  })
  expect_identical(wi_check(x, "coord_missing")$n, 1)
  expect_identical(wi_check(x, "coord_missing")$verdict, "found")
  expect_true(is.na(wi_check(x, "coord_spacing")$n))
  expect_identical(wi_check(read_wi(), "coord_missing")$n, 0)
  expect_no_warning(read_wi(function(x) {
    x$deployments[2, c("longitude", "latitude")] <- NA
    x
  }))
})

test_that("a line cut short stops the read", {
  expect_error(read_wi(after = function(d) {
    f <- file.path(d, "images.csv")
    l <- readLines(f)
    l[length(l)] <- paste(strsplit(l[length(l)], ",")[[1]][1:5], collapse = ",")
    writeLines(l, f)
  }), "images.csv could not be read")
})

test_that("every image of a deployment the bundle lacks is counted, blank or not", {
  x <- read_wi(function(x) {
    x$images$deployment_id[11] <- "dy"
    x
  })
  # the puma of dx and the blank of dy
  expect_identical(wi_check(x, "rec_orphan")$n, 2)
})

test_that("a file that does not read cleanly as a CSV stops the read", {
  # cut inside a quoted field
  cut <- function(d) {
    f <- file.path(d, "images.csv")
    l <- readLines(f)
    l[length(l)] <- paste0(sub(",[^,]*$", "", l[length(l)]), ',"seen, th')
    writeLines(l, f)
  }
  expect_error(read_wi(function(x) {
    x$images$individual_animal_notes <- "a note"
    x
  }, after = cut), "images.csv could not be read")
  # a stray quote in an unquoted field of the first lines, which swallows the rows after it:
  # read.csv's only word of it is that the final line is incomplete, though the file ends in a
  # newline (further down, it warns of an end of file inside a quoted string)
  stray <- function(d) {
    f <- file.path(d, "images.csv")
    l <- readLines(f)
    i <- grep('"IMGX4.JPG"', l, fixed = TRUE)
    stopifnot(length(i) == 1)
    l[i] <- sub('"IMGX4.JPG"', 'IMG"4.JPG', l[i], fixed = TRUE)
    writeLines(l, f)
  }
  expect_error(read_wi(function(x) {
    x$images$filename[x$images$image_id == "i2"] <- "IMGX4.JPG"
    x
  }, after = stray), "images.csv could not be read")
  # a small table with no newline at its end reads
  x <- read_wi(after = function(d) {
    f <- file.path(d, "projects.csv")
    l <- readLines(f)
    writeChar(paste(l, collapse = "\n"), f, eos = NULL)
  })
  expect_identical(wi_plain(x), wi_plain(read_wi()))
})

test_that("a filled is_blank that is not 0 or 1 stops, whatever as.integer() makes of it", {
  expect_error(read_wi(function(x) {
    x$images$is_blank <- ifelse(x$images$common_name %in% "Blank", "1", "0")
    x$images$is_blank[1] <- "0.7"
    x
  }), "is_blank holds values other than 0 and 1")
})

test_that("a bundle with no deployments stops with a message that says so", {
  expect_error(read_wi(function(x) {
    x$deployments <- x$deployments[0, ]
    x
  }), "has no deployments")
})

test_that("a fixes data frame read by base read.csv(), with text of unknown encoding, reads", {
  # the place that sorts first is the one a radix sort checks, so P1's two deployments move
  f <- tempfile(fileext = ".csv")
  writeLines(c("deployment_id,field,from,to,reason", "d1,placename,P1,\u00c1rbol,r", "d4,placename,P1,\u00c1rbol,r"),
             f, useBytes = TRUE)
  fx <- utils::read.csv(f, colClasses = "character")
  x <- read_wi(fixes = fx)
  expect_identical(unique(x$site[x$visit %in% c("d1", "d4")]), "\u00c1rbol")
})

# Every file of a bundle written without its final newline, as the platform writes them.
unend <- function(d) {
  for (f in list.files(d, full.names = TRUE)) {
    b <- readBin(f, "raw", n = file.size(f))
    writeBin(b[-length(b)], f)
  }
}

test_that("a bundle whose files end without a newline reads as one whose files have it", {
  expect_identical(wi_plain(read_wi(after = unend)), wi_plain(read_wi()))
  expect_identical(wi_plain(read_wi(split = 2L, after = unend)), wi_plain(read_wi()))
})

test_that("a stray quote stops the read wherever it sits, and two of them cannot pair", {
  stray <- function(id, to) {
    function(d) {
      f <- file.path(d, "images.csv")
      l <- readLines(f)
      for (k in seq_along(id)) {
        i <- grep(paste0('"', id[k], '.JPG"'), l, fixed = TRUE)
        stopifnot(length(i) == 1)
        l[i] <- sub(paste0('"', id[k], '.JPG"'), to[k], l[i], fixed = TRUE)
      }
      writeLines(l, f)
    }
  }
  named <- function(x) {
    x$images$filename <- paste0(x$images$image_id, ".JPG")
    x$images$filename[4] <- "i3b.JPG"
    x
  }
  # in an unended file, in the first data row
  expect_error(read_wi(named, after = function(d) {
    stray("i1", 'IMG"1.JPG')(d)
    unend(d)
  }), "could not be read")
  # two on different rows, which read.csv pairs into one field, swallowing the rows between
  expect_error(read_wi(named, after = stray(c("i5", "i8"), c('IMG"5.JPG', 'IMG"8.JPG'))), "could not be read")
  # the same two, in quoted fields
  expect_error(read_wi(named, after = stray(c("i5", "i8"), c('"IMG"5.JPG"', '"IMG"8.JPG"'))), "could not be read")
  # a quote doubled inside a quoted field is text
  x <- read_wi(function(x) {
    x$images$individual_animal_notes[1] <- 'a "quoted" note, with a comma'
    x
  }, after = unend)
  expect_identical(wi_plain(x), wi_plain(read_wi()))
})

test_that("the fixes file is read as the bundle is, and a stray quote in it stops", {
  f <- tempfile(fileext = ".csv")
  writeLines(c("deployment_id,field,from,to,reason", "d3,drop,,,moved 5\" north", "d4,placename,P1,P4,r"), f)
  expect_error(read_wi(fixes = f), "could not be read")
})

test_that("an image id of spaces, or the text NA, is no id", {
  # two files of one second sharing an id that is no id: the larger, not their sum
  for (id in c(" ", "NA")) {
    x <- read_wi(function(x) {
      x$images$image_id[1:2] <- id
      x$images$filename[1:2] <- c("a.JPG", "b.JPG")
      x
    })
    expect_identical(x$count[x$taxon %in% "Tapirus bairdii"], 2, label = paste0("id '", id, "'"))
  }
})

test_that("a NUL byte stops the read with a message that says so", {
  expect_error(read_wi(after = function(d) {
    f <- file.path(d, "cameras.csv")
    b <- readBin(f, "raw", n = file.size(f))
    writeBin(c(b[1:40], as.raw(0L), b[41:length(b)]), f)
  }), "NUL byte")
})

test_that("a fix with an empty to clears the value, as an empty field in the bundle does", {
  x <- read_wi(fixes = wi_fixes(
    c("d2", "longitude", "-84.02", "", "r"), c("d2", "feature_type", "Road dirt", "", "r")
  ))
  dep <- attr(x, "deployments")
  expect_true(is.na(dep$longitude[dep$deployment_id == "d2"]))
  expect_true(is.na(dep$feature_type[dep$deployment_id == "d2"]))
  expect_identical(wi_check(x, "coord_missing")$n, 1)
})

test_that("a blank line in the middle of a file, which read.csv skips, stops the read", {
  expect_error(read_wi(after = function(d) {
    f <- file.path(d, "images.csv")
    l <- readLines(f)
    writeLines(append(l, "", after = 4), f)
  }), "images.csv could not be read: 1 records have a different number of fields")
})

test_that("a file that is not UTF-8 text stops the read with a message that says so", {
  expect_error(read_wi(after = function(d) {
    f <- file.path(d, "cameras.csv")
    l <- readLines(f)
    l[2] <- sub("Maker", "Mak\xe9r", l[2], useBytes = TRUE)
    writeLines(l, f, useBytes = TRUE)
  }), "lines are not UTF-8 text")
})

test_that("a record with a field more or less than the header stops the read", {
  # every row one field longer, which read.csv would read as row names, shifting each column
  expect_error(read_wi(after = function(d) {
    f <- file.path(d, "cameras.csv")
    l <- readLines(f)
    l[-1] <- paste0(l[-1], ",")
    writeLines(l, f)
  }), "different number of fields from the header")
})

test_that("a header that repeats a column stops the read", {
  expect_error(read_wi(after = function(d) {
    f <- file.path(d, "cameras.csv")
    l <- readLines(f)
    l[1] <- sub('"make"', '"model"', l[1], fixed = TRUE)
    writeLines(l, f)
  }), "repeats a column: model")
})

test_that("an hour past 23 does not parse", {
  expect_error(read_wi(function(x) {
    x$deployments$end_date[2] <- "2020-01-19 24:00:00"
    x
  }), "deployments end_date: 1 values do not parse")
})

test_that("a count that is not a whole number written in digits stops the read", {
  for (n in c("2.5", "0x10", "-1")) {
    expect_error(read_wi(function(x) {
      x$images$number_of_objects[1] <- n
      x
    }), "not a whole count", label = n)
  }
})

test_that("a no-break space is trimmed as a space is", {
  x <- read_wi(function(x) {
    x$images$common_name[5] <- "Blank\u00a0"
    x$images$genus[1] <- "\u00a0Tapirus"
    x
  })
  expect_false(any(grepl("Blank", x$taxon)))
  expect_true("Tapirus bairdii" %in% x$taxon)
})

test_that("every test of white space alone counts a no-break space as white space", {
  nb <- "\u00a0"
  # what was trimmed is counted with the same pattern that trimmed it
  x <- read_wi(function(x) {
    x$images$common_name[5] <- paste0("Blank", nb)
    x$deployments$placename[2] <- paste0("P2", nb)
    x
  })
  expect_identical(wi_check(x, "read_padded_label")$n, 1)
  expect_identical(wi_check(x, "read_padded_placename")$n, 1)
  # an image id of a no-break space alone is no id
  y <- read_wi(function(x) {
    x$images$image_id[1:2] <- nb
    x$images$filename[1:2] <- c("a.JPG", "b.JPG")
    x
  })
  expect_identical(y$count[y$taxon %in% "Tapirus bairdii"], 2)
  # a fix's reason or to of a no-break space alone is none
  expect_error(read_wi(fixes = wi_fixes(c("d1", "placename", "P1", "P9", nb))), "a fix with no reason")
  z <- read_wi(fixes = wi_fixes(c("d2", "feature_type", "Road dirt", nb, "r")))
  dep <- attr(z, "deployments")
  expect_true(is.na(dep$feature_type[dep$deployment_id == "d2"]))
})

test_that("a file whose lines end in a carriage return alone stops with a message that says so", {
  expect_error(read_wi(after = function(d) {
    f <- file.path(d, "cameras.csv")
    l <- readLines(f)
    writeChar(paste(l, collapse = "\r"), f, eos = NULL)
  }), "carriage return alone")
})

## The cameras' clock (peek#121) ------------------------------------------------------------

# The rows of a table with its times taken back by `hours` (each row's own, where a vector).
back <- function(v, hours) v + hours * 3600

test_that("one offset moves start, end and time to UTC, and leaves effort, count and the order", {
  x0 <- read_wi()
  x6 <- read_wi(utc_offset = -6)
  # a camera six hours behind UTC wrote 10:00 for 16:00 UTC
  expect_identical(x6$time, back(x0$time, 6))
  expect_identical(x6$start, back(x0$start, 6))
  expect_identical(x6$end, back(x0$end, 6))
  expect_identical(x6$time[1], utc("2020-01-05 16:00:00"))
  expect_identical(attr(x6$time, "tzone"), "UTC")
  for (col in c("survey", "site", "visit", "replicate", "effort", "effort_unit", "taxon", "detected", "count")) {
    expect_identical(x6[[col]], x0[[col]], info = col)
  }
  expect_identical(x6$utc_offset, rep(-6, nrow(x6)))
  expect_identical(x0$utc_offset, rep(NA_real_, nrow(x0)))
})

test_that("an offset a deployment moves each deployment by its own, in whatever order given", {
  x0 <- read_wi()
  given <- c(d3 = 2, d1 = -6, d4 = 0, d2 = 5.75)
  x <- read_wi(utc_offset = given)
  h <- unname(given[x0$visit])
  expect_identical(x$utc_offset, h)
  expect_identical(x$time, back(x0$time, -h))
  expect_identical(x$start, back(x0$start, -h))
  expect_identical(x$end, back(x0$end, -h))
  expect_identical(x$visit, x0$visit)
  expect_identical(x$effort, x0$effort)
  # d2 is 5 hours 45 minutes ahead: its puma at 15:00 on the camera was 09:15 UTC
  expect_identical(x$time[x$visit == "d2"], utc("2020-01-20 09:15:00"))
})

test_that("an offset of 0 changes nothing but the column and the offset's checks", {
  x0 <- read_wi()
  z <- read_wi(utc_offset = 0)
  expect_identical(z$utc_offset, rep(0, nrow(z)))
  keep <- setdiff(names(x0), "utc_offset")
  expect_identical(wi_plain(z)[keep], wi_plain(x0)[keep])
  new <- c("time_utc_offset", "time_offset_longitude")
  c0 <- attr(x0, "checks")
  cz <- attr(z, "checks")
  expect_identical(cz[!cz$id %in% new, ], c0[!c0$id %in% new, ])
})

test_that("the end at midnight, the last second and the drops are decided on the camera's clock", {
  edit <- function(x) {
    x$images$timestamp[9] <- "2020-01-20 23:59:59"
    x
  }
  x0 <- read_wi(edit)
  x <- read_wi(edit, utc_offset = -6)
  # d2's end, written at midnight, is the last second of its date on the camera's clock
  expect_identical(x$end[x$visit == "d2"][1], utc("2020-01-21 05:59:59"))
  expect_identical(wi_check(x, "rec_midnight_end")$n, 3)
  # the puma on that last second is in d2, and the one five days later is not
  expect_true(utc("2020-01-21 05:59:59") %in% x$time[x$taxon %in% "Puma concolor"])
  expect_identical(wi_check(x, "rec_outside")$n, wi_check(x0, "rec_outside")$n)
  # dates are the camera's: moved first, each end written at midnight would read as 06:00, not
  # a date, and the checks that count by date would read other dates
  for (id in c("time_outside_dates", "time_outside_times", "time_clock", "time_max_offset", "effort_one_date",
               "effort_overlap", "effort_handover")) {
    expect_identical(wi_check(x, id), wi_check(x0, id), info = id)
  }
})

test_that("every check but the offset's is the same with an offset and without", {
  x0 <- read_wi()
  new <- c("time_utc_offset", "time_offset_longitude")
  for (off in list(-6, c(d1 = 3, d2 = -11, d3 = 14, d4 = -12))) {
    c0 <- attr(x0, "checks")
    c1 <- attr(read_wi(utc_offset = off), "checks")
    expect_identical(c1[!c1$id %in% new, ], c0[!c0$id %in% new, ])
    expect_identical(sum(c1$id %in% new), 2L)
  }
})

test_that("the deployments carry the offset and agree with the table", {
  x <- read_wi(utc_offset = c(d1 = -6, d2 = -5, d3 = -6, d4 = 0))
  dep <- attr(x, "deployments")
  expect_identical(dep$utc_offset, c(-6, -5, -6, 0))
  one <- x[!duplicated(x$visit), ]
  k <- match(one$visit, dep$deployment_id)
  expect_identical(dep$start[k], one$start)
  expect_identical(dep$end[k], one$end)
  expect_identical(dep$start[1], utc("2020-01-01 14:00:00"))
  expect_identical(attr(read_wi(), "deployments")$utc_offset, rep(NA_real_, 4))
})

test_that("an offset that cannot be the cameras' stops the read", {
  expect_error(read_wi(utc_offset = "-6"), "utc_offset")
  expect_error(read_wi(utc_offset = NA_real_), "utc_offset")
  expect_error(read_wi(utc_offset = Inf), "utc_offset")
  expect_error(read_wi(utc_offset = numeric(0)), "utc_offset")
  expect_error(read_wi(utc_offset = 15), "-12 to 14")
  expect_error(read_wi(utc_offset = -12.5), "-12 to 14")
  expect_error(read_wi(utc_offset = c(-6, -5)), "named")
  expect_error(read_wi(utc_offset = c(d1 = -6, -6, d3 = -6, d4 = -6)), "named")
  expect_error(read_wi(utc_offset = c(d1 = -6, d2 = NA, d3 = -6, d4 = -6)), "utc_offset")
  expect_error(read_wi(utc_offset = c(d1 = -6, d1 = -5, d2 = -6, d3 = -6, d4 = -6)), "d1")
  expect_error(read_wi(utc_offset = c(d1 = -6, d2 = -6, d3 = -6, d4 = -6, dz = -6)), "dz")
  expect_error(read_wi(utc_offset = c(d1 = -6, d2 = -6, d3 = -6)), "d4")
  # the edges are offsets clocks are set to
  expect_identical(unique(read_wi(utc_offset = 14)$utc_offset), 14)
  expect_identical(unique(read_wi(utc_offset = -12)$utc_offset), -12)
})

test_that("a deployment a fix drops may be named in the offsets, or left out", {
  drop <- wi_fixes(c("d4", "drop", "", "", "uploaded twice"))
  a <- read_wi(fixes = drop, utc_offset = c(d1 = -6, d2 = -6, d3 = -6, d4 = -6))
  b <- read_wi(fixes = drop, utc_offset = c(d1 = -6, d2 = -6, d3 = -6))
  expect_identical(a, b)
  expect_false("d4" %in% a$visit)
})

test_that("the offset's checks say whether one was given and whether it fits the longitude", {
  none <- read_wi()
  expect_identical(wi_check(none, "time_utc_offset")$verdict, "found")
  expect_identical(wi_check(none, "time_utc_offset")$n, 0)
  expect_identical(wi_check(none, "time_offset_longitude")$verdict, "info")
  given <- read_wi(utc_offset = -6)
  expect_identical(wi_check(given, "time_utc_offset")$verdict, "info")
  expect_identical(wi_check(given, "time_utc_offset")$n, 4)
  expect_match(wi_check(given, "time_utc_offset")$value, "-6")
  # 84 degrees west is 5.6 hours behind UTC by the sun
  expect_identical(wi_check(given, "time_offset_longitude")$verdict, "pass")
  expect_identical(wi_check(given, "time_offset_longitude")$n, 0)
  # the sign turned round is 11.6 hours from the sun
  wrong <- read_wi(utc_offset = c(d1 = 6, d2 = -6, d3 = 6, d4 = -6))
  expect_identical(wi_check(wrong, "time_offset_longitude")$verdict, "found")
  expect_identical(wi_check(wrong, "time_offset_longitude")$n, 2)
  expect_match(wi_check(wrong, "time_offset_longitude")$value, "d1, d3")
  # just inside and just outside 4 hours of 84.00 to 84.02 degrees west (-5.600 to -5.601)
  expect_identical(wi_check(read_wi(utc_offset = -1.61), "time_offset_longitude")$n, 0)
  expect_identical(wi_check(read_wi(utc_offset = -1.59), "time_offset_longitude")$n, 4)
  # round the clock: 14 hours ahead at 165 degrees west (11 behind by the sun) is 1 hour from
  # the sun, not 25
  far <- read_wi(function(x) {
    x$deployments$longitude <- "-165"
    x
  }, utc_offset = 14)
  expect_identical(wi_check(far, "time_offset_longitude")$n, 0)
  # a deployment with no longitude is not judged
  nolon <- read_wi(function(x) {
    x$deployments$longitude[3] <- ""
    x
  }, utc_offset = 6)
  expect_identical(wi_check(nolon, "time_offset_longitude")$n, 3)
  expect_identical(attr(none, "checks")$group[attr(none, "checks")$id == "time_utc_offset"], "time")
})

test_that("the example bundle with its cameras' offset gives the first deer at 06:41 UTC, near its sun", {
  d <- system.file("extdata", "wi_example", package = "peek")
  x <- pk_records_wi(d, survey = "example", utc_offset = -6)
  one <- x[which(x$taxon == "Odocoileus virginianus")[1], ]
  expect_identical(one$time, utc("2021-03-03 06:41:53"))
  expect_identical(wi_check(x, "time_offset_longitude")$verdict, "pass")
})

test_that("a bundle with no images reads with an offset, its deployments moved", {
  empty <- function(x) {
    x$images <- x$images[0, ]
    x
  }
  x0 <- read_wi(empty)
  x <- read_wi(empty, utc_offset = c(d1 = -6, d2 = 1, d3 = -6, d4 = 0))
  expect_identical(x$utc_offset, c(-6, 1, -6, 0))
  expect_identical(x$start, back(x0$start, -x$utc_offset))
  expect_true(all(is.na(x$time)))
  expect_identical(pk_records_check(x), wi_plain(x))
  # d2's 1 hour ahead and d4's clock on UTC are both far from 84 degrees west's 5.6 hours behind
  expect_identical(wi_check(x, "time_offset_longitude")$n, 2)
  expect_match(wi_check(x, "time_offset_longitude")$value, "d2, d4")
})

## What the read drops (peek#126) -----------------------------------------------------------

# The dropped rows of the bundle in helper-wi.R, written by hand: the person half an hour before
# d1's start, the puma after d2's end (a date written at midnight, so its last second), d4's
# picture with no time, and the puma of a deployment the bundle lacks.
dropped_want <- function() {
  data.frame(
    deployment_id = c("d1", "d2", "d4", "dx"), image_id = c("i7", "i9", "i13", "i12"),
    filename = NA_character_, time = utc(c("2020-01-01 07:30:00", "2020-01-25 15:00:00", NA, "2020-01-05 10:00:00")),
    taxon = c("Homo sapiens", "Puma concolor", "Puma concolor", "Puma concolor"), count = c(1, 1, 1, 1),
    utc_offset = NA_real_, reason = c("outside", "outside", "no_timestamp", "orphan"),
    side = c("before", "after", NA, NA), gap_days = c(1800 / 86400, 399601 / 86400, NA, NA),
    stringsAsFactors = FALSE
  )
}

# Each count of what was dropped is its rows in the table: a table first, so a count of 0 does
# not pass on a read that returns none.
expect_dropped_counted <- function(x) {
  d <- attr(x, "dropped")
  expect_s3_class(d, "data.frame")
  expect_identical(names(d), names(dropped_want()))
  reasons <- c("orphan", "no_timestamp", "no_name", "outside", "model_only")
  expect_true(all(d$reason %in% reasons))
  for (r in reasons) expect_identical(as.numeric(sum(d$reason == r)), wi_check(x, paste0("rec_", r))$n, info = r)
}

test_that("what the read dropped comes back beside the checks, each row with its reason", {
  x <- read_wi(function(x) {
    x$images$filename[8] <- "person.JPG"
    x
  })
  want <- dropped_want()
  want$filename[1] <- "person.JPG"
  expect_identical(attr(x, "dropped"), want)
  expect_dropped_counted(x)
})

test_that("a dropped row that names nothing, or that only the model named, says so", {
  x <- read_wi(function(x) {
    x$images[3:4, c("class", "genus", "species", "common_name", "wi_taxon_id")] <- NA
    x
  })
  d <- attr(x, "dropped")
  expect_identical(d$image_id[d$reason == "no_name"], c("i3", "i3"))
  expect_identical(d$taxon[d$reason == "no_name"], c(NA_character_, NA_character_))
  expect_dropped_counted(x)
  # the model's rows, only when they are dropped: d1's tapir and deer, and d3's jaguar
  edit <- function(x) {
    x$images$identified_by[x$images$image_id %in% c("i2", "i3", "i11")] <- "Computer vision"
    x
  }
  y <- read_wi(edit, model_only = "drop")
  d <- attr(y, "dropped")
  m <- d[d$reason == "model_only", ]
  expect_identical(m$image_id, c("i2", "i3", "i3", "i11"))
  expect_identical(m$taxon, c("Tapirus bairdii", "Odocoileus virginianus", "Odocoileus virginianus", "Panthera onca"))
  # each row's own count, before the rows of one second are merged
  expect_identical(m$count, c(2, 1, 1, 1))
  expect_true(all(is.na(m$side) & is.na(m$gap_days)))
  expect_dropped_counted(y)
  kept <- read_wi(edit)
  expect_identical(attr(kept, "dropped"), dropped_want())
  expect_dropped_counted(kept)
})

test_that("a blank picture of a deployment the bundle lacks is listed, under its label", {
  x <- read_wi(function(x) {
    x$images$deployment_id[11] <- "dy"
    x
  })
  d <- attr(x, "dropped")
  expect_identical(d$taxon[d$reason == "orphan"], c("Blank", "Puma concolor"))
  expect_dropped_counted(x)
})

test_that("the example bundle's dropped rows are its counts", {
  d <- system.file("extdata", "wi_example", package = "peek")
  expect_dropped_counted(pk_records_wi(d, survey = "example"))
  expect_dropped_counted(pk_records_wi(d, survey = "example", model_only = "drop", utc_offset = -6))
})

test_that("a dropped row's time is moved to UTC as the table's is, and its gap is not", {
  x <- read_wi(utc_offset = c(d1 = -6, d2 = 2, d3 = 0, d4 = 1))
  want <- dropped_want()
  want$time[1:2] <- utc(c("2020-01-01 13:30:00", "2020-01-25 13:00:00"))
  # the orphan has no deployment, so no offset: its time is as the camera wrote it
  want$utc_offset <- c(-6, 2, 1, NA)
  expect_identical(attr(x, "dropped"), want)
})

test_that("a row dropped for two reasons is listed once, under the first", {
  x <- read_wi(function(x) {
    none <- c("class", "genus", "species", "common_name", "wi_taxon_id")
    # the person before d1's start names nothing; the puma after d2's end is the model's; d4's
    # picture with no time names nothing; and the orphan has no time and names nothing
    x$images[c(8, 13, 14), none] <- NA
    x$images$identified_by[10] <- "Computer vision"
    x$images$timestamp[13] <- NA
    x
  }, model_only = "drop")
  d <- attr(x, "dropped")
  expect_identical(d$image_id, c("i7", "i9", "i13", "i12"))
  expect_identical(d$reason, c("no_name", "outside", "no_timestamp", "orphan"))
  expect_dropped_counted(x)
})

test_that("dropped rows are in the deployments' order, then by time, and are not merged", {
  x <- read_wi(function(x) {
    i <- x$images
    late <- i[c(10, 10, 10), ]
    # two images of one second after d2's end, and one a day before them, written after them
    late$image_id <- c("z1", "z2", "z3")
    late$timestamp <- c("2020-01-24 10:00:00", "2020-01-24 10:00:00", "2020-01-23 10:00:00")
    untimed <- i[10, ]
    untimed$image_id <- "z4"
    untimed$timestamp <- NA
    # two orphans, the later time first, ahead of every other row
    lone <- i[c(13, 13), ]
    lone$image_id <- c("o1", "o2")
    lone$timestamp <- c("2020-03-01 10:00:00", "2020-02-01 10:00:00")
    x$images <- rbind(lone, untimed, late, i)
    x
  })
  d <- attr(x, "dropped")
  expect_identical(d$image_id, c("i7", "z3", "z1", "z2", "i9", "z4", "i13", "o1", "o2", "i12"))
  expect_dropped_counted(x)
})

test_that("a read that drops nothing returns the table with its columns and no rows", {
  want <- dropped_want()[0, ]
  x <- read_wi(function(x) {
    x$images <- x$images[-c(8, 10, 13, 14), ]
    x
  })
  expect_identical(attr(x, "dropped"), want)
  none <- read_wi(function(x) {
    x$images <- x$images[0, ]
    x
  }, utc_offset = -6)
  expect_identical(attr(none, "dropped"), want)
})

test_that("the pictures of a deployment a fix drops leave with it, and are not listed", {
  x <- read_wi(fixes = wi_fixes(c("d2", "drop", "", "", "uploaded twice")))
  expect_identical(attr(x, "dropped")$deployment_id, c("d1", "d4", "dx"))
})

## A camera whose clock reset (peek#153) ----------------------------------------------------

# A fixes table with the two optional columns, one row per shift: deployment_id, from, to,
# window_from, window_to.
wi_shifts <- function(...) {
  rows <- list(...)
  fx <- do.call(wi_fixes, lapply(rows, function(r) c(r[1], "timestamp", r[2], r[3], "the clock reset")))
  fx$window_from <- vapply(rows, `[`, "", 4)
  fx$window_to <- vapply(rows, `[`, "", 5)
  fx
}

# The bundle with the times of images `i` written `by` seconds from the true ones.
clock_off <- function(i, by) {
  function(x) {
    x$images$timestamp[i] <- format(utc(x$images$timestamp[i]) + by, "%Y-%m-%d %H:%M:%S", tz = "UTC")
    x
  }
}

# A read less the row of the checks that counts the pictures moved, which differs by design.
but_moved <- function(x) {
  ch <- attr(x, "checks")
  attr(x, "checks") <- ch[ch$id != "read_fixes_timestamp", ]
  x
}

# d1's clock at 2017-01-01 00:00:00 when its first picture, the person at 07:30 on 2020-01-01,
# was taken: 1,095 days and 7 hours 30 minutes behind
reset <- -(1095 * 86400 + 7.5 * 3600)

test_that("a camera whose clock reset is put back by the true time of one picture", {
  edit <- clock_off(1:8, reset)
  expect_identical(edit(wi_tables())$images$timestamp[c(1, 8)], c("2017-01-05 02:30:00", "2017-01-01 00:00:00"))
  base <- read_wi()
  lost <- read_wi(edit)
  expect_identical(lost$detected[lost$visit == "d1"], 0L)
  fx <- wi_fixes(c("d1", "timestamp", "2017-01-05 02:30:00", "2020-01-05 10:00:00", "the clock reset"))
  x <- read_wi(edit, fixes = fx)
  # the records, the deployments, the dropped rows and every check but the moved count
  expect_identical(but_moved(x), but_moved(base))
  # the person at 07:30, before the 08:00 start and on its date, is moved and not refused, and
  # is dropped as outside, at its moved time
  d <- attr(x, "dropped")
  expect_identical(d$time[d$deployment_id == "d1"], utc("2020-01-01 07:30:00"))
  expect_identical(d$side[d$deployment_id == "d1"], "before")
  # every picture of d1, the blank and the model failure too, and no deployment changed
  expect_identical(wi_check(x, "read_fixes_timestamp")$n, 8)
  expect_identical(wi_check(x, "read_fixes_timestamp")$verdict, "info")
  expect_match(wi_check(x, "read_fixes_timestamp")$value, "8 pictures, in 1 deployments", fixed = TRUE)
  expect_identical(wi_check(x, "read_fixes")$n, 0)
  expect_identical(wi_check(base, "read_fixes_timestamp")$n, 0)
})

test_that("a window moves its own pictures, both ends included, and no other", {
  # reset part way through: from the deer on, up to the set-up shot
  edit <- clock_off(3:7, reset)
  x <- read_wi(edit, fixes = wi_shifts(
    c("d1", "2017-01-06 04:30:00", "2020-01-06 12:00:00", "2017-01-06 04:30:00", "2017-01-08 01:00:00")
  ))
  expect_identical(but_moved(x), but_moved(read_wi()))
  expect_identical(wi_check(x, "read_fixes_timestamp")$n, 5)
  # a day later for the deer (two rows) and the blank at 09:00 the next day, the window's two
  # ends; the model failure half an hour after it, and the tapir before it, stay
  day <- c("d1", "2020-01-06 12:00:00", "2020-01-07 12:00:00")
  y <- read_wi(fixes = wi_shifts(c(day, "2020-01-06 12:00:00", "2020-01-07 09:00:00")))
  expect_identical(wi_check(y, "read_fixes_timestamp")$n, 3)
  expect_identical(y$time[y$taxon %in% "Odocoileus virginianus"], utc("2020-01-07 12:00:00"))
  expect_identical(y$time[y$taxon %in% "Tapirus bairdii"], utc("2020-01-05 10:00:00"))
  # one end left empty is open: to the end, the set-up shot too, and from the start
  open_to <- read_wi(fixes = wi_shifts(c(day, "2020-01-06 12:00:00", "")))
  expect_identical(wi_check(open_to, "read_fixes_timestamp")$n, 5)
  open_from <- read_wi(fixes = wi_shifts(c(day, NA, "2020-01-06 12:00:00")))
  expect_identical(wi_check(open_from, "read_fixes_timestamp")$n, 5)
  expect_identical(open_from$time[open_from$taxon %in% "Setup_Pickup"], utc("2020-01-08 08:30:00"))
})

test_that("two windows of one deployment are matched on the times as written, before any is moved", {
  # the tapirs reset to 2017; the pictures after them two days behind. The tapirs' true time,
  # 10:00 on 5 January, lies in the second window
  edit <- function(x) clock_off(3:7, -2 * 86400)(clock_off(1:2, reset)(x))
  shifts <- list(
    c("d1", "2017-01-05 02:30:00", "2020-01-05 10:00:00", "", "2017-12-31 23:59:59"),
    c("d1", "2020-01-04 12:00:00", "2020-01-06 12:00:00", "2020-01-04 00:00:00", "2020-01-06 23:59:59")
  )
  for (o in list(1:2, 2:1)) {
    x <- read_wi(edit, fixes = do.call(wi_shifts, shifts[o]))
    expect_identical(but_moved(x), but_moved(read_wi()))
    expect_identical(wi_check(x, "read_fixes_timestamp")$n, 7)
    expect_match(wi_check(x, "read_fixes_timestamp")$value, "in 1 deployments", fixed = TRUE)
  }
})

test_that("a picture put back in its deployment is a record, and leaves the dropped table", {
  x <- read_wi(fixes = wi_shifts(
    c("d2", "2020-01-25 15:00:00", "2020-01-18 15:00:00", "2020-01-25 15:00:00", "2020-01-25 15:00:00")
  ))
  expect_true(utc("2020-01-18 15:00:00") %in% x$time[x$visit == "d2"])
  expect_false("i9" %in% attr(x, "dropped")$image_id)
  expect_dropped_counted(x)
})

test_that("a shift is held to the deployment's dates as the other fixes leave them", {
  dates <- wi_fixes(
    c("d1", "start_date", "2020-01-01 08:00:00", "2021-01-01 08:00:00", "typed wrong"),
    c("d1", "end_date", "2020-01-31 17:00:00", "2021-01-31 17:00:00", "typed wrong")
  )
  shift <- wi_fixes(c("d1", "timestamp", "2020-01-05 10:00:00", "2021-01-05 10:00:00", "the clock reset"))
  x <- read_wi(fixes = rbind(shift, dates))
  expect_identical(x$time[x$taxon %in% "Tapirus bairdii"], utc("2021-01-05 10:00:00"))
  expect_identical(wi_check(x, "read_fixes")$n, 2)
  expect_identical(wi_check(x, "read_fixes_timestamp")$n, 8)
  expect_error(read_wi(fixes = shift), "outside its deployment's dates")
})

test_that("a shift and the cameras' offset each move a picture once", {
  fx <- wi_fixes(c("d1", "timestamp", "2017-01-05 02:30:00", "2020-01-05 10:00:00", "the clock reset"))
  x <- read_wi(clock_off(1:8, reset), fixes = fx, utc_offset = -6)
  expect_identical(but_moved(x), but_moved(read_wi(utc_offset = -6)))
  expect_identical(x$time[1], utc("2020-01-05 16:00:00"))
})

test_that("a picture with no time is left alone by a shift of its deployment", {
  x <- read_wi(fixes = wi_fixes(c("d4", "timestamp", "2020-02-05 06:00:00", "2020-02-06 06:00:00", "r")))
  # d4's blank moves; its picture with no time stays without one, and is dropped for it
  expect_identical(wi_check(x, "read_fixes_timestamp")$n, 1)
  expect_identical(attr(x, "dropped"), dropped_want())
})

test_that("a fixes file holds the window columns, or none of them, and an empty cell is open", {
  edit <- clock_off(3:7, reset)
  fx <- wi_shifts(c("d1", "2017-01-06 04:30:00", "2020-01-06 12:00:00", "", "2017-12-31 23:59:59"))
  other <- wi_fixes(c("d3", "drop", "", "", "r"))
  other$window_from <- other$window_to <- ""
  fx <- rbind(fx, other)
  f <- tempfile(fileext = ".csv")
  utils::write.csv(fx, f, row.names = FALSE, na = "")
  want <- read_wi(edit, fixes = fx)
  expect_identical(wi_check(want, "read_fixes_timestamp")$n, 5)
  expect_identical(read_wi(edit, fixes = f), want)
  # white space alone, a no-break space included, is an empty cell
  fx$window_from <- "\u00a0"
  expect_identical(read_wi(edit, fixes = fx), want)
  # one column alone: the other is open
  one <- fx[c("deployment_id", "field", "from", "to", "reason", "window_to")]
  expect_identical(read_wi(edit, fixes = one), want)
})

test_that("a shift that does not fit the bundle stops the read", {
  stops <- function(fixes, pattern) expect_error(read_wi(fixes = fixes), pattern)
  shift <- function(id = "d1", from = "2020-01-05 10:00:00", to = "2020-01-06 10:00:00", w_from = "", w_to = "") {
    wi_shifts(c(id, from, to, w_from, w_to))
  }
  stops(shift(id = "nope"), "a deployment the bundle lacks: nope")
  # the picture it names: none at that time, one of another deployment, or one outside the window
  none <- "d1 has no picture timed '2020-01-05 10:00:01'"
  stops(shift(from = "2020-01-05 10:00:01"), none)
  stops(shift(from = "2020-01-20 15:00:00"), "d1 has no picture timed '2020-01-20 15:00:00'")
  stops(shift(w_from = "2020-01-06 00:00:00"), "d1 has no picture timed '2020-01-05 10:00:00' in the fix's window")
  # what is not a time, or is not given
  stops(shift(from = "2020-01-05"), "`fixes` timestamp from: 1 values do not parse")
  stops(shift(to = "2020-01-06"), "`fixes` timestamp to: 1 values do not parse")
  stops(shift(w_from = "2020-01-01"), "`fixes` window_from: 1 values do not parse")
  stops(shift(w_to = "NA"), "`fixes` window_to: 1 values do not parse")
  stops(shift(from = " "), "d1 timestamp needs both a from and a to")
  stops(shift(to = ""), "d1 timestamp needs both a from and a to")
  # two windows that share a picture
  stops(rbind(shift(w_to = "2020-01-06 12:00:00"),
              shift(from = "2020-01-06 12:00:00", to = "2020-01-07 12:00:00", w_from = "2020-01-06 12:00:00")),
        "moves a picture of d1 twice")
  # a window on a field that moves no picture
  other <- wi_fixes(c("d1", "placename", "P1", "P9", "r"))
  other$window_from <- "2020-01-01 00:00:00"
  stops(other, "a window on placename")
  other$window_from <- NULL
  other$window_to <- "2020-01-01 00:00:00"
  stops(other, "a window on placename")
  # a moved picture on a date outside its deployment: d2's last puma, five days past the end
  stops(shift(id = "d2", from = "2020-01-20 15:00:00", to = "2020-01-19 15:00:00"),
        "leaves 1 of its 3 pictures on a date outside its deployment's dates.*2020-01-24 15:00:00")
  # before the start as after the end, and a blank as any other
  stops(shift(id = "d2", from = "2020-01-10 01:00:00", to = "2019-12-31 23:59:59", w_to = "2020-01-10 01:00:00"),
        "leaves 1 of its 1 pictures on a date outside.*2019-12-31 23:59:59")
  # a deployment another fix drops
  stops(rbind(shift(), transform(wi_fixes(c("d1", "drop", "", "", "r")), window_from = "", window_to = "")),
        "drops d1 and moves its pictures")
})

## A run of pictures filed under the wrong deployment (peek#162) -----------------------------

# The bundle with a file name for each picture, numbered in the order of its deployment's times,
# and d1's 0002 to 0006 seven seconds past the minute: every other time in the bundle is on a
# whole minute, which the check of shared pictures leaves out.
#   d1  0001 the person (images row 8), 0002 and 0003 the tapirs, 0004 the deer (rows 3 and 4),
#       0005 the blank, 0006 the model failure, 0007 the set-up shot
#   d2  0007 the blank, 0008 the puma on its end date, 0009 the puma after it
named <- function(x) {
  n <- c(2, 3, 4, 4, 5, 6, 7, 1, 8, 9, 7, 1, 1, 1, 2)
  x$images$filename <- sprintf("IMG_%04d.JPG", as.integer(n))
  x$images$timestamp[1:6] <- sub(":00$", ":07", x$images$timestamp[1:6])
  x
}

# That bundle with d1's 0002 to 0006, from 5 to 7 January, filed under d2 as well, whose dates
# hold them, under image ids of their own: five pictures in six rows.
filed <- function(x) {
  x <- named(x)
  run <- x$images[1:6, ]
  run$deployment_id <- "d2"
  run$image_id <- paste0("j", run$image_id)
  x$images <- rbind(x$images, run)
  x
}

# A fixes table of runs left out, one a row: deployment_id, the first and the last file name.
wi_runs <- function(...) {
  do.call(wi_fixes, lapply(list(...), function(r) c(r[1], "drop_files", r[2], r[3], "filed under two cameras")))
}

run_d2 <- wi_runs(c("d2", "IMG_0002.JPG", "IMG_0006.JPG"))

# A read less the rows of the checks that count the files as they were read, and the pictures left
# out, which differ by design from those of a bundle that never held the run.
but_run <- function(x) {
  ch <- attr(x, "checks")
  attr(x, "checks") <- ch[!ch$id %in% c("read_rows", "read_is_blank_filled", "read_fixes_files"), ]
  rownames(attr(x, "checks")) <- NULL
  x
}

# d1 alone, each of its pictures under the name given, at the time given: the pictures a run
# leaves are those still in the table or the dropped rows. No picture is blank.
files_left <- function(names, from, to, times = NULL, fixes = wi_runs(c("d1", from, to))) {
  if (is.null(times)) times <- format(utc("2020-01-05 10:00:00") + seq_along(names), tz = "UTC")
  x <- read_wi(function(x) {
    x$deployments <- x$deployments[1, ]
    x$images <- x$images[rep(1, length(names)), ]
    x$images$filename <- names
    # a taxon of its own for each picture, so the table says which are left
    x$images$species <- paste0("s", seq_along(names))
    x$images$image_id <- paste0("p", seq_along(names))
    x$images$timestamp <- times
    x
  }, fixes = fixes)
  taxon <- c(x$taxon, attr(x, "dropped")$taxon)
  names[sort(as.integer(sub("^Tapirus s", "", taxon[!is.na(taxon)])))]
}

test_that("a run of pictures left out of a deployment reads as a bundle that never held it", {
  clean <- read_wi(named)
  # without the fix the tapirs and the deer are also at d2
  twice <- read_wi(filed)
  expect_identical(sum(twice$visit == "d2"), 3L)
  expect_false(identical(but_run(twice), but_run(clean)))
  x <- read_wi(filed, fixes = run_d2)
  # the records, the deployments, the dropped rows and every other check
  expect_identical(but_run(x), but_run(clean))
  # five pictures, the deer's of two rows counted once
  n <- wi_check(x, "read_fixes_files")
  expect_identical(n$n, 5)
  expect_identical(n$verdict, "info")
  expect_identical(n$value, "5 pictures, 6 rows, in 1 deployments")
  expect_identical(wi_check(x, "read_fixes")$n, 0)
  expect_identical(wi_check(clean, "read_fixes_files")$n, 0)
})

test_that("both ends of a run are in it, and the pictures beside it are left", {
  x <- read_wi(named, fixes = wi_runs(c("d1", "IMG_0003.JPG", "IMG_0005.JPG")))
  # one tapir of the two, the set-up shot, and the person before the start
  expect_identical(x$taxon[x$visit == "d1"], c("Tapirus bairdii", "Setup_Pickup"))
  expect_identical(x$count[x$visit == "d1"], c(1, 1))
  expect_identical(attr(x, "dropped")$filename[1], "IMG_0001.JPG")
  # the blank at 0005 is gone, and the model failure at 0006 is not
  expect_identical(wi_check(x, "read_is_blank")$n, wi_check(read_wi(named), "read_is_blank")$n - 1)
  expect_identical(wi_check(x, "read_fixes_files")$value, "3 pictures, 4 rows, in 1 deployments")
  # d2's and d4's pictures of those names are theirs
  expect_identical(x[x$visit != "d1", ], read_wi(named)[read_wi(named)$visit != "d1", ], ignore_attr = TRUE)
})

test_that("a picture with no time leaves with the run", {
  # d4's 0001 has no time, and 0002 is its blank
  x <- read_wi(named, fixes = wi_runs(c("d4", "IMG_0001.JPG", "IMG_0001.JPG")))
  expect_identical(wi_check(x, "rec_no_timestamp")$n, 0)
  expect_identical(wi_check(x, "read_fixes_files")$n, 1)
  expect_identical(files_left(paste0(1:4, ".JPG"), "1.JPG", "3.JPG",
                              c("2020-01-05 10:00:00", NA, "2020-01-05 10:00:02", "2020-01-05 10:00:03")), "4.JPG")
})

test_that("names are in the order of their numbers, not of their text", {
  left <- function(...) files_left(c(...)[-(1:2)], ..1, ..2)
  expect_identical(left("9.JPG", "10.JPG", "8.JPG", "9.JPG", "10.JPG", "11.JPG"), c("8.JPG", "11.JPG"))
  # names of digits alone
  expect_identical(left("9", "10", "8", "9", "10", "11"), c("8", "11"))
  # whatever their zeros
  expect_identical(left("IMG_0009", "IMG_10", "IMG_8", "IMG_0009", "IMG_10", "IMG_011"), c("IMG_8", "IMG_011"))
  # a name of two numbers: the first, then the second
  expect_identical(
    left("2-IMG_0003.JPG", "10-IMG_0001.JPG",
         "1-IMG_0009.JPG", "2-IMG_0002.JPG", "2-IMG_0003.JPG", "2-IMG_0010.JPG", "10-IMG_0001.JPG", "10-IMG_0002.JPG"),
    c("1-IMG_0009.JPG", "2-IMG_0002.JPG", "10-IMG_0002.JPG")
  )
  # a date and time to the thousandth of a second: 17 digits, and the last two are one number to
  # as.numeric()
  long <- c("20200105100000122", "20200105100000123", "20200105100000124")
  expect_identical(as.numeric(long[2]), as.numeric(long[3]))
  expect_identical(left(long[1], long[2], long), long[3])
  # so a second number does not decide between them
  expect_identical(left("20200105100000123-2", "20200105100000124-1", "20200105100000123-2", "20200105100000124-1",
                        "20200105100000124-2"), "20200105100000124-2")
  # one number written two ways is two names, and a run of one leaves the other
  expect_identical(left("IMG_001", "IMG_001", "IMG_001", "IMG_1"), "IMG_1")
  expect_identical(left("IMG_1", "IMG_1", "IMG_001", "IMG_1"), "IMG_001")
})

test_that("a run's file names given as numbers stop the read, and from a file they are text", {
  # a number has lost a name's zeros, and from 16 digits on it can be another name: read.csv() makes
  # ...123 and ...125 both ...124
  for (ends in list(c("0009", "0010"), c("20200105100000123", "20200105100000125"))) {
    f <- tempfile(fileext = ".csv")
    utils::write.csv(wi_runs(c("d1", ends)), f, row.names = FALSE)
    names <- if (nchar(ends[1]) == 4) c("0008", "0009", "0010") else paste0("2020010510000012", 2:5)
    expect_identical(files_left(names, fixes = f), names[1])
    expect_error(files_left(names, fixes = utils::read.csv(f)), "must give `from` and `to` as text")
    expect_identical(files_left(names, fixes = utils::read.csv(f, colClasses = "character")), names[1])
  }
  # one end alone, whole or not, and a factor, which is text
  fx <- wi_runs(c("d1", "9", "10"))
  expect_error(files_left(c("8", "9", "10"), fixes = transform(fx, from = 9L)), "must give `from` and `to` as text")
  expect_error(files_left(c("8", "9", "10"), fixes = transform(fx, to = 10)), "must give `from` and `to` as text")
  expect_identical(files_left(c("8", "9", "10"), fixes = transform(fx, from = factor(from), to = factor(to))), "8")
  # an end left out of the file, which read.csv() reads as a column of logical NA, is an empty end
  f <- tempfile(fileext = ".csv")
  utils::write.csv(wi_runs(c("d1", "", "10")), f, row.names = FALSE)
  fx <- transform(utils::read.csv(f), to = "10")
  expect_true(is.logical(fx$from))
  expect_error(files_left(c("8", "9", "10"), fixes = fx), "needs both a from and a to")
  # the other fixes take a number as they did
  fx <- transform(wi_fixes(c("d1", "longitude", "", "", "typed wrong")), from = -84.01, to = -84.5)
  expect_identical(attr(read_wi(fixes = fx), "deployments")$longitude[1], -84.5)
})

test_that("a run leaves the pictures of another series, and those with no name", {
  names <- c("IMG_0001.JPG", "IMG_0002.JPG", "IMG_0002.MP4", "IMG_0002.jpg", "IMG_0002 - Copy.JPG", "DSC_0002.JPG",
             NA, " ", "NA", "IMG_0003.JPG", "IMG_0004.JPG")
  expect_identical(files_left(names, "IMG_0001.JPG", "IMG_0003.JPG"), names[c(3:9, 11)])
  # a name with no number is a run of one, by the same name twice
  expect_identical(files_left(c("first.JPG", "IMG_1.JPG", "last.JPG"), "first.JPG", "first.JPG"),
                   c("IMG_1.JPG", "last.JPG"))
})

test_that("a deployment may have several runs, in any order, and so may several deployments", {
  runs <- list(c("d1", "2.JPG", "3.JPG"), c("d1", "5.JPG", "5.JPG"))
  for (o in list(1:2, 2:1)) {
    expect_identical(files_left(paste0(1:6, ".JPG"), fixes = do.call(wi_runs, runs[o])), c("1.JPG", "4.JPG", "6.JPG"))
  }
  x <- read_wi(named, fixes = wi_runs(c("d1", "IMG_0002.JPG", "IMG_0003.JPG"), c("d1", "IMG_0005.JPG", "IMG_0005.JPG")))
  expect_identical(wi_check(x, "read_fixes_files")$value, "3 pictures, 3 rows, in 1 deployments")
  # d1's 0007 and d2's 0007 are two pictures of one name
  x <- read_wi(named, fixes = wi_runs(c("d1", "IMG_0006.JPG", "IMG_0007.JPG"), c("d2", "IMG_0007.JPG", "IMG_0007.JPG")))
  expect_identical(wi_check(x, "read_fixes_files")$value, "3 pictures, 3 rows, in 2 deployments")
})

test_that("a run is left out before a clock is moved, on the times the camera wrote", {
  # d2's blank and the puma of its end date written two days early, and the run as it was: a
  # clock's fix up to the 19th would move the run too, were it there
  late <- function(x) clock_off(c(9, 11), -2 * 86400)(x)
  fx <- wi_shifts(c("d2", "2020-01-18 15:00:00", "2020-01-20 15:00:00", "", "2020-01-19 00:00:00"))
  run <- transform(run_d2, window_from = "", window_to = "")
  x <- read_wi(function(x) late(filed(x)), fixes = rbind(fx, run))
  expect_identical(but_run(x), but_run(read_wi(function(x) late(named(x)), fixes = fx)))
  expect_identical(wi_check(x, "read_fixes_timestamp")$n, 2)
  expect_identical(wi_check(x, "read_fixes_files")$n, 5)
  # so a clock's fix that names a picture of the run finds none
  gone <- wi_fixes(c("d2", "timestamp", "2020-01-05 10:00:07", "2020-01-05 11:00:07", "r"))
  expect_error(read_wi(filed, fixes = rbind(run_d2, gone)), "d2 has no picture timed '2020-01-05 10:00:07'")
})

test_that("the pictures of a run are not listed as dropped, one outside the dates too", {
  # d2's 0009 is the puma after its end, listed without the fix
  expect_true("IMG_0009.JPG" %in% attr(read_wi(named), "dropped")$filename)
  x <- read_wi(named, fixes = wi_runs(c("d2", "IMG_0009.JPG", "IMG_0009.JPG")))
  expect_false("IMG_0009.JPG" %in% attr(x, "dropped")$filename)
  expect_identical(wi_check(x, "rec_outside")$n, 1)
  expect_dropped_counted(x)
})

test_that("a run is left out the same from a fixes file, and with the cameras' offset", {
  f <- tempfile(fileext = ".csv")
  utils::write.csv(run_d2, f, row.names = FALSE)
  expect_identical(read_wi(filed, fixes = f), read_wi(filed, fixes = run_d2))
  expect_identical(but_run(read_wi(filed, fixes = run_d2, utc_offset = -6)), but_run(read_wi(named, utc_offset = -6)))
})

test_that("a run that does not fit the deployment stops the read", {
  stops <- function(fixes, pattern, edit = named) expect_error(read_wi(edit, fixes = fixes), pattern)
  run <- function(from = "IMG_0002.JPG", to = "IMG_0004.JPG", id = "d1") wi_runs(c(id, from, to))
  stops(run(id = "nope"), "a deployment the bundle lacks: nope")
  stops(run(from = " "), "d1 drop_files needs both a from and a to")
  stops(run(to = ""), "d1 drop_files needs both a from and a to")
  # an end that is no picture of the deployment: of none, or of another one
  stops(run(to = "IMG_0099.JPG"), "d1 has no picture with the file name 'IMG_0099.JPG'")
  stops(run(from = "IMG_0008.JPG"), "d1 has no picture with the file name 'IMG_0008.JPG'")
  stops(run(from = "IMG_0004.JPG", to = "IMG_0002.JPG"), "'IMG_0004.JPG' comes after 'IMG_0002.JPG'")
  # no order: two series, or two names with no number
  other <- function(a, b) {
    function(x) {
      x <- named(x)
      x$images$filename[c(1, 5)] <- c(a, b)
      x
    }
  }
  stops(run("IMG_0002.JPG", "DSC_0005.JPG"), "no order", other("IMG_0002.JPG", "DSC_0005.JPG"))
  stops(run("a.JPG", "b.JPG"), "no order", other("a.JPG", "b.JPG"))
  # the text NA is no file name
  stops(run("NA", "NA"), "d1 has no picture with the file name 'NA'", other("NA", "NA"))
  # two runs that share a picture
  stops(rbind(run(), run("IMG_0004.JPG", "IMG_0005.JPG")), "leaves out a picture of d1 twice")
  # all the deployment holds, by one run or by two
  stops(run("IMG_0001.JPG", "IMG_0007.JPG"), "every picture of d1.*`drop`")
  stops(rbind(run("IMG_0001.JPG", "IMG_0003.JPG"), run("IMG_0004.JPG", "IMG_0007.JPG")), "every picture of d1.*`drop`")
  # a deployment another fix drops, in either order, before its pictures are gone
  drop <- wi_fixes(c("d1", "drop", "", "", "r"))
  stops(rbind(drop, run()), "drops d1 and leaves out a run of its pictures")
  stops(rbind(run(), drop), "drops d1 and leaves out a run of its pictures")
  # a window, which only a clock's fix takes
  w <- run()
  w$window_from <- "2020-01-01 00:00:00"
  stops(w, "a window on drop_files")
})

test_that("a run whose names do not follow its pictures' times stops the read", {
  names <- paste0(1:5, ".JPG")
  at <- function(s) sprintf("2020-01-05 10:00:%02d", as.integer(s))
  # the clock went back between 3 and 4: one fix for each side of it is the remedy
  back <- at(c(11, 12, 13, 1, 2))
  expect_error(files_left(names, "2.JPG", "5.JPG", back), "go back at '4.JPG'")
  sides <- wi_runs(c("d1", "2.JPG", "3.JPG"), c("d1", "4.JPG", "5.JPG"))
  expect_identical(files_left(names, times = back, fixes = sides), "1.JPG")
  # a step back outside the run is not its own; one time twice is no step back
  expect_identical(files_left(names, "1.JPG", "3.JPG", back), c("4.JPG", "5.JPG"))
  expect_identical(files_left(names, "1.JPG", "3.JPG", at(c(1, 1, 1, 2, 3))), c("4.JPG", "5.JPG"))
  # a picture with no time between them does not hide the step
  expect_error(files_left(names, "2.JPG", "5.JPG", replace(back, 4, NA)), "go back at '5.JPG'")
  # a name at two times, the run's last, so that no later name goes back
  twice <- c("1.JPG", "2.JPG", "3.JPG", "3.JPG", "4.JPG")
  expect_error(files_left(twice, "2.JPG", "3.JPG", at(1:5)), "'3.JPG' stands at 2 times in d1")
  expect_error(files_left(twice, "3.JPG", "3.JPG", at(1:5)), "'3.JPG' stands at 2 times in d1")
  expect_identical(files_left(twice, "1.JPG", "2.JPG", at(1:5)), c("3.JPG", "3.JPG", "4.JPG"))
})

## Pictures that stand in two deployments (peek#162) ----------------------------------------

shared <- function(x) wi_check(x, "time_shared_pictures")

test_that("pictures filed under two deployments are found, and the fix clears them", {
  x <- shared(read_wi(filed))
  expect_identical(x$verdict, "found")
  expect_identical(x$n, 1)
  # the deer's picture is two rows, and one picture
  expect_identical(x$value, "1 pairs: d1 / d2 (5 pictures)")
  expect_identical(x$group, "time")
  y <- shared(read_wi(filed, fixes = run_d2))
  expect_identical(y$verdict, "pass")
  expect_identical(y$n, 0)
  expect_identical(y$value, "none")
  # a deployment uploaded twice, whole, is cleared by leaving it out
  whole <- function(x) {
    x <- filed(x)
    x$deployments <- rbind(x$deployments, transform(x$deployments[1, ], deployment_id = "d5"))
    x$images <- rbind(x$images, transform(x$images[1:8, ], deployment_id = "d5"))
    x
  }
  drop <- wi_fixes(c("d5", "drop", "", "", "uploaded twice"))
  expect_identical(shared(read_wi(whole, fixes = drop))$value, x$value)
})

test_that("the pictures are compared by the times the camera wrote, whatever a clock's fix moves", {
  # d1's pictures moved an hour, so its times are no longer those of the run under d2
  fx <- wi_fixes(c("d1", "timestamp", "2020-01-05 10:00:07", "2020-01-05 11:00:07", "the clock was behind"))
  expect_identical(shared(read_wi(filed, fixes = fx))$value, "1 pairs: d1 / d2 (5 pictures)")
  # and a move that makes two times one makes no pair
  apart <- function(x) {
    x <- filed(x)
    x$images$timestamp[1:6] <- sub(":07$", ":09", x$images$timestamp[1:6])
    x
  }
  fx <- wi_fixes(c("d1", "timestamp", "2020-01-05 10:00:09", "2020-01-05 10:00:07", "two seconds ahead"))
  expect_identical(shared(read_wi(apart, fixes = fx))$n, 0)
})

test_that("three deployments that hold one picture are three pairs", {
  x <- read_wi(function(x) {
    x <- named(x)
    x$images$deployment_id[c(1, 2, 3)] <- c("d1", "d2", "d3")
    x$images$filename[1:3] <- "IMG_0002.JPG"
    x$images$timestamp[1:3] <- "2020-01-05 10:00:07"
    x
  })
  expect_identical(shared(x)$n, 3)
  expect_identical(shared(x)$value, "3 pairs: d1 / d2 (1 pictures), d1 / d3 (1 pictures), d2 / d3 (1 pictures)")
})

test_that("pictures that are not one picture filed twice make no pair", {
  none <- function(edit) {
    x <- shared(read_wi(edit))
    expect_identical(list(x$value, x$verdict, x$n), list("none", "pass", 0))
  }
  # one deployment's own burst and its picture of two rows, under one name and second
  none(function(x) {
    x <- named(x)
    x$images$filename[1:2] <- "IMG_0002.JPG"
    x
  })
  # on whole minutes, as cameras that take a picture on a set hour
  none(function(x) {
    x <- filed(x)
    x$images$timestamp <- sub(":07$", ":00", x$images$timestamp)
    x
  })
  # the same times under other names, and the same names at other times
  none(function(x) {
    x <- filed(x)
    x$images$filename[16:21] <- sub("IMG", "DSC", x$images$filename[16:21])
    x
  })
  none(function(x) {
    x <- filed(x)
    x$images$timestamp[16:21] <- sub(":07$", ":08", x$images$timestamp[16:21])
    x
  })
  # one of the two is no deployment of the bundle's
  none(function(x) {
    x <- filed(x)
    x$images$deployment_id[16:21] <- "dx"
    x
  })
  # no name at all, or none that is one, at one second in two deployments
  for (nm in c(NA, " ", "NA")) {
    none(function(x) {
      x <- filed(x)
      x$images$filename <- nm
      x
    })
  }
})

test_that("the check of shared pictures reads a bundle with no pictures, and one with no times", {
  expect_identical(shared(read_wi(function(x) {
    x$images <- x$images[0, ]
    x
  }))$n, 0)
  expect_identical(shared(read_wi(function(x) {
    x <- filed(x)
    x$images$timestamp <- NA
    x
  }))$n, 0)
})
