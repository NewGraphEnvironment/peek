# A simulated Wildlife Insights bundle for pk_records_wi()'s examples, tests and article
# (peek#25): four CSV files in the shape of the platform's public download, written to
# inst/extdata/wi_example/. Every value is drawn here from a seed, so nothing in it belongs to
# a real project.
#
# Usage, from the package root:
#   Rscript data-raw/wi_example.R
#
# Seven places, eight deployments, five mammal species, about three months. It holds one of
# each case the reader handles: a camera swapped at one place (P01), a fuzzed deployment with no
# place name, a place name with a trailing tab, an epithet written with its genus's initial,
# blanks and both of the model's failure codes, set-up shots, bursts of images at one second,
# an image written as two rows, ends written at midnight and one with a real time, a picture
# taken after its deployment's end date, an image of a deployment the bundle lacks, an image
# with no timestamp, a deployment with only blanks (P05) and one with no picture at all (P06).

pkgload::load_all(quiet = TRUE)
set.seed(20261125)
out <- file.path("inst", "extdata", "wi_example")
dir.create(out, showWarnings = FALSE, recursive = TRUE)

cols <- function(table) wi_columns_known[[table]]
frame <- function(table, ...) {
  given <- data.frame(..., stringsAsFactors = FALSE, check.names = FALSE)
  x <- as.data.frame(
    stats::setNames(rep(list(rep(NA_character_, nrow(given))), length(cols(table))), cols(table)),
    stringsAsFactors = FALSE, check.names = FALSE
  )
  x[names(given)] <- lapply(given, as.character)
  x
}
stamp <- function(t) format(t, "%Y-%m-%d %H:%M:%S", tz = "UTC")
# each element parsed alone: as.POSIXct() picks one format for a whole vector, and would drop
# the times of a vector that mixes dates and times
utc <- function(x) {
  x <- ifelse(nchar(x) == 10, paste(x, "00:00:00"), x)
  as.POSIXct(x, format = "%Y-%m-%d %H:%M:%S", tz = "UTC")
}

projects <- frame(
  "projects", project_id = "9000001", project_name = "Simulated camera survey",
  project_short_name = "simulated", country_code = "CRI", project_blank_images = "Yes",
  metadata_license = "CC0", image_license = "CC0", count_optional = "No", project_type = "image"
)
cameras <- frame(
  "cameras", project_id = "9000001", camera_id = sprintf("cam%02d", 1:8),
  camera_name = sprintf("Camera %d", 1:8), make = "Simulated", model = c(rep("Model A", 6), "Model B", NA)
)

dep <- data.frame(
  deployment_id = c("P01_a", "P01_b", "P02_a", "P03_a", "P04_a", "P05_a", "P06_a", "F01_a"),
  placename = c("P01", "P01", "P02", "P03\t", "P04", "P05", "P06", NA),
  longitude = c("-84.0012", "-84.0012", "-84.0148", "-84.0275", "-84.0093", "-84.0331", "-84.0189", "-84"),
  latitude = c("10.4021", "10.4021", "10.4113", "10.3987", "10.4246", "10.4152", "10.3902", "10"),
  start = utc(c("2021-03-01", "2021-04-15", "2021-03-02", "2021-03-02", "2021-03-03 09:15:00", "2021-03-03",
                "2021-03-04", "2021-03-05")),
  end = utc(c("2021-04-15", "2021-05-30", "2021-05-28", "2021-05-27", "2021-05-26 16:40:00", "2021-05-26",
              "2021-05-25", "2021-05-20")),
  camera_id = sprintf("cam%02d", c(1, 2, 3, 4, 5, 6, 7, 8)),
  feature_type = c("Trail game", "Trail game", "Road dirt", "Trail game", "Water source", "Trail game", "Trail game",
                   "Trail game"),
  fuzzed = c(rep("false", 7), "true"),
  stringsAsFactors = FALSE
)
deployments <- frame(
  "deployments", project_id = "9000001", deployment_id = dep$deployment_id, placename = dep$placename,
  longitude = dep$longitude, latitude = dep$latitude, start_date = stamp(dep$start), end_date = stamp(dep$end),
  feature_type = dep$feature_type, camera_id = dep$camera_id, camera_name = sub("cam0?", "Camera ", dep$camera_id),
  sensor_height = "Knee height", sensor_orientation = "Parallel", fuzzed = dep$fuzzed, deployment_fuzzed = "false"
)

species <- data.frame(
  genus = c("Odocoileus", "Puma", "Tapirus", "Pecari", "Dasyprocta"),
  species = c("virginianus", "concolor", "bairdii", "tajacu", "punctata"),
  common_name = c("White-tailed Deer", "Puma", "Baird's Tapir", "Collared Peccary", "Central American Agouti"),
  family = c("Cervidae", "Felidae", "Tapiridae", "Tayassuidae", "Dasyproctidae"),
  order = c("Cetartiodactyla", "Carnivora", "Perissodactyla", "Cetartiodactyla", "Rodentia"),
  # events a camera day where the species lives, and how many animals an event shows at most
  rate = c(0.25, 0.04, 0.08, 0.15, 0.4), group = c(2, 1, 1, 6, 1),
  stringsAsFactors = FALSE
)
labels <- wi_labels
id_of <- function(name) labels$wi_taxon_id[labels$common_name == name]

rows <- list()
add <- function(...) rows[[length(rows) + 1L]] <<- data.frame(..., stringsAsFactors = FALSE)
image_no <- 0L
next_image <- function() {
  image_no <<- image_no + 1L
  sprintf("img%05d", image_no)
}
for (i in seq_len(nrow(dep))) {
  d <- dep[i, ]
  if (d$deployment_id == "P06_a") next # its camera recorded nothing
  days <- as.numeric(difftime(d$end, d$start, units = "days"))
  # set-up and take-down shots, on the first and last dates, inside the deployment's times
  for (t in if (d$deployment_id != "P05_a") c(d$start + 600, d$end - 900)) {
    add(deployment_id = d$deployment_id, image_id = next_image(),
        timestamp = stamp(as.POSIXct(t, origin = "1970-01-01", tz = "UTC")),
        class = NA,
        genus = NA, species = NA, family = NA, order = NA, common_name = "Setup_Pickup",
        wi_taxon_id = id_of("Setup_Pickup"), number_of_objects = "1", identified_by = "Person")
  }
  if (d$deployment_id != "P05_a") {
    for (s in seq_len(nrow(species))) {
      n_events <- stats::rpois(1, species$rate[s] * days)
      for (e in seq_len(n_events)) {
        t <- d$start + stats::runif(1, 0, days * 86400)
        n <- sample.int(species$group[s], 1)
        # a burst of one to three images, the first two at one second
        burst <- sample.int(3, 1)
        for (b in seq_len(burst)) {
          tb <- t + c(0, 0, 1)[b]
          add(deployment_id = d$deployment_id, image_id = next_image(), timestamp = stamp(tb), class = "Mammalia",
              genus = species$genus[s], species = species$species[s], family = species$family[s],
              order = species$order[s], common_name = species$common_name[s],
              wi_taxon_id = paste0("sim-", tolower(species$genus[s])),
              number_of_objects = as.character(max(1, n - (b - 1))),
              identified_by = sample(c("Person", "Computer vision"), 1, prob = c(0.9, 0.1)))
        }
      }
    }
  }
  # blanks, and the model's two failure codes
  for (k in seq_len(stats::rpois(1, 0.5 * days))) {
    lab <- sample(c("Blank", "No CV Result", "CV Failed"), 1, prob = c(0.9, 0.07, 0.03))
    add(deployment_id = d$deployment_id, image_id = next_image(),
        timestamp = stamp(d$start + stats::runif(1, 0, days * 86400)),
        class = if (lab == "Blank") NA else lab, genus = NA, species = NA, family = NA, order = NA,
        common_name = lab, wi_taxon_id = if (lab == "Blank") id_of("Blank") else NA, number_of_objects = NA,
        identified_by = "Computer vision")
  }
}
img <- do.call(rbind, rows)
# one deer image written as two rows: a doe and her fawn
deer <- which(img$genus %in% "Odocoileus")[1]
two <- img[deer, ]
img$number_of_objects[deer] <- "1"
two$number_of_objects <- "1"
img <- rbind(img, two)
# an epithet written with its genus's initial
img$species[which(img$genus %in% "Pecari")[1]] <- "P. tajacu"
# a puma photographed two days after P02_a's end date (its clock or its end date is wrong)
add_row <- function(...) img <<- rbind(img, data.frame(..., stringsAsFactors = FALSE))
add_row(deployment_id = "P02_a", image_id = next_image(), timestamp = "2021-05-30 03:12:44", class = "Mammalia",
        genus = "Puma", species = "concolor", family = "Felidae", order = "Carnivora", common_name = "Puma",
        wi_taxon_id = "sim-puma", number_of_objects = "1", identified_by = "Person")
# an image of a deployment the bundle lacks, and one with no timestamp
add_row(deployment_id = "P09_a", image_id = next_image(), timestamp = "2021-04-02 11:20:05", class = "Mammalia",
        genus = "Dasyprocta", species = "punctata", family = "Dasyproctidae", order = "Rodentia",
        common_name = "Central American Agouti", wi_taxon_id = "sim-dasyprocta", number_of_objects = "1",
        identified_by = "Person")
add_row(deployment_id = "P03_a", image_id = next_image(), timestamp = NA, class = "Mammalia", genus = "Tapirus",
        species = "bairdii", family = "Tapiridae", order = "Perissodactyla", common_name = "Baird's Tapir",
        wi_taxon_id = "sim-tapirus", number_of_objects = "1", identified_by = "Person")
img <- img[order(img$deployment_id, img$timestamp, img$image_id, method = "radix"), ]
fuzzed <- img$deployment_id %in% dep$deployment_id[dep$fuzzed == "true"]
images <- frame(
  "images", project_id = "9000001", deployment_id = img$deployment_id, image_id = img$image_id,
  filename = paste0(img$image_id, ".JPG"), is_blank = NA, identified_by = img$identified_by,
  wi_taxon_id = img$wi_taxon_id, class = img$class, order = img$order, family = img$family, genus = img$genus,
  species = img$species, common_name = img$common_name, timestamp = img$timestamp,
  number_of_objects = img$number_of_objects, license = "CC0",
  fuzzed = ifelse(fuzzed, "true", "false"), deployment_fuzzed = "false"
)

for (t in c("projects", "cameras", "deployments", "images")) {
  utils::write.csv(get(t), file.path(out, paste0(t, ".csv")), row.names = FALSE, na = "", fileEncoding = "UTF-8")
}
x <- pk_records_wi(out, survey = "example")
cat("wrote", out, ":", nrow(images), "images,", nrow(deployments), "deployments;", nrow(x), "records,",
    sum(x$detected == 1), "detections\n")
