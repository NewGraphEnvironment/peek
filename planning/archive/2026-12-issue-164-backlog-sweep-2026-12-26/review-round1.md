## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 headings under `## Mechanisms`, table rows skipped, and
  "Documentation Staleness"; 24 headings not read.
- `code-check-shell.md`: "`gh` CLI" (its longest lines cut short), "`gh api` prints an HTTP error's body on
  stdout and exits 1, ignoring `--jq`", "A list read page by page repeats an item when the list grows between
  pages", "git pathspec excludes: use the long form", "`git diff a..b` compares TIPS; a change on `a` shows
  up as the branch's", "A failed `git fetch` leaves the comparison you make next reading stale refs",
  "A verification command can be shadowed by a shell function or alias"; 70 headings not read.
- `code-check-r.md`: "Cross-function consistency for label/string normalization"; 137 headings not read.
- `code-check-spatial.md`: none, the diff uses nothing it covers; 103 headings not read.

index, diff and changed files read from file.

## Findings

- **[severity: security]** `planning/active/progress.md:34` — kind: a private repository's name, in a file
  that is committed and public. It is inside the resume block. The repo's `CLAUDE.md` ("The repository is
  written as public") has a private repo described by its role, never by name, and the public scan of
  `planning/backlog.md` alone does not read this file. The file goes to `planning/archive/` as it stands.
  - **Rule:** none

## Checked and held

`planning/backlog.md`, the new text:

- 26 issues are open, #164 among them. Every one is placed but #164. No issue is newer than #164.
- The closed lines match the closing references of pull requests #136, #157, #158 and #163, and #159 was
  filed and closed between the two passes.
- Pull request #160 is open, its two checks passed, it conflicts with `main` at `4198f48` in
  `data-raw/logs/recovery_run/README.md` alone, it adds to `research/lessons.md`, and its diff names neither
  #161 nor #162.
- The research check, run on the branch, prints the five word counts the paragraph gives; #132's body took in
  `research/records.md` on 2026-12-24.
- #99's sentence and #137's three claims are still in their files, and CRAN's unmarked is 1.5.2.
- The park's patch applies to `main`'s file, and what differs from it is only what #163's merge changes.

Batch 22, read against `R/records-wi.R`, `R/pk_records_wi.R` and #162's body: the refusal of two changes to
one field and its `timestamp` exception, the order of a dropped deployment and a `timestamp` fix, what
`attr(x, "dropped")` leaves out, the fix's row, and no logged run owed. Its Touches line is the set of files
batch 20's pull request changed for the same reader, less that branch's own notes and one other function's help.

Batch 23, run on a copy: #161's example gives the two rows its body shows; `taxon` refuses two names;
`history_state()` over two names gives 1, `NA`, 0 and 0 in the cases the batch names; two rows of one name at
one time are refused; one row a pass with no time passes the check and then stops a history by days. The joint
code hides both species in the electrofishing reader. `R/pk_history_build.R` is in no model's recovery
sources. `_pkgdown.yml` selects by stem, so a new `pk_records_` export needs no edit there.

The table: the lanes give three clashes, as the plan says (17 with 18, 17 with 19, 18 with 19, all
unordered); moves 17, 18 and 19 are each free and each ticks on a copy.

The two drafted comments agree with the batches, the issue bodies and the merge of #163.

Private text: the added lines were searched for home paths, host names and private repository names. The one
hit is the finding above.
