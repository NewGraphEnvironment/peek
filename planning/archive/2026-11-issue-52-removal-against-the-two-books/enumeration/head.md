# The enumeration that ends the branch review of #52

Round 2 found defects inside round 1's fixes, so a quiet round cannot end the loop: an
enumeration does.

## The mechanism

**A sentence written from another sentence about the fact, and not from the thing it is
about.** It is the mechanism #69's review named, and both of round 2's inside-a-fix findings
are it. Round 1 said the curvature at the edge "grows with the fish" and gave one survey; the
fix repeated the account and the survey and ran no other. Round 1b said "sampled more than
once" of one book's exercises; the fix said it of each book without opening the other. The
third finding was a clause changed where the finding pointed and left in its third copy.

## The candidate set

`enumeration/sentences_list.py`, beside this file, lists every unit of every line the branch
adds to `research/bayesian_alignment_removal.md`, `research/bayesian_alignment.md`,
`research/README.md` and `CLAUDE.md`: each sentence of prose, each quotation, each heading and
each table row, with no filter on words. `enumeration_write.py` gives each what it rests on,
and stops unless every unit has an entry and every entry is used. What can be counted (rows,
verdicts, which headings name which chapters, lines cited outside the table) it counts from
the files.

What rests on a reader of the review and not on me is said so: round 1's reader read each row
against the function around its line, round 1b's opened every page then cited, round 2's ran
the surveys named, round 3's ran what the code's comments say. A sentence reworded or cut says
at which round. Five sentences were tightened while this list was first made, and the entry of
each says so in those words (the script counts them).

## What round 3 did to it

Round 3 was asked to break this list, and did. Its mechanism is this one taken a generation
further: **an entry that rests on prose about the code** (a comment, a reason a function
returns, the help page, a line of `research/recovery.md`) rests on the sentence the research
file was written from, so the two agree by construction. Its reader listed the units whose
entry did (the table in `review-round3.md`) and ran or read each it could, marking one not
testable and settling one from an archive: two failed, both at an edge the file
is about. The fit reproduces the mean pass of capture only where the likelihood has a maximum
inside 0 and 1, and at two passes the goodness-of-fit row gives its reason to fits it is false
of (#98, and a second row that should change). The interval is narrower than a fish from about
15 passes (#99). It also found that the file said it fits nothing new after the fixes had put
a fit in it, that this list credited one reading to every page a row cites, that its splitter
merged two sentences that open with "peek", and that two of the five tightened sentences were
not named.

Each is fixed: pages are credited page by page, and the set is {UNITS} units.

## What round 4 did to it

Round 4 read the fixes and this list again. In the research file it found one thing, inside
round 3's fix: "every two-pass fit is told" the two-pass reason, which is so only of a fit
whose check is asked for, since `pk_diag_gof()` reads `nsim` before the model's reasons. I had
run that case myself while round 4 worked. Its name for it is this mechanism's third
generation: a sentence written from a reviewer's run that carries a setting of that run. The
rest was in this list: one string credited round 1's reader and round 3's with every row,
three of them rewritten after both; six entries still named prose about the code; and this
head said round 3's reader "ran each" and that one class was left resting on prose.

So the script now takes from git which rows stand as round 1's reader read them, and stops on
a row changed since that has no note of who tested it as it stands. The six entries name what
was run or read. What still rests on something that cannot be run is said in its entry, and is
three things: what the file takes from the papers it did not read (its Limits say so), that the
model is what its simulator draws, and that the rule was written before any result, which
rests on #12's archive.

Not in the set: the two scripts (read by rounds 1 and 2, and the runner run in three clones),
the planning notes, and the bodies of the five issues the read filed: #95, #96 and #97 (read by
rounds 1b and 2; #95 edited twice with the file), and #98 and #99 (read by round 4's reader,
who ran the code each shows; #98 edited once with the file).
