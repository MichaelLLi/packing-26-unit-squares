#!/bin/bash
# Build the whole project from its sources with a bound on the number of jobs and on memory.
#
# Lake runs its build jobs on the Lean task pool, so LEAN_NUM_THREADS bounds the number of Lean
# processes that Lake starts at once, and each of these processes inherits the same bound for its
# own threads.  With LEAN_NUM_THREADS=2 at most two Lean processes with two threads each run.
# The 40 kernel computations of the core property are built one at a time (about 5 GB each).
#
# Usage, from the project root (the Mathlib build under .lake/packages must exist; the build
# products of the project itself, .lake/build, may be absent):
#   bash tools/build_from_scratch.sh [threads]        default: 2
# The log with the wall time of every stage is build_from_scratch.log.
export PATH="$HOME/.elan/bin:$PATH"
cd "$(dirname "$0")/.." || exit 1
export LEAN_NUM_THREADS="${1:-2}"
LOG=build_from_scratch.log
echo "start $(date) threads=$LEAN_NUM_THREADS" > "$LOG"
stage() {
  local s e rc
  s=$(date +%s)
  lake build "$@" > stage.out 2>&1
  rc=$?
  e=$(date +%s)
  echo "stage [$*] exit $rc seconds $((e - s))" >> "$LOG"
  if [ $rc -ne 0 ]; then grep -n "error" stage.out | head -20 >> "$LOG"; echo "FAILED $(date)" >> "$LOG"; exit $rc; fi
}
stage SqCheck SqCli SqClass
stage Sq26Lean.Defs Sq26Lean.Framework
stage Sq26Lean.CoreLemma.Main
stage Sq26Lean.Known.Packs26
stage Sq26Lean.CP.Sound Sq26Lean.CP.Cert Sq26Lean.CP.MarksQ
for k in $(seq -w 1 24); do stage "Sq26Lean.CP.Master$k"; done
for k in $(seq -w 1 16); do stage "Sq26Lean.CP.Rows$k"; done
stage Sq26Lean.CP.Concentric
stage Sq26Lean.Framework.CoverCheck
stage Sq26Lean.Framework.Main
stage Sq26Lean.Checker.TreeInst
stage Sq26Lean.Rules.Final560
stage Sq26Lean.Final
stage Sq26Lean.LeafCheckStatement Sq26Lean.Tree.Inst
stage Sq26Lean.Main
stage
echo "DONE $(date)" >> "$LOG"
