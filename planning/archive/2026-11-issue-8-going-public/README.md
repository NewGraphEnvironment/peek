# #8: Going public — the bar and the flip (first pull request)

**Outcome:** the readiness pull request the owner chose at the plan gate (decision 1a). `research/public.md` holds the bar as ten rows with their state and artifacts, the counts of what turns public at the flip, and the flip's nine steps. #60 was filed for the literature check and attached to #9. #8's body was rewritten once and the issue stays open for the flip. The places behind the counts are in an issue in the private first-user repo. Decision 2 (the remedy for each kind) is the owner's, now that the counts exist; decision 3 (`/claude-md-init --pre-public`) runs in a follow-up.

## Measurement

- The bar on 2026-11-23: five of ten rows met (the four models' recovery in their bundles at `413bfde`; every dependency on CRAN or shipped with R). Not met: #14, #60, the readers' table checks, the full mutation run after #14, a tagged release.
- What turns public, 2026-11-23 16:52 UTC: names that must not be published are in 102 of 481 commits, in 245 tree lines (205 in `planning/archive/`), and in issue and pull-request text; none in 183 of 184 Actions logs, none in commits only `gh-pages` holds, and no client slug anywhere. Counts by kind are in `research/public.md`.
- Wrong turns: the first scan split history on a string its own source contains, summed per-kind counts as lines, read 4 of 184 Actions logs, and missed `~` home paths; three review rounds found and fixed each (`review-round1.md` to `review-round3.md`).

## Evidence

`data-raw/public_scan.py`, run three times (16:37, 16:41, 16:52 UTC); `research/public.md`, "How the review was made".
