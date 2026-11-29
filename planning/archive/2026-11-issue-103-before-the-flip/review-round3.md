## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of the H3s under `## Mechanisms` (table rows and evidence blocks skipped), read as far as "Zero-length, empty, and unset are three different things"; the remaining Mechanisms H3s ("The probe is broken before the world is", "Written data outlives the fix", "Serialization loses meaning silently", "One fact derived twice") by their index lines only. Other sections not read: none names a tool or shape that round 2's fixes use.
- code-check-r.md: none read. The only R change since round 1 is one identifier renamed (`records_fdis_compare.R:233-234`), and no use of the old name is left.
- code-check-shell.md: none read. No shell code in the diff.
- code-check-spatial.md: none read. No spatial code.

Index, diff and changed files read from file.

## Mechanism

**What they all assume:** each kind in the terms file is a regex written by hand, and that regex *is* the definition of "private". The scrub ran on the same patterns. The prose was then written from the scan's counts: the rule at CLAUDE.md:59-64, the counts and claims in research/public.md, and #110's done condition. So a form that no pattern names is invisible to the scrub, to the scan and to the prose all at once. A zero means "nothing these patterns match", not "nothing private". There is a second way this goes wrong. Each count copied into prose is a second copy of a fact. It stays in step only while every copy is found by searching for it, and a copy split across a line break is not found.

Every place this reaches, with what I measured. All probes are wider than the scan: case ignored and any non-alphanumeric character taken as a boundary, unless stated. They ran over the tree at HEAD and, through `public_scan.github()` with probe kinds, over the current and earlier text of all 81 issues and 29 pull requests.

- **First-user kind (round 1's fix):** only the accepted line in `R/recovery-occupancy.R`. Holds.
- **Host kind (round 2's fix):** `_` is now a boundary. But the right-hand boundary also changed: the body's pattern counted a name followed by `-`, and terms4's does not. That is finding 2. A capitalised form of either host that is not a chip name: none in the tree or in issue and PR text. A capitalised `M1`/`M4`: chip names, accepted by decision (round 2).
- **Course kind:** I tried the course's name with any separator, the book's title in any spelling, and the instructor and lab forms. The tree mentions "the course" only in generic terms (its chapter, a file named for it). Nothing names it. Issue and PR text adds nothing beyond the scan's own hit.
- **Login and home-path kind:** I tried the projects folder under `~` in any case, `$HOME`, `/home/`, the git login name, and the three Claude login names. None appears in the tree or in issue and PR text. One tree line has the config-directory form of a second login. That is finding 3.
- **Private repo, three forms:** names on the conventions repo's bare list, case ignored, after `/`, or before `::`. In the tree this finds only the uppercase program acronym, below the marker, in the conventions repo's text. The private repos on neither of the conventions repo's bare lists (about 50: proposals, project slugs, tool repos) are not counted in any bare form. None of them is in the tree or in issue and PR text; the only match is an English word, a past tense.
- **Client-slug kind:** the pattern needs exactly two lower-case words before the year, so a slug of three or more parts, or one joined with hyphens, is not counted. A probe for any `word[_-]word…[_-]20NN` token found none in the tree or in history.
- **The terms the next run is told to use** (CLAUDE.md:66-68: the private issue's body, then each comment's changes, the latest winning): rebuilt from the issue today, they give exactly terms4.json. Holds.
- **Copies of the counts in prose:** every cell of research/public.md's table matches `scan_full4.txt`. These also match: 890 commits, 210 commits with a hit (7 of them on the branch: `a2a901b`, `2716551`, `949156b`, `fb482c7`, `ff074c3`, `e1b1397`, `866e5f1`), 97 current lines in 27 items, 44 commits only on `gh-pages`, 19 binary files at `866e5f1`, 307 of 308 logs, 78 private repos, 81 issues and 29 pull requests. #110's body matches too: 27 items, 97 = 34+47+11+4+1, 27 R&D lines. One copy was not updated: finding 1.
- **The scrub's own edits from round 2:** `n_method1` has no leftover of the old name. The reworded archive line in issue-2's findings matches nothing.

## Findings

- **[severity: fragile]** research/public.md:127-128: "The totals in "What the counts say" (26 / items, 210 and 7 commits, 44 commits)". The fourth scan gives 27 items, and research/public.md:77 and #110's body both say 27. Round 2's fix updated the other commit counts in this same parenthesis, but missed "26" because it ends line 127 and "items" begins line 128. This is the copy the repo's CLAUDE.md lesson "Search siblings with line breaks folded" warns about. Change it to 27.
  - **Rule:** none

- **[severity: fragile]** The host kind in terms4.json (outside the repo; the round 2 comment on the private terms issue). Round 2 changed the right-hand boundary from `(?![A-Za-z0-9_])` to `(?![A-Za-z0-9-])`. That stops counting `_`, as intended, but it also starts treating `-` *after* a name as part of a word. The body's pattern counted that case. The reason given for keeping `-` (progress.md:53, the private comment: "would count `grep -m1`") applies only to the left-hand side, where `-` comes *before* the name. So a host name at the start of a hyphenated file, branch or session name (`<host>-…`) is now counted by neither the scan nor any scrub run with these terms. research/public.md:97-99 describes the change only as a widening.
  - Measured with the old and new patterns over `git log -p --cc` on origin's refs: no line counted by the old pattern is lost by the new one. A probe of the tree and of issue and PR text finds no such form either. So no count moved, but the guard is narrower than the one it replaced, and nothing says so.
  - Fix: restore `(?![A-Za-z0-9_])` on the right, or drop `_` from it, while keeping the left-hand `-` exclusion for `grep -m1`. Then re-run, and confirm the host counts stay at 399 / 99 / 0 / 11 / 18.
  - **Rule:** code-check.md "A guard that fails toward pass" (where a new guard replaces an old one, prove what each catches by restoring the old) ; code-check.md "A proxy is not the property"

- **[severity: fragile]** planning/archive/2026-11-issue-1-scaffold/review-round3.md:34 gives the config directory of a second Claude login, a home-relative path built from the login's name. That names one of the owner's logins. The machine-wide rules keep logins out of the repo, and CLAUDE.md's "Claude logins" section says to name no account in repo text. No kind counts this form. The login kind matches the OS user name, the absolute home prefix and the projects folder under `~`, and research/public.md:114-115 says "other `~/` paths are not" counted. So the tree's zero, and "The tree holds 5 lines, each accepted" (research/public.md:69), cannot see it, and the scrub, which ran on the same patterns, left it. This file is not in the branch's diff: the line has been there since issue 1. No issue or PR text has the form (probed). Reword the line, for example "both login profiles' project memory dirs", and consider adding `~/\.claude-` to the login kind.
  - **Rule:** code-check.md "A proxy is not the property"
