# Code-check round 10 of #45 (HEAD 201f356, delta 20ef314..HEAD -- vignettes/ CLAUDE.md)

## Checklist read

- `code-check-python.md` (marked read in full): read. Nothing in it applies; the delta has no Python.
- `code-check.md`, `## Mechanisms`: read the lead prose of all fourteen H3s. Applied: "A proxy is not
  the property", "Restore the bug and prove the guard fires", "A guard's scope, escape hatches, and
  remedies", "One fact derived twice".
- `code-check-r.md`: read by heading. The delta uses `stopifnot()` with `round()` and a float
  comparison, so I checked "`tolerance` in testthat is RELATIVE…" (index only: it is about testthat,
  not `stopifnot()`, so it does not apply). No other R heading names a tool or shape the delta uses.
- `code-check-shell.md`, `code-check-spatial.md`: no heading names anything the delta uses.
- Read in full: `vignettes/occupancy.Rmd`, `CLAUDE.md` lines 130-160. Also read: the delta,
  `R/recovery.R` (`recovery_bar`, how `states` coverage is counted), `R/recovery-occupancy.R` (every
  design's `fit =`), `R/pk_fit_occupancy.R` (the `level` formal), and the bundle's `states` and `built`.
- Rendered the article from a detached worktree of HEAD (`/tmp/peek-r10-71713`, now removed) against
  the installed package. It renders with no error, and the bar paragraph and the "was it here?"
  paragraph read as intended. The printed numbers: the bar is 48%–52% at a truth of 50% and 13%–17% at
  15%; "not 2% of the truth" is 49%–51%; the farthest pair is 14.1% against 12.5% in "Many visits,
  weak detection"; coverage is 93.6% or more; calibration is 14.1% against 12.4%.

## Findings

**[low]** vignettes/occupancy.Rmd:612 — `all(abs(sts$coverage - fit2$level) <= 0.025)` checks the
recovery coverage against the article's example fit `fit2`, not against the level the recovery fits
used. Every design in `R/recovery-occupancy.R` (lines 37, 73, 98, 128, 142, 159, 168) calls
`pk_fit_occupancy()` with no `level`, so the recovery fits use the formal default (0.95). The bundle
does not record a level. The two agree today only because `fit2` also takes the default, and
`state-guards` (line 451) pins `fit2$level == 0.95`. So the guard holds through that chain, not
because it reads the claim's own reference. Give `fit2` an explicit level for a reason of its own, or
let one recovery design pass `level =`, and the guard compares against the wrong number with nothing
to flag it. A better reference is `formals(pk_fit_occupancy)$level`, read the way line 400 already
reads `nsim`. That formal is in `recovery_sources`, so the bundle-digest test ties it to the bundle.
**Rule:** `code-check.md`, "A proxy is not the property". **Inside a round-9 fix?** yes.

**[low]** vignettes/occupancy.Rmd:609 — the one-decimal guard
`abs(round(100 * far$mean, 1) - round(100 * far$truth, 1)) <= bar_pts` cannot catch anything the
full-precision guard at line 616 (`abs(far$bias) <= b$bar[["bias"]]`) misses. It can only fail
falsely. Each printed value is within 0.05 points of its true value, and both are multiples of 0.1.
So when the true gap is at most 2.00, the printed gap is at most 2.0. The one exception is a true gap
of exactly 2.00 with the two roundings going opposite ways, which is a tie of measure zero. At a
printed gap of exactly 2.0, the subtraction can land above 2 in floating point and the guard fails a
true sentence. Measured: with `far$mean = 0.0439` and `far$truth = 0.024`, the full-precision guard
is `TRUE`, and this guard is `FALSE` because `4.4 - 2.4` is `2.0000000000000004`. That is why
round 9 found no bundle value that trips it while the full guard passes: none can, except this false
failure. The sibling guard at line 111 adds `+ 1e-9` for this reason. Add the same tolerance, or drop
the guard, since line 616 already implies it. **Rule:** `code-check.md`, "Restore the bug and prove
the guard fires" (it cannot go red for the defect it names; the only red it can show is a wrong
one). **Inside a round-9 fix?** yes.

## Checked and found sound (no finding)

- **CLAUDE.md paragraph (lines 143-154)** reads consistently from start to end. A gap is two numbers
  side by side. A bar on that gap is in percentage points, defined once with worked bounds and one
  "not 2% of the truth" sentence, and the term stands alone after that. That sentence is the only
  place a share's gap meets "% of the truth". A count's gap is "percent of the truth". The
  requirement and the prohibition from round 9 no longer collide.
- **The article follows it.** "Percentage points" is bold and defined once (line 530), with bounds
  worked at 50% and 15% (lines 531-533). The one "not 2% of the truth" sentence is at line 534, with
  its own bounds. The term stands alone in its second use (line 627). A grep of `vignettes/*.Rmd`,
  `README*` and `NEWS.md` finds no other "of the truth" or "percentage point" in prose, only the
  code comment at line 608. The bar appears first at line 530: the answer section quotes pairs but
  no bar.
- **"as the estimates above are" (line 627)** is held by `all(in_table$meets_bar)` (line 583).
  **"in the same survey"** is held by `identical(far$design, cal$design)`, and the rendered page
  prints the same 14.1% in both places.
- **The 2.5-point tolerance** contradicts nothing the article says. The definition of coverage says
  "should be near 95%", and ±2.5 points is a reading of "near". The bar's 90% is looser, and the
  guard sits inside it. It also matches the answer section's `cover_lo >= 0.93`. The bundle's
  `states` coverage runs from 93.6% (drops) to 96.7% (long_weak), 1.1 and 0.8 points inside the two
  edges. A rebuild could trip the upper edge, but it would fail loudly and the sentence would then
  need rewording, which is the guard's job. The tolerance is not printed anywhere, so no number in
  the prose has to match it.
