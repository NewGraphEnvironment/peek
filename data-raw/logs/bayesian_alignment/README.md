# Bayesian alignment checks

Logs of the check that holds `research/bayesian_alignment.md` to its books and to the code.

- **What produced these.** `data-raw/bayesian_alignment_check.R` looks for every quoted
  passage on the printed page it cites, in the PDFs of *Statistical Rethinking* (2nd ed.) and
  *Bayesian Data Analysis* (3rd ed.), and holds every row of the file's table of choices to
  the line of code it names. It prints one line per quote and per table, then `PASS` or the
  failures.
- **The filename.** `yyyymmdd_bayesian_alignment_check.txt`: the UTC date of the run. A run on
  the same day replaces the day's file, so the file is the last run of that day. Since #54 the
  script names the log itself by the branch it runs on: nothing after the date on the default
  branch, `i<N>` after it on a branch named `<N>-…`, and no log at all on a detached HEAD or a
  branch whose name starts with no issue number. A further
  `_<what>` segment is a run made for one question:
  `20261116_bayesian_alignment_check_planted-defects.txt` is
  `data-raw/bayesian_alignment_mutate.py`, which writes every line of it: the check run on a
  fixture it passes, then on that fixture with one defect planted a run (in the research file,
  in the check's settings, or in the package's code in a worktree), every one of which it must
  fail with the message expected of it. It ends by holding every failure the check can report
  to the cases, and lists any that no case produced with the reason. It names the md5 of the
  script it ran, the commit, and whether the tree was as committed.
  `20261116_bayesian_alignment_check_recovery-log.txt` is the check run after #22 changed what
  the recovery log says ran, kept apart so #18's run of the same day stays as it was.
  `20261116_bayesian_alignment_check_boundary.txt` is the check run after #19 changed what a
  fit reports at a boundary, on the code with #22 merged in, kept apart for the same reason;
  `20261116_bayesian_alignment_check_planted-defects-boundary.txt` is the planted defects run
  again on that code, since #19 gave the check a setting to own (`boundary_fitted`).
  `20261117_bayesian_alignment_check_site-state.txt` is the check run after #20 put the
  probability that a site holds the species on the fit (the row `no_site_state`, now aligned),
  kept apart from that day's run on `main`;
  `20261117_bayesian_alignment_check_planted-defects-site-state.txt` is the planted defects run
  again on that code, with the case for a state the fit did not carry taken out.
  `20261118_bayesian_alignment_check.txt` is the check run after #21 made the goodness-of-fit
  check say when it does not apply (the row `gof_keeps_missing`, now `differs`, and no row left
  that should change), with the 23 lines the table cites that had moved renumbered and all 53
  held to their anchors;
  `20261118_bayesian_alignment_check_planted-defects-gof-skip.txt` is the planted defects run
  again on that code.
  `20261120_bayesian_alignment_check.txt` is the check run after `main` (with #35) was merged
  into #21's branch: #35 had moved one line the table cites in `data-raw/recovery_run.R`, and
  that citation was renumbered first.
  `20261120_bayesian_alignment_check_planted-defects-merged.txt` is the planted defects run
  on that merged code.
  From 2026-11-25 (#69) the check reads a file for each model in its `models`, and a log has
  a block a model, headed `== <model>: <file> md5 <md5>`, under one head whose second line
  names the commit and the models run, and above one closing `PASS` or `FAILED`. A run with
  `MD=` set, or of fewer models than `models` holds, writes no log, so a day's file is always
  of every model. The check is two files from that date,
  `data-raw/bayesian_alignment_check.R` (each model's settings, and the loop) and
  `data-raw/bayesian_alignment_check-model.R` (the check of one model's file), and the planted
  defects' log names the md5 of both.
  `20261125_i69_bayesian_alignment_check.txt` and
  `20261125_i69_bayesian_alignment_check_planted-defects.txt` were each written more than once
  that day, as #69's branch went from the consolidated `research/bayesian_alignment.md` (#64)
  to the check split in two, to multi-scale occupancy's file (#39), and through that branch's
  review. `git log --follow` on each file has every one; the file is the last, and names the
  commit it ran at.
- **Why they are kept.** Each is the record that the quotes were on their pages and the rows
  on their lines. A log names the commit it ran at and says whether the research file and the
  code it was held to were as committed; only a log that says they were is evidence for that
  commit. They are evidence, not leftovers.

Naming: `yyyymmdd_noun_verb-detail_target.ext` from 2026-11-16, the first file here.
From 2026-11-22 a log made on a feature branch carries its issue as `i<N>` after the date
(`20261122_i12_…`), so two branches logging one run on one day do not collide; earlier files
are not renamed. Until #54 (2026-11-24) that segment was added by hand, by renaming the file
before it was committed; the script now writes it.
