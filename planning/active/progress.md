# Progress — Backlog move 10: Before the flip (#103)

## Session 2026-11-29

- Plan-mode exploration — phases approved by user
- Created branch `103-backlog-move-10-before-the-flip-write-as` off origin/main
- Scaffolded PWF baseline from issue #103 with approved phases
- Next: start Phase 0

## Phase 0 and 1, 2026-11-29
- #8's stranded claim released, with a comment there; the member re-check of batch 13 printed nothing (rc 0).
- `--pre-public`: `.claude/visibility` reads `pre-public`, tracked; the conventions below the marker rebuilt from soul's published main (`4b00ceaf`); `check_public_render.sh --file` clean.
- The scan's patterns still find 5 lines below the marker, all soul's own convention text (a private repo's bare name in four examples, and the generic `/Users/<name>` path). They are soul's to change at the source, not here; recorded as the residue below the marker.
- Soul's floor list of private repos names one repo GitHub now reports public (made public 2026-11-29, 16:59 UTC), so `public_scan.py` refuses its list, as it should. The probes here ran on a scratch copy of the floor without that name.
- Commits: `2716551`

## Phase 2, 2026-11-29
- The text above the marker went from 52,838 to 23,361 bytes. The 93 bullets of the 14 "What peek#N added" blocks are in `research/lessons.md` under eight topic headings, each ending with its issue and date. One bullet's host name in an `ssh` example became `<host>`.
- Coverage: every removed non-blank line of `CLAUDE.md` is a line of `research/lessons.md` (with the appended provenance stripped), except the 14 block headers, the 5 reworded lines and the 9 lines of the course section, which went to private session memory.
- `check_public_render.sh --above` flags 48 lines, every one of them peek's own `#N` or name. `research_check.sh` flags `research/lessons.md` for words only (5,272), as it does four other files here.
