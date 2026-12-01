# Group detections into independent events

A camera that sees one deer walk past can take ten pictures of it.
Counted as ten detections they say more about how long the deer stood
there than about how often deer come by. `pk_events_group()` numbers the
detections so that pictures close together in time are one event.

## Usage

``` r
pk_events_group(x, window = 30)
```

## Arguments

- x:

  A data frame of detection records: see
  [`pk_records_check()`](https://newgraphenvironment.github.io/peek/reference/pk_records_check.md),
  which is run first.

- window:

  The gap, in minutes, at which a detection starts a new event. One
  number, 0 or more. Default 30.

## Value

`x`, checked, with one more column: `event`, an integer that is the same
for the detections of one event and `NA` on a row that is not a
detection. Rows keep their order. A column of `x` already called `event`
is replaced.

## Details

Detections are taken one taxon at one site at a time, in time order. A
detection starts a new event when `window` minutes or more have passed
since the detection before it; otherwise it joins that detection's
event. The gap is measured from the previous detection, not from the
start of the event, so an animal that stays in view keeps one event
however long it stays. A `window` of 0 makes every detection its own
event.

Events are grouped by site, not by visit, so a detection just before a
camera was swapped and one just after it can be one event. A detection
with no `time` cannot be placed, and is its own event. A row that is not
a detection (`detected` 0 or `NA`) has no event.

The window is a choice, and the result depends on it: 30 minutes is the
window O'Brien et al. (2003) used for camera traps, and no value is
right for every species. State the one you used.

## References

O'Brien, T. G., Kinnaird, M. F. and Wibisono, H. T. (2003). Crouching
tigers, hidden prey: Sumatran tiger and prey populations in a tropical
forest landscape. *Animal Conservation* 6, 131-139.
[doi:10.1017/S1367943003003172](https://doi.org/10.1017/S1367943003003172)

## See also

[`pk_records_check()`](https://newgraphenvironment.github.io/peek/reference/pk_records_check.md),
[`pk_effort_tally()`](https://newgraphenvironment.github.io/peek/reference/pk_effort_tally.md),
[`pk_history_build()`](https://newgraphenvironment.github.io/peek/reference/pk_history_build.md)

## Examples

``` r
x <- readRDS(system.file("extdata", "records_example.rds", package = "peek"))
events <- pk_events_group(x, window = 30)

# pictures of deer, and the events they make
deer <- events[events$taxon %in% "Odocoileus hemionus", ]
c(pictures = nrow(deer), events = length(unique(deer$event)))
#> pictures   events 
#>       40       18 

# a shorter window splits more of them
length(unique(pk_events_group(x, window = 2)$event[x$taxon %in% "Odocoileus hemionus"]))
#> [1] 32
```
