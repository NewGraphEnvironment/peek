## Checklist read

Diff 86991a3..HEAD (outside data-raw/logs). Derived from research/references.csv: 149 rows, 108 supports, 32 names the work, 9 supports in part; the 9 are 6 copy limits (gelman, ridout x3, hedger x2) and 3 sound (rota, chao 2014 x2). Checked references.md (140 / 9 / 108 / 32 / 9, "Nine rows, of two kinds", Chao bullet), research/public.md, NEWS.md, archive README and task_plan against these; searched tracked files (planning/archive included) for "783", "first page alone", "common for camera", "supports in part", "owed", "open, #94": no stale copy left. O'Brien anchors: the prose anchor and the reference-entry anchor are each on exactly one line of R/pk_events_group.R; man/pk_events_group.Rd carries the roxygen sentence. Both .bib files print 783--791.

## Findings

- fragile, research/references.csv:69 (row for R/pk_events_group.R, anchor "O'Brien, T. G., Kinnaird, ..."): the claim says "The @references entry (lines 30 to 32)". The reword added a line to the roxygen above it, so the entry is now at lines 31 to 33 of R/pk_events_group.R. A line number in a research row that is one off; the anchor itself still resolves, so tests do not notice. **Rule:** The check of citations holds the table, not the prose beside it (peek#68: read every file:line in prose against the code).

Everything else in the diff is consistent.
