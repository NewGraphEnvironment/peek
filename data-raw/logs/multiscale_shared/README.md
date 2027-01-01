# Sites that share water

Logs of what `pk_fit_multiscale()` estimates where a survey's sites are not independent: sites
in pairs on one stream, whose states go together or whose water carries DNA from the upper
site into the lower site's samples.

- **What produced these.** `data-raw/multiscale_shared.R` builds each kind of survey as a
  recovery design (40 pairs of sites, 5 samples a site, 3 replicates of each, occupancy 0.5,
  DNA in 0.6 of samples, detection in a replicate 0.6) and runs it through the package's
  harness, `recovery_run()`, 10,000 surveys a kind. It prints a line a kind: the correlation
  between the two states of a pair, the share of theta carried downstream, the bias and
  coverage of the three estimates and of the two unseen states, the share of sites with a
  positive that did not hold the species, and whether the survey meets what a standard design
  is held to, with its margin. From `_02_` it also prints, for each kind, what was drawn: the
  correlation between a pair's states, and the share of samples that held DNA at each of six
  classes of site (an upper site with the species and without; a lower site by its own state
  and the upper's). It stops unless those are what the kind names. It writes the same table to
  `inst/vignette-data/shared_multiscale.rds`, which the model's article reads.
- **The questions it answers.** How far the coverage of an interval falls as the two sites of
  a pair come to share a state, whether the estimates move, and what DNA carried downstream
  does to them (peek#50).
- **The filename.** `yyyymmdd_i<N>_multiscale_shared_pairs.txt`: the UTC date the run started,
  the issue of the branch it was made on, the script, and what its surveys are made of.
- **Why they are kept.** Each is the contemporaneous record of a measurement: the commit it
  ran at, the machine, and every number `research/recovery_multiscale_rule.md` states from it. They are
  evidence, not leftovers.

Naming: `yyyymmdd_noun_verb-detail_target.ext`, with `i<N>` after the date on a feature
branch, from 2026-11-25, the first file here.

`20261125_i68_multiscale_shared_pairs.txt` is the first run, on peek#68's branch at `867fa09`
on the Apple M4 Max. `_02_` is the script at `f619971`, once it held what it drew at every
class of site and not at one: every number the first run printed came back as it was, with
the shares of samples that held DNA at each class beside them.

`20261127_i92_multiscale_shared_pairs.txt` is the script at peek#92's `962c446` on the Apple M4
Max, on three designs (`balanced`, and `fewer` and `rarer`, named at peek#92's gate before
their run), eight kinds each: `balanced`'s eight came back with every number as `_02_` printed
them, and every design's control met the bars.
