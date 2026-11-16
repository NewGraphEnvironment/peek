# The surveys single-season occupancy is tested on (peek#3). The numbers were fixed in the
# plan before any recovery result of this code existed.
#
# "Standard" is a rule, not a list: at least 60 sites, psi between 0.3 and 0.7, and a
# probability of at least 0.8 that the visits made detect the species at a site that holds it
# (1 - prod(1 - p); MacKenzie and Royle 2005). That describes peeking's fits, which are of its
# focal species. A hard case is outside the rule, or breaks an assumption of the model on
# purpose; it is held to what it is measured to do. `falling_p_by_pass` meets the rule and is
# fitted with the model its surveys were drawn from, so it is standard: it is the hard case
# before it with the assumption restored.
recovery_designs_occupancy <- function() {
  # psi and p from the estimates table, each against the one value it was simulated from
  constant <- function(psi, p) {
    function(fit, sim) {
      cbind(
        data.frame(parameter = c("psi", "p"), truth = c(psi, p)),
        fit$estimates[c("estimate", "lower", "upper")]
      )
    }
  }
  plain <- function(kind, description, n_site, n_visit, psi, p, turnover = 0) {
    list(
      kind = kind, description = description,
      simulate = function() pk_sim_occupancy(n_site, n_visit, psi = psi, p = p, turnover = turnover),
      fit = function(sim) pk_fit_occupancy(sim, nsim = 0),
      targets = constant(psi, p)
    )
  }
  pass <- function(n_site) matrix(as.character(rep(1:3, each = n_site)), n_site, 3)
  falling <- c(0.6, 0.4, 0.2)

  list(
    camera_weeks = plain(
      "standard", "Camera weeks: 100 sites, 8 visits, psi 0.5, p 0.3", 100, 8, 0.5, 0.3
    ),
    pcr_visits = plain(
      "standard", "PCR replicates as visits: 175 samples, 3 visits, psi 0.4, p 0.7", 175, 3, 0.4, 0.7
    ),
    drops = list(
      kind = "standard",
      description = "Drops in groups: 138 sites with 4, 5 or 6 visits (a third each), psi 0.6, p 0.4",
      simulate = function() {
        y <- pk_sim_occupancy(138, 6, psi = 0.6, p = 0.4)
        y[1:46, 5:6] <- NA
        y[47:92, 6] <- NA
        y
      },
      fit = function(sim) pk_fit_occupancy(sim, nsim = 0),
      targets = constant(0.6, 0.4)
    ),
    long_weak = plain(
      "standard", "A long survey with weak detection: 60 sites, 12 visits, psi 0.5, p 0.15", 60, 12, 0.5, 0.15
    ),
    covariates = list(
      kind = "standard",
      description = paste(
        "Covariates: 150 sites, 8 visits, a tenth of visits missing,",
        "logit psi = elev, logit p = -1.8 + 0.6 log(days)"
      ),
      simulate = function() {
        elev <- stats::rnorm(150)
        days <- matrix(sample(1:7, 150 * 8, replace = TRUE), 150, 8)
        y <- pk_sim_occupancy(
          150, 8, psi = stats::plogis(elev), p = stats::plogis(-1.8 + 0.6 * log(days)), missing = 0.1
        )
        list(y = y, site = data.frame(elev = elev), visit = list(days = days))
      },
      fit = function(sim) {
        pk_fit_occupancy(sim$y, psi = ~elev, p = ~ log(days), site = sim$site, visit = sim$visit, nsim = 0)
      },
      targets = function(fit, sim) {
        elev <- c(-1, 0, 1)
        days <- c(2, 7)
        rbind(
          cbind(
            data.frame(parameter = paste("psi at elev", elev), truth = stats::plogis(elev)),
            stats::predict(fit, data.frame(elev = elev))[c("estimate", "lower", "upper")]
          ),
          cbind(
            data.frame(parameter = paste("p at", days, "days"), truth = stats::plogis(-1.8 + 0.6 * log(days))),
            stats::predict(fit, data.frame(days = days), parameter = "p")[c("estimate", "lower", "upper")]
          )
        )
      }
    ),
    low_p = plain("hard", "Low detection, few visits: 100 sites, 3 visits, psi 0.5, p 0.1", 100, 3, 0.5, 0.1),
    small = plain("hard", "A small survey: 20 sites, 5 visits, psi 0.5, p 0.3", 20, 5, 0.5, 0.3),
    rare = plain("hard", "A rare species: 175 sites, 3 visits, psi 0.1, p 0.3", 175, 3, 0.1, 0.3),
    closure = list(
      kind = "hard",
      description = paste(
        "Closure broken: 100 sites, 8 visits, psi 0.5, p 0.3,",
        "each site's state redrawn before a visit with probability 0.3"
      ),
      simulate = function() pk_sim_occupancy(100, 8, psi = 0.5, p = 0.3, turnover = 0.3),
      fit = function(sim) pk_fit_occupancy(sim, nsim = 0),
      targets = function(fit, sim) {
        used <- mean(rowSums(attr(sim, "truth")$z) > 0)
        cbind(
          data.frame(parameter = c("psi, against occupancy at a visit", "psi, against sites ever used"),
                     truth = c(0.5, used)),
          fit$estimates[c(1, 1), c("estimate", "lower", "upper")]
        )
      }
    ),
    falling_p = list(
      kind = "hard",
      description = "Detection falling by pass, fitted with one p: 150 sites, psi 0.7, p 0.6, 0.4, 0.2",
      simulate = function() pk_sim_occupancy(150, 3, psi = 0.7, p = falling),
      fit = function(sim) pk_fit_occupancy(sim, nsim = 0),
      targets = function(fit, sim) {
        cbind(data.frame(parameter = "psi", truth = 0.7), fit$estimates[1, c("estimate", "lower", "upper")])
      }
    ),
    falling_p_by_pass = list(
      kind = "standard",
      description = paste(
        "Detection falling by pass, fitted with a p for each pass:",
        "150 sites, psi 0.7, p 0.6, 0.4, 0.2"
      ),
      simulate = function() pk_sim_occupancy(150, 3, psi = 0.7, p = falling),
      fit = function(sim) pk_fit_occupancy(sim, p = ~pass, visit = list(pass = pass(150)), nsim = 0),
      targets = function(fit, sim) {
        rbind(
          cbind(data.frame(parameter = "psi", truth = 0.7), fit$estimates[1, c("estimate", "lower", "upper")]),
          cbind(
            data.frame(parameter = paste("p at pass", 1:3), truth = falling),
            stats::predict(fit, data.frame(pass = as.character(1:3)), parameter = "p")[c("estimate", "lower", "upper")]
          )
        )
      }
    )
  )
}
