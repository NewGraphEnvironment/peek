# Review round 1, share b: #191

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of the H3s under "Mechanisms" (two long sections cut short on screen: "Restore the bug and prove the guard fires" after its first paragraphs, and those between it and "One fact derived twice"); "An ordered dispatch makes severity ordering load-bearing, and nothing enforces it", "Documentation Staleness", "A link to a repo-hosted artifact must be *tracked*, not merely present", "Secrets in Committed Files". The other standalone headings were read in the index only.
- `code-check-r.md`: searched for readxl and iNEXT; no section read whole. `code-check-shell.md`, `code-check-spatial.md`: index only, since the diff has no shell script or spatial code.
- index, diff and changed files read from file (the index by its copy in the project's rules; of the changed files, this share's parts)

## Findings

- **[severity: fragile]** planning/backlog.md:261 (and the same text at planning/active/backlog_edits.py:21) — "its two new examples hold in iNEXT" is true of the first and false of the second. Run with iNEXT 3.0.2:
  - first, `ChaoRichness(c(40, 1, rep(2, 25), 10, 12), "incidence_freq")`: 28 observed, 28.02, lower end 28, upper 28.998. Holds.
  - second, 200 units, 30 species in two units each and five in twenty: iNEXT gives 35 with an interval of **35.639** to 43.547. The 35 to 43.5 in #187 is what `pk_fit_richness()` returns (35 to 43.547, `coverage` and `seen_twice` both passing), because the fit puts the lower end at the species observed.
  Why it matters: #187 heads both examples "about iNEXT's own interval", and batch 36 rewrites that help from them. A session that trusts this clause would write 35 to 43.5 as iNEXT's interval, where iNEXT's own starts above its estimate. Fix: "the first holds in iNEXT and the second in the fit, whose lower end is the species observed (iNEXT's own is 35.6)".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Sentences checked

Held unless the last column says otherwise. `br/N` is the exported branch of that issue.

### The Verified paragraph

| sentence | source | result |
|---|---|---|
| 30 open issues; moves 22, 24, 25, 26, 27, 29 open | GitHub's open list less the three new umbrellas; the Moves table | held |
| ten bodies placed nowhere, none with a comment | the saved comment files, all empty | held |
| #193 and #194 split from #28 at move 24's gate | both bodies | held |
| `96e2553`, peek 0.11.2; moves 23 and 28 merged as #190 and #184 | git log, `DESCRIPTION`, both pull requests | held |
| every open move but 27 is claimed | branches on origin for 27, 28, 177, 65, 80 | held |
| #187: 18.0 and 20.4; 33.9 and 40.3 | run: 18.047 and 33.886; 20.387 and 40.306 | held |
| #181's means and coverages are `research/recovery.csv`'s | its rows `hundred`, `two_hundred`, `high_end` | held |
| #187's body gained two sentences on 2027-01-01, before the file was written | edit at 03:51 UTC, commit at 04:20 UTC | held |
| its two new examples hold in iNEXT | run | **false for the second** |
| 1 of 2, 12 of 15, 2 of 3, 0 of 29 uncited | #186's script rerun on each model | held |
| unmarked 1.5.2 is CRAN's latest; crate's 73 open | CRAN's database; GitHub | held |
| nothing else open in the organisation on these subjects | not searched again | not checked |
| word counts 24,282; 3,159; 3,069; 4,865; 3,221 | the research check rerun | held |

### Singles line

| sentence | source | result |
|---|---|---|
| crate's latest release is 0.29.0 and has no such schema | release list; registry and schemas at that tag | held |

### Batch 39

| sentence | source | result |
|---|---|---|
| `gof_refit` names one page; #182 lists five more | `research/bayesian_alignment.md:386`; #182 (pp. 93, 100, 379, 548, 571) | held |
| #183: BDA3 pp. 502 to 510 against `kernel_rule` | #183; `research/bayesian_alignment_overlap.md:189` | held |
| a page or quote added changes pinned counts | `n_pages`, `n_quotes` in the check | held |
| the overlap file is at the line of 3,000 words | 2,995 on main, 3,000 on br/80, which this move waits on | held |
| the script counts the line that opens a constant | the script; its output | held |
| #80's read leaves 1 of 24, a `list(` | script run on br/80: `R/recovery-richness.R:20` | held |
| 8 of the 15 hold a number, most in the four constants | output: 8, of which 7 | held |
| an anchor is a whole line, there once; `margin = 2` is twice | the check's header and its line 359; lines 92 and 146 | held |
| `R/recovery.R` sets six more, `R/utils.R` one, some with a row; no other shared file sets one | every file parsed; anchors `bar`, `bar_count`, `recovery_no_gof` | held |
| the check's header and two files' limits say such a constant asks for no row | the check, lines 73 to 76; overlap 251; br/80's richness 256 | held |
| `research/README.md` counts rows; `CLAUDE.md` says what the check asks; `research/references.md` counts the verdicts | read | held |
| #80 writes richness's file and entry | br/80 | held |
| five models once move 29 merges | `models` on main has four, br/80's entry is the fifth | held |

### Batch 40

| sentence | source | result |
|---|---|---|
| hour is the `replicate`, season the `visit`, no row for an outage, 2,520 rows left out and named | #193 | held |
| `NA` where another was counted that hour; `research/records.md` says "that season" | #193; `research/records.md`, unchanged on br/28 | held |
| `data-raw/records_fdis_compare.R` is the precedent | file exists | held |
| `wi_csv_read()` is strict and calls every file the bundle's; move 22 adds an argument | `R/records-wi.R:120`; br/27, `whose =` | held |
| batch 29 still lists both readers | its Touches and text | held |

### Batch 41

| sentence | source | result |
|---|---|---|
| three sheets; device the `site`, window the `visit`, written first | #194 | held |
| readxl optional, answered on #27 on 2027-01-01 | #27; br/27's `DESCRIPTION` | held |
| `pcr_workbook_read()` is in that move's `R/records-pcr.R` | br/27, same bytes as origin's tip | held |
| it reads each cell as its own type | `col_types = "list"`; 3,000 random date cells came back to the second, beside a text column | held |
| dates in two forms, repeats, videos outside the window | #194 | held |
| all 81 windows have some, from 2% to all | br/28's `findings.md:49` | held |
| path `R/records-pcr.R` on Touches | absent on main, made by move 22, which this move waits on; the lanes tool reads it | held |

### Rows, sections, umbrella, script and notes

| check | result |
|---|---|
| the six Moves rows and seven Order rows parse; `next`, `free`, `members`, `touches`, `lanes` | held: no move UNKNOWN, all twelve members under their move |
| umbrella check for moves 30 to 35 | nothing but the settled note on move 35 |
| #198 against the file | holds batch 39 word for word, its "why here" and three titles as they are; live body equals the saved one |
| `backlog_edits.py` over origin's file, stand-ins replaced | byte-identical to `planning/backlog.md`; a second run refuses, exit 1 |
| counts in the notes: 30 placed (19, 8, 3), 36 review findings, seven issues with a comment | held |
| `task_plan.md` line 92 says move 22 has no pull request | true when parked; `progress.md` records #195 since, so no finding |
| private text: home paths, env files and three private names searched in the diff | none found |

Not read for this share: batches 35 to 38 and umbrellas 196 and 197.
