# A fit most tests can share: 120 sites, 5 visits, nothing unusual about it.
fit_plain <- function(nsim = 0, seed = 31, ...) {
  set.seed(seed)
  pk_fit_occupancy(pk_sim_occupancy(120, 5, psi = 0.6, p = 0.4), nsim = nsim, ...)
}

diag_cols <- c("check", "parameter", "value", "limit", "pass", "note")

# A fit of an estimator with no model behind it: one estimate, and no design, coefficient,
# likelihood or optimiser. Built by hand, so the checks every fit shares can be read on it
# without any one model's fit function.
fit_bare <- function() {
  peek:::new_pk_fit(
    model = "bare", backend = c(package = "peek", version = "0"),
    estimates = data.frame(parameter = "overlap", estimate = 0.6, se = 0.05, lower = 0.5, upper = 0.7),
    coefficients = data.frame(
      parameter = character(), term = character(), estimate = numeric(), se = numeric(),
      lower = numeric(), upper = numeric()
    ),
    vcov = NULL, loglik = NA_real_, aic = NA_real_, n = c(detections_a = 100, detections_b = 80),
    level = 0.95, convergence = list(none = "the estimator has no optimiser"), designs = list(),
    fitted = list(), data = list()
  )
}
