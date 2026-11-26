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

`planning/active/enumeration/sentences_list.py` lists every unit of every line the branch
adds to `research/bayesian_alignment_removal.md`, `research/bayesian_alignment.md`,
`research/README.md` and `CLAUDE.md`: each sentence of prose, each quotation, each heading and
each table row, with no filter on words. `enumeration_write.py` gives each what it rests on,
and stops unless every unit has an entry and every entry is used. What can be counted (rows,
verdicts, which headings name which chapters, lines cited outside the table) it counts from
the files.

What rests on a reader of the review and not on me is said so: round 1's reader read each row
against the function around its line, round 1b's opened every page then cited, round 2's ran
the surveys named. A sentence reworded or cut says at which round. Five sentences were
tightened while this list was made, each named below; nothing else in it failed to hold.

Not in the set: the two scripts (read by rounds 1 and 2, and the runner run in three clones),
the planning notes, and the bodies of #95, #96 and #97 (read by rounds 1b and 2; #95 edited
twice with the file).
