# Findings — research/lessons.md is past its 3,000-word line, and the lessons of the last two reads are not in it (#185)

## Issue context

**If we do this:** the lessons a branch reads at its start fit under the 3,000-word line the research check holds, and the lessons numbered below sit where the next read against the two books will find them. **If we never do:** the file is flagged at every archive, and they live only in this issue.

## Problem

- `research/lessons.md` is 3,106 prose words with #56's four lessons (2,999 before them); its line is 3,000.
- `research/lessons_results.md` is past the same line: 3,069 prose words on `main` at v0.11.2, 3,102 once #65's addition merges.
- #56's review ran four rounds and 36 findings, and what it taught was learned after the file was already over its line, so none of it was added:

1. **A correction to a review finding is written from the thing, never from the finding's account of it.** All six of round 2's findings were inside round 1's corrections, and three of round 3's inside round 2's: each had been worded from a reviewer's sentence, a search's snippet or a script's own filter.
2. **A fact with several copies is corrected at every copy.** A page for one of BDA3's patterns was corrected in a table row and left wrong in the file's limits; an issue's list gained a page while its title kept the old count.
3. **A closing list's hold on a number covers every copy of it.** Count the token in the file and require each copy to sit inside a named phrase; a hold on one substring let a second copy change unseen.
4. **A hold on a number also holds what the number is of.** A phrase that held "2.77" passed when the sentence's "at 400 detections" was changed to another size; the size now sits inside the held phrase.
5. **A superlative and a count in one sentence come from one population.** "Four of the 45 pairs, among them the pair furthest from its truth" took its count from the 45 pairs run and its superlative from the 25 the rule chose on, and stood through two rounds.
6. **An anchor added to hold a constant's line goes on a row that says something of that line**, and a constant written over several lines needs every value line anchored, counted by parsing the file.
7. **A list's "read by round N" column is not written before round N reads it**, and each sentence of an issue is run against its page before the issue is filed.

## From the read of richness (#80)

What the fifth read learned that is in neither the file nor the seven above. They are kept here for the same reason, and the file was not edited by that branch.

8. **A sentence that says one thing came before another is written from the commits and the plan of the time, not from a research file's account.** The plan of #80 said a first rule was "replaced before any fit", from `research/recovery.md`'s prose; #14's archived plan shows it was replaced after a prototype's fits.
9. **An earlier read's "outside both books" is the reach of that read's search.** #18 found nothing on counting species never seen; a search of both books' text by page found BDA3's exercise on exactly that (ch. 13, pp. 349-350). A verdict of absence is re-searched by the next read that meets the topic, and says which words were searched.
10. **A known hit tests a search only if one of the search's own words is on its page.** Of four passages the plan named to test its word families, none of the families found one (BDA3 p. 59); a family was added for it.
11. **A row of the check has one file, so a plan that names a row's anchors checks each anchor's file against the row's.** The plan put a line of the logged run's script on a row of another file, which the check cannot hold; the lines went to the pattern's own row for that script.
12. **A model that adds to code every model shares changes what the pattern's rows say.** Richness's estimate with no interval made two sentences of the pattern file untrue (every estimate held to a coverage; a missing interval only a miss), and added two choices no row held. Read the pattern's rows on the shared code a model changed, and find every copy of the pattern's count of rows.
13. **A number the check passes is not thereby held to its source.** Two of four numbers from a bundle were in the check's pool by another cell's chance, so the check held neither to the bundle; the closing list does. A file named in `csvs_own` is kept only if the finished file has a number in it and in no other pool, shown red with the file taken out.
14. **Write a research file to its line from the first draft.** The research check counts prose outside the table; the first whole draft ran 3,577 words against 3,000 and was cut to 2,968, and each cut is a sentence a reviewer then has to find gone. The table carries what the code does; the prose carries only the argument for a verdict.

15. **A sentence about what an estimate, a wrapped package or a run does is written from what defines it, not from a probe.** The review of #80 made 38 findings over four rounds, none a bug in code: each was a sentence given the reach of every survey when it was written from a few surveys, one column of a bundle, a comment, or another file's prose. What defines the thing is the package's source, the test's own assertion, the other columns of the bundle.
16. **A clause found short of its source twice is cut.** Three clauses were reworded after a first finding and found short again at the next round (a root mean square error under new words; iNEXT's interval "wholly above the truth" under a narrower condition; "and not otherwise" after a formula). Each second rewording cost a round.
17. **A row that says what the help says is written from the help's lines.** The first draft of such a sentence misread the help's condition and was caught only because the lines were read before the commit.
18. **A closing list's scripts are shown red before a reviewer reads them.** The list pinned a number to its producer and then said "held" of the words beside it: a count in words, a quantifier, a row's verdict and a sentence opening in lower case each passed when changed. A count in words needs a phrase the script holds; a row is read by its whole line; a page is credited to a read only where the words that cite it are the words of that read; a sorting a sentence counts is typed where the script can count it.
19. **A list made from the branch's diff reads the committed tree and a named base.** Regenerated before the commit it listed the old sentences; in a reviewer's clone, where the default branch's ref is the source checkout's own, it listed 505 units for 190. Pass the base's commit, and regenerate after the commit.
20. **What the tests "write out from the papers" is read from the tests' code and the references file's rows, not from the tests' header comment.** The comment gave a variance and a second form of coverage to the papers; the code has them as the wrapped package arranges them, and a test asserts as much.

## Proposed Solution

Bring the file under its line first (cut a lesson a guard now holds, or split a topic out as the earlier consolidation did), then add the numbered lessons under the reads against the two books and under articles and their review. Which lessons go is the owner's call; this issue only keeps them and the count of words.

Move 30 of `planning/backlog.md`: read batch 35 there before planning.


## From the eDNA readers (#27)

Two lessons of #27 went into `research/lessons.md` under "Readers" before this was read, so the file is now 3,215 prose words by the research check. One more is kept here:

17. **A help sentence or a message is checked on every route that reaches it.** Nearly every fault the five rounds on #27's branch found was a sentence written for one case (one species, one of the two file shapes, a CSV and not a workbook, a file with no gaps) and reached by another. List the routes first, then run each message on each.


## At the build (2027-01-01 UTC)

- `origin/main` merged: `cb34b472e0be49a2bcbf594b6f6f4a6c6519affa`. It is the "old" text the
  checks read. Both lessons files are unchanged on `main` since the park.
- #80's pull request (#199) has merged, so its archive is on `main`. #65's (#192) is open and
  reads `dirty`.
- Words by the research check: `lessons.md` 3,215, `lessons_results.md` 3,069. By topic, as the
  plan has them.
- #185's body holds the same 21 numbered entries, and no subsection of answers at the plan gate.
