## Outcome

The occupancy article now writes every share as a percent and shows each truth beside its
average estimate, in both results tables, the bullets, the "was it here?" paragraph and a new
first figure (open circle for the truth, filled dot for the estimate, on a 0–100% axis). The bar
is written as its bounds, worked on two truths from the table, with a sentence that the 2 is
added to and taken from the truth rather than 2% of it: the owner asked for that at the gate
after finding "within 2% of the truth" and "percentage points" both hard to read. The rule is
in `CLAUDE.md` under "One article per model" for the four model articles to come.
`records.Rmd` (two sentences) and the README example sentence follow it.

What was learned is in the code-check. Five rounds, each of rounds 2 to 5 finding a defect
inside the previous round's fix, all of one mechanism (named in round 3): a sentence names a
set in the reader's words ("the range", "every check", "these surveys", "a dot inside its
circle"), its guard tests the code's variable, and nothing maps one to the other. The answer
paragraph went through three definitions of the set it covers (the survey rule; the rule and
"the model's assumptions"; the list of three assumptions missed constant detection and the
split covariate) before it settled on the code's own: surveys fitted with a model that matches
how they were drawn, which is exactly `kind == "standard"`. The loop ended on an enumeration of
the 29 sentences, captions and labels that name that set (`review-enumeration.md`).

## Measurement

Words in the occupancy article's rendered prose (`article_count.R`: headings, paragraphs, list
items, table cells and captions, code and references dropped): 3,174 on `main`, 3,399 after the
rewrite (+7%), 3,518 after the first code-check (+11%), and 3,579 (+13%) after the owner's later changes and
rounds 6 to 8. Source lines 703 → 825. records.Rmd 836 → 849.
The issue forecast no count; the floor was set by the explained bar and by two numbers where
there had been one signed gap.

Every new guard shown red by hand with `guards_red.R`: one defect applied to the bundle per
run, 18 defects, each stopping the build at the guard it names, and the unbroken bundle passing
(rounds 1 to 5 also in `findings.md`).

Reviewer agents: eleven (a plan review and ten code-check rounds), against a working bound of
about five. Every round from 2 on found something real; all but rounds 6 and 9, which reviewed
new owner-requested text, found it inside the previous round's fix.

## After the first review

The owner then asked, from the review copy, for four changes: the farthest pair named by its row
in figure 1; an answer that opens with the question and how it was tested, then three points
(where the estimates are right, the other surveys tried, what the checks flag) naming only
surveys that were simulated; "the range tested" replaced by the conditions themselves, with the
MacKenzie and Royle (2005) citation moved to the sentence on p\*, the only part of the rule the
paper defines (it sets no site count or occupancy band, and its efficient designs reach a p\* of
85% to 95%); and figure 2 as bars of sites by how many visits found the species. Rounds 6 to 8
reviewed those commits: the rare survey misses two conditions, not one (round 6); naming it so
made "the fits where detection is too low" cover two surveys (round 7, inside round 6's fix);
and the phrase that fixed it needed a guard that its numbers name one survey (round 8, inside
round 7's). Round 8 ended on an enumeration of the 26 places the article describes the surveys
outside the conditions (`review-round8.md`).

The owner then chose to name the bar's unit: "within 2 percentage points", defined once with worked
bounds and the relative reading it is not, reversing the gate's ban on the term once the bounds
alone read awkwardly where later sections refer back. The "was it here?" paragraph was rewritten to
say what it tests. Rounds 9 and 10 reviewed that, ending on an enumeration of the three places the
article uses the term (`review-enumeration.md`).

Closed by: PR for #45
