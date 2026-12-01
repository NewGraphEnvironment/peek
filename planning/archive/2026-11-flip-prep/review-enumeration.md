# The enumeration that ends the flip PR's review (2026-12-01)

Round 3 found defects inside round 2's fixes (the NEWS claim and the status line), so the loop ends on an enumeration, not a quiet round. Its mechanism: sentences described the end state the author pictured (the merge and the flip as one moment), and summaries compressed a list kept elsewhere.

**The set, by construction:** every line the branch adds outside `planning/archive/` that states peek's visibility, the site's indexing, the scrub, the marker, or a time (`git diff origin/main | grep '^+' | grep -iE 'public|private|flip|index|search engine|scrub|marker|since|token|GITHUB_PAT'`): 16 lines, each read against the facts.

| line | verdict |
|---|---|
| `.claude/visibility`: `public` | the marker this branch sets; the conventions repo's writers read it as `pre-public` until GitHub agrees |
| CLAUDE.md: "public from the flip" | time-qualified; true from step 7 |
| CLAUDE.md: the site "public and indexed", "kept out of search engines until #8's pull request that prepared the flip" | true from this merge's deploy; the first deploy (2026-11-16, gh-pages' first commit) carried both guard lines |
| CLAUDE.md: the marker "reads `public` from #8's pull request" | true from this merge (`dae526e`) |
| CLAUDE.md: what is public and the rule for it | a rule, not a state |
| NEWS: "were scrubbed of private names, with the exceptions `research/public.md` lists" | true: the exceptions are that file's accepted lines |
| dev/dev.R: "The repo was private until the flip" | past tense, true from step 7 |
| research/public.md: Verified line, status line, opening, reader row, marker line | each checked: nine of ten rows met; the steps before the flip named; the owner's decision on the readers dated |

Nothing in the set states a state that is not true at the merge, or at the flip where it says so.
