# The starting list of #18's review

Moved here on 2026-11-25 from `research/bayesian_alignment.md`, as it stood at `d13a138`, when that file was
consolidated (#64): it is the story of how the review began, and the research file holds what is known now.
Its last column says what became of each prediction.

## The list

The issue's twelve rows were predictions. Each was read against the code before a book was
opened.

| # | the starting row | what the code does | the row |
|---|---|---|---|
| 1 | a Wald interval on the logit scale, standard error by the delta method | The interval's ends are carried back from the logit scale; the delta method gives only the `se` column; with covariates the row is the mean fitted logit carried back. | sharpened |
| 2 | maximum likelihood with no prior, so an estimate can sit at 0 or 1 | As written: +0.122, with 0.2835 of fits failing a check. | stood |
| 3 | a fit run from two starts, the higher likelihood kept | The default's fit is kept unless the other is better by more than `0.001`; a start that errors is dropped uncompared. | wrong as written |
| 4 | goodness of fit as a bootstrap chi-square p-value read against 0.05 | As written, in one tail, and each simulated survey is refitted, from one set of fitted values, with the data's missing visits; c-hat is printed and unused. | sharpened |
| 5 | the bar: mean within 0.02 and 95% intervals covering in at least 90% of 1,000 fits | As written; also a floor with no ceiling, errored fits left out, the goodness-of-fit check off, and a limit on the share of flagged fits. | sharpened |
| 6 | diagnostics as pass or fail against fixed limits | Nine rows, each keeping its value and limit beside the verdict; the boundary check read the headline row only, until #19. | sharpened |
| 7 | AIC on every fit | As written, and nothing compares two fits. | stood |
| 8 | covariates by formula, with nothing said about which covariate belongs where | One thing is said: occupancy takes site covariates only. An offset and a random effect are refused. | wrong in part |
| 9 | not detected as a mixture of absent and missed | As written, and the state was never given back; since #20 it is. | stood, with a gap |
| 10 | closure broken: occupancy biased +0.273 and no check catches it | The bias is as written; 0.1175 of fits fail a check and the bias among the rest is +0.243. | sharpened |
| 11 | no pooling across sites, species or surveys | As written; a random effect is refused by name, and no decision not to pool is recorded. | stood |
| 12 | the rule for a standard design: detection of 0.8 or more | The 0.8 is the chance that the visits made detect the species at least once, not a detection at one visit. | wrong as written |
