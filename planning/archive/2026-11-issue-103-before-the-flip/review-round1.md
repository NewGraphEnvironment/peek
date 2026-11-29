## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all fourteen H3s under `## Mechanisms` (table rows and evidence blocks skipped), and "Documentation Staleness". Not read: the other headings under "Rules that stand alone", "Security" and "Spreadsheets and PDFs" (none names a tool or shape this diff uses).
- code-check-r.md: "A `data-raw/` script must load the source tree, not the installed package". The other headings were not read (about 150): the R change is a rename of identifiers and strings in one script.
- code-check-shell.md: none read. The diff adds no shell code.
- code-check-spatial.md: none read. No spatial code.

Index, diff and changed files read from file.

## Findings

- **[severity: security]** the scan's first-user-repo kind (the pattern lives in the terms file, outside the repo); the effect shows in research/public.md:60, :69-73 and the flip's step 1 (:126-129). The pattern matches only the lower-case name with `_` and `-` counted as word characters. So it does not see the name capitalised at the start of a sentence, or inside an identifier (an upper-case env var, a `snake_case` variable). With the case ignored and `_`/`-` allowed as boundaries, the tree at HEAD holds 6 more lines naming the first-user repo, in 5 files, none of them accepted:
  - data-raw/logs/records_fdis_compare/README.md:15 and planning/active/task_plan.md:65 were both added by this branch: the old env var's name, quoted;
  - planning/archive/2026-11-issue-25-wildlife-insights-reader/task_plan.md:43 and :67: the name, capitalised, as a possessive;
  - planning/archive/2026-11-issue-26-electrofishing-reader/review-round1.md:30 and review-round3.md:66: the old variable's name.

  The scrub used the same predicate, so it missed them as well. So the sentence "The tree holds 5 lines, each accepted" is false, and so is the zero the flip waits for. The history column (629) is short by 71 lines in 12 commits. Measured with the same widening, the current text and the earlier revisions of issues and pull requests miss nothing. This is the coverage guard and the thing it checks sharing one predicate: the zero says "nothing the pattern sees", not "nothing private". Widen the kind to ignore case and to allow `_`/`-` as boundaries, keeping the case-sensitive host kind as it is. Then scrub the 6 lines and re-run.
  - **Rule:** code-check.md "A proxy is not the property" ; code-check.md "A guard that fails toward pass"

- **[severity: fragile]** research/public.md:131 ("the three revisions deleted by hand by #110"); CLAUDE.md:66 ("the three exceptions, revisions deleted by hand"). There are more than three revisions to delete. Measured through GraphQL today: #8 has 6 earlier body revisions that name the course; PR #6 has 1; #27's body has 6 earlier revisions, the ones the private survey design is in. That is 3 items and at least 8 revisions. public.md:48-50 describes the items correctly, but a flip step that counts "three revisions" invites stopping after three deletions and leaving the rest public. Say "the earlier revisions of #8, #6 and #27".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** CLAUDE.md:26-28, the check to run before `/planning-archive`. It cannot run as written. The real conventions-repo `skills/_shared/filter_conventions.sh` (last changed at `99f4d831`) still lists the repository GitHub made public, so `public_scan.py` exits `private repo list short: 1 floor name(s) missing`; I ran it with that file today. The line gives none of the four required arguments. The private issue it points to holds the 2026-11-23 terms in its header (its body); the current terms, with the `exempts` kind, are in a comment. Neither the issue nor CLAUDE.md says to drop the stale floor name. Only research/public.md:95-97 mentions the scratch copy. The failure is loud, so it does not pass anything. But the rule every branch is now told to follow fails for everyone until the conventions repo's issue lands, unless the reader rebuilds the copy.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** research/public.md:35-37 ("turns public whole: … Each was read") against what `public_scan.py` reads. Two inputs that turn public are not read:
  - (a) `git log -p` prints no diff for a merge commit, so the conflict resolutions of the 51 merges on origin's refs are not scanned. Measured with `--cc`, they hold 3 lines that match. Each line's text is also among the full scan's hits, so nothing new leaks today, but the statement "every commit is read" is untrue of merges.
  - (b) Actions artifacts are not read. Two have not expired: `Linux-X64-r-0-results`, which holds the R CMD check directory and the source tarball, and `github-pages`. Both can be downloaded once the repo is public. Measured: the check artifact holds only copies of the 5 accepted tree lines, and the pages artifact is built from `gh-pages`, which the scan reads.

  Neither adds a leak today. Name them in "What becomes public", or have the scan read them, so a later run cannot miss a resolution or an artifact that does hold one. Also checked, and found absent: a wiki, discussions, commit comments, milestones, releases, force pushes, and a pushed commit that no origin ref reaches (all 321 activity events resolve). None of the 113 binary blobs in history matches a kind; three PNG matches were random bytes.
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: fragile]** data-raw/logs/records_fdis_compare/20261125_i26_records_fdis_compare_elkr.txt:9 and :17, against the README's claim (README.md:125-128) that the reworded lines "match".
  - The script prints input names with `sprintf("%-15s …")`, so `owner_passes` would get three spaces before `sha256`. The log has two, while `owner_catch` correctly has five.
  - Line 17 begins "The owner's tables:", where the script (records_fdis_compare.R:107) prints "the owner's tables:".

  This is minor, but the log is evidence that the README says was edited only where the script's words changed.
  - **Rule:** none

- **[severity: fragile]** planning/archive/2026-11-issue-93-occupancy-form-removal-checks/review-sentences.csv. The scrub rewrote the file's line endings from CRLF to LF: 374 carriage returns removed, all of its 374 lines in the diff, for one line whose content changed (`git diff --ignore-cr-at-eol` shows 1). review-verdict.md and README.md in that archive cite the file. Its content is unchanged, but the byte identity of an archived record is lost. It is the only changed file whose carriage-return count moved.
  - **Rule:** code-check.md "A shared working tree, and what generators leave in it"

- **[severity: fragile]** research/public.md:74-76 says "four name a private repo in an example". Of the 4 private-repo lines below the marker, only one is an example: the `grep` command. The other three are prose about that repo's own work: a count of instances in a day of its work, a measurement that its site leaked a section, and its research README given as a model. The count is right; the description is not.
  - **Rule:** none

## Checked and found sound

- `data-raw/public_scan.py`:
  - `item_texts()` is right. On 20 edited issues, the newest `userContentEdit` equals the current body each time and the original is the last edit, so leaving out the equal edit removes only the duplicate. Keeping only each rename's `previousTitle` loses no title.
  - `exempts`: kinds are built before exemptions are applied, an unknown kind exits, and an existing `blank` is kept.
  - `--only tree` limits the reading and the printed surfaces.
  - At HEAD the tree-only run reproduces 5 / 0 / 5. Every count in the public.md table, and 96 lines in 26 items, 202 commits, 5 of them #103's, 44 commits only `gh-pages` holds with no hit, 19 binary files, 307 of 308 logs and the 17:48 end time, all match `hits_full2.tsv` and `scan_full2.txt`.
- `data-raw/records_fdis_compare.R`: it parses, and no identifier is left half-renamed. `only_peek` (only in the reader) is correctly unchanged; every use of the renamed set is now `only_owner`, and `owner_site` / `dir_owner` are consistent.
- `data-raw/bayesian_alignment_mutate.py`: `other#99` still fails the check's `(?<![A-Za-z0-9/])#N` lookbehind, so the case still plants what it says.
- `research/lessons.md`: all 93 bullets match base CLAUDE.md word for word, whitespace normalised. The one exception is `<host>` in the #93 ssh bullet. Each suffix carries its block's issue and date. There are 8 topics, matching CLAUDE.md's list.
- The changed dependency CSVs: `origin` is copied through and never compared to a value. No `research/references.csv` anchor sits in a changed file.

Note: to check reachability I ran `git fetch origin '+refs/pull/*/head:refs/remotes/origin/pr/*'` in the checkout. It updates refs under `.git` only; no tracked file changed.
