#!/bin/bash
# Build the 40 kernel computations of the core property one at a time, so that at most one Lean
# process of about 5 GB runs.  (A plain `lake build` runs up to four of them at once, about 20 GB
# in total; the four chains of imports among the files prevent more.)
# Usage, from the project root:  bash tools/build_cp_sequential.sh
export PATH="$HOME/.elan/bin:$PATH"
cd "$(dirname "$0")/.." || exit 1
lake build Sq26Lean.CP.Cert Sq26Lean.CP.MarksQ || exit 1
for k in $(seq -w 1 24); do
  lake build "Sq26Lean.CP.Master$k" || exit 1
done
for k in $(seq -w 1 16); do
  lake build "Sq26Lean.CP.Rows$k" || exit 1
done
lake build Sq26Lean.CP.Main
