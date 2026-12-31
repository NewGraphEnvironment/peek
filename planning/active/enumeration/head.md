# The enumeration that ends the branch review of #56

Round 2 found six defects, each inside one of round 1's fixes, so a quiet round cannot end the
loop: an enumeration does.

## The mechanism

**A fix written from the finding's account of one case, and stated of the whole.** Round 1b
said one page of BDA3 defines another procedure under the bootstrap's name; the fix said that
is what the book has "elsewhere", and two more pages use the classical one. Round 1 said three
constants were on no cited line; the fix cited each one's first line and wrote that each "is on
a line a row cites", of constants that run over many lines. Round 1b said five designs do not
judge sample size only; the fix named what each judges from its name, and the one named for
its peak has two. Round 1b said a sentence on a circle was wider than its search; the fix
narrowed the sentence and searched one family more, and the next reader searched another. It
is the mechanism the two reads before this one named (a sentence written from another sentence
about the fact, and not from the thing it is about), met here in the fixes.

## The candidate set

`enumeration/sentences_list.py`, beside this file, lists every unit of every line the branch
adds to `research/bayesian_alignment_overlap.md`, `research/bayesian_alignment.md`,
`research/README.md`, `research/lessons.md` and `CLAUDE.md`: each sentence of prose, each
quotation, each heading and each table row, with no filter on words. `enumeration_write.py`
gives each what it rests on, and stops unless every unit has an entry and every entry is used.
What can be counted it counts, and each number of a form the check does not read (points, a
count of Monte Carlo errors, a share to two decimals) it computes from the CSV and holds to the
file's words, stopping where one does not hold. For the constants, the guard round 2 found
short, the set is taken by parsing: `enumeration/constants_anchored.R` takes every top-level
constant of the estimator's three files with the lines it runs over.

What rests on a reader of the review and not on me is said so, by round. The last column is
read from git, not typed: the earliest of the commits the rounds read at which the unit stands
in its file word for word. A unit first standing after round 2's commit was written in round
2's fixes or while this list was made, and round 3's reader was given this list and asked to
break it.

{UNITS} units.
