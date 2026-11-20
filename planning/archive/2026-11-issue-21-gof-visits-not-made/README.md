## Outcome

The goodness-of-fit check now says when it does not apply. It gives each simulated survey the
data's own missing visits, so it takes them as fixed before the survey; under a protocol that
stops visiting a site at its first detection that is wrong, and the check rejected sound
surveys. Where no site was visited after its first detection, and some site had an occasion
left, the `gof` row is now not run: no p-value, `pass` `NA`, and a note that says why. Nothing
is simulated for it and nothing warns. A model gives the reason with a fourth method,
`gof_skip()`, whose default is that the check applies; `occupancy_stopped()` reads the pattern
from the history. A fifth scenario, `stops`, holds it in the tests and the logged run.
`?pk_diag_gof`, `?pk_fit_occupancy`, the article and NEWS say what the check assumes.
`research/bayesian_alignment.md`'s row `gof_keeps_missing` is `differs`, and no row is left
that should change. No new exported function and no new argument.

Decided at the gate (owner, 2026-11-18): step one here and the argument that names the rule
as its own issue (#38); the row not run, with the reason; no warning.

What was learned. The pattern is a guess from the history, wrong in both directions at its
edges, which the plan review measured and the documentation now states: a survey that plans
fewer visits at some sites and has few detections can show it, and one site visited again
after a detection hides it. The rule stands as approved; #38 is what ends the guess. A probe
of #38's idea showed the rule simulated restores the check's level and that the check then
saw nothing of the one failure tried. The review's four rounds found nothing in the package's
code after round 1's documentation sentence; every later finding was one fact with a home in
the code, a CSV or a log, retyped by hand in prose that nothing reads back. It ended on an
enumeration of 140 such items in the lines the branch added to the notes.

## Measurement

With the check run on surveys whose visits stop at a first detection (100 sites, 5 visits,
psi 0.5, detection 0.4, 39 simulated surveys each, model true), on the code before the change:
40 of 40 rejected (seed 61); 12 of 12 (seed 12, as #18's review had it). After it, the check
ran on 0 of 40 in the tests and 0 of 200 in the logged run.

The plan's probe of simulating the rule, 60 surveys each: 2 rejected with the model true (seed
21), so the level is restored; 1 rejected with detection of 0.6 at half the sites and 0.1 at
the rest (seed 22), with the present statistic and with a chi-square on the visit of first
detection alike.

The rule's edges, 2,000 surveys each with no stopping rule, half the sites visited once and
half twice (seed 71): the pattern showed in 374 surveys of 30 sites, 107 of 60 and 7 of 120 at
psi 0.3 and a detection of 0.3, and in 2 of 60 sites at psi 0.5 and 0.4. Of 12 stopped surveys
with one site's later visits restored (seed 72), 12 were run and 12 rejected. None of the
twelve recovery designs and none of the other four scenarios showed the pattern in 200
surveys each.

Logged run, 2,000 surveys a design at `7a4e84e`: every standard design meets the bar, no fit
raised an error, and the four earlier scenarios reject 0.040, 0.545, 1.000 and 0.130 of 200
surveys, as before. Against the run logged for #20, one design moved, `split`, in the three
shares #35 is about (coverage 0.948 to 0.949, optimiser 0.949 to 0.947, boundary 0.658 to
0.6585) and its share of sites with no interval (0.98648 to 0.9865): this run was made on the
second of #35's two machines.

Mutation table at `b7b5038`: 232 of 232 defects noticed, the six new rows among them; 193 of
200 tests turned red, and the seven that did not are the seven `research/recovery.md` gives
reasons for. It took 3 hours 29 minutes by its own stamps against 89 minutes for #20, and why
was not looked for. Alignment check at `1a6b6c9`, tree as committed: PASS, 53 rows, 9
`differs`, 0 to change; 104 of 104 planted defects failed as expected at `7f61078`.
`devtools::check()` at `5983d70`: 0 errors, 0 warnings, 0 notes.

Wrong turns kept. The red of Phase 1 was at first an error on a scenario that did not exist
yet, and was then measured apart as a number. The plan put the mutation run before the logged
run, where it would have stopped on the bundle's tests. The renumbering of line citations
matched whole `file:line` only and missed a short form. A header, a README line and a
paragraph each stated a count of themselves that was one wider than the thing counted; round
4 found all three, one of them inside round 3's fix. One commit went in without its planning
edits when a script stopped on an ambiguous match, and the next commit carries them.

## After the archive: `main` moved before the merge

#35 merged first, and edits the same script, test, mutation table and notes, so this branch
took `main` in (`b322960`) and both long runs were made again on the merged code, on the
Apple M4 Max, the machine `main`'s rule says to rebuild on. Logged run at `b322960`,
2026-11-20: every standard design meets the bar, the check ran on 0 of 200 `stops` surveys,
and five of the six CSVs are byte for byte `main`'s, so #21 moved no design's number; the
`split` cells this branch's first run had moved were that run's machine, an Apple M1 Max.
Mutation table at `7cf4d3e`: 236 of 236 defects noticed, 195 of 202 tests red, the same seven
under none. `devtools::check()` at `8d41265`: 0 errors, 0 warnings, 0 notes. The merge had its
own review rounds, which found no defect in the code. `progress.md`'s last session has the
steps.

## Evidence

In `data-raw/logs/recovery_run/`: `20261118_02_recovery_run_occupancy.txt` and
`20261118_02_recovery_mutate_occupancy.txt` (the branch's own run and table, on the Apple M1
Max, given `_02` at the merge: the plain names of that day are #35's), and
`20261120_recovery_run_occupancy.txt` and `20261120_recovery_mutate_occupancy.txt` (both again
on the merged code, on the Apple M4 Max). In `data-raw/logs/bayesian_alignment/`: the two
`20261118_bayesian_alignment_check*` files of the branch and the two of 2026-11-20 on the
merged code. The probes' code and output are in `findings.md` here. The verdict is
`research/recovery.md`, "Goodness of fit", and the row `gof_keeps_missing` of
`research/bayesian_alignment.md`.

## Owed

- `/gh-pr-merge` is the owner's to invoke; after it, confirm the published article carries
  the new row
- Done 2026-11-20: #35 merged first, so this branch merged `main` in and both runs were made
  again (above).
- For the owner: whether the rule should tolerate a site visited again, or ask for more than
  one stopped site. It stands as approved; #38 carries both edges.

Closed by: the pull request for #21, #42.
