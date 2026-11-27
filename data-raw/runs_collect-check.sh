#!/usr/bin/env bash
# data-raw/runs_collect-check.sh
# ---------------------------------------------------------------------------
# Show each refusal of data-raw/runs_collect.sh red (peek#91), as bayesian_alignment_mutate.py
# and references_mutate.R do for their checks:
#   data-raw/runs_collect-check.sh
# In a scratch clone of this checkout, named `peek`, on a branch `9999-runs-check`, it commits
# this checkout's runs_launch.sh and runs_collect.sh beside a stub list of two runs (one whose
# row names a model to merge, one with a bundle and a CSV of its own) and a stub script that
# writes what a run writes in seconds. One launch, then one collect that must pass and copy
# what the list names; then each refusal planted in turn, the collect required to stop with its
# own words and to copy nothing, and the plant undone. `--logs-only` is required to copy the
# logs and nothing else. Last, the rows of this checkout's data-raw/runs_list.tsv that name a
# model are held to the five names data-raw/recovery_run-merge.R reads, and a list planted
# with one name changed is required to fail that. It ends `k of k refusals shown`, and exits 1
# unless every one was.
# ---------------------------------------------------------------------------
set -u
REPO=$(git rev-parse --show-toplevel) || exit 1
cd "$REPO" || exit 1
echo "started $(date -u +%Y-%m-%dT%H:%M:%SZ)"
echo "commit $(git rev-parse HEAD)"
S=$(mktemp -d "${TMPDIR:-/tmp}/runs_check.XXXXXX") || exit 1
trap 'rm -rf "$S"' EXIT
P="$S/peek"
gitp() { git -C "$P" -c user.name=check -c user.email=check@example.invalid "$@"; }

git clone -q "$REPO" "$P" || exit 1
gitp checkout -q -b 9999-runs-check || exit 1
cp data-raw/runs_launch.sh data-raw/runs_collect.sh "$P/data-raw/" || exit 1
printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\n' \
  name command log_dir log_stem bundle merge csv \
  occ "data-raw/runs_stub.R occ" recovery_run stub_occ recovery_occupancy occupancy "" \
  extra "data-raw/runs_stub.R extra" stub_logs stub_extra stub_extra "" stub_extra.csv \
  > "$P/data-raw/runs_list.tsv"
cat > "$P/data-raw/runs_stub.R" <<'STUB'
# a run in seconds: the three lines a log is read by, a bundle, and a CSV
name <- commandArgs(TRUE)[1]
stamp <- function() format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
cat("started", stamp(), "\n")
cat("commit", system2("git", c("rev-parse", "HEAD"), stdout = TRUE), "\n")
if (name == "occ") {
  b <- readRDS("inst/vignette-data/recovery_occupancy.rds")
  b$stub <- TRUE
  saveRDS(b, "inst/vignette-data/recovery_occupancy.rds")
} else {
  saveRDS(list(stub = TRUE), "inst/vignette-data/stub_extra.rds")
  utils::write.csv(data.frame(stub = 1), "research/stub_extra.csv", row.names = FALSE)
}
cat("finished", stamp(), "\n")
STUB
gitp add data-raw/runs_launch.sh data-raw/runs_collect.sh data-raw/runs_list.tsv data-raw/runs_stub.R || exit 1
gitp commit -q -m "stub runs" || exit 1
C=$(gitp rev-parse HEAD)
R="$S/runs"

echo
echo "== launch"
( cd "$P" && REPO="$P" bash data-raw/runs_launch.sh "$C" "$R" ) | sed 's/^load: .*/load: (read)/' || exit 1
for n in occ extra; do [ "$(cat "$R/$n/rc")" = "0" ] || { echo "the stub run $n failed:"; cat "$R/$n/run.log"; exit 1; }; done

reset() { gitp checkout -q 9999-runs-check && gitp reset -q --hard "$C" && gitp clean -qfd -- data-raw/logs inst research; }
collect() { ( cd "$P" && bash data-raw/runs_collect.sh "$@" ) 2>&1; }
day=$(date -u +%Y%m%d)
fail=0

echo
echo "== a collect that passes"
out=$(collect "$C" "$R"); rc=$?
printf '%s\n' "$out" | sed 's/^/  /'
if [ "$rc" -eq 0 ] && [ -f "$P/inst/vignette-data/stub_extra.rds" ] && [ -f "$P/research/stub_extra.csv" ] \
  && [ -f "$P/data-raw/logs/stub_logs/${day}_i9999_stub_extra.txt" ] \
  && [ -f "$P/data-raw/logs/recovery_run/${day}_i9999_stub_occ.txt" ] \
  && Rscript -e 'stopifnot(isTRUE(readRDS(commandArgs(TRUE)[1])$stub))' "$P/inst/vignette-data/recovery_occupancy.rds" > /dev/null 2>&1 \
  && printf '%s\n' "$out" | grep -q 'wrote research/recovery.csv for occupancy'; then
  echo "  passed, and copied the bundles, the CSV, both logs and the merged rows"
else
  echo "  FAILED: rc $rc, or something the list names was not copied"; fail=1
fi
reset
out=$(collect --logs-only "$C" "$R"); out=$(collect --logs-only "$C" "$R")
if [ -f "$P/data-raw/logs/stub_logs/${day}_i9999_02_stub_extra.txt" ]; then
  echo "  a second collect names its log with a sequence segment: ${day}_i9999_02_stub_extra.txt"
else
  echo "  FAILED: a second collect did not add a sequence segment"; fail=1
fi
reset

shown=0
total=0
# expect <words the refusal prints>: the collect must exit non-zero with them and copy nothing
expect() {
  total=$((total + 1))
  before=$(gitp status --porcelain --untracked-files=all)
  out=$(collect "$C" "$R"); rc=$?
  after=$(gitp status --porcelain --untracked-files=all)
  if [ "$rc" -ne 0 ] && printf '%s\n' "$out" | grep -qF -- "$1" && [ "$before" = "$after" ]; then
    shown=$((shown + 1)); echo "  shown: $out"
  else
    echo "  NOT SHOWN (rc $rc, expected \"$1\", copied: $([ "$before" = "$after" ] && echo nothing || echo something)): $out"
  fi
}

echo
echo "== each refusal, planted"
echo "1. a run whose rc is not 0"
echo 1 > "$R/extra/rc"; expect "REFUSE: extra did not end with status 0 and a finished line"; echo 0 > "$R/extra/rc"
echo "2. a clone not at the commit"
git -C "$R/extra/peek" -c user.name=check -c user.email=check@example.invalid commit -q --allow-empty -m moved
expect "REFUSE: extra's clone is not at"; git -C "$R/extra/peek" reset -q --hard "$C"
for line in commit finished started; do
  case "$line" in
    commit) echo "3. a log with no commit line"; words="REFUSE: extra's log does not name" ;;
    finished) echo "4. a log with no finished line"; words="REFUSE: extra did not end with status 0 and a finished line" ;;
    started) echo "5. a log with no started line"; words="REFUSE: extra's log has no started line" ;;
  esac
  cp "$R/extra/run.log" "$S/run.log.kept"
  grep -v "^$line " "$S/run.log.kept" > "$R/extra/run.log"
  expect "$words"; cp "$S/run.log.kept" "$R/extra/run.log"
done
echo "6. this checkout not at the commit"
gitp commit -q --allow-empty -m moved; expect "REFUSE: this checkout is not at"; reset
echo "7. uncommitted changes under what the runs read"
echo "# planted" >> "$P/tests/testthat/test-names.R"; expect "REFUSE: this checkout has uncommitted changes"; reset
echo "8. no branch to name the logs by, planted two ways: counted once, and shown only if both fire"
s0=$shown
gitp checkout -q --detach "$C"; expect "REFUSE: no branch to name the logs by (HEAD is detached)"; reset
gitp checkout -q -b no-issue-here; expect "REFUSE: no branch to name the logs by (the branch no-issue-here"
reset; gitp branch -q -D no-issue-here
total=$((total - 1))
if [ $((shown - s0)) -eq 2 ]; then shown=$((shown - 1)); else shown=$s0; fi

echo
echo "== --logs-only"
before=$(Rscript -e 'cat(tools::md5sum(commandArgs(TRUE)[1]))' "$P/inst/vignette-data/recovery_occupancy.rds")
out=$(collect --logs-only "$C" "$R"); rc=$?
after=$(Rscript -e 'cat(tools::md5sum(commandArgs(TRUE)[1]))' "$P/inst/vignette-data/recovery_occupancy.rds")
if [ "$rc" -eq 0 ] && [ "$before" = "$after" ] && [ ! -e "$P/inst/vignette-data/stub_extra.rds" ] \
  && [ ! -e "$P/research/stub_extra.csv" ] && [ -z "$(gitp status --porcelain -- research inst)" ] \
  && [ -f "$P/data-raw/logs/stub_logs/${day}_i9999_stub_extra.txt" ]; then
  echo "  copied the two logs and no bundle, CSV or merged row"
else
  echo "  FAILED: rc $rc, or something but the logs was copied"; fail=1
fi
reset
echo "  and a run that stopped: its log is kept under --logs-only, and said to be a stopped run's"
echo 1 > "$R/extra/rc"; cp "$R/extra/run.log" "$S/run.log.kept"; grep -v '^finished ' "$S/run.log.kept" > "$R/extra/run.log"
out=$(collect --logs-only "$C" "$R"); rc=$?
if [ "$rc" -eq 0 ] && printf '%s\n' "$out" | grep -q 'extra stopped (rc 1, finished line: 0)' \
  && [ -f "$P/data-raw/logs/stub_logs/${day}_i9999_stub_extra.txt" ] && [ ! -e "$P/inst/vignette-data/stub_extra.rds" ]; then
  echo "  copied the stopped run's log, and said so"
else
  echo "  FAILED: rc $rc: $out"; fail=1
fi
echo "  and with no rc at all, it still refuses"
rm "$R/extra/rc"; out=$(collect --logs-only "$C" "$R"); rc=$?
if [ "$rc" -ne 0 ] && printf '%s\n' "$out" | grep -qF "REFUSE: extra did not end with status 0 and a finished line"; then
  echo "  shown: $out"
else
  echo "  FAILED: rc $rc: $out"; fail=1
fi
echo 0 > "$R/extra/rc"; cp "$S/run.log.kept" "$R/extra/run.log"
reset

echo
echo "== the list's rows that name a model, against data-raw/recovery_run-merge.R's names"
held() {  # held <list>: exit 0 where the list's model-to-name pairs are the merge script's
  Rscript -e '
    a <- commandArgs(TRUE)
    runs <- utils::read.delim(a[1], colClasses = "character", na.strings = character(), quote = "", comment.char = "")
    runs <- runs[nzchar(runs$merge), ]
    code <- parse(a[2])
    at <- vapply(code, function(e) is.call(e) && identical(e[[1]], as.name("<-")) && identical(e[[2]], as.name("runs")) &&
                   is.call(e[[3]]) && identical(e[[3]][[1]], as.name("c")), logical(1))
    if (sum(at) != 1) stop("the merge script writes its names other than once as runs <- c(...)")
    theirs <- eval(code[[which(at)]][[3]])
    ours <- stats::setNames(runs$name, runs$merge)
    if (!identical(ours[order(names(ours))], theirs[order(names(theirs))])) {
      stop("the list pairs ", paste(names(ours), ours, sep = "=", collapse = " "),
           "; the merge script ", paste(names(theirs), theirs, sep = "=", collapse = " "))
    }' "$1" data-raw/recovery_run-merge.R 2>&1
}
if out=$(held data-raw/runs_list.tsv); then
  echo "  this checkout's list: the same five pairs"
else
  echo "  FAILED on this checkout's list: $out"; fail=1
fi
echo "9. a list with one name changed"
total=$((total + 1))
awk -F'\t' -v OFS='\t' 'NR > 1 && $1 == "ms" { $1 = "msx" } { print }' data-raw/runs_list.tsv > "$S/list.tsv"
if out=$(held "$S/list.tsv"); then
  echo "  NOT SHOWN: a list naming msx passed"
else
  shown=$((shown + 1)); echo "  shown: $(printf '%s\n' "$out" | grep -m1 'the list pairs')"
fi

echo
echo "finished $(date -u +%Y-%m-%dT%H:%M:%SZ)"
echo "$shown of $total refusals shown"
[ "$shown" -eq "$total" ] && [ "$fail" -eq 0 ]
