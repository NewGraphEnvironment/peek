# Findings — Backlog move 4: The models against the two books (#69)

## Issue context

**If we do it:** multi-scale occupancy, removal, activity overlap and richness are each read against *Statistical Rethinking* and BDA3 with rows the alignment check holds, and `research/bayesian_alignment.md` is consolidated before it grows by four models. **If we never do:** the review covers occupancy only.

Move 4 of `planning/backlog.md`. Run `/planning-init <this issue>` after move 2 (both write `research/bayesian_alignment.md`).

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 4, and places it nowhere in `planning/backlog.md`.

## Batch 4: the models against the two books

**Why here:** one read of the books, one consolidation of the file, and the check's `models` vector extended and run once. Richness's review is owed by #14 and joins when filed.

**Touches:** `research/bayesian_alignment.md`, `data-raw/bayesian_alignment_check.R`, `data-raw/logs/bayesian_alignment/`

**At the gate:** one pull request for all four models, or the first two here and the rest split.

| issue | title |
|---|---|
| #39 | Read multi-scale occupancy against Statistical Rethinking and BDA3 |
| #52 | Read removal against Statistical Rethinking and BDA3 |
| #56 | Read activity overlap against Statistical Rethinking and BDA3 |
| #64 | Consolidate research/bayesian_alignment.md before four more models add their rows |

No comment on #69, #39, #52, #56 or #64 (read 2026-11-25).

## Measured for the plan (2026-11-25, `origin/main` at `d13a138`)

**What each model would ask of the check** (the package loaded with `pkgload::load_all()`, its
exports read by the file that defines them, as the check's denominator reads them; logged
checks from `research/recovery_flags.csv`):

| model | lines in its own files under `R/` | defaults | rule elements | check names logged | settings |
|---|---:|---:|---:|---:|---:|
| occupancy | 895 | 6 | 4 | 10 | 20 |
| multiscale | 1,088 | 6 | 8 | 11 | 25 |
| removal | 486 | 2 | 6 | 8 | 16 |
| overlap | 796 | 2 | 5 | 7 | 14 |
| richness | 581 | 3 | 3 | 7 | 13 |

The check's own count for occupancy is 24 settings: it adds the two elements of `recovery_bar`
and the defaults of exports in the files every model shares (`pk_diag_gof(nsim)`,
`pk_diag_gof(alpha)`, `pk_diag_boundary(distance)`), and drops `any`, which is no check.
The counts above read a model's own three files only, so they are a floor for each model.

- multiscale's defaults: `pk_fit_multiscale(psi)`, `(theta)`, `(p)` each `~1`, `(level)` 0.95,
  `(nsim)` 199, `pk_sim_multiscale(missing)` 0.
- multiscale's rule: sites 35, psi_low 0.3, psi_high 0.7, theta_low 0.1, theta_high 0.9,
  detected 0.8, sample_detected 0.8, resampled 0.5.
- multiscale's logged checks: any, optimiser, hessian, standard_errors, boundary,
  sites_with_detection, sites_resampled, samples_replicated, replicates_without_detection, gof,
  boundary_fitted. Three are its own: sites_resampled, samples_replicated,
  replicates_without_detection.
- The `mentions` tripwire, counted over each model's own files with comment lines left out:
  `/aic/` matches 2 lines of `R/pk_fit_multiscale.R`, 2 of `R/pk_fit_removal.R`, 1 of
  `R/pk_fit_overlap.R`, 1 of `R/pk_fit_richness.R`; `/penal|prior|occuPEN/` and `/c.?hat/`
  match none in any of the four.

**The alignment file by section** (words, table rows included; `research_check.sh` counts
6,955 prose words, rows opening with `|` left out, against its line of 3,000):

| section | words |
|---|---:|
| In brief | 626 |
| The questions, one at a time | 4,213 |
| The choices | 3,398 |
| What should change | 172 |
| What to measure | 272 |
| The starting list | 477 |
| What this means for each model | 916 |
| Limits of this review | 377 |
| The pages read | 52 |

**The check as it stands.** Its last logged run, `20261125_i26_bayesian_alignment_check.txt`
at `26314f8`: PASS, 27 quotes, 124 page citations, 53 rows, 24 settings, 12 starting rows.
The last planted-defects run, `20261124_i67_*_planted-defects-pages-read.txt` at `addd6fa`:
104 of 104, 59 failures the check can report, 57 seen red, 2 excused. Neither log gives a
duration.

**What else reads these files.** `data-raw/references_check.R` reads the alignment check's
`books` lines for BDA3's file and offset, one line a book. No row of
`research/references.csv` is anchored in the alignment file. `CLAUDE.md`'s "Read against two
books" paragraph sends a model's plan to the section "What this means for each model".
`research/README.md`, `research/references.md` and `research/recovery.md` name the file, and
`recovery.md` one row of it (`likelihood_no_prior`).

**Where the run is made.** Both PDFs are under `~/Zotero/storage` on the M1 Max, and
knowledge's `statistics` store is in that repo's main checkout there
(`data/rag/statistics.duckdb`); its md5 is read in Phase 3 against the one the file's header
names.

## Errors Encountered

| Error | Resolution |
|-------|------------|
| GitHub answered HTTP 503 twice for #64's comments while the plan was being read | Read again a few minutes later: no comments |
