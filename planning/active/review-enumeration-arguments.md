# Enumeration after round 2: every argument, every odd value (#2)

Round 2 found a defect inside round 1's fix: `chk::chk_whole_number()` lets through a number
that is whole only to eight figures, and the periods were cut with it unrounded. The mechanism
is an argument check that accepts a value the arithmetic after it does not expect. So the
candidate set is every argument of the four functions beside `x` (`window`, `by`, `taxon`,
`visit`), each given 23 odd values: 92 cases, run at the commit that carries this file by the
script below. Each is refused, or accepted with a result that is right for the value:

- `window`: `Inf` and `1e308` put all of a taxon's detections at a site in one event, which is
  what an endless window means. Fractions are minutes.
- `by`: only the three strings pass.
- `taxon`: any one string passes; one the table never names warns.
- `visit`: `7L`, `7 + 1e-9` and `0.07 * 100` cut the same weeks as 7; `1e308` is one column
  named by the survey's first day; `7 - 1e-9`, `1.5`, `0`, `Inf` and every non-number are refused.

Nothing accepted goes on to a wrong answer, so the set is closed.

## The output

```

## pk_events_group(window =) 
TRUE               refused: `window` must be a number (non-missing numeric scalar).
7L                 ACCEPTED: data frame 3 rows, events 12NA
NA                 refused: `window` must be a number (non-missing numeric scalar).
NA_real_           refused: `window` must be a number (non-missing numeric scalar).
NA_character_      refused: `window` must be a number (non-missing numeric scalar).
NaN                refused: `window` must be a number (non-missing numeric scalar).
Inf                ACCEPTED: data frame 3 rows, events 11NA
-Inf               refused: `window` must be greater than or equal to 0, not -Inf.
1e308              ACCEPTED: data frame 3 rows, events 11NA
7 + 1e-9           ACCEPTED: data frame 3 rows, events 12NA
0.07 * 100         ACCEPTED: data frame 3 rows, events 12NA
7 - 1e-9           ACCEPTED: data frame 3 rows, events 12NA
0                  ACCEPTED: data frame 3 rows, events 12NA
-1                 refused: `window` must be greater than or equal to 0, not -1.
1.5                ACCEPTED: data frame 3 rows, events 12NA
""                 refused: `window` must be a number (non-missing numeric scalar).
character(0)       refused: `window` must be a number (non-missing numeric scalar).
NULL               refused: `window` must be a number (non-missing numeric scalar).
list(7)            refused: `window` must be a number (non-missing numeric scalar).
c(7, 14)           refused: `window` must be a number (non-missing numeric scalar).
factor("visit")    refused: `window` must be a number (non-missing numeric scalar).
"7"                refused: `window` must be a number (non-missing numeric scalar).
"Visit"            refused: `window` must be a number (non-missing numeric scalar).

## pk_effort_tally(by =) 
TRUE               refused: `by` must be a string (non-missing character scalar).
7L                 refused: `by` must be a string (non-missing character scalar).
NA                 refused: `by` must be a string (non-missing character scalar).
NA_real_           refused: `by` must be a string (non-missing character scalar).
NA_character_      refused: `by` must be a string (non-missing character scalar).
NaN                refused: `by` must be a string (non-missing character scalar).
Inf                refused: `by` must be a string (non-missing character scalar).
-Inf               refused: `by` must be a string (non-missing character scalar).
1e308              refused: `by` must be a string (non-missing character scalar).
7 + 1e-9           refused: `by` must be a string (non-missing character scalar).
0.07 * 100         refused: `by` must be a string (non-missing character scalar).
7 - 1e-9           refused: `by` must be a string (non-missing character scalar).
0                  refused: `by` must be a string (non-missing character scalar).
-1                 refused: `by` must be a string (non-missing character scalar).
1.5                refused: `by` must be a string (non-missing character scalar).
""                 refused: `by` must match 'day', 'visit' or 'week', not ''.
character(0)       refused: `by` must be a string (non-missing character scalar).
NULL               refused: `by` must be a string (non-missing character scalar).
list(7)            refused: `by` must be a string (non-missing character scalar).
c(7, 14)           refused: `by` must be a string (non-missing character scalar).
factor("visit")    refused: `by` must be a string (non-missing character scalar).
"7"                refused: `by` must match 'day', 'visit' or 'week', not '7'.
"Visit"            refused: `by` must match 'day', 'visit' or 'week', not 'Visit'.

## pk_history_build(taxon =) 
TRUE               refused: `taxon` must be a string (non-missing character scalar).
7L                 refused: `taxon` must be a string (non-missing character scalar).
NA                 refused: `taxon` must be a string (non-missing character scalar).
NA_real_           refused: `taxon` must be a string (non-missing character scalar).
NA_character_      refused: `taxon` must be a string (non-missing character scalar).
NaN                refused: `taxon` must be a string (non-missing character scalar).
Inf                refused: `taxon` must be a string (non-missing character scalar).
-Inf               refused: `taxon` must be a string (non-missing character scalar).
1e308              refused: `taxon` must be a string (non-missing character scalar).
7 + 1e-9           refused: `taxon` must be a string (non-missing character scalar).
0.07 * 100         refused: `taxon` must be a string (non-missing character scalar).
7 - 1e-9           refused: `taxon` must be a string (non-missing character scalar).
0                  refused: `taxon` must be a string (non-missing character scalar).
-1                 refused: `taxon` must be a string (non-missing character scalar).
1.5                refused: `taxon` must be a string (non-missing character scalar).
   warning: No row of `x` names the taxon "", so the history holds no detection.
""                 ACCEPTED: matrix 2 x 2 [v1,v2] 0NANA0
character(0)       refused: `taxon` must be a string (non-missing character scalar).
NULL               refused: `taxon` must be a string (non-missing character scalar).
list(7)            refused: `taxon` must be a string (non-missing character scalar).
c(7, 14)           refused: `taxon` must be a string (non-missing character scalar).
factor("visit")    refused: `taxon` must be a string (non-missing character scalar).
   warning: No row of `x` names the taxon "7", so the history holds no detection.
"7"                ACCEPTED: matrix 2 x 2 [v1,v2] 0NANA0
   warning: No row of `x` names the taxon "Visit", so the history holds no detection.
"Visit"            ACCEPTED: matrix 2 x 2 [v1,v2] 0NANA0

## pk_history_build(visit =) 
TRUE               refused: `visit` must be a whole number (non-missing integer scalar or double equivalent).
7L                 ACCEPTED: matrix 2 x 2 [2024-06-03,2024-06-10] 1NA00
NA                 refused: `visit` must be a whole number (non-missing integer scalar or double equivalent).
NA_real_           refused: `visit` must be a whole number (non-missing integer scalar or double equivalent).
NA_character_      refused: `visit` must be a string (non-missing character scalar).
NaN                refused: `visit` must be a whole number (non-missing integer scalar or double equivalent).
Inf                refused: `visit` must be less than Inf, not Inf.
-Inf               refused: `visit` must be greater than or equal to 1, not -Inf.
1e308              ACCEPTED: matrix 2 x 1 [2024-06-03] 10
7 + 1e-9           ACCEPTED: matrix 2 x 2 [2024-06-03,2024-06-10] 1NA00
0.07 * 100         ACCEPTED: matrix 2 x 2 [2024-06-03,2024-06-10] 1NA00
7 - 1e-9           refused: `visit` must be a whole number (non-missing integer scalar or double equivalent).
0                  refused: `visit` must be greater than or equal to 1, not 0.
-1                 refused: `visit` must be greater than or equal to 1, not -1.
1.5                refused: `visit` must be a whole number (non-missing integer scalar or double equivalent).
""                 refused: `visit` must match 'replicate' or 'visit', not ''.
character(0)       refused: `visit` must be a string (non-missing character scalar).
NULL               refused: `visit` must be a whole number (non-missing integer scalar or double equivalent).
list(7)            refused: `visit` must be a whole number (non-missing integer scalar or double equivalent).
c(7, 14)           refused: `visit` must be a whole number (non-missing integer scalar or double equivalent).
factor("visit")    refused: `visit` must be a whole number (non-missing integer scalar or double equivalent).
"7"                refused: `visit` must match 'replicate' or 'visit', not '7'.
"Visit"            refused: `visit` must match 'replicate' or 'visit', not 'Visit'.
```

## The script

```r
# Every argument of the four functions beside `x`, given every odd value: refused, or
# accepted with what came back. Run from the package root.
pkgload::load_all(".", quiet = TRUE)
source("tests/testthat/helper-records.R")
x <- rbind(
  rec(site = "a", time = utc(c("2024-06-04 05:00:00", "2024-06-04 05:20:00")), taxon = "deer", detected = 1L),
  rec(site = "b", visit = "v2", start = utc("2024-06-10 00:00:00"), end = utc("2024-06-17 00:00:00"), effort = 7)
)
odd <- list(
  `TRUE` = TRUE, `7L` = 7L, `NA` = NA, `NA_real_` = NA_real_, `NA_character_` = NA_character_, `NaN` = NaN,
  `Inf` = Inf, `-Inf` = -Inf, `1e308` = 1e308, `7 + 1e-9` = 7 + 1e-9, `0.07 * 100` = 0.07 * 100,
  `7 - 1e-9` = 7 - 1e-9, `0` = 0, `-1` = -1, `1.5` = 1.5, `""` = "", `character(0)` = character(0),
  `NULL` = NULL, `list(7)` = list(7), `c(7, 14)` = c(7, 14), `factor("visit")` = factor("visit"),
  `"7"` = "7", `"Visit"` = "Visit"
)
show <- function(v) {
  if (is.matrix(v)) return(paste0("matrix ", nrow(v), " x ", ncol(v), " [", paste(colnames(v), collapse = ","), "] ",
                                  paste(ifelse(is.na(v), "NA", v), collapse = "")))
  if (is.data.frame(v)) return(paste0("data frame ", nrow(v), " rows", if ("event" %in% names(v))
    paste0(", events ", paste(ifelse(is.na(v$event), "NA", v$event), collapse = ""))))
  paste(class(v), collapse = "/")
}
try_one <- function(f) {
  tryCatch(withCallingHandlers(paste("ACCEPTED:", show(f())), warning = function(w) {
    message("   warning: ", conditionMessage(w)); invokeRestart("muffleWarning")
  }), error = function(e) paste("refused:", gsub("\\s+", " ", conditionMessage(e))))
}
calls <- list(
  "pk_events_group(window =)" = function(v) pk_events_group(x, window = v),
  "pk_effort_tally(by =)" = function(v) pk_effort_tally(x, by = v),
  "pk_history_build(taxon =)" = function(v) pk_history_build(x, taxon = v),
  "pk_history_build(visit =)" = function(v) pk_history_build(x, taxon = "deer", visit = v)
)
for (nm in names(calls)) {
  cat("\n##", nm, "\n")
  for (k in names(odd)) cat(sprintf("%-18s %s\n", k, try_one(function() calls[[nm]](odd[[k]]))))
}
```
