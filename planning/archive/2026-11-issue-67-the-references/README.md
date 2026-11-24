# Backlog move 2: the references (#67, carrying #62, #60 and #54)

## Outcome

Every citation in the five model articles, the function documentation, the README, NEWS and
the `.bib` files was read against the page of the work that says it, wherever a copy of the
work could be had, and the read is kept as a record (`research/references.csv`, 147 rows, with
`research/references.md`) that a check and a test hold. No cited work contradicts what is
attributed to it. The two scripts the read depends on were fixed first: `data-raw/vignette_bib.R`
writes all five `.bib` files or none (#62), and the alignment check names its log by the branch
it runs on (#54). The read corrected two citations, three reference entries and one `.bib`
entry, and filed #73 (the `.bib` from the Zotero library, split from this move), #74 (four
statements that say more than their page) and NewGraphEnvironment/knowledge#274 (seven works
the library lacks). #60 stays open on the works not yet read from the store.

What was learned is mostly about claims. The branch review ran four rounds and each after
the first found most of its defects inside the round before's fix. Round 3 named why: a
sentence that states a quantity or a scope ("every citation", "each page and quote", "no row
can reach them") and was never run over the things it names, and a fix that swaps in a nearer
index and writes a new sentence no more executed than the old one. The review ended when the
fixes stopped rewording and cut sentences back to what was run, pointed at the one place that
holds a list, and read every edit back from its file.

## Measurement

- **The record** (`research/references.csv` at `addd6fa`): 147 rows, as 116 places a file
  attributes something to a work, 19 distinct `.bib` entries and 12 rows for what #18 left
  outside its two books. By verdict: 95 `supports`, 32 `names the work`, 14 `supports in
  part`, 6 `not read`, none `does not say it` or `contradicts`. 26 works: 19 in the Zotero
  group library with 125 rows, each held to its page and quote by the check; 3 read from
  copies outside the library (16 rows, held by nothing); 4 not read (6 rows).
- **The readers.** Three agents read 125 rows from one brief; a check written without sight
  of theirs held 111 of the 112 library rows on its first run. The one miss, and one before
  it, were quotes split by something set between their lines.
- **`vignette_bib.R`.** 19 requests where the old script made 25, one for each entry of each file. A real 429 from Crossref
  was retried on the first run and the five files came out byte for byte as committed.
  Against saved records: the new script leaves five emptied files untouched on a 503, on a
  429 at every try, on a fix that no longer matches and on a corrected page range; the script
  at `origin/main` under the same refusal rewrites one file of five.
- **The planted defects.** `data-raw/references_mutate.R`: 29 defects, 29 failed as expected,
  21 of the check's 22 failures seen red and one excused with its reason.
  `data-raw/bayesian_alignment_mutate.py`: 104 of 104, after one case that had been failing on
  `main` since #11 merged (103 of 104 at `4d14dbb`) was given a model name no model has.
- **The whole suite** at `addd6fa`, in a clone: `[ FAIL 0 | WARN 0 | SKIP 1 | PASS 4074 ]`, 18
  minutes on the Apple M4 Max. `lint_package()`: 50 lints, none not on `origin/main`.
- **The review.** Four rounds, 7, 8, 5 and 5 findings, 3 of them bugs, all fixed; 4, 5 and 5
  of the last three rounds' findings sat inside or beside the round before's fix. Rounds 3
  and 4 ran 57 rows of sentences and guard sets (`review-enumeration.md`); the branch adds 66
  guard calls.

Wrong turns, kept:

- **The Zotero MCP tools answered "No items found"** for three works that a read of
  `zotero.sqlite` then confirmed absent, and would have answered the same for works that are
  there. The owner redirected to the Zotero and literature skills; nothing was taken from the
  MCP's answers.
- **The first red runs of the bib script proved nothing:** every stubbed run halted at
  `citation("peek")`, because the clone's directory was not named `peek`.
- **A page fix that could not stop** was written by this branch and caught by round 1: a row
  of `fixes` whose replacement holds its target passed its own guard on a corrected record.
- **A sentence taken from a reviewer was false.** Round 2 said two tests could be reached by
  no mutation row; it went into `research/recovery.md` unrun, and round 3 wrote the row and
  ran it.
- **An enumeration that miscounted itself:** the first tally of the branch's guards said 59
  where its own rule gives 61, and closed on a sentence two of its rows contradicted.
- **An edit recorded as made that had not landed** (the references logs' README, round 3),
  found by round 4.
- **The plan had the verdicts for the rows outside the two books written into the alignment
  file**, with its check taught journal papers. The plan review counted 11 places that check
  misreads one; the owner chose the references record instead (decision 22).

## Evidence

- `data-raw/logs/references/20261124_i67_*`: the references check and its planted defects at
  `addd6fa`, each from a tree as committed.
- `data-raw/logs/bayesian_alignment/20261124_i67_*`: the alignment check and its planted
  defects at `addd6fa`, the same.
- `review-plan.md`, `review-round1.md` to `review-round4.md`, `review-enumeration.md` and
  `review-verdict.md` in this directory: the plan review, the four rounds, what was done with
  each row, and how the review ended.
- `findings.md` has each guard's red run with its time, and the commands' results on the
  final tree.
- `reader/`: the brief the three reading agents were given, the two page helpers it names
  (`pg.py`, `sent.py`, run from a session's scratch folder) and the script that merged their
  rows. Kept for the read of the works knowledge#274 asks for.

The verdict layer is `research/references.md`; the reason two of the references tests have a
mutation row and one has not is in `research/recovery.md`.

## Owed

- Once knowledge has the missing works in its store: read them there, replace their rows, run the references check, and update #8's row.
- Any row or topic of decision 11 goes to the owner with its queries. Done 2026-11-24, with the
  merge's report: `optimiser_code` and `bar_refuses`, both in #60's State section.

Closed by: the pull request for branch `67-backlog-move-2-the-references-waiting`, which
fixes #62 and #54 and relates to #60.
