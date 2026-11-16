test_that("an ordinary survey can inform both estimates", {
  skip_if_not_installed("unmarked")
  fit <- fit_plain()
  d <- pk_diag_sample(fit)
  expect_named(d, diag_cols)
  expect_identical(d$check, c("sites_with_detection", "sites_revisited", "visits_without_detection"))
  expect_identical(d$pass, c(TRUE, TRUE, TRUE))
  y <- fit$data$y
  expect_identical(d$value, as.numeric(c(sum(rowSums(y) > 0), nrow(y), sum(y == 0))))
  expect_identical(d$limit, c(1, 1, 1))
})

test_that("a survey with no detection at all is flagged", {
  skip_if_not_installed("unmarked")
  fit <- pk_fit_occupancy(matrix(0L, 25, 4), nsim = 0)
  d <- pk_diag_sample(fit)
  expect_identical(d$pass, c(FALSE, TRUE, TRUE))
  expect_identical(d$value[1], 0)
})

test_that("a survey with one visit a site cannot separate psi from p, and is flagged", {
  skip_if_not_installed("unmarked")
  set.seed(41)
  y <- pk_sim_occupancy(60, 1, psi = 0.6, p = 0.5)
  d <- pk_diag_sample(pk_fit_occupancy(y, nsim = 0))
  expect_identical(d$pass[d$check == "sites_revisited"], FALSE)
  # a second visit made at only some sites is enough to pass
  y2 <- cbind(y, c(rep(NA, 50), rep(0L, 10)))
  d2 <- pk_diag_sample(pk_fit_occupancy(y2, nsim = 0))
  expect_identical(d2$value[d2$check == "sites_revisited"], 10)
  expect_identical(d2$pass[d2$check == "sites_revisited"], TRUE)
})

test_that("a survey where every visit made was a detection is flagged", {
  skip_if_not_installed("unmarked")
  d <- pk_diag_sample(pk_fit_occupancy(matrix(1L, 20, 4), nsim = 0))
  expect_identical(d$pass, c(TRUE, TRUE, FALSE))
})

test_that("only a fit is accepted", {
  expect_error(pk_diag_sample(matrix(0L, 3, 3)), "pk_fit_")
})
