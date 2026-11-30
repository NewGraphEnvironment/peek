# The enumeration that ends #103's review (2026-11-29)

Rounds 1 to 3 each found a form of a private name that the scan's hand-written patterns could not see, round 2's and round 3's inside the fix before them (the round-3 mechanism: the scrub, the scan and the prose all rest on one set of patterns). So the loop ends on an enumeration, not a quiet round.

**The set, by construction:** every private term the scan has a kind for, written as a bare string: the 78 private repositories GitHub lists in the organisation (peek excluded), the first-user repo's name, the four host names, six forms of the course's names, and four home-path forms (the home directory's absolute prefix, the login, the projects folder under `~`, a second login's config directory under `~`). 93 terms. Each was searched over every tracked text file at the branch head (742 files, `CLAUDE.md` split at its marker), ignoring case, with any non-alphanumeric character as a boundary (no trailing boundary for a path prefix). The script and its hits are in the session's scratch directory; the terms themselves are kept in the first-user repo's issue 51.

**Every hit, classified** (terms named by kind, not by the name, as the hits are what must not be published):

| term | lines | what they are | verdict |
|---|---|---|---|
| repo | 738 | the word DNA, in prose and code | a word, on the conventions repo's list for a human reader |
| host | 383 | chip names only | not a host |
| host | 198 | chip names (Apple M1 Max and the like), and `grep -m1` in four shell lines | not a host |
| repo | 171 | the conventions repo named as the conventions' source, in the conventions repo's own text below the marker and in ours | on that list; accepted |
| repo | 55 | the word trap (camera trap) | a word, on that list |
| repo | 41 | flick named as the camera-image tool, in the boundary | on that list; accepted |
| repo | 20 | chef named as the table renderer, in the boundary | on that list; accepted |
| repo | 16 | the governance repo named in words (scrubbed since, at the owner's word) | on that list; accepted |
| login | 6 | the four test placeholders, a GitHub API path in data-raw/dependencies_measure.R, the conventions repo's text below the marker | accepted, or not a home path |
| repo | 5 | the program's acronym in the conventions repo's text below the marker | the conventions repo's text |
| repo | 4 | the conventions repo's text below the marker (one example command, three lines of prose) | the conventions repo's text |
| repo | 2 | the English verb, twice, in an archived review | not the repo |
| repo | 1 | the conventions repo's text below the marker (the same example command) | the conventions repo's text |
| repo | 1 | the conventions repo's text below the marker | the conventions repo's text |
| repo | 1 | the comment in R/recovery-occupancy.R | accepted (rides #107) |
| first_user | 1 | the same comment | accepted (rides #107) |
| course | 1 | a reviewer's generic description in this branch's round 2 file; it names no course | not the course |
| repo | 1 | research/boundary.md's ecosystem table | on that list; accepted |

No other term had a hit. Nothing sits outside an accepted class or a reading that is not the name. The three round-3 findings were fixed before this ran.

One mistake in the probe itself: its first form put a trailing boundary on the path-prefix terms, so the home prefix could not match a path; the run above has that fixed, and it finds the four placeholders the scan counts.

## Again after round 4 (2026-11-29, after the conventions and governance repos were named by role)

The same 93 terms over the 746 tracked text files at the head after round 4's fixes. The conventions repo's name has no hit outside `CLAUDE.md`'s generated text below its marker (25 lines) and the marker itself, kept as a constant in `data-raw/public_scan.py`. The governance repo's name has 11 hits, every one the English word. The scan's tree-only form at the same head finds only the accepted lines (the occupancy comment, the four test placeholders) and the generated text below the marker.

Round 4 also found sentences the rewrite had mangled, so every phrase the rewrite added ("the conventions repo", "the governance repo") was counted in the lines added since the verdict, 186 of them; the 115 with a word before them on their line were listed with that word, and each reads as English (prepositions, conjunctions, verbs naming an action on the repo), and the mangled ones round 4 named were fixed first.
