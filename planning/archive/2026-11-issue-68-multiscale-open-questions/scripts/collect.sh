#!/opt/homebrew/bin/bash
# Bring the side-by-side runs of peek#68 back into the checkout.
#   collect.sh <commit> <directory the runs were launched in>
# Refuses unless every run ended with status 0 at that commit. Copies each clone's bundle,
# puts the five logged runs' rows into research/ by data-raw/recovery_run-merge.R, copies the
# CSVs the three choice scripts write, and names each log by the UTC date its run started.
set -u
C=$1; D=$2; REPO=${REPO:?set REPO to the checkout the runs are collected into}
cd "$REPO" || exit 1
names=(occ ms rem ovl rich samples shared smoothing interval range)
for n in "${names[@]}"; do
  [ "$(cat "$D/$n/rc" 2>/dev/null)" = "0" ] || { echo "REFUSE: $n did not end with status 0"; exit 1; }
  [ "$(git -C "$D/$n/peek" rev-parse HEAD)" = "$C" ] || { echo "REFUSE: $n is not at $C"; exit 1; }
  grep -q "^commit $C" "$D/$n/run.log" || { echo "REFUSE: $n's log does not name $C"; exit 1; }
  grep -q "^finished " "$D/$n/run.log" || { echo "REFUSE: $n's log has no finished line"; exit 1; }
done
[ "$(git rev-parse HEAD)" = "$C" ] || { echo "REFUSE: the checkout is not at $C"; exit 1; }
# what the runs read or write must be as committed; the article and planning/ may be in progress
[ -z "$(git status --porcelain --untracked-files=no -- R DESCRIPTION NAMESPACE data-raw inst research tests)" ] \
  || { echo "REFUSE: the checkout has uncommitted changes under what the runs read or write"; exit 1; }
declare -A bundle=(
  [occ]=recovery_occupancy [ms]=recovery_multiscale [rem]=recovery_removal [ovl]=recovery_overlap
  [rich]=recovery_richness [samples]=samples_multiscale [shared]=shared_multiscale
  [smoothing]=smoothing_overlap [interval]=interval_overlap [range]=range_richness
)
declare -A logdir=(
  [occ]=recovery_run [ms]=recovery_run [rem]=recovery_run [ovl]=recovery_run [rich]=recovery_run
  [samples]=multiscale_samples [shared]=multiscale_shared [smoothing]=overlap_smoothing
  [interval]=overlap_interval [range]=richness_range
)
declare -A stem=(
  [occ]=recovery_run_occupancy [ms]=recovery_run_multiscale [rem]=recovery_run_removal
  [ovl]=recovery_run_overlap [rich]=recovery_run_richness [samples]=multiscale_samples_occupancy
  [shared]=multiscale_shared_pairs [smoothing]=overlap_smoothing_bias
  [interval]=overlap_interval_coverage [range]=richness_range_floor
)
for n in "${names[@]}"; do
  cp "$D/$n/peek/inst/vignette-data/${bundle[$n]}.rds" "inst/vignette-data/${bundle[$n]}.rds" || exit 1
  day=$(grep -m1 '^started ' "$D/$n/run.log" | awk '{print $2}' | cut -c1-10 | tr -d '-')
  [ ${#day} -eq 8 ] || { echo "REFUSE: no start date in $n's log"; exit 1; }
  to="data-raw/logs/${logdir[$n]}/${day}_i68_${stem[$n]}.txt"
  k=1
  while [ -e "$to" ]; do k=$((k + 1)); to="data-raw/logs/${logdir[$n]}/${day}_i68_$(printf '%02d' "$k")_${stem[$n]}.txt"; done
  cp "$D/$n/run.log" "$to" || exit 1
  echo "$n: bundle ${bundle[$n]}.rds, log $to"
done
M=$(mktemp -d "$D/merge.XXXXXX") || exit 1
for n in occ ms rem ovl rich; do
  mkdir -p "$M/$n" && cp "$D/$n/peek/research/"recovery*.csv "$M/$n/" || exit 1
done
Rscript data-raw/recovery_run-merge.R "$M" || { echo "REFUSE: the merge failed"; exit 1; }
cp "$D/smoothing/peek/research/recovery_smoothing.csv" research/ || exit 1
cp "$D/interval/peek/research/recovery_interval.csv" research/ || exit 1
cp "$D/range/peek/research/recovery_range.csv" "$D/range/peek/research/recovery_range_theirs.csv" research/ || exit 1
git status --short | head -60
