#!/usr/bin/env bash
# data-raw/runs_collect.sh
# ---------------------------------------------------------------------------
# Bring the runs data-raw/runs_launch.sh started back into this checkout (peek#91):
#   data-raw/runs_collect.sh [--logs-only] <commit> <directory the runs were launched in>
# The runs are those <directory>/names lists. Each of these refuses, before anything is copied:
#   a run whose rc is not 0;
#   a clone not at the commit;
#   a log with no line `commit <sha>` of that commit;
#   a log with no line starting `finished `;
#   a log with no line `started <stamp>`, the UTC time its log is dated by;
#   this checkout not at the commit;
#   uncommitted changes under R, DESCRIPTION, NAMESPACE, data-raw, inst, research or tests
#     (what the runs read or write; the article and planning/ may be in progress);
#   no branch to name the logs by: data-raw/log_name.R gives NA on a detached HEAD or a branch
#     whose name starts with no issue number.
# Then, for each run in data-raw/runs_list.tsv's order: its bundle (column `bundle`) to
# inst/vignette-data/, its log to data-raw/logs/<log_dir>/<day>_i<N>_<log_stem>.txt, with <day>
# the UTC date its run started and a sequence segment after i<N> where the name is taken
# (`<day>_<log_stem>.txt` on the default branch), and the CSVs its row lists (column `csv`)
# from its clone's research/. The runs whose row names a model (column `merge`) have their
# research/recovery*.csv put into research/ by data-raw/recovery_run-merge.R, which finds each
# under the list's name for it (its own copy of the five names, held equal to the list's by
# data-raw/runs_collect-check.sh).
# --logs-only copies the logs alone: for a run whose bundle and CSVs are not kept. It also takes
# the log of a run that stopped (an rc not 0, or no `finished` line), since a script that stops
# on what it measured, as multiscale_samples.R does on a floor it did not expect, has printed it
# first: such a log is copied and said to be a stopped run's, and every other refusal stands.
# Written for /bin/bash 3.2 as macOS ships it.
# ---------------------------------------------------------------------------
set -u
logs_only=0
if [ "${1:-}" = "--logs-only" ]; then logs_only=1; shift; fi
if [ "$#" -ne 2 ]; then
  echo "usage: data-raw/runs_collect.sh [--logs-only] <commit> <directory>" >&2
  exit 2
fi
REPO=$(git rev-parse --show-toplevel) || exit 1
cd "$REPO" || exit 1
C=$(git rev-parse --verify -q "$1^{commit}") || { echo "REFUSE: $1 is not a commit here"; exit 1; }
D=$2
[ -s "$D/names" ] || { echo "REFUSE: $D/names is missing: $D is not a directory runs_launch.sh started"; exit 1; }
names=$(cat "$D/names")

for n in $names; do
  rc=$(cat "$D/$n/rc" 2>/dev/null)
  if [ "$rc" != "0" ] || ! grep -q '^finished ' "$D/$n/run.log"; then
    [ "$logs_only" -eq 1 ] && [ -n "$rc" ] \
      || { echo "REFUSE: $n did not end with status 0 and a finished line"; exit 1; }
    echo "$n stopped (rc $rc, finished line: $(grep -c '^finished ' "$D/$n/run.log")): its log is kept as a stopped run's"
  fi
  [ "$(git -C "$D/$n/peek" rev-parse HEAD 2>/dev/null)" = "$C" ] || { echo "REFUSE: $n's clone is not at $C"; exit 1; }
  grep -qx "commit $C *" "$D/$n/run.log" || { echo "REFUSE: $n's log does not name $C"; exit 1; }
  day=$(grep -m1 '^started [0-9]\{4\}-[0-9][0-9]-[0-9][0-9]T' "$D/$n/run.log" | cut -c9-18 | tr -d '-')
  [ "${#day}" -eq 8 ] || { echo "REFUSE: $n's log has no started line to date it by"; exit 1; }
done
[ "$(git rev-parse HEAD)" = "$C" ] || { echo "REFUSE: this checkout is not at $C"; exit 1; }
[ -z "$(git status --porcelain --untracked-files=no -- R DESCRIPTION NAMESPACE data-raw inst research tests)" ] \
  || { echo "REFUSE: this checkout has uncommitted changes under what the runs read or write"; exit 1; }
# only the _i<N> segment of log_path() is taken, since its date is today and a log's is its run's;
# no backslash in the program: Rscript -e turns each pair of them into one
seg=$(Rscript -e 'source("data-raw/log_name.R"); p <- log_path("x", "y"); b <- basename(p)
  cat(if (is.na(p)) paste("NA", attr(p, "why")) else paste0("ok ", substr(b, 9, nchar(b) - 6)))')
case "$seg" in
  ok*) seg=${seg#ok } ;;
  *) echo "REFUSE: no branch to name the logs by (${seg#NA })"; exit 1 ;;
esac

list=data-raw/runs_list.tsv
field() {  # field <name> <column>: that run's value in the list
  awk -F'\t' -v n="$1" -v c="$2" '
    NR == 1 { for (i = 1; i <= NF; i++) h[$i] = i; if (!(c in h)) exit 1; next }
    $1 == n { print $(h[c]); exit }' "$list"
}
order=$(awk -F'\t' 'NR > 1 && $1 != "" { print $1 }' "$list")
M=""
for n in $order; do
  printf '%s\n' $names | grep -qxF -- "$n" || continue
  dir=$(field "$n" log_dir) && stem=$(field "$n" log_stem) || { echo "the list lacks a column"; exit 1; }
  day=$(grep -m1 '^started ' "$D/$n/run.log" | cut -c9-18 | tr -d '-')
  mkdir -p "data-raw/logs/$dir" || exit 1
  to="data-raw/logs/$dir/${day}${seg}_${stem}.txt"
  k=1
  while [ -e "$to" ]; do
    k=$((k + 1))
    to="data-raw/logs/$dir/${day}${seg}_$(printf '%02d' "$k")_${stem}.txt"
  done
  cp "$D/$n/run.log" "$to" || exit 1
  echo "$n: log $to"
  [ "$logs_only" -eq 0 ] || continue
  b=$(field "$n" bundle)
  if [ -n "$b" ]; then
    cp "$D/$n/peek/inst/vignette-data/$b.rds" "inst/vignette-data/$b.rds" || exit 1
    echo "$n: bundle inst/vignette-data/$b.rds"
  fi
  for f in $(field "$n" csv); do
    cp "$D/$n/peek/research/$f" "research/$f" || exit 1
    echo "$n: research/$f"
  done
  if [ -n "$(field "$n" merge)" ]; then
    [ -n "$M" ] || M=$(mktemp -d "$D/merge.XXXXXX") || exit 1
    mkdir -p "$M/$n" && cp "$D/$n/peek/research/"recovery*.csv "$M/$n/" || exit 1
  fi
done
if [ -n "$M" ]; then
  Rscript data-raw/recovery_run-merge.R "$M" || { echo "the merge failed: research/ may be part written"; exit 1; }
fi
git status --short
