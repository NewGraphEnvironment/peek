## Checklist read

- `code-check-python.md`: read in full. Nothing in this diff is Python.
- `code-check-r.md`, `code-check-shell.md`, `code-check-spatial.md`: their indexes in the checklist, read against what this delta touches. The delta is three prose sentences, so no R, shell or spatial rule applies.
- `code-check.md`: the prose of all fourteen H3s under `## Mechanisms`, with table rows and evidence blocks skipped. The ones that bear on this delta: "One fact derived twice" (a line number or a figure is produced by the commit it was read at, so cite the commit beside it), "Written data outlives the fix" (when a derived value changes, list every artifact that quotes it), "The probe is broken before the world is" (a differential baseline is valid only against the merge base, so re-derive it when you use it), and "A guard's scope, escape hatches, and remedies" (a time qualifier means do not re-point it).
- Also applied: CLAUDE.md "A relative descriptor is meaningless without its anchor" and "Measure before you characterise" (a measurement carries the artifact it was taken from).

## What was checked

**(1) Is `4d14dbb` the commit the reference script was copied from? Yes.**
- `origin/main` on the first-parent line: `b899acc` (#14's merge, 15:09Z), then `4d14dbb` (2026-11-24T15:10:31Z), then `56ac773` (#67's merge, 21:40:00Z). `56ac773^1` is `4d14dbb`, so `main` was `4d14dbb` from 15:10Z to 21:40Z. That covers both the clone at about 19:22Z and the serial run's start at 21:33:30Z. `git merge-base 06c5ff5 origin/main` is also `4d14dbb`.
- `data-raw/recovery_mutate.R` at `4d14dbb` has 537 rows. The `mutations` list, evaluated from the file at `4d14dbb` and passed to `digest::digest(algo = "md5")`, gives `138d19df644888db936894a47dcca36d`, which is the digest `findings.md` records. The same digest comes from `06c5ff5`'s copy. `origin/main` now has 539 rows, with digest `3bfe6e468a08f852caf6059ac1a677cd`.
- The file is byte for byte the same at `b899acc` and `4d14dbb`, so either commit names the same script. `4d14dbb` is the right one to name, because it was `main`'s tip when the copy was made.
- `R/` and `tests/` are the same at `4d14dbb` and `06c5ff5`.

**(2) The three edited sentences.**
- research/recovery.md:1934–1937 reads correctly. The paragraph opens "at `06c5ff5`", so "run on the same commit" can only mean `06c5ff5`. "Before #67" holds.
- research/public.md, the "Every guard shown red" row: "`main`'s serial script as it was at `4d14dbb`" holds, and the row's other figures hold too (537, 422 of 436, 14 = 2+2+1+8+1, and the 38da9ef run turning 3 of 4 red).
- data-raw/logs/recovery_run/README.md:111 reads ambiguously. See Findings.

**(3) The mechanism: what each anchored statement in the branch's own changes is tied to.**

| place | statement | anchor named? | still true? |
|---|---|---|---|
| CLAUDE.md:139–142 | 4 workers by default; 2 h 10 min against 4 h 29 min; about 1.8 times slower | row count ("at 537 rows"), machine, and a pointer to the section that names `06c5ff5` | yes. The code's default is `min(4, cores)` |
| CLAUDE.md:242–243 | 52 minutes for both logged runs | #11's dated block | yes, unchanged from main |
| README:105 | 4 by default | none needed | yes |
| README:109–110 | workers4 log at `06c5ff5`, M4 Max | commit and machine | yes. The log header names `06c5ff5`, 4 workers, 16 cores |
| README:111–112 | serial script at `4d14dbb`, "run on the same commit and machine after it" | script commit named; the run's commit is now ambiguous | see F1 |
| README:117–119 | references run at `38da9ef` | commit | yes. The log names `38da9ef` (a merge of origin/main), 2 rows noticed |
| public.md:3 Verified | "the guard row the same day [2026-11-24], at `06c5ff5`" | date and commit | no: the row now also rests on the `38da9ef` run of 2026-11-25. See F2 |
| public.md:5 Status | three of ten not met | count | yes |
| public.md guard row | 537, 422/436, 14, `4d14dbb`, `38da9ef`, 3 of 4, `115ab9c` 536 and 420/436 | each named | yes |
| recovery.md:13 Issues | #63, whole table twice at `06c5ff5` on 2026-11-24 | commit and date (UTC start) | yes |
| recovery.md:471 | 4 by default | none needed | yes |
| recovery.md:476–477 | "a run of `main`'s serial script at one commit" | no: the bare "`main`'s" this round set out to remove | see F3 |
| recovery.md:1934–1952 | `06c5ff5`, `4d14dbb`, 537, 422/436, 2 h 10 against 4 h 29, 18 min, 112 against 251, 2.1, 1.79, 1.66 (1.19–3.06), 52 rows, 84%, 112.1 against 112.4 | commit, machine and date | yes (round 5 recomputed these; the anchors are unchanged) |
| recovery.md:1966–1968 | both rows run by id at `38da9ef` | commit | yes |
| recovery_mutate.R header | 4 by default, never more than the cores | the code | yes |

## Findings

- **[severity: claim, minor]** data-raw/logs/recovery_run/README.md:111–112 — the round-5 fix introduced an ambiguity. The sentence now reads "`…_serial.txt` is `main`'s serial script at `4d14dbb`, copied out of the tree, run on the same commit and machine after it". The nearest commit before "the same commit" is now `4d14dbb`, so a reader can take the serial run to have been made at `4d14dbb`. It was run at `06c5ff5`, which the log's own `commit` line shows, and the comparison depends on both runs sharing that commit. Before the fix, `06c5ff5` was the only commit in the sentence, so "the same commit" could not be misread.
  - Remedy: name the commit, for example "run at `06c5ff5` on the same machine after it".
  - **Rule:** CLAUDE.md "A relative descriptor is meaningless without its anchor"; code-check.md "One fact derived twice" (cite the commit beside a derived fact).

- **[severity: claim, minor]** research/public.md:3 — the Verified line dates the guard row "the same day [2026-11-24], at `06c5ff5` (#63)". Since round 4, that row also states the run at `38da9ef` (#67's two rows noticed, three of four tests turned red). That log, `20261125_i63_recovery_mutate_references.txt`, started 2026-11-25T02:09:43Z at `38da9ef`. So part of the row was last made true on a later day and at a later commit than the anchor says. This is the same mechanism as rounds 4 and 5: the row's content moved and its anchor stayed where it was.
  - Remedy: for example "and the guard row at `06c5ff5` on 2026-11-24, with #67's rows at `38da9ef` on 2026-11-25 (#63)".
  - **Rule:** code-check.md "Written data outlives the fix" (when a derived value changes, list every artifact quoting it); planning.md "The header is the provenance" (when it was last true, with a section-level date where one part is re-verified alone).

- **[severity: claim, minor]** research/recovery.md:476–477 — "at #63 a run side by side and a run of `main`'s serial script at one commit were compared row by row". This is the bare "`main`'s serial script" that round 5 flagged and that this delta fixed at line 1936, README:111 and the public.md row, but not here. Since #67, `main`'s script has 539 rows and digest `3bfe6e46…`, not the 537-row script that ran. "At one commit" also does not say which one. The sentence points to the section that now names both commits, so the harm is one hop, but the sentence is wrong as it stands.
  - Remedy: for example "a run of the serial script from `main` at `4d14dbb`, both at `06c5ff5`, were compared row by row".
  - **Rule:** CLAUDE.md "Measure before you characterise" (a measurement carries the artifact it was taken from); code-check.md "A guard's scope, escape hatches, and remedies" (terminate by enumeration: a restatement one place over keeps the defect).

Every other anchored statement in the table above names its anchor, and each still holds.
