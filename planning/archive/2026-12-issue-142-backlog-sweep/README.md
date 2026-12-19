## Outcome

The backlog pass of 2026-12-18, planned and parked as #142 and written at the coordinator's go.
`planning/backlog.md` places every open issue of the frozen set of 33: #137 (three stale claims in
the research notes and `CLAUDE.md`) a single after pull request #136, and #139 (a survey that
visits the same place in several years, fitted with covariates) a single whose choice of backend
is the owner's at its own gate. No move, batch or closure was added; the lanes are unchanged and
the next move is `/planning-init #140`. #139's body gained a fourth option, the random intercept
through `unmarked::occu()`, which peek already wraps, with its measurement and what each option
costs in logged runs. Learned, at review: a coverage against a truth the fit does not estimate is
not a measure of its intervals (`research/lessons.md`, "Prototypes, rules and verdicts chosen on
results"); and the cost of an option is a floor where a shared step may have to change.

## Measurement

40 simulated surveys, unmarked 1.5.2, seed 142 (the script is in `findings.md`, "#139 measured"):
59 places over six years, eight visits, detection 0.4, a place standard deviation of 1.2 on the
logit scale, a true slope of 0.8 for a covariate measured at the place. With the place left out
the slope averaged 0.598, its mean standard error 0.116 against a spread of 0.144 (0.81 of it),
and the 95% interval covered 0.8 in 55% of fits; with the place as a random intercept the slope
averaged 0.741 and covered 0.8 in 95%. The first draft read the 55% as the intervals failing;
round 1 of the review showed that standard errors at 0.81 of the spread alone would cover about
89%, so most of the gap is the slope's, and the pass and #139's body now give the averages and
the standard error instead. It moved #139's options by one, and decides none of them.

Closed by: the pull request for branch 142-backlog-sweep-2026-12-18
