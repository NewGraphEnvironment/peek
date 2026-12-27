# The live recovery runs of the three models whose test files are split (peek#151): each design,
# 1,000 seeded surveys, from the seed of its model. A model's main file and its -hard file both
# call its function. Removal and richness keep their own, in their one test file each.
run_occupancy <- function(design) {
  peek:::recovery_run("occupancy", design, reps = 1000, seed = 20261115)
}
run_multiscale <- function(design) {
  peek:::recovery_run("multiscale", design, reps = 1000, seed = 20261115)
}
run_overlap <- function(design) {
  peek:::recovery_run("overlap", design, reps = 1000, seed = 20261123)
}

# the share of fits a check flagged, 0 where no fit has a row of it
flag_share <- function(run, check) {
  out <- run$flags$share[run$flags$check == check]
  if (length(out)) out else 0
}
