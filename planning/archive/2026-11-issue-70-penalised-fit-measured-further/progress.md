# Progress — Backlog move 5: The penalised fit, measured further (#70)

## Session 2026-11-28

- Plan-mode exploration — phases approved by user (gate questions answered: every design at 2,000 for #31; sd 2.5, probability scale and the fixed 0.02 rule for #33)
- Created branch `70-backlog-move-5-the-penalised-fit-measure` off origin/main
- Scaffolded PWF baseline from issue #70 with approved phases
- Next: start Phase 1

## Phases 1-2 and the branch review, 2026-11-28

- Phase 1: the stand-in forwards `control` (red at HEAD, green after); the units test and its
  mutation row (`6d27cdc`, then `7ab2bd3`).
- Phase 2: #33's measurement, #31's CSV, workers, the run list (`1b7ca60`).
- Plan review (`review-plan.md`), folded into `7ab2bd3`.
- `/code-check branch`: six rounds. Round 1 three fragile findings (`7ab2bd3`); rounds 2, 3 and 4
  each one inside the previous fix (`8456056`, `dd1e69e`, `0a4f6a3`, `8c0b0c1`); round 5 verified
  the enumeration of every stop in the script and found a duplicated design name unrefused
  (`6b510a5`); round 6 clean. Verdict: enumeration, at `6b510a5`.
- Next: merge `main`, push, the two logged runs on the M4 Max.

## Phases 3-4, 2026-11-28 to 2026-11-29

- Logged runs on the M4 Max at `8c12f98` (`pen` 1 h 35 min, `penboot` 5 h 19 min, beside another
  session's job), collected there, checksums equal (`b7ca5af`).
- #33: adds signal by its rule (via `small`); the build filed as #107. #31: the bootstrap covers
  about as well as the Hessian on standard designs and less at low detection.
- unmarked's `nonparboot()` hang captured as the conventions repo's issue 1360 on the upstream track (nothing posted).
- Write-up (`44d96b5`), corrected from its claim list (`be4f741`) and round 7 (`5961a89`); alignment
  check logged after the last edit (`60296eb`). Rounds 7 and 8 reviewed the write-up; verdict:
  enumeration, eight rounds, at `60296eb`.
- Next: archive and the pull request.
