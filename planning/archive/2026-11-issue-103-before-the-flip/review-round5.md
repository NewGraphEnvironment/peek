# Code-check round 5 (#103, with #110 taken in), HEAD 41de562

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 H3s under `## Mechanisms`, table rows skipped. Rules that stand alone, Security, Spreadsheets and PDFs: headings only; none names a tool or shape this diff uses (0 sections read, 28 not).
- `code-check-shell.md`: read "`gh api` prints an HTTP error's body on stdout and exits 1, ignoring `--jq`" and "`gh` CLI"; the other headings name tools or shapes this diff does not use (2 read, the rest not).
- `code-check-r.md`: read "A raw-accept `gh::gh()` result is bytes, and a GraphQL failure arrives with HTTP 200" (the GraphQL-error shape the new script meets through the CLI); no R changes in the diff (1 read, the rest not).
- `code-check-spatial.md`: no heading names a tool or shape this diff uses (0 read).

## Findings

- **[severity: fragile]** PR #111 body, "Test plan", the `/code-check branch` line: it says the review took "3 rounds" and "ended on an enumeration of 93 private terms over all 742 tracked files", citing `review-verdict.md`. That file, as changed in this very diff, says `rounds: 4` and "the 93 private terms searched over the 746 tracked text files, and the 186 role phrases the rewrite added", reviewed at `62e2284`. The body was rewritten this round (the #110 lines are new) and this line was left at the round-3 verdict, so the merge record and the file it cites disagree. Restate it from `review-verdict.md` after this round.
  - **Rule:** code-check.md, "Written data outlives the fix" (a derived value changed; every artifact quoting it, PR descriptions included, is re-read).

- **[severity: fragile]** Issue #110 body, "If we never do", second sentence: "The R&D tracking line, 27 current lines, stays", in a sentence that attributes its counts to the scan's `github` column at `fefe3a2`. `research/public.md`'s table gives that column's R&D row as 28 at `fefe3a2`, and the post-edit scan (`after_hits.tsv`) also counts 28. The 27 was carried unchanged from the body's 17:48Z revision (counts at `ee9211d`), before PR #111 was opened at 20:51Z with its own R&D line. The body was edited this round (23:46Z) without the number being re-read.
  - **Rule:** code-check.md, "Written data outlives the fix" (verify a filed body by parsing it after a derived value changes).

## Checked, no finding

- **The API edits** (33 before/after blocks, identical to the applied diff): no R&D tracking line and no closing keyword was touched (no R&D tracking line, no `Fixes`/`Closes`/`Resolves` line among the changed lines). The one machine-read line changed is #8's first claim comment (`in-flight: branch ...`, its session name's host part made a placeholder inside the code span). It is not live: #8 carries no `in-flight` label, a later claim comment names the issue branch, and a 2026-11-29 comment records the claim's release; the conventions repo's claim reader reads the newest claim line and only with the label on. Every `<host>` placeholder sits inside backticks, so none is swallowed as an HTML tag. Host replacements all fall in host contexts. Cross-repo links to this repo (`NewGraphEnvironment/peek#N`) were kept. Two rewrites read clumsily ("Filed in the first-user repo as the first-user repo's issue 44"; a checkbox line starting in lower case in #57 and #77), and #6's "the course it learned from" makes `CLAUDE.md` the antecedent of "it", the phrase the tree already uses; none changes a fact.
- **Current text now:** re-scanned live with `public_scan.py`'s own `kinds_build` and `scan` (78 private repos, the terms and conventions copies given): #110, #111 (both edited at 23:46Z, after the 23:45Z scan), #103, #8, #6 and #27 hold only #111's R&D line. Counts confirmed: 81 issues and 30 pull requests; 33 texts changed in 33 items, #111 the 34th with nothing to change; 28 R&D lines in current text.
- **`data-raw/public_revisions_list.py`:** run read-only: 15 lines (#8 body 6, #6 body 2, #27 body 7), exit 1, matching progress.md, research/public.md, #110 and #111. The query resolves both kinds (`issueOrPullRequest` with both fragments; #6 reports `PullRequest`). The "newest edit equals the current body" exclusion holds: #27 has 8 edits and lists 7 under the `all` rule, #6 has 3 and lists 2. `gh api graphql` exits 1 on a GraphQL error and on a missing number (measured), so neither reads as "none left". Pagination guards cover comments and each node's edits. The course pattern carries no anchor, so a whole-text search agrees with the scan's line search. Reach: the script reads bodies and issue comments, not review bodies, review comments or title renames, which the scan does read. Measured live: #6 has no reviews, and #6, #8 and #27 have no title renames, so nothing escapes it today. A rename's earlier title cannot be deleted by hand anyway.
- **Prose numbers:** 123 lines in 34 items; 33 texts; 23:45 UTC (file time 16:45 at -0700); 15 revisions and their split; `CLAUDE.md` above the marker 24,928 bytes; the verdict's `rounds: 4` and `reviewed: 62e2284`. All agree with what was run, except the two findings above.

index, diff and changed files read from file
