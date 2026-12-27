# A Wildlife Insights bundle written by hand to a temporary directory, in the shape its public
# download takes (projects.csv, cameras.csv, deployments.csv, images.csv), so every rule of
# `pk_records_wi()` has a case with a known answer.
#
# Four deployments and one image of a deployment the bundle lacks:
#   d1  place P1, real times (08:00 to 17:00): a tapir burst at one second (counts 1 and 2), a
#       deer image written as two rows (1 and 1), a blank, a model failure, a set-up shot
#       inside its times and a person half an hour before its start
#   d2  place P2, an end written at midnight: a puma on its end date, and one five days after
#   d3  fuzzed, no place name: a jaguar
#   d4  place P1 again, after d1: a picture with no time, and a blank
wi_tables <- function() {
  cols <- function(table) peek:::wi_columns_known[[table]]
  frame <- function(table, ...) {
    given <- data.frame(..., stringsAsFactors = FALSE, check.names = FALSE)
    out <- as.data.frame(
      stats::setNames(rep(list(rep(NA_character_, nrow(given))), length(cols(table))), cols(table)),
      stringsAsFactors = FALSE, check.names = FALSE
    )
    out[names(given)] <- lapply(given, as.character)
    out
  }
  projects <- frame("projects", project_id = "1", project_name = "Test project", country_code = "CRI")
  cameras <- frame(
    "cameras", project_id = "1", camera_id = c("c1", "c2", "c3"), make = "Maker",
    model = c("M-1", "M-2", NA)
  )
  deployments <- frame(
    "deployments", project_id = "1", deployment_id = c("d1", "d2", "d3", "d4"),
    placename = c("P1", "P2", NA, "P1"),
    longitude = c("-84.01", "-84.02", "-84", "-84.01"), latitude = c("10.4", "10.41", "10", "10.4"),
    start_date = c("2020-01-01 08:00:00", "2020-01-01 00:00:00", "2020-02-01 00:00:00", "2020-02-01 00:00:00"),
    end_date = c("2020-01-31 17:00:00", "2020-01-20 00:00:00", "2020-02-10 00:00:00", "2020-02-28 00:00:00"),
    feature_type = c("Trail game", "Road dirt", "None", "Trail game"), camera_id = c("c1", "c2", "c3", "c2"),
    fuzzed = c("false", "false", "true", "false"), deployment_fuzzed = "false"
  )
  setup <- "c47b0c62-3d30-493f-8196-d362cf119cbf"
  blank <- "f1856211-cfb7-4a5b-9158-c0f72fd09ee6"
  images <- frame(
    "images", project_id = "1",
    deployment_id = c("d1", "d1", "d1", "d1", "d1", "d1", "d1", "d1", "d2", "d2", "d2", "d3", "dx", "d4", "d4"),
    image_id = c("i1", "i2", "i3", "i3", "i4", "i5", "i6", "i7", "i8", "i9", "i10", "i11", "i12", "i13", "i14"),
    identified_by = c("Person", "Person", "Person", "Person", "Computer vision", "Computer vision", "Person",
                      "Person", "Person", "Person", "Computer vision", "Person", "Person", "Person",
                      "Computer vision"),
    wi_taxon_id = c("t-tapir", "t-tapir", "t-deer", "t-deer", blank, NA, setup, "t-human", "t-puma", "t-puma",
                    blank, "t-jaguar", "t-puma", "t-puma", blank),
    class = c("Mammalia", "Mammalia", "Mammalia", "Mammalia", NA, "No CV Result", NA, "Mammalia", "Mammalia",
              "Mammalia", NA, "Mammalia", "Mammalia", "Mammalia", NA),
    genus = c("Tapirus", "Tapirus", "Odocoileus", "Odocoileus", NA, NA, NA, "Homo", "Puma", "Puma", NA,
              "Panthera", "Puma", "Puma", NA),
    species = c("bairdii", "bairdii", "virginianus", "virginianus", NA, NA, NA, "sapiens", "concolor",
                "concolor", NA, "onca", "concolor", "concolor", NA),
    common_name = c("Baird's Tapir", "Baird's Tapir", "White-tailed Deer", "White-tailed Deer", "Blank",
                    "No CV Result", "Setup_Pickup", "Human", "Puma", "Puma", "Blank", "Jaguar", "Puma", "Puma",
                    "Blank"),
    timestamp = c("2020-01-05 10:00:00", "2020-01-05 10:00:00", "2020-01-06 12:00:00", "2020-01-06 12:00:00",
                  "2020-01-07 09:00:00", "2020-01-07 09:30:00", "2020-01-08 08:30:00", "2020-01-01 07:30:00",
                  "2020-01-20 15:00:00", "2020-01-25 15:00:00", "2020-01-10 01:00:00", "2020-02-03 22:00:00",
                  "2020-01-05 10:00:00", NA, "2020-02-05 06:00:00"),
    number_of_objects = c("1", "2", "1", "1", "1", "1", "1", "1", "1", "1", "1", "1", "1", "1", "1"),
    fuzzed = c(rep("false", 11), "true", "false", "false", "false"), deployment_fuzzed = "false"
  )
  list(projects = projects, cameras = cameras, deployments = deployments, images = images)
}

# The tables written as a bundle's CSV files in a new temporary directory, which is returned.
# `split` writes the image table as a large bundle does: images_0.csv, images_1.csv, ..., each
# with the header, and no images.csv. `after` edits the written directory.
wi_write <- function(x = wi_tables(), split = 0L, after = NULL) {
  d <- tempfile("wi_bundle_")
  dir.create(d)
  write <- function(t, f) utils::write.csv(t, file.path(d, f), row.names = FALSE, na = "")
  for (t in setdiff(names(x), if (split) "images")) write(x[[t]], paste0(t, ".csv"))
  if (split) {
    part <- split(seq_len(nrow(x$images)), cut(seq_len(nrow(x$images)), split, labels = FALSE))
    for (i in seq_along(part)) write(x$images[part[[i]], ], sprintf("images_%d.csv", i - 1L))
  }
  if (!is.null(after)) after(d)
  d
}

# The bundle read: `edit` changes the tables before they are written.
read_wi <- function(edit = NULL, survey = "wi", fixes = NULL, model_only = "keep", utc_offset = NULL, ...) {
  x <- wi_tables()
  if (!is.null(edit)) x <- edit(x)
  pk_records_wi(wi_write(x, ...), survey = survey, fixes = fixes, model_only = model_only, utc_offset = utc_offset)
}

# One check's row of the checks a read returns.
wi_check <- function(x, id) {
  ch <- attr(x, "checks")
  ch[ch$id == id, ]
}

# A fixes table, one row per change: deployment_id, field, from, to, reason.
wi_fixes <- function(...) {
  rows <- list(...)
  data.frame(
    deployment_id = vapply(rows, `[`, "", 1), field = vapply(rows, `[`, "", 2),
    from = vapply(rows, `[`, "", 3), to = vapply(rows, `[`, "", 4), reason = vapply(rows, `[`, "", 5),
    stringsAsFactors = FALSE
  )
}

# The records alone, without the checks, deployments and dropped rows a read carries as attributes.
wi_plain <- function(x) {
  attr(x, "checks") <- NULL
  attr(x, "deployments") <- NULL
  attr(x, "dropped") <- NULL
  x
}
