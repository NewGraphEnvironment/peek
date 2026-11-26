#!/opt/homebrew/bin/bash
# The logged runs of peek#68, side by side, each in its own clone of the branch at one commit.
#   launch.sh <commit> <directory>
# Each run's output is <directory>/<name>/run.log and its exit status <directory>/<name>/rc.
# Each gets a port of its own for its workers, so two runs starting together cannot take one.
set -u
C=$1; D=$2; REPO=${REPO:?set REPO to the checkout the runs are collected into}
names=(occ ms rem ovl rich samples shared smoothing interval range)
declare -A cmd=(
  [occ]="data-raw/recovery_run.R occupancy" [ms]="data-raw/recovery_run.R multiscale"
  [rem]="data-raw/recovery_run.R removal" [ovl]="data-raw/recovery_run.R overlap"
  [rich]="data-raw/recovery_run.R richness" [samples]="data-raw/multiscale_samples.R"
  [shared]="data-raw/multiscale_shared.R" [smoothing]="data-raw/overlap_smoothing.R"
  [interval]="data-raw/overlap_interval.R" [range]="data-raw/richness_range.R"
)
mkdir -p "$D" || exit 1
date -u +%Y-%m-%dT%H:%M:%SZ > "$D/launched"
pids=()
port=11110
for n in "${names[@]}"; do
  mkdir -p "$D/$n" || exit 1
  git clone -q "$REPO" "$D/$n/peek" || { echo "clone failed for $n"; exit 1; }
  git -C "$D/$n/peek" checkout -q "$C" || { echo "checkout failed for $n"; exit 1; }
  [ "$(git -C "$D/$n/peek" rev-parse HEAD)" = "$C" ] || { echo "$n is not at $C"; exit 1; }
done
for n in "${names[@]}"; do
  port=$((port + 71))
  ( cd "$D/$n/peek" || exit 1
    # shellcheck disable=SC2086
    R_PARALLEL_PORT=$port caffeinate -i Rscript ${cmd[$n]} > "$D/$n/run.log" 2>&1
    echo "$?" > "$D/$n/rc" ) &
  pids+=("$!")
  echo "started $n (port $port)"
done
for p in "${pids[@]}"; do wait "$p"; done
date -u +%Y-%m-%dT%H:%M:%SZ > "$D/finished"
for n in "${names[@]}"; do echo "$n rc=$(cat "$D/$n/rc" 2>/dev/null || echo missing)"; done
