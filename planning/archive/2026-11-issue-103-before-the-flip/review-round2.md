## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all fourteen H3s under `## Mechanisms` (table rows and evidence blocks skipped). The other sections were not read; none names a tool or shape that the fixes or the branch use.
- code-check-r.md: none read. The fixes change no R code. The branch's one R change is an identifier rename, which round 1 checked. I ran R once, to confirm how `print(table())` pads its header.
- code-check-shell.md: none read. The diff adds no shell code.
- code-check-spatial.md: none read. The diff has no spatial code.

Index, diff and changed files read from file.

## The round-1 fixes

- The wider first-user pattern holds. At 9a73d14 a tree probe with an even wider form (case ignored, any non-alphanumeric boundary, and separators allowed between the letters) finds only the accepted line in `R/recovery-occupancy.R`. The current text of issues and pull requests reads the same 47 lines under the old pattern and the new one.
- The `--cc` change is correct. Merge diffs are now read, and non-merge output is unchanged.
- The records_fdis_compare log now matches the script. R prints the table's header line with no trailing padding (checked by running R), `%-15s` gives `owner_passes` four spaces, and line 17 is lower case as at `records_fdis_compare.R:107`.
- The CSV's carriage returns are restored. Across the whole branch, no changed file's carriage-return count moved. The CSV's net diff is one line.
- The revisions deleted by hand match the hits. The course hits in earlier revisions are in #8 (6) and #6 (1) only, and the current course hit is #6's.
- The CLAUDE.md terms instruction checks out. The private issue's body and two later comments give `terms3.json` when the latest one wins: five kinds, `rd_tracking` added, and the first-user pattern changed.
- The numbers in `research/public.md` match the third scan:
  - the table, line for line;
  - 888 commits, and 208 commits with a hit (unique SHAs in `hits_full3.tsv`), 6 of them on the branch (`a2a901b`, `2716551`, `949156b`, `fb482c7`, `ff074c3`, `e1b1397`);
  - 96 current lines in 26 items;
  - 44 gh-pages-only commits, none with a hit;
  - 307 of 308 logs read, and 0 rerun attempts (`attempt > 1`), so "latest attempt only" leaves nothing out;
  - 2 unexpired artifacts;
  - 19 binary files;
  - "every count outside history and the tree is as the second run's" (it holds for the tree too);
  - the conventions copy differs from the conventions file at `4b00ceaf` by the one floor name.
- Also checked, and found clean:
  - origin's 6 non-PR ref names and 29 PR head-branch names;
  - the labels, the About text, homepage and topics;
  - milestones (none).
  - 19 tree binaries, decompressed: the bundles hold only a CPU string.
  - Every binary blob in history (121), decompressed: no hit for any term, including case-insensitive first-user and home-path forms.

## Findings

- **[severity: fragile]** CLAUDE.md:60-61 ("its tree, commits, issues and pull requests name no private repo") and research/public.md:73 ("`CLAUDE.md` above the marker holds none"), against what the bare-name kind reads.
  - `public_scan.py` counts a bare private-repo name only for the 11 names on the conventions file's `PUBLIC_LEAK_BARE_NAMES`. The private repos that file puts on `PUBLIC_LEAK_BARE_HUMAN` are on its floor list, and GitHub lists them as private, but the scan never counts them bare. So the zero in the table's "a private repo's bare name" row does not stand for the sentence.
  - Measured at 9a73d14, case ignored, word boundaries:
    - CLAUDE.md above the marker names three such private repos on 5 lines: 64, 65, 72, 306 and 312. Lines 64-65 were added by round 1's fix, and name a file path inside one of them.
    - The rest of the tree names one of them on 131 lines, another on 38, a third on 17, and a fourth on research/boundary.md:56 (a table row).
    - This branch's own new planning text names two of them: planning/active/task_plan.md:21 and :89.
  - This is the round-1 mechanism on a different kind: the sentence's population ("no private repo") is wider than the predicate behind its zero. Either have the owner accept these names, and say in both files that the bare-name kind follows the conventions file's bare list and leaves out names it treats as ordinary words; or reword the lines.
  - **Rule:** code-check.md "A proxy is not the property" ; code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** The host kind (terms file, outside the repo) still reads `_` and `-` as part of a word. Round 1 found that defect in the first-user pattern, and the fix widened only that kind. A host name inside an identifier is therefore not counted:
  - planning/archive/2026-11-issue-35-recovery-run-names-its-machine/review-round2.md:129 (a file name built from a host name);
  - the current body of #8, in an "in-flight" line naming a dispatch branch built from a host name.

  The #8 line is current text. It is not among the 10 the `github` column counts, so #110's done condition ("the `github` column is 0 for every kind") and the flip's step 1 (research/public.md:132-135) would both pass with it still published. The scrub replaced host names only where the old pattern matched, so it missed these two as well. Measured with a probe that matches the host names only next to `_` or `-`: tree 1 line, current GitHub text 1, earlier revisions 1 (an R variable, a false positive). A probe that ignores case flags many capitalised chip names. The scrub writes those on purpose, so leave case-sensitivity as it is and only stop counting `_`/`-` as word characters (keep the `blank` for CPU strings), as round 1's fix did for the first-user kind. Then reword the two lines and re-run.
  - **Rule:** code-check.md "A proxy is not the property" ; code-check.md "A guard that fails toward pass"

- **[severity: fragile]** planning/archive/2026-11-issue-2-detection-record-table/findings.md:101. The scrub replaced the first-user repo's name inside a path. What is left is a directory path that still names the course by kind and year: a `courses/` directory whose name joins a year and the course's subject. The course kind's pattern needs the subject followed by the word for a course, so it does not match the reversed form inside a path, and the tree's course column reads 0. CLAUDE.md:60-61 says the tree names nothing of the course it learned from. Reword the line (for example, "the course's data directory is absent"), and consider letting the course kind match the path form.
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: fragile]** research/public.md:80 says "6 of them are #103's own, whose diffs carry the lines the scrub removed". The count is right, but not the description. The baseline `a2a901b` has only added lines among its hits (3 `+` lines, later reworded). `e1b1397`'s 6 lines are round 1's rewordings, not the scrub's. `fb482c7` and `949156b` also carry 4 added lines between them. Say that these commits' diffs hold lines that later commits on the branch removed or reworded.
  - **Rule:** none
