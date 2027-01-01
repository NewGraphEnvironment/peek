# Review round 1b: every page against the sentence that cites it

## Checklist read

- The checklist's index: the headings of its Python and R parts and the first half of its shell
  part, not the rest. None of the language rules read bears on a diff that is citations in prose.
- `code-check.md`, `## Mechanisms`: the prose of "A guard that fails toward pass", "A fixture that
  cannot reach the failure mode", "A proxy is not the property", "Verification that reads its own
  output" and "A guard's scope, escape hatches, and remedies" in full; the opening paragraphs of
  the other nine. Table rows skipped.
- pages read: 34 of the 34 cited pages read whole (Rethinking 2, 8, 56, 58, 61, 97, 107, 161, 213,
  319, 499, 555; BDA3 33, 59, 80, 84, 89, 91, 92, 95, 96, 115, 145, 201, 202, 211, 233, 267, 270,
  301, 349, 350, 420, 450), with the neighbours a passage ran onto (BDA3 pp. 210, 212, 351;
  Rethinking pp. 554, 556).
- Citations listed: 72 of the form `<book> ch. N, p. N` and 5 quotations in
  `research/bayesian_alignment_richness.md` (77), the one page the diff adds to
  `research/bayesian_alignment.md` (`bar_point`, BDA3 ch. 10, p. 270), and the paragraph added to
  `research/references.md`. Every chapter number agrees with its page's running head, the seven
  section headings' chapter lists included, and "The pages read" lists the 34 pages cited.
- Quotations: all five are on their pages word for word (BDA3 pp. 33, 211, 350, 420; Rethinking
  p. 8), and each is used for what its passage is about. `Rscript
  data-raw/bayesian_alignment_check.R richness` in the review clone printed PASS.
- Negative claims: both books' text was dumped page by page, front matter, references and indexes
  included, and searched. "richness" and "sample coverage" have no line in either book, with no
  hit for a word broken at a line end (`rich-`, `cov-`). The sentence in "Limits of this read"
  holds.
- Search for an uncited passage (unseen, species, diversity, capture, recapture, undetected,
  population size, Turing, Chao, Thisted, how many, number of species / classes / components /
  clusters, extrapolat, truncat): nothing that would change a verdict. One passage of the same
  kind as the three the file lists (BDA3 pp. 59, 80, 233) is not cited: BDA3 pp. 227-228,
  truncated data, where the number of weighings is unknown and is given a prior. It is one more
  unknown count given a prior, so `unseen_counted` and the sentence "The other passages found are
  each of one unknown count given a prior" stand as written. Not a finding.
- Verdict against page: every row with a verdict of aligned, differs or differs by design was
  read against its page for direction. One does not hold (first finding). `sample_checks`
  (differs, on BDA3 p. 89) cites its page for what the pattern's checks mark, as the overlap
  file's row of the same name does; left as the files' convention.
- The pattern file's `bar_point` (BDA3 p. 270 has both halves: "the errors have zero mean and the
  correct interval coverage") and the sentences added to `bar` and `bar_coverage`, which cite no
  new page: hold. `research/references.md`'s paragraph: true of BDA3 pp. 349-350.

## Findings

- **[severity: bug]** `research/bayesian_alignment_richness.md:215` (`unit_is_visit`, verdict
  aligned) — the sentence "Fitting at the level where the units are drawn on their own is the
  book's principle for a cluster sample (BDA3 ch. 8, p. 211)." BDA3 p. 211 states another
  principle: "The general principle of modeling for cluster sampling is to include a parameter for
  each level of clustering." The page's example starts from independence at the lowest level
  (students within classes) and adds a parameter for the class and one for the school; it does not
  advise fitting at the level of the cluster alone. The same file gives the principle as the page
  has it twice (the quotation at lines 98-99, and row `units_not_independent`, line 214, "a
  parameter for each level of clustering ... and the estimate has one level"). A fit with a site
  as the unit still has one level, so by the file's own reading of the page it is not what the
  page asks, and the page does not support "aligned" for this row: the row's choice is a unit that
  is one visit, and its comparison is a one-level estimate at a coarser unit. The row's numbers
  are not in question; the attribution and the verdict's direction are.
  - **Rule:** code-check.md "A proxy is not the property" (the check holds the page to its
    chapter and the quotation to its words, not the meaning of the row built on the page)

- **[severity: fragile]** `research/bayesian_alignment_richness.md:75` (section "Is counting what
  was never seen in the books?") — the sentence "BDA3 sets the problem as an exercise on data of
  the kind this estimate uses, the number of species observed exactly once, twice and so on". BDA3
  p. 349 has counts of individuals: "the number of times an animal from species i is caught", and
  p. 350 "496 species observed and 3266 animals caught". This estimate does not use that kind:
  the file's own row `incidence_only` (line 223) says "how often a unit detected a species is not
  used" and names "the field's two kinds of data ... the units a species was detected in or the
  times it was detected". The exercise's data are of the second kind and the estimate's of the
  first. The table row `unseen_counted` (line 191) says only "on the number of species observed
  exactly once, twice and so on", which the page carries; the prose adds "of the kind this
  estimate uses", and the paragraph that lists how the estimate differs from the exercise (lines
  83-84) does not name this difference.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (a paraphrase that
    added a claim its source does not make)

- **[severity: fragile]** `research/bayesian_alignment_richness.md:197` (`gof_none`) — the clause
  "its own answer to this problem ends in a check of the model against the data (BDA3 ch. 13,
  p. 350)". On BDA3 p. 350 the check is part (e), "Evaluate the fit of the model to the data using
  appropriate posterior predictive checks", and the exercise ends in part (f), "Discuss the
  sensitivity of the inference in (d) to each of the model assumptions." The prose at lines 78-80
  and row `unseen_counted` have the order right (a check, then the sensitivity). The page also
  gives no answer of the book's: it sets the parts for the reader. The point the row draws from
  it, that the book's treatment includes a check of the model, is on the page; "ends in" is not.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (a paraphrase that
    added a claim its source does not make)
