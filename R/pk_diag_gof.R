#' Check goodness of fit by simulation
#'
#' Asks whether the data look like data the fitted model could have produced. A statistic
#' that measures the distance between the data and the fit is computed, then computed again
#' for `nsim` surveys simulated from the fit and refitted. The p-value is the share of
#' simulated surveys at least as far from their own fit as the data are from theirs. A small
#' p-value says the model is missing something: detection that differs among sites, visits
#' that are not independent, a state that changed during the survey.
#'
#' For an occupancy fit the statistic is the chi-square of MacKenzie and Bailey (2004): the
#' observed and expected number of sites with each detection history, among sites visited on
#' the same occasions. The `note` also gives c-hat, the statistic divided by its mean over the
#' simulated surveys. A value well above 1 can be overdispersion. With many visits most of the
#' distinct histories are seen at one site, and one the model gives a tiny chance can carry the
#' whole statistic: c-hat can then be near 0 or in the hundreds where the model holds, and in the
#' billions where it does not, and is no measure to widen a standard error by. Read the p-value.
#'
#' For a multi-scale fit the statistic is a chi-square of the same kind, one level down: the
#' observed and expected number of samples with none, one, two and so on of their replicates
#' positive, among samples with the same number of replicates run. With many replicates a sample,
#' one count the model gives a tiny chance can carry it in the same way, so read the p-value there
#' too.
#'
#' A removal fit has two statistics, each a row, both read on the same simulated surveys. `gof`
#' is a chi-square of the catch on each pass, summed over the sites, against the fit: it sees a
#' capture probability that falls from pass to pass, but seldom one that differs among sites,
#' since catches summed over sites of high and low capture still fall much as one probability's
#' would. `gof_sites` is the same chi-square taken site by site and summed, which sees capture
#' that differs among sites. See [pk_fit_removal()] for where each is not run.
#'
#' An overlap fit ([pk_fit_overlap()]) has no model of the detections behind it, so there is no
#' survey to simulate from it: its row is not run at any `nsim`, and says why, or at `nsim = 0`
#' that none was asked for.
#'
#' The check has little power to see some failures. Simulation shows that a state that
#' changes between visits can pass it (see the occupancy article), so passing is not proof
#' that the model's assumptions hold. Nor does a multi-scale fit's check see DNA that is
#' likelier in some sites' samples than in others' where the fit gives every site one value.
#' Its statistic counts the samples with each number of positive replicates over all the sites
#' together, so which site a sample came from is not in it. That was measured on surveys with
#' the same number of samples at every site and of replicates in every sample, which failed the
#' check no more often than surveys the model fits (see the multi-scale occupancy article).
#'
#' A simulated survey is given the data's own visits that were not made. So the check takes
#' those as fixed before the survey began, or lost for reasons that have nothing to do with
#' what was seen. A protocol that stops visiting a site once the species is found there breaks
#' that: the real sites stopped because of a detection, and the simulated ones stop where the
#' real ones did, whatever they detected. The check then fails surveys the model fits. Where no
#' site was visited after its first detection, and some site had an occasion left, an occupancy
#' fit's check is therefore not run, and its `note` says so. A multi-scale fit's check reads the
#' same pattern in each sample's replicates: it is not run where no sample had a replicate run
#' after its first positive, and some sample had one left.
#'
#' That pattern is read from the history, and it is not the protocol. A survey that planned
#' fewer visits at some sites and has few detections can show it with no stopping rule, and
#' then has no check either. And one site visited again after a detection is enough for the
#' check to run, and to fail a survey that otherwise stopped. Nor is every protocol that decides
#' on what was seen read: replicates run in batches, with a second batch only where the first
#' showed nothing, keep a check that runs and fails surveys the model fits. The estimates are
#' fitted the same way in every case: see [pk_fit_occupancy()] and [pk_fit_multiscale()].
#'
#' The simulated surveys use R's random number generator, so call [set.seed()] first for a
#' p-value that can be reproduced.
#'
#' @param fit A fit returned by a `pk_fit_*()` function.
#' @param nsim Number of simulated surveys. Default 199. 0 returns a row that says the check
#'   was not run.
#' @param alpha The p-value below which the check fails. Default 0.05.
#'
#' @return A data frame with one row for each statistic (one, `gof`, for every model but
#'   removal, which has `gof` and `gof_sites`) and the columns of `fit$diagnostics`: `check`,
#'   `parameter`, `value` (the p-value), `limit` (`alpha`), `pass` and `note` (the statistic,
#'   c-hat and the number of simulated surveys). Where a check was not run, `value` and `pass`
#'   are `NA` and `note` says why.
#'
#' @references
#' MacKenzie, D. I. and Bailey, L. L. (2004). Assessing the fit of site-occupancy models.
#' *Journal of Agricultural, Biological, and Environmental Statistics* 9, 300-318.
#' \doi{10.1198/108571104X3361}
#'
#' @seealso [pk_diag_convergence()], [pk_diag_boundary()], [pk_diag_sample()]
#' @export
#' @examplesIf requireNamespace("unmarked", quietly = TRUE)
#' set.seed(1)
#' fit <- pk_fit_occupancy(pk_sim_occupancy(100, 5, psi = 0.6, p = 0.3), nsim = 0)
#' pk_diag_gof(fit, nsim = 39)
pk_diag_gof <- function(fit, nsim = 199, alpha = 0.05) {
  check_fit(fit)
  chk::chk_whole_number(nsim)
  chk::chk_gte(nsim)
  chk::chk_number(alpha)
  chk::chk_range(alpha, c(0, 1), inclusive = FALSE)
  checks <- gof_checks(fit)
  not_run <- function(check, why) diagnostics_row(check, NA_real_, alpha, NA, why)
  rows <- function(each) {
    out <- do.call(rbind, lapply(checks, each))
    rownames(out) <- NULL
    out
  }
  if (nsim == 0) return(rows(function(k) not_run(k, "not run (nsim = 0)")))
  why <- gof_skip(fit)
  # one reason with no name is the fit's, and no statistic runs; a named reason is that
  # statistic's, and the others run
  if (!is.null(why) && is.null(names(why))) return(rows(function(k) not_run(k, paste0("not run: ", why))))
  if (length(setdiff(names(why), checks))) {
    unknown <- paste(setdiff(names(why), checks), collapse = ", ")
    chk::abort_chk("A reason was given for a statistic the model does not have: ", unknown, ".")
  }
  run <- setdiff(checks, names(why))
  read <- function(y, fitted) {
    value <- gof_statistic(fit, y, fitted)
    if (is.null(names(value))) names(value) <- checks
    value[run]
  }
  observed <- read(fit$data$y, fit$fitted)
  simulated <- matrix(NA_real_, nsim, length(run), dimnames = list(NULL, run))
  for (b in seq_len(nsim)) {
    y_sim <- gof_simulate(fit)
    fitted_sim <- tryCatch(gof_refit(fit, y_sim), error = function(e) NULL)
    if (!is.null(fitted_sim)) simulated[b, ] <- read(y_sim, fitted_sim)
  }
  rows(function(k) {
    if (k %in% names(why)) return(not_run(k, paste0("not run: ", why[[k]])))
    # each statistic keeps the simulated surveys on which it could be computed
    ok <- is.finite(simulated[, k])
    if (!is.finite(observed[[k]]) || !any(ok)) return(not_run(k, "not run: the statistic could not be computed"))
    sims <- simulated[ok, k]
    p_value <- (1 + sum(sims >= observed[[k]])) / (sum(ok) + 1)
    note <- sprintf(
      "chi-square %.1f, c-hat %.2f, %d simulated surveys", observed[[k]], observed[[k]] / mean(sims), sum(ok)
    )
    if (!all(ok)) note <- paste0(note, " (", sum(!ok), " more could not be refitted)")
    diagnostics_row(k, p_value, alpha, p_value >= alpha, note)
  })
}

# Three things a model supplies so its fits can be checked this way: the statistic for a
# survey and the fitted values it is compared with, a survey simulated from the fit, and the
# fitted values of the same model refitted to a survey. Two more it may supply: the reason the
# check does not apply to a fit, where the simulation cannot stand for how the data were
# collected (with none, the check applies to every fit); and the names of its rows, where it
# has more than one statistic (#109). A model with several returns them from `gof_statistic()`
# as a vector named by row, and may give a reason for one of them alone, named by its row; a
# reason with no name is the fit's, and stops every row.
gof_statistic <- function(fit, y, fitted) {
  UseMethod("gof_statistic")
}

gof_simulate <- function(fit) {
  UseMethod("gof_simulate")
}

gof_refit <- function(fit, y) {
  UseMethod("gof_refit")
}

gof_skip <- function(fit) {
  UseMethod("gof_skip")
}

#' @export
gof_skip.default <- function(fit) {
  NULL
}

gof_checks <- function(fit) {
  UseMethod("gof_checks")
}

#' @export
gof_checks.default <- function(fit) {
  "gof"
}

# Every check a fit carries, in the order the table shows them.
diagnostics_all <- function(fit, nsim) {
  out <- rbind(pk_diag_convergence(fit), pk_diag_boundary(fit), pk_diag_sample(fit), pk_diag_gof(fit, nsim = nsim))
  rownames(out) <- NULL
  out
}
