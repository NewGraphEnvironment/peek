# Plan review for #12 (Plan agent, spawned 2026-11-21T21:10Z, reply written here by the session)

Findings as returned, with the session's verdicts after probing.

- **Blocker 1, joint fixed-N likelihood biases p** (floor: p 0.494, N -12.3%; varied_n p 0.590, N -3.8%;
  300 sites still 0.49). CONFIRMED independently (findings.md, proto2/proto3). Fixed: conditional
  multinomial in p, N = T / pi (decision 17 corrected). Equals `multinomPois()` (p, se of logit p, mean
  N = lambda, to ~1e-6) and FSA's Seber2/Seber3 on one site, exactly.
- **Blocker 2, N = T unreachable by the log(N - T) interval** (four_pass coverage 0.329). CONFIRMED (0.333).
  Fixed: interval widened to whole fish (1.000 / 0.958 / 0.976). Changes the owner's decision 8: asked.
- **Blocker 3, bundle test and recovery_tables.R assume states and a `stop` field.** To verify and fix in
  Phase 4/7 (states optional per model; removal scenarios `stop = FALSE`; `one_run(NULL)`).
- **Ordering 1, the multi-scale samples bundle digests multiscale's sources and the bar.** Phase 8 gains the
  `data-raw/multiscale_samples.R` run on the M4 Max.
- **Ordering 2, mutation rows citing lines Phase 4 rewrites** (e.g. `recovery_bar`, `fit_checked`'s blanking
  line); removal rows naming `recovery-bundle` run after the logged run. Folded into Phase 4 and 7.
- **Gap 1, alignment-check rows cite lines Phase 4 edits.** Folded into Phase 4.
- **Gap 2, N's MCSE understated across sites of one survey.** Folded into Phase 4 (per-survey means first).
- **Gap 3, contracts:** gof_simulate rounds N (done); `convergence$start` absent: starts block skips (Phase 4).
- **Gap 4, decision 6 has no checkbox; Moran missing from the oracle.** Phase 3 oracles add Moran (by
  definition differs) and Phase 10's article states the restatement check.
- **Gap 5, zero-catch sites stay in N targets and count as not covering;** counted rows' `pass` not NA. The
  sample check folds counts into `catch_declines`' note (no NA pass row).
- **Assumption 1, FSA Zippin is whole-fish N; tolerance about one fish.** CONFIRMED: Zippin differs by
  definition (85 vs 86.29 on 45, 22, 10); Seber is the exact oracle.
- **Assumption 2, "identical" CSV rows means the old columns.** Adopted.
- **Acceptance:** two_pass_low_p asserts the measured share flagged; Phase 6 default is `count = FALSE`
  (TRUE asks for counts); bounded search (`optimize`) replaces BFGS. Adopted.
