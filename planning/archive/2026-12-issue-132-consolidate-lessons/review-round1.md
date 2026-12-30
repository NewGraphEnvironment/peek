## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 H3 under `## Mechanisms` (tables skipped) and "Documentation Staleness"; the other 24 H3 not read.
- `code-check-r.md`: 3 sections ("R processes run side by side on Linux need `OMP_NUM_THREADS=1`", "Rscript reads a script as it runs...", "`read.delim()` quotes by default..." in part); the other 139 not read.
- `code-check-shell.md`: 2 sections ("`git diff a..b` compares TIPS...", "A failed `git fetch`..."); the other 77 not read.
- `code-check-spatial.md`: none; 103 not read.
- index, diff and changed files read from file (the changed research and planning files read from the repository).

All 196 ledger rows were read against the old bullets. `lessons_check.py` and `records_sections_check.py` both read OK at `7da2e43`. The four moved sections match apart from the listed repoint. I found no pointer left wrong in the tree. Word counts match `findings.md`. In the planning files, a search for home paths, host names and private repository names found no home path or host name, and one bare repository name (`progress.md:32`) of the kind the conventions allow bare.

## Findings

- **[severity: bug]** `research/lessons_results.md:33-35` — The #11 figure is under "Logged runs side by side on the M4 Max", but it was not a side-by-side run. The `20261121_*` logs show occupancy 07:21:46 to 07:37:46, multi-scale 07:37:47 to 07:56:34, then samples 07:56:34 to 08:11:27. That is 52 minutes one after another, and #11's archive gives the same span (07:19Z to 08:11Z). "52 too at #11" reads as a second measurement of the side-by-side kind, or as a confirmation of #12's serial estimate that says nothing about being serial. A later session budgeting parallel runs would take 3 runs side by side as 52 minutes. Say it was one after another, outside the side-by-side list.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: bug]** `research/lessons.md:3` — The header's **Issues:** list omits #14, although the lesson at lines 64-65 is tagged `(#14, 2026-11-23)`. `task_plan.md` says each list is built from that file's tags, and `lessons_check.py` never reads the headers. The `lessons_results.md` list matches its tags.
  - **Rule:** code-check.md "One fact derived twice"

- **[severity: fragile]** `research/lessons_results.md:5` and `research/lessons.md:5` — The old trigger for every topic was "before its plan, a long run, or a review of a write-up". `lessons_results.md` now says only "before a long run or a review of a write-up". It holds the plan-time lessons ("Read the paper before a plan takes a number from it", "Prototype before writing the tests", "A design labelled hard at the gate", "say at the gate what the file adds"), so a session following the header skips them at planning. `lessons.md` now says only "before its plan", though it holds the lessons for reviews (the reference and book reads) and for long runs (ssh, the API limit). `CLAUDE.md`'s "at the start of a branch's work" only partly covers this.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `research/lessons.md:56-57` — "A defect no row can show red may be guarding nothing: drop the branch, not the test." In the source (#130) the branch was dropped because it was shown why it guarded nothing: adding and taking off one number is exact while a time keeps its power of two. The new text turns "may be" into an unconditional instruction to delete. It also sits beside line 52's lesson that an unnoticed row often means the test never reaches the line. A session could delete a real guard because its mutation row went unnoticed. Add the condition: drop it once you can show why it cannot matter.
  - **Rule:** code-check.md "Restore the bug and prove the guard fires"

- **[severity: fragile]** `research/lessons_results.md:121-123` — Old: searches agree only to about 1e-6 "where the top is flat and unmarked's gradient numerical". That condition is gone. "unmarked called directly" has also become "a backend". The lesson now says any two searches, anywhere, agree only to 1e-6, which licenses a loose tolerance in tests where neither condition holds.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `research/lessons_results.md:68-70` — "the suite side by side took about four times its serial time" lost its caveat, "the two timed on different runners". The ratio now reads as a like-for-like measurement, which it was not.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `research/lessons_results.md:146-164` — Two instructions about review were lost.
  - Old bullets 101 and 107 warned about a reviewer's own words: "one was a reviewer's own wording taken in unrun", "a fix that repeated the reviewer's account and its one example", "a fix that carried the reviewer's `nsim`", and "run a sentence about the code on the code ... before a reviewer does". No ledger row carries any of this, and no new lesson mentions a reviewer's wording. A session would paste a reviewer's proposed sentence into a fix unrun, which is what failed repeatedly.
  - Ledger row 114, "the claim list found errors before any reviewer", is marked merged into "The list that ends a review loop...". That lesson (lines 146-150) says nothing about making the list before the first review.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `research/lessons_results.md:171-173` — The old lesson (#15) said a re-measure left wrong "every claim whose source was not the CSV": a plan whose event had passed, a decision written as a state, a one-day figure, a qualifier lost in a cut. The new text drops that class. It files "plans whose events have passed and decisions written as states" under "each changed fact's other copies", but they are not copies of any changed fact. A session would grep the copies of the numbers it rewrote and miss them. Say to re-read every claim whose source is not the re-measured data.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `research/lessons.md:21` and `:130` — Two references were left with nothing to refer to.
  - "`convergence$none` as why those rows are not run": the old text said "its convergence rows", and "convergence" was cut, so "those rows" names nothing.
  - "the mutation row that flips such a flag is noticed only there": no flag is mentioned (the old text had "its flag", the fix's Latin-1 flag). The consequence that gave `Encoding<-` its point was also cut ("a branch taken on its flag failed on every empty sort").
  - **Rule:** none

- **[severity: fragile]** `planning/active/lessons_check.py:151-152` (also `:87`) — The check passes two wrong results.
  - The list of lost names and numbers is a substring test over text that includes the dated tags, so a short number is "found" inside any date. Run against the real files, it hides 30 numbers in 22 bullets. For example, bullet 14's "22" is masked by `2026-11-22`. `task_plan.md` says it lists "every backticked name and number ... its targets lack", and `findings.md` accounts only for the listed ones.
  - The eight headings are counted across the two files together, so a topic moved into the wrong file passes, leaving both headers and `CLAUDE.md` untrue. The current placement is right.
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: fragile]** `planning/active/task_plan.md:134` — The box "say so in the pull request body" (that whichever of this and #173 merges second brings `main` in) is ticked, but no pull request exists yet (`gh pr list --head` returns none; #173 is open). `progress.md:103` states it as "the PR body says". A ticked box invites `/gh-pr-push` to leave the note out. Untick it until the body carries it.
  - **Rule:** none
