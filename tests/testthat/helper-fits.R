# A fit most tests can share: 120 sites, 5 visits, nothing unusual about it.
fit_plain <- function(nsim = 0, seed = 31, ...) {
  set.seed(seed)
  pk_fit_occupancy(pk_sim_occupancy(120, 5, psi = 0.6, p = 0.4), nsim = nsim, ...)
}

diag_cols <- c("check", "parameter", "value", "limit", "pass", "note")
