# Code-check round 3, reader c: U206 to U320 (batches 39, 40, 41 and the closing line)

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of the 14 H3 sections under "Mechanisms" (table rows skipped), and "Documentation Staleness"; the other 24 headings not read past their index line.
- `code-check-shell.md`: "Git plumbing calls whose default answers a different question", its first two thirds; the rest not read past their index lines.
- `code-check-r.md`, `code-check-spatial.md`: no section read past its heading; the diff has no R or spatial code.

In the diff, the earlier rounds' review files were not read, since they are no source; a search for `history_times` printed one line of
`review-round2b.md`, and the finding below was then checked against the files themselves. Of `planning/backlog.md`, batches 35 to 41, the singles and the closed section were read whole.

index, diff and changed files read from file, but for what the lines above leave out

## Findings

- **[severity: fragile]** planning/backlog.md, batch 41 (U308 against U281 to U302) — The batch's text says that where the reader takes the clock's offset as `pk_records_wi()` does, "`pk_history_times()` and its help" change too, and its Touches line names none of their files: `R/pk_history_times.R`, `man/pk_history_times.Rd`, and `tests/testthat/test-pk_history_times.R`, whose lines 373, 375, 380 and 405 expect the message to name `pk_records_wi(utc_offset`. The lanes check reads only the Touches line, so move 35 shows no clash on those files with move 24, whose branch already edits all three (`git diff --stat origin/main...origin/28-read-the-fish-camera-sets-into-detection`). Batch 29 puts a file that depends on an answer on its line (`_pkgdown.yml`, "which is why `_pkgdown.yml` is on the line above"). Mechanism: a file the text sends the work to, left off the line that scripts read. It reaches this one place in batches 39 to 41. The sentence is one round 2 added. The same sentence says the step and its help "name that reader alone": true of main today, and no longer true once move 24 merges, whose branch makes the message name no reader and the help name two. Fix: add the three paths to the line; "which name that reader alone" can go.
  - **Rule:** code-check.md "One fact derived twice"

Nothing else in the 115 units was found false.

## Seen, and not raised

- Batch 39's line has no `research/lessons.md`. The last merged read (pull request #184) edited it and batches 33 and 34 name it; #80's branch left it alone and kept its lessons in #185's body, and batches 36 to 38 do not name it either. So the file has no one practice, and the plan review settled the lines. The pass can add it or not.

## The other checks

- `is/198.md` against batch 39: the text from `**Touches:**` to `Members:` is equal, compared by script. Its wait (move 29), title and "Why here" agree with the Moves and Order rows. The saved bodies of #182, #183, #186, #193, #194 and #198 equal the live ones.
- `is/193.md` against batch 40, `is/194.md` against batch 41: nothing contradicts. #194's item 2 is struck through as answered, as the batch has it. "From 2% to all of its rows" (U314) is not in #194's body; its source is the plan notes on move 24's branch.
- `planning/active/backlog_edits.py`, run on a copy of `origin/main`'s file (`0821878`), stand-ins then replaced by #196 to #198: equal to `planning/backlog.md`, 116,343 characters each. A second run, a run on the finished file, a run with no argument, a run with the singles heading changed and one with #29's line changed each refuse with exit 1; the files given were unchanged in the two cases compared after an altered anchor and in the finished file. It also runs on the file as it was at `96e2553`.

## Enumeration

"Checkout" is the branch's tree. Issue numbers are the saved bodies. "No claim" is a heading, a name or an instruction with nothing to check.

| units | source opened | verdict |
|---|---|---|
| U206 | planning/backlog.md:1107 | no claim (number) |
| U207 | is/198.md title; Order row 39 | held |
| U208 | Moves row 33, `#198`; issue #198 open | held |
| U209, U210, U211, U212 | `os.path.exists` in the checkout | held |
| U213 | not in the checkout; present in `br2/80` (move 29, which this waits on) | held |
| U214, U215, U216, U217, U218, U219, U220, U221 | `os.path.exists` in the checkout | held |
| U222 | research/bayesian_alignment.md:386 ("p. 96 names the bootstrap only"); #182's list, pp. 93, 100, 379, 548, 571 beside 96: five more | held |
| U223 | #183, "Read BDA3 pp. 502 to 510 whole against the row `kernel_rule`"; research/bayesian_alignment_overlap.md:189 | held |
| U224 | bayesian_alignment_check.R:30, 39-41, 104-112 (the PDFs), 132-133, 247-248, 347-348, 441-442 (`n_quotes`, `n_pages` a model) | held |
| U225 | the research check: overlap 2,995 words, line 3,000 | held |
| U226 | bayesian_alignment_check.R:71-75; #186 | held |
| U227 | `constants_anchored.R` from #56's archive run for each model: 1 of 2, 12 of 15, 2 of 3, 0 of 29; its `holds` test counts an opening line | held |
| U228 | the same script in `br2/80`: 24 lines, 1 not cited, `R/recovery-richness.R:20`, `list(` | held |
| U229 | the 15 walked: 7 open a constant or rename a function (occupancy :242; multi-scale :23, :49, :90, :144, :187; removal :164), 8 hold a number (multi-scale :50, :51, :91, :92, :145, :146, :188; removal :165), 7 of the 8 in the four constants | held |
| U230 | bayesian_alignment_check-model.R:351-360; `R/recovery-multiscale.R`:92 and :146, whole lines `margin = 2` | held |
| U231 | `constants_anchored.R`, `files <-`, three paths under `R/` | held |
| U232 | every file under `R/` parsed for a top-level assignment that is no function: `R/recovery.R` :30, :34, :39, :89, :273, :300; `R/utils.R`:20; none in `R/fit-object.R` or `R/pk_diag_*.R`. Rows for `recovery_bar`, `recovery_bar_count`, `recovery_no_gof` (check :169, :170, :178), none for the other four | held |
| U233 | bayesian_alignment_check.R:71-75; overlap :251-256; richness in `br2/80` :259-262; no such sentence in the other three files | held |
| U234 | research/README.md:21-24 (58, 36, 36, 33 choices; the tables have 58, 36, 36, 33 rows); CLAUDE.md:286-297; research/references.md:140 ("Six of its rows"; six counted); 12 rows of references.csv anchored in it, one of them on `gof_refit` | held |
| U235 | `br2/80`: the file is there, `models` names richness (check :127); Moves row 33 waits on 29 | held |
| U236 | the Touches line has no path under `R/` | held |
| U237 | follows from the walk as #186 (a) has it | held |
| U238 | #186, options (a) and (b) | held |
| U239, U240 | gate questions | no claim |
| U241 | `br2/80` check :127, five models; #182, #183 for the pages | held |
| U242, U243 | Order row 39; is/198.md's table | held |
| U244 | planning/backlog.md:1142 | no claim (number) |
| U245 | #193's title and subject | held |
| U246 | Moves row 34; #193 open | held |
| U247, U250, U251, U255, U256 | marked new: absent from the checkout and from the four branches | held |
| U248, U249, U252, U253, U254, U257, U258, U259, U260, U261, U262, U263, U264 | `os.path.exists` in the checkout | held |
| U265 | #193; #28's answer 1 at its plan gate | held |
| U266 | #193, "Moved from #28 (owner, 2026-11-16 and 2026-11-27)" and its first and last bullets | held |
| U267 | #193, "To plan for", first bullet; research/records.md:239 ("that season") | held |
| U268 | data-raw/records_fdis_compare.R:7-12 (its inputs come by environment variable); #193, a test on made-up rows | held |
| U269 | R/records-columns.R:124-133 | held |
| U270 | R/records-wi.R:127-129, `whose`; `origin/main` against `96e2553` for when it came | held |
| U271 | R/records-wi.R:128 ("The bundle has no"), whatever `whose` is; R/records-pcr.R:22 looks first, and both PCR readers reach a file through it | held |
| U272 | planning/backlog.md, batch 29: its line and text name both readers | held |
| U273 | #28's live body: the archive reader alone, the other two to #193 and #194 | held |
| U274 | instruction | no claim |
| U275 | #193, "Open for the gate" | held |
| U276, U277 | Order row 40 | held |
| U278 | planning/backlog.md:1163 | no claim (number) |
| U279 | #194's title and subject | held |
| U280 | Moves row 35; #194 open | held |
| U281, U285, U286, U288, U289, U292, U293 | marked new: absent from the checkout and from the four branches | held |
| U282, U283, U284, U287, U290, U291, U294, U295, U296, U297, U298, U299, U300, U301, U302 | `os.path.exists` in the checkout | held (the line is short: the finding) |
| U303 | #194, "one Excel workbook of three sheets"; split from #28 | held |
| U304 | #194, "To plan for", first bullet; research/records.md has no such section yet | held |
| U305 | #27, "Answered at the plan gate, 2027-01-01", 2; DESCRIPTION:38; Moves rows 22 and 35 | held |
| U306 | R/records-pcr.R, `pcr_workbook_read()`, `col_types = "list"`, and `pcr_cell_text()`; #194, second bullet | held |
| U307 | research/dependencies.md:30 | held |
| U308 | R/pk_history_times.R:9-14, :34, :75, :109, :136-139: no other reader named | held on main; see the finding |
| U309 | #194, "To plan for": the three things | held |
| U310 | #28's plan, step 3, and #194 on the published file | held |
| U311 | R/records-columns.R:124-133 | held |
| U312 | instruction | no claim |
| U313 | #194, "Open for the gate", 1 and 3 (2 answered) | held |
| U314 | #194, item 3 (all 81 windows, no absences left); `br2/28` planning/active/findings.md:49 (2% to 100%) | held |
| U315 | a suggestion put to the gate | no claim |
| U316, U317 | Order row 41 | held |
| U318 | crate's issue 73, open; its latest release v0.29.0, published 2026-12-31; no detection schema among that tag's files under `inst/extdata/schemas` by name | held |
| U319 | pull request #195, merged 2027-01-01 04:23 UTC; Moves row 22 | held |
| U320 | #27, closed a second later; batch 27's title | held |

115 units, U206 to U320, each on a line above; none is left.
