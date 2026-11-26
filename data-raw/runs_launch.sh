#!/usr/bin/env bash
# data-raw/runs_launch.sh
# ---------------------------------------------------------------------------
# Start logged runs side by side (peek#91), each in its own clone of the checkout at one
# commit, so runs that write the same files cannot race:
#   data-raw/runs_launch.sh <commit> <directory> [name ...]
# The runs are the rows of data-raw/runs_list.tsv as the commit has it: every row by default,
# or the names given. For each, <directory>/<name>/peek is the clone (named `peek`, since
# citation("peek") under pkgload reads a checkout's directory name), <directory>/<name>/run.log
# its output and <directory>/<name>/rc its exit status. <directory>/names lists the runs
# started, and <directory>/launched and <directory>/finished their UTC times. Each run gets a
# port of its own for its workers (R_PARALLEL_PORT), so two runs starting together cannot
# take one, and runs under `caffeinate -i` where the machine has it.
#
# REPO is the checkout cloned from, by default the one this is run from. The script waits for
# every run, so start it in the background; data-raw/runs_collect.sh brings the results back.
# Written for /bin/bash 3.2 as macOS ships it: no associative arrays, the list read with awk.
# ---------------------------------------------------------------------------
set -u
if [ "$#" -lt 2 ]; then
  echo "usage: data-raw/runs_launch.sh <commit> <directory> [name ...]" >&2
  exit 2
fi
REPO=${REPO:-$(git rev-parse --show-toplevel)} || exit 1
C=$(git -C "$REPO" rev-parse --verify -q "$1^{commit}") || { echo "REFUSE: $1 is not a commit of $REPO"; exit 1; }
D=$2
shift 2

echo "load: $(uptime)"
list=$(git -C "$REPO" show "$C:data-raw/runs_list.tsv") || { echo "REFUSE: $C has no data-raw/runs_list.tsv"; exit 1; }
field() {  # field <name> <column>: that run's value in the list, or exit 1 where there is no such column
  printf '%s\n' "$list" | awk -F'\t' -v n="$1" -v c="$2" '
    NR == 1 { for (i = 1; i <= NF; i++) h[$i] = i; if (!(c in h)) exit 1; next }
    $1 == n { print $(h[c]); exit }'
}
all=$(printf '%s\n' "$list" | awk -F'\t' 'NR > 1 && $1 != "" { print $1 }')
if [ "$#" -gt 0 ]; then
  for n in "$@"; do
    printf '%s\n' "$all" | grep -qxF -- "$n" || { echo "REFUSE: no run named $n in the list"; exit 1; }
  done
  names="$*"
else
  names=$(printf '%s\n' "$all" | tr '\n' ' ')
fi

mkdir -p "$D" || exit 1
D=$(cd "$D" && pwd) || exit 1
for n in $names; do
  [ ! -e "$D/$n" ] || { echo "REFUSE: $D/$n is there already: launch into a new directory"; exit 1; }
done
for n in $names; do
  mkdir -p "$D/$n" || exit 1
  git clone -q "$REPO" "$D/$n/peek" || { echo "clone failed for $n"; exit 1; }
  git -C "$D/$n/peek" checkout -q "$C" || { echo "checkout failed for $n"; exit 1; }
  [ "$(git -C "$D/$n/peek" rev-parse HEAD)" = "$C" ] || { echo "$n is not at $C"; exit 1; }
done
printf '%s\n' $names > "$D/names"
echo "$C" > "$D/commit"
date -u +%Y-%m-%dT%H:%M:%SZ > "$D/launched"

stay=""
if command -v caffeinate > /dev/null 2>&1; then stay="caffeinate -i"; fi
pids=""
port=11110
for n in $names; do
  port=$((port + 71))
  cmd=$(field "$n" command) || { echo "REFUSE: the list has no command column"; exit 1; }
  ( cd "$D/$n/peek" || exit 1
    # the command is words from the list: a script and its arguments
    # shellcheck disable=SC2086
    R_PARALLEL_PORT=$port $stay Rscript $cmd > "$D/$n/run.log" 2>&1
    echo "$?" > "$D/$n/rc" ) &
  pids="$pids $!"
  echo "started $n (port $port): Rscript $cmd"
done
for p in $pids; do wait "$p"; done
date -u +%Y-%m-%dT%H:%M:%SZ > "$D/finished"
for n in $names; do echo "$n rc=$(cat "$D/$n/rc" 2>/dev/null || echo missing)"; done
