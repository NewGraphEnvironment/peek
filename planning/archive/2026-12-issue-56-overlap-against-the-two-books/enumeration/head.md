# The enumeration that ends the branch review of #56

Round 2 found six defects, each inside one of round 1's fixes, so a quiet round cannot end the
loop: an enumeration does.

## The mechanism

**A fix written from the finding's account of one case, and stated of the whole.** Round 1b
said one page of BDA3 defines another procedure under the bootstrap's name; the fix said that
is what the book has "elsewhere", and two more pages are exercises that use the classical one. Round 1 said three
constants were on no cited line; the fix cited each one's first line and wrote that each "is on
a line a row cites", of constants that run over many lines. Round 1b said five designs do not
judge sample size only; the fix named what each judges from its name, and the one named for
its peak has two. Round 1b said a sentence on a circle was wider than its search; the fix
narrowed the sentence and searched one family more, and the next reader searched another. It
is the mechanism the two reads before this one named (a sentence written from another sentence
about the fact, and not from the thing it is about), met here in the fixes.

Round 3's reader was given this list to break, and gave the mechanism its fuller form: **a
sentence is checked against another account of the fact** (a finding, the snippet a search
prints, a reviewer's suggested wording, a script's own filter), **and a fact with several
copies is fixed only where that account points.** It broke the list in six places, and the
list as it stands is the one after those fixes: the sentence on a time that wraps, in its
third wording, was contradicted by a page its own bullet cites, and is cut, its passages kept
in #183; a superlative taken from the 25 pairs the rule chose on was written of the run's 45;
an issue's title kept a count its list had outgrown; this list's own holds read one copy of a
number written twice; entries of it credited a reader, or typed a number, wrongly; and
three of round 2's anchors sat on rows that said nothing of their lines.

## The candidate set

`enumeration/sentences_list.py`, beside this file, lists every unit of every line the branch
adds to `research/bayesian_alignment_overlap.md`, `research/bayesian_alignment.md`,
`research/README.md`, `research/lessons.md` and `CLAUDE.md`: each sentence of prose, each
quotation, each heading and each table row, with no filter on words. `enumeration_write.py`
gives each what it rests on, and stops unless every unit has an entry and every entry is used.
What can be counted it counts, and each number of a form the check does not read (points, a
count of Monte Carlo errors, a share to two decimals) it computes from the CSV and holds to the
file's words at every place the number is written (each copy must sit inside a phrase the
script names, and the file may have no other), stopping where one does not hold. For the constants, the guard round 2 found
short, the set is taken by parsing: `enumeration/constants_anchored.R` takes every top-level
constant of the estimator's three files with the lines it runs over.

What rests on a reader of the review and not on me is said so, by round. The last column is
read from git, not typed: the earliest of the commits the rounds read at which the unit stands
in its file word for word. Round 3's reader read the list at its first commit and recomputed that column for all
of its units by another route. Round 4's reader read round 3's fixes: the five units they
rewrote, the three issue bodies and this list's rebuilt holds (25 changes to the research file
made one at a time in a clone, 22 of which stopped the script). Its five findings were of the
same mechanism, one inside round 3's fix: a count of designs true at 400 detections was written
with no size. Each sentence that gives a number of the smoothing run now names the size it is
of, and the script's phrase for each holds the size with the number. A unit first standing after
round 4's commit was written in those fixes; no reader has read it as it stands, which is said
in the pull request.

{UNITS} units.
