# The surveys single-season occupancy is tested on (peek#3). The numbers were fixed in the
# plan before any recovery result of this code existed.
#
# "Standard" is a rule, not a list: at least 60 sites, psi between 0.3 and 0.7, and a
# probability of at least 0.8 that the visits made detect the species at a site that holds it
# (1 - prod(1 - p); MacKenzie and Royle 2005). That describes peeking's fits, which are of its
# focal species. A hard case is outside the rule, or breaks an assumption of the model on
# purpose; it is held to what it is measured to do. `falling_p_by_pass` meets the rule and is
# fitted with the model its surveys were drawn from, so it is standard: it is the hard case
# before it with the assumption restored. `split` meets the rule too, and breaks the
# assumption that occupancy changes smoothly with a covariate: the species is at every site
# above a value of the covariate and at none below, so no finite slope fits best. It is held
# to what the checks say of it, and to detection, which the model does estimate (peek#19).
#
# The rule is `recovery_rule_occupancy`, below; the tests hold every design to it and the
# article prints it.
#
# Each design's numbers are written once, in its `facts`. The simulator, the truth the
# estimates are held against and the description are all built from them, so none can
# disagree with another, and the article reads the same facts from the bundle.
recovery_rule_occupancy <- c(sites = 60, psi_low = 0.3, psi_high = 0.7, detected = 0.8)

recovery_designs_occupancy <- function() {
  show <- function(x) paste(format(x, trim = TRUE), collapse = ", ")
  pick <- function(est, i = seq_len(nrow(est))) est[i, c("estimate", "lower", "upper")]

  # one psi and one p, each held against the value it was simulated from
  plain <- function(kind, label, sites, visits, psi, p, turnover = 0) {
    facts <- list(sites = sites, visits = visits, psi = psi, p = p, turnover = turnover)
    list(
      kind = kind, facts = facts,
      description = paste0(
        label, ": ", sites, " sites, ", visits, " visits, psi ", show(psi), ", p ", show(p),
        if (turnover > 0) paste0(", each site's state redrawn before a visit with probability ", show(turnover))
      ),
      simulate = function() pk_sim_occupancy(sites, visits, psi = psi, p = p, turnover = turnover),
      fit = function(sim) pk_fit_occupancy(sim, nsim = 0),
      targets = function(fit, sim) {
        cbind(data.frame(parameter = c("psi", "p"), truth = c(psi, p)), pick(fit$estimates))
      }
    )
  }

  drops <- list(sites = 138, visits = c(4, 5, 6), psi = 0.6, p = 0.4)
  covs <- list(sites = 150, visits = 8, missing = 0.1, psi_slope = 1, p_intercept = -1.8, p_slope = 0.6,
               days = c(1, 7), elev = c(-1, 0, 1), days_at = c(2, 7))
  closure <- list(sites = 100, visits = 8, psi = 0.5, p = 0.3, turnover = 0.3)
  falling <- list(sites = 150, visits = 3, psi = 0.7, p = c(0.6, 0.4, 0.2))
  splits <- list(sites = 80, visits = 4, p = 0.9, elev_above = 0)
  pass <- matrix(as.character(rep(seq_len(falling$visits), each = falling$sites)), falling$sites, falling$visits)
  simulate_falling <- function() pk_sim_occupancy(falling$sites, falling$visits, psi = falling$psi, p = falling$p)
  falling_words <- paste0(falling$sites, " sites, psi ", show(falling$psi), ", p ", show(falling$p))

  designs <- list(
    camera_weeks = plain("standard", "Camera weeks", 100, 8, 0.5, 0.3),
    pcr_visits = plain("standard", "PCR replicates as visits", 175, 3, 0.4, 0.7),
    drops = list(
      kind = "standard", facts = drops,
      description = paste0(
        "Drops in groups: ", drops$sites, " sites with ", show(drops$visits), " visits (a third each), psi ",
        show(drops$psi), ", p ", show(drops$p)
      ),
      simulate = function() {
        most <- max(drops$visits)
        y <- pk_sim_occupancy(drops$sites, most, psi = drops$psi, p = drops$p)
        # the sites in equal groups, each group visited one of the numbers of times
        group <- rep(seq_along(drops$visits), each = drops$sites / length(drops$visits))
        for (g in seq_along(drops$visits)) {
          if (drops$visits[g] < most) y[group == g, (drops$visits[g] + 1):most] <- NA
        }
        y
      },
      fit = function(sim) pk_fit_occupancy(sim, nsim = 0),
      targets = function(fit, sim) {
        cbind(data.frame(parameter = c("psi", "p"), truth = c(drops$psi, drops$p)), pick(fit$estimates))
      }
    ),
    long_weak = plain("standard", "A long survey with weak detection", 60, 12, 0.5, 0.15),
    covariates = list(
      kind = "standard", facts = covs,
      description = paste0(
        "Covariates: ", covs$sites, " sites, ", covs$visits, " visits, ", show(covs$missing),
        " of visits missing, logit psi = ", show(covs$psi_slope), " * elev, logit p = ", show(covs$p_intercept),
        " + ", show(covs$p_slope), " * log(days), days ", covs$days[1], " to ", covs$days[2]
      ),
      simulate = function() {
        elev <- stats::rnorm(covs$sites)
        days <- matrix(
          sample(covs$days[1]:covs$days[2], covs$sites * covs$visits, replace = TRUE), covs$sites, covs$visits
        )
        y <- pk_sim_occupancy(
          covs$sites, covs$visits, psi = stats::plogis(covs$psi_slope * elev),
          p = stats::plogis(covs$p_intercept + covs$p_slope * log(days)), missing = covs$missing
        )
        list(y = y, site = data.frame(elev = elev), visit = list(days = days))
      },
      fit = function(sim) {
        pk_fit_occupancy(sim$y, psi = ~elev, p = ~ log(days), site = sim$site, visit = sim$visit, nsim = 0)
      },
      targets = function(fit, sim) {
        rbind(
          cbind(
            data.frame(parameter = paste("psi at elev", covs$elev), truth = stats::plogis(covs$psi_slope * covs$elev)),
            pick(stats::predict(fit, data.frame(elev = covs$elev)))
          ),
          cbind(
            data.frame(
              parameter = paste("p at", covs$days_at, "days"),
              truth = stats::plogis(covs$p_intercept + covs$p_slope * log(covs$days_at))
            ),
            pick(stats::predict(fit, data.frame(days = covs$days_at), parameter = "p"))
          )
        )
      }
    ),
    low_p = plain("hard", "Low detection, few visits", 100, 3, 0.5, 0.1),
    small = plain("hard", "A small survey", 20, 5, 0.5, 0.3),
    rare = plain("hard", "A rare species", 175, 3, 0.1, 0.3),
    closure = list(
      kind = "hard", facts = closure,
      description = paste0(
        "Closure broken: ", closure$sites, " sites, ", closure$visits, " visits, psi ", show(closure$psi), ", p ",
        show(closure$p), ", each site's state redrawn before a visit with probability ", show(closure$turnover)
      ),
      simulate = function() {
        pk_sim_occupancy(closure$sites, closure$visits, psi = closure$psi, p = closure$p, turnover = closure$turnover)
      },
      fit = function(sim) pk_fit_occupancy(sim, nsim = 0),
      targets = function(fit, sim) {
        used <- mean(rowSums(attr(sim, "truth")$z) > 0)
        cbind(
          data.frame(parameter = c("psi, against occupancy at a visit", "psi, against sites ever used"),
                     truth = c(closure$psi, used)),
          pick(fit$estimates, c(1, 1))
        )
      }
    ),
    falling_p = list(
      kind = "hard", facts = falling,
      description = paste0("Detection falling by pass, fitted with one p: ", falling_words),
      simulate = simulate_falling,
      fit = function(sim) pk_fit_occupancy(sim, nsim = 0),
      targets = function(fit, sim) {
        cbind(data.frame(parameter = "psi", truth = falling$psi), pick(fit$estimates, 1))
      }
    ),
    split = list(
      kind = "hard", facts = splits,
      description = paste0(
        "A covariate that splits the sites: ", splits$sites, " sites, ", splits$visits, " visits, p ",
        show(splits$p), ", the species at every site with elev above ", show(splits$elev_above),
        " and at no other, fitted with psi ~ elev"
      ),
      simulate = function() {
        elev <- stats::rnorm(splits$sites)
        y <- pk_sim_occupancy(splits$sites, splits$visits, psi = as.numeric(elev > splits$elev_above), p = splits$p)
        list(y = y, site = data.frame(elev = elev))
      },
      fit = function(sim) pk_fit_occupancy(sim$y, psi = ~elev, site = sim$site, nsim = 0),
      targets = function(fit, sim) {
        cbind(data.frame(parameter = "p", truth = splits$p), pick(fit$estimates, 2))
      }
    ),
    falling_p_by_pass = list(
      kind = "standard", facts = falling,
      description = paste0("Detection falling by pass, fitted with a p for each pass: ", falling_words),
      simulate = simulate_falling,
      fit = function(sim) pk_fit_occupancy(sim, p = ~pass, visit = list(pass = pass), nsim = 0),
      targets = function(fit, sim) {
        each <- stats::predict(fit, data.frame(pass = as.character(seq_len(falling$visits))), parameter = "p")
        rbind(
          cbind(data.frame(parameter = "psi", truth = falling$psi), pick(fit$estimates, 1)),
          cbind(data.frame(parameter = paste("p at pass", seq_len(falling$visits)), truth = falling$p), pick(each))
        )
      }
    )
  )
  # Every design holds the unseen state too (peek#20): each fitted site, with what the fit gave
  # it, what it should have been, and the state the simulator drew. Where closure is broken a
  # site's state is not one thing, and "holds the species" is read as ever used.
  ever_used <- function(z) rowSums(z) > 0
  at_every_visit <- function(z) z[, 1] == 1L
  for (k in names(designs)) {
    designs[[k]]$states <- states_occupancy(if (k == "closure") ever_used else at_every_visit)
  }
  designs
}

# A design's `states`: one row per fitted site. `truth` is the probability that the site holds
# the species given its history, at the values the survey was simulated from: the formula of
# `occupancy_states()`, written again here from the simulator's `psi` and `p`, so the two are
# held against each other. `occupied` is the state the simulator drew, read by `occupied()`
# from its sites x visits matrix. Sites are matched by the row of `y`, as the fit names them.
states_occupancy <- function(occupied) {
  # made in a loop: without this each design would read the loop's last choice
  force(occupied)
  function(fit, sim) {
    y <- if (is.list(sim)) sim$y else sim
    truth <- attr(y, "truth")
    missed <- 1 - truth$p
    missed[is.na(y)] <- 1
    missed <- apply(missed, 1, prod)
    held <- truth$psi * missed
    # a site sure to hold the species and sure to be detected cannot come back empty: no truth
    prob <- ifelse(held + 1 - truth$psi > 0, held / (held + 1 - truth$psi), NA_real_)
    prob[rowSums(y, na.rm = TRUE) > 0] <- 1
    s <- fit$states$site
    data.frame(
      state = "site", detected = s$detected, truth = prob[s$site], estimate = s$estimate, lower = s$lower,
      upper = s$upper, occupied = occupied(truth$z)[s$site]
    )
  }
}

# The surveys the goodness-of-fit check is measured on, each written once: the logged run and
# the tests both simulate from these. `p` with more than one value puts the sites in equal
# groups with a detection each, which one p for every site cannot represent. `stop` is a
# protocol that makes no visit to a site after its first detection (peek#21): the model holds
# there, and the check, which takes the visits not made as fixed in advance, does not apply.
# `stops` is last, so the scenarios before it draw the surveys they always drew.
recovery_gof_occupancy <- function() {
  list(
    holds = list(what = "model holds", sites = 100, visits = 8, psi = 0.5, p = 0.3, turnover = 0, stop = FALSE),
    differs = list(what = "detection differs among sites", sites = 100, visits = 8, psi = 0.5, p = c(0.6, 0.1),
                   turnover = 0, stop = FALSE),
    differs_strongly = list(what = "detection differs strongly among sites", sites = 200, visits = 5, psi = 0.9,
                            p = c(0.95, 0.05), turnover = 0, stop = FALSE),
    closure = list(what = "closure broken", sites = 100, visits = 8, psi = 0.5, p = 0.3, turnover = 0.3,
                   stop = FALSE),
    stops = list(what = "model holds, visits stop at a site's first detection", sites = 100, visits = 5, psi = 0.5,
                 p = 0.4, turnover = 0, stop = TRUE)
  )
}

recovery_gof_simulate <- function(scenario) {
  p <- matrix(rep(scenario$p, each = scenario$sites / length(scenario$p)), scenario$sites, scenario$visits)
  y <- pk_sim_occupancy(scenario$sites, scenario$visits, psi = scenario$psi, p = p, turnover = scenario$turnover)
  if (scenario$stop) y[occupancy_after_detection(y)] <- NA_integer_
  y
}
# the name the logged run finds a model's simulator by
recovery_gof_sim_occupancy <- recovery_gof_simulate
