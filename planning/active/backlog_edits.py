"""Edit planning/backlog.md in place for the pass of 2026-12-30 (#176).

Usage: python3 backlog_edits.py <path to the backlog file>

Each edit is on an anchor that must match exactly once. On any refusal nothing is written and the
exit status is 1. A second run refuses, by the new move's stand-in number.
"""
import sys

STANDIN = "#90001"

# #56 and #80: singles in order (owner, 2026-11-26) until the owner answered that they become moves (2026-12-31).
READS_AS_MOVES = True

VERIFIED = """**Verified:** 2026-12-30 against 19 open issues, no move open · **Produced by:** a read of every open
issue's body and comments. This file already placed all of them but this pass's own: #9 as a track and the
other 17 as singles, which nothing starts · probed against
`origin/main` `d5d6356` (peek 0.11.1), after moves 18 to 21 merged as pull requests #173, #172, #175
and #174 · @COUNT@ singles leave for moves: each waits on nothing outside this file, or on an answer that a
move's own gate can ask for.
#27 and #28 had their gates answered on 2026-11-27. #104 follows #27's reader. #65 waited on move 20,
merged. #47, #81 and #83 each need an answer from the owner, and each has one that costs no logged run · @READS@ · #27's premise holds: 30 sites of 4 samples and 3 PCRs, every id
unique, give an array of 30 x 120 x 360, and 30 x 4 x 3 where the ids are numbered within a site · #28's
holds: its file of weir counts has 2,520 rows dated 2021-02-21 to 02-27, of 89,280 · #47's holds: deer
photographed at 68% of sites, fitted at 72%, held 78% · #81's holds: neither help page names DNA that is
likelier in some sites' samples than in others' · the other singles stay, each for the reason it gives:
unmarked 1.5.2 is still CRAN's latest (#51); crate's issue 73, which #29 needs, is open; #4 and #5 each
have a stem to ask the owner for; #38 is a single by the owner's word (2026-11-26); #97 and #107 each wait on the owner's answer, where a yes is a
design and logged runs of its own; and #139 waits on the owner's choice among the ways its line gives, from help
text, which costs no logged run, to a term in the fit, which needs a design and logged runs · the research check flagged `research/recovery.md` (24,282 words, #65),
`research/bayesian_alignment.md` (4,838), `research/bayesian_alignment_removal.md` (3,221), both as at
earlier passes, and, for the first time, `research/lessons_results.md` (3,069, 69 over the line since move 20 added
to it): recorded here, no issue filed · no closure proposed · this pass is #176.
"""

READS_YES = "#56 and #80 leave the singles for a move each, 28 and 29, one after the other: singles in order by the owner's answer of 2026-11-26, changed by the owner's answer to this pass"
READS_NO = "#56, then #80, stay singles in order, as the owner answered on 2026-11-26"

MOVES = """| - [ ] 22 | #27 | 27: the eDNA readers (1 issue) | open | A | — | opus |
| - [ ] 23 | #47 | 28: Get started, built around what a survey missed (1 issue) | open | B | — | opus |
| - [ ] 24 | #28 | 29: the fish camera readers (1 issue) | open | A | — | opus |
| - [ ] 25 | #90001 | 30: two questions the reads left (2 issues) | open | C | — | fable |
| - [ ] 26 | #65 | 31: the recovery notes, cut to what holds (1 issue) | open | D | — | opus then sonnet |
| - [ ] 27 | #104 | 32: a digital PCR laboratory's results (1 issue) | open | A | 22 | opus |
"""

ORDER = """| 27 | #27 | the eDNA readers: #27 | 1 | the two readers' names; what a reader takes: a path, workbooks included (suggested), a path to a CSV, or a table already read | — | its other decisions were made on 2026-11-27, and batch 32 is built on its long reader |
| 28 | #47 | Get started, built around what a survey missed: #47 | 1 | how a reader gets the records table (suggested: a second file under `inst/extdata/`) | — | the first page a user opens; with the suggested answer it changes no file under `R/` |
| 29 | #28 | the fish camera readers: #28 | 1 | the three readers' names; whether xml2 joins `Suggests`; whether a reader opens a workbook, unless move 22 has answered it | — | its other decisions were made on 2026-11-27; it needs no code of batch 27 |
| 30 | #90001 | two questions the reads left: #81, #83 | 2 | #81: a sentence in two help pages (suggested), or a second statistic, measured in an issue of its own; #83: the verdict of each of two rows | — | both turn on the same two alignment files, and one run of the alignment check serves both |
| 31 | #65 | the recovery notes, cut to what holds: #65 | 1 | a file per model with `research/recovery.md` as the index (suggested), or one file cut in place | — | the longest file the research check flags, and every model's section adds to it |
| 32 | #104 | a digital PCR laboratory's results: #104 | 1 | the reader's name; how the user states the threshold for a well's call; the columns that say what a rerun was | — | built on batch 27's long reader |
"""

BATCHES = """### 27. The eDNA readers

- [ ] Carried by move 22, #27

**Touches:** a new `R/pk_records_long.R`, a new `R/pk_records_wide.R`, `R/records-columns.R`, `R/pk_history_build.R`, `NAMESPACE`, `DESCRIPTION`, `_pkgdown.yml`, `man/pk_history_build.Rd`, a new `man/pk_records_long.Rd`, a new `man/pk_records_wide.Rd`, a new `tests/testthat/test-pk_records_long.R`, a new `tests/testthat/test-pk_records_wide.R`, `tests/testthat/test-pk_history_build.R`, `data-raw/recovery_mutate.R`, `data-raw/logs/recovery_run/`, a new `data-raw/records_pcr_compare.R`, a new `data-raw/logs/records_pcr_compare/`, `research/records.md`, `research/boundary.md`, `research/public.md`, `research/dependencies.md`, `research/dependencies.csv`, `data-raw/dependencies_candidates.csv`, `data-raw/dependencies_tables.py`, `data-raw/logs/dependencies_measure/`, `research/lessons.md`, `data-raw/logs/bayesian_alignment/`, `vignettes/peek.Rmd`, `CLAUDE.md`, `NEWS.md`

#27: a long reader (one row per PCR, its columns named by argument) and a wide one (one column per
PCR), and `pk_history_build(replicate = TRUE)` numbering visits within their site and replicates within
their visit, with the labels as an attribute. The file names above are free to change. Six things to
plan for. The array's dimension names change, and tests in `tests/testthat/test-pk_history_build.R`
pick cells by label, as a user's code may, so `NEWS.md` says so. The goby survey is an Excel file, and
`DESCRIPTION` lists no package that reads one: a reader that opens it puts readxl in `Suggests`, which
is measured for `research/dependencies.md` first. The family is defined as reading files on disk, and both
readers built take a path, so one that takes a table already read changes that definition, in `CLAUDE.md`,
`_pkgdown.yml`, `R/records-columns.R` and `research/boundary.md`. The counts
#27 names are compared by a script on the published files, which are not in this repo, as
`data-raw/records_fdis_compare.R` does for electrofishing. And `vignettes/peek.Rmd` says eDNA results
have no reader yet and `research/public.md` that #27 is not built: both change. `research/lessons.md` is a word under the research
check's 3,000, so a lesson there adds no net length. If the move is more than one pull request, the long reader
goes first, since batch 32 is built on it. A new reader is listed in
`records_readers` (`R/records-columns.R`) and `R/pk_history_build.R` is in no model's recovery sources,
so no logged run.

**Gate:** the two readers' names, and what a reader takes: a path, workbooks included, with readxl in
`Suggests` (suggested), a path to a CSV the user exports from the workbook, or a table already read.

Members: #27.

### 28. Get started, built around what a survey missed

- [ ] Carried by move 23, #47

**Touches:** `vignettes/peek.Rmd`, a new `data-raw/records_start.R`, a new `inst/extdata/records_start.rds`, `R/records-columns.R`, `NAMESPACE`, `_pkgdown.yml`, `NEWS.md`

#47: the first page opens with the share of sites where the species was seen, the share fitted and the
share held, on a survey the reader can run. Its body has four ways for the reader to get the records.
There is a fifth: a file under `inst/extdata/` read in one line, as five help pages read
`records_example.rds` now. That file is too small to use here: 12 sites and 4 weeks, on which the fitted
occupancy's interval runs from 0% to 100%. A second one, drawn by a script in `data-raw/` from the facts of
occupancy's `long_weak` design (60 sites, 12 visits, occupancy 0.5, detection 0.15), adds no export, no
help topic and so no section of `_pkgdown.yml`. The design is chosen before its result is seen, never the
seed. Batches 27, 29 and 32 change what the page's last section says peek does not read. With the suggested
answer no file under `R/` changes, so there is no logged run, and `R/records-columns.R`, `NAMESPACE` and `_pkgdown.yml`
stay as they are: they are on the line above for the body's first two ways. The first, as a documented dataset, needs
a help topic and a section of `_pkgdown.yml`, and the second is a new export. Either adds a file under `R/`, which
`tests/testthat/test-recovery-bundle.R` wants named in a list: one in `R/records-columns.R` costs no logged run.

**Gate:** how a reader gets the table: a second file under `inst/extdata/` (suggested), or one of the
four ways in #47's body.

Members: #47.

### 29. The fish camera readers

- [ ] Carried by move 24, #28

**Touches:** a new `R/pk_records_dwca.R`, a new `R/pk_records_weir.R`, a new `R/pk_records_underwater.R`, `R/records-columns.R`, `NAMESPACE`, `DESCRIPTION`, `_pkgdown.yml`, a new `man/pk_records_dwca.Rd`, a new `man/pk_records_weir.Rd`, a new `man/pk_records_underwater.Rd`, a new `tests/testthat/test-pk_records_dwca.R`, a new `tests/testthat/test-pk_records_weir.R`, a new `tests/testthat/test-pk_records_underwater.R`, `data-raw/recovery_mutate.R`, `data-raw/logs/recovery_run/`, a new `data-raw/records_fish_compare.R`, a new `data-raw/logs/records_fish_compare/`, `research/records.md`, `research/boundary.md`, `research/public.md`, `research/dependencies.md`, `research/dependencies.csv`, `data-raw/dependencies_candidates.csv`, `data-raw/dependencies_tables.py`, `data-raw/logs/dependencies_measure/`, `research/lessons.md`, `data-raw/logs/bayesian_alignment/`, `vignettes/peek.Rmd`, `CLAUDE.md`, `NEWS.md`

#28: a reader of Darwin Core archives, which takes both baited-video sets, one of the weir's hourly
counts and one of the underwater camera's workbook. The file names above are free to change. Five things
to plan for. `research/records.md` says how the weir's hours fill the table and nothing of baited video
or the underwater camera, so those two are written there first. The underwater camera's data are an Excel
workbook, so batch 27's question on spreadsheets comes up here too, and whichever is built second follows
the first's answer. If that answer is a table already read, whichever is built first changes the family's definition
in the files batch 27 names, which is why `_pkgdown.yml` is on the line above. A Darwin Core archive names its columns in an XML file, and
`DESCRIPTION` has no package that reads one: the reader takes the archive's text files by their own headers, or
xml2 joins `Suggests`. The 2,520 rows dated 2021-02-21 to 02-27 are left out and named in the checks, as
#28 decides, and a test on made-up rows holds that. And `research/boundary.md` and
`research/public.md` say the readers are not built, and `vignettes/peek.Rmd` counts the sources peek reads.
Three readers may be more than one pull request holds: the plan then carries the Darwin Core reader and
files each other as its own issue. Readers are in `records_readers`, outside every model's digest, so no
logged run.

**Gate:** the three readers' names; whether xml2 joins `Suggests`; and, unless move 22 has answered it, whether a
reader opens a workbook.

Members: #28.

### 30. Two questions the reads left

- [ ] Carried by move 25, #90001

**Touches:** `research/bayesian_alignment.md`, `research/bayesian_alignment_multiscale.md`, `research/references.csv`, `research/references.md`, `data-raw/bayesian_alignment_check.R`, `data-raw/logs/bayesian_alignment/`, `R/pk_diag_gof.R`, `R/pk_fit_multiscale.R`, `man/pk_diag_gof.Rd`, `man/pk_fit_multiscale.Rd`, `NEWS.md`

#81: multi-scale's goodness-of-fit check does not see DNA that is likelier in some sites' samples than in
others': in the logged run it rejected 2% of such surveys and 4.5% of sound ones. The article says so and
the two help pages do not. #83: two rows of the pattern's file, a false detection and a run that refuses
to write a result, keep a verdict given before the passages #83 lists were found; multi-scale's file has
the first of them too. A help line moves no model's digest, so the suggested answer costs no logged run; it
does move the lines that the two alignment files and `research/references.csv` cite, so those rows are updated and the
check is run with its planted defects. `research/references.md` counts six rows as outside the books, which a
changed verdict makes stale. A new page or quote changes the counts the check pins for each file. #83 reads each
passage on its printed page before its verdict is written. The reads of #56 and #80 meet the same question, a rule
fixed before its results, so whichever is second reads the first's verdict.

**Gate:** for #81, a sentence in `?pk_diag_gof` and `?pk_fit_multiscale` (suggested), or a second statistic,
which is measured first and costs multi-scale's logged run, so it is split from this move as an issue of
its own. For #83, the verdict of each row, from the options in its body, which the plan puts to the owner with the
passages beside them.

Members: #81, #83.

### 31. The recovery notes, cut to what holds

- [ ] Carried by move 26, #65

**Touches:** `research/recovery.md`, a new `research/recovery_occupancy.md`, a new `research/recovery_multiscale.md`, a new `research/recovery_removal.md`, a new `research/recovery_overlap.md`, a new `research/recovery_richness.md`, `data-raw/recovery_tables.R`, `data-raw/recovery_mutate.R`, `data-raw/multiscale_starts.R`, `R/pk_fit_occupancy.R`, `R/pk_fit_multiscale.R`, `R/recovery.R`, `R/recovery-multiscale.R`, `tests/testthat/test-pk_fit_overlap.R`, `tests/testthat/test-recovery-bundle.R`, `tests/testthat/test-recovery-occupancy.R`, `tests/testthat/test-recovery-occupancy-hard.R`, `tests/testthat/test-recovery-multiscale.R`, `tests/testthat/test-recovery-multiscale-hard.R`, `tests/testthat/test-recovery-removal.R`, `tests/testthat/test-recovery-overlap.R`, `tests/testthat/test-recovery-overlap-hard.R`, `tests/testthat/test-recovery-richness.R`, `data-raw/logs/multiscale_samples/README.md`, `data-raw/logs/multiscale_starts/README.md`, `data-raw/logs/bayesian_alignment/`, `research/README.md`, `research/bayesian_alignment.md`, `research/bayesian_alignment_multiscale.md`, `research/bayesian_alignment_removal.md`, `research/dependencies.md`, `research/histories.md`, `research/public.md`, `research/references.md`, `research/lessons_results.md`, `CLAUDE.md`

#65: `research/recovery.md` is 24,282 words by the research check, over a line of 3,000. Counted with its tables, the
occupancy section is about 12,400 words, multi-scale's 8,000, richness's 7,600, overlap's 3,600 and
removal's 3,300, so a file per model still needs each section's run-by-run history cut to its verdict. The
new files above are the suggested answer's, beside the CSVs of the same stem, free to change. Four things
to hold. `data-raw/recovery_tables.R` writes the tables between markers in the one file, and moves with
them. `CLAUDE.md`, the notes and the two log READMEs above cite sections by heading, so each old heading is searched for across the
repo. Comments in the files above under `R/`, `tests/` and `data-raw/` name `research/recovery.md`, some of them as the
file that has the tables or the long run: those the split makes false are edited, and a comment moves no digest. `data-raw/recovery_run.R` names it in a string it prints,
which is in every model's digest, so that line is left and the index says where `split` is. And the tests no mutation row turned red, each
with its reason, stand in four sections, "Each guard shown red", which is where the mutation script sends its reader:
they become one list. Prose only, so no logged run.

**Done when:** no reason, verdict or table a reader is sent to is lost, and each file is under 3,000 words by the
research check or its header says why not.

**Gate:** a file per model, with `research/recovery.md` as the index and the shared bar (suggested), or one
file cut in place.

Members: #65.

### 32. A digital PCR laboratory's results

- [ ] Carried by move 27, #104

**Touches:** a new `R/pk_records_dpcr.R`, `R/records-columns.R`, `NAMESPACE`, a new `man/pk_records_dpcr.Rd`, a new `tests/testthat/test-pk_records_dpcr.R`, `data-raw/recovery_mutate.R`, `data-raw/logs/recovery_run/`, `research/records.md`, `research/public.md`, `research/lessons.md`, `data-raw/logs/bayesian_alignment/`, `vignettes/peek.Rmd`, `CLAUDE.md`, `NEWS.md`

#104: one row per well, with a retest or a cleaned rerun kept and marked, a field blank never a field
sample, and a well's call made from its droplet counts by a threshold the user states, the laboratory's own
call beside it. It is built on batch 27's long reader and takes
its input the same way, so it waits on move 22. The file name above is free to
change. Tested on rows made up in the export's shape; the comparison with a real season is made outside
this repo and reported as counts, as #104 says. The help says that the goodness-of-fit check cannot
simulate a rerun chosen by a first result (#38). A reader is outside every model's digest, so no logged
run.

**Gate:** the reader's name, how the user states the threshold, and the columns that say what a rerun was.

Members: #104.

"""

READS_MOVES = """| - [ ] 28 | #56 | 33: activity overlap against the two books (1 issue) | open | C | — | fable |
| - [ ] 29 | #80 | 34: richness against the two books (1 issue) | open | C | 28 | fable |
"""

READS_ORDER = """| 33 | #56 | activity overlap against the two books: #56 | 1 | — | likely | first of the two reads left, each a pull request of its own (owner, 2026-11-25), in order (owner, 2026-11-26) |
| 34 | #80 | richness against the two books: #80 | 1 | — | likely | after batch 33, one read after the other (owner, 2026-11-26) |
"""

READS_BATCHES = """### 33. Activity overlap against the two books

- [ ] Carried by move 28, #56

**Touches:** a new `research/bayesian_alignment_overlap.md`, `research/bayesian_alignment.md`, `research/README.md`, `data-raw/bayesian_alignment_check.R`, `data-raw/bayesian_alignment_check-model.R`, `research/lessons.md`, `data-raw/logs/bayesian_alignment/`, `CLAUDE.md`

#56: a row and a verdict for every choice in `pk_fit_overlap()` and `pk_sim_overlap()`, in a file of its
own, and an entry for overlap in the alignment check, which covers occupancy, multi-scale occupancy and
removal now. The check takes its numbers from five CSVs, and overlap's smoothing and interval are in two
others: the plan adds those files to the check or names each number in the entry. It starts from what the review of removal's read found, as #56 says. The check reads the two
books' PDFs, so it runs on a machine that has them. A row whose verdict is that something should change
is filed as an issue, as removal's were, and nothing under `R/` changes here. The new file stays under the
research check's 3,000 words where it can: removal's is 3,221. No gate.

Members: #56.

### 34. Richness against the two books

- [ ] Carried by move 29, #80

**Touches:** a new `research/bayesian_alignment_richness.md`, `research/bayesian_alignment.md`, `research/README.md`, `data-raw/bayesian_alignment_check.R`, `data-raw/bayesian_alignment_check-model.R`, `research/lessons.md`, `data-raw/logs/bayesian_alignment/`, `CLAUDE.md`

#80: the same read for `pk_fit_richness()` and `pk_sim_richness()`, the last of the five models. It
follows batch 33, one read after the other (owner, 2026-11-26), and starts from what that read's review
found. The check's entry, the file's length and what is done with a row that should change are as batch 33
has them. No gate.

Members: #80.

"""

# Singles that leave the list: each line starts with this text, once, and is taken out whole.
SINGLES_OUT = ["- #27: ", "- #28: ", "- #104: ", "- #47: ", "- #65: ", "- #83: ", "- #81: "]

# (anchor, replacement), each anchor exactly once.
REPLACE = [
    ("- #29: the record schema registered in crate, with a crate upgrade at its gate.\n",
     "- #29: the record schema registered in crate, with a crate upgrade at its gate; crate's own issue for it, 73, is open and its latest release (0.28.0, read 2026-12-30) has no such schema.\n"),
]


def refuse(why):
    print("REFUSE: " + why)
    sys.exit(1)


def once(text, anchor):
    n = text.count(anchor)
    if n != 1:
        refuse("%d matches, not 1, for: %s" % (n, anchor[:90].replace("\n", " ")))


def before(text, anchor, new):
    once(text, anchor)
    return text.replace(anchor, new + anchor)


def after_line(text, start, new):
    """Insert `new` below the one line that starts with `start`."""
    lines = text.splitlines(keepends=True)
    at = [i for i, line in enumerate(lines) if line.startswith(start)]
    if len(at) != 1:
        refuse("%d lines, not 1, start with: %s" % (len(at), start))
    return "".join(lines[: at[0] + 1]) + new + "".join(lines[at[0] + 1:])


def main():
    # The owner's answer on #56 and #80, taken at the go: True makes them moves 28 and 29.
    verified = VERIFIED.replace("@COUNT@", "nine" if READS_AS_MOVES else "seven")
    verified = verified.replace("@READS@", READS_YES if READS_AS_MOVES else READS_NO)
    moves, order, batches, out = MOVES, ORDER, BATCHES, list(SINGLES_OUT)
    if READS_AS_MOVES:
        moves, order, batches = moves + READS_MOVES, order + READS_ORDER, batches + READS_BATCHES
        out.append("- #56, then #80: ")
    if len(sys.argv) != 2:
        refuse("give the path to the backlog file")
    path = sys.argv[1]
    with open(path, encoding="utf-8") as f:
        text = f.read()
    if STANDIN in text or "this pass is #176" in text:
        refuse("the edits of this pass are already there")
    text = before(text, "How to use this file: `/backlog-sweep` writes it.", verified + "\n")
    text = after_line(text, "| - [x] 21 | #132 |", moves)
    text = after_line(text, "| 26 | #132 |", order)
    text = before(text, "## Singles\n", batches)
    for start in out:
        lines = text.splitlines(keepends=True)
        at = [i for i, line in enumerate(lines) if line.startswith(start)]
        if len(at) != 1:
            refuse("%d lines, not 1, start with: %s" % (len(at), start))
        del lines[at[0]]
        text = "".join(lines)
    for old, new in REPLACE:
        once(text, old)
        text = text.replace(old, new)
    with open(path, "w", encoding="utf-8") as f:
        f.write(text)
    print("EDITED: " + path)


if __name__ == "__main__":
    main()
