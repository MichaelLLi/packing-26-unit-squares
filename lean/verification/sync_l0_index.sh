#!/bin/bash
# Copy for the repository (11 December 2026): the machine paths of the original are replaced by the placeholders
# <LEAN_PROJECT> and <L3_PROJECT> of final_build.sh in this folder; nothing else is changed.
# Bring the index of the exclusion facts of board L0 (agent L3) into this project (agent L1).
# L3's build_index.py writes Sq26Lean/Facts/L0ex_<k>.lean (chunks of 100 facts, never changed once
# written) and Sq26Lean/Facts/L0ex.lean (the list `Sq26.Facts.L0ex.all` and
# `Sq26.Facts.L0ex.run : ExternalRun masterBoard all`) in <L3_PROJECT>.  This script
# copies them to L0Index/ (module names L0Index.L0ex_<k>, L0Index.L0ex; the declarations keep their
# names), compiles the chunks that are new and then the index, each with tools/mk_ext.sh against
# the build of THIS project.  Usage:  bash tools/sync_l0_index.sh [parallel compiles, default 4]
cd <LEAN_PROJECT> || exit 1
SRC=<L3_PROJECT>/Sq26Lean/Facts
J=${1:-4}
mkdir -p L0Index tfacts/L0Index
# a consistent snapshot: the index first, then the chunks it names
sed 's/^import Sq26Lean\.Facts\.L0ex_/import L0Index.L0ex_/' "$SRC/L0ex.lean" > L0Index/L0ex.lean.new
chunks=$(grep -o '^import L0Index\.L0ex_[0-9]*' L0Index/L0ex.lean.new | sed 's/.*L0ex_//')
todo=""
for k in $chunks; do
  if [ ! -f "L0Index/L0ex_$k.lean" ]; then cp "$SRC/L0ex_$k.lean" "L0Index/L0ex_$k.lean" || exit 1; fi
  if [ ! -f "tfacts/L0Index/L0ex_$k.olean" ]; then todo="$todo L0Index/L0ex_$k.lean"; fi
done
mv -f L0Index/L0ex.lean.new L0Index/L0ex.lean
n=$(echo $chunks | wc -w)
echo "index of $n chunks; to compile:$todo"
if [ -n "$todo" ]; then
  echo $todo | tr ' ' '\n' | xargs -P "$J" -I{} bash tools/mk_ext.sh {} || { echo "a chunk failed"; exit 1; }
fi
bash tools/mk_ext.sh L0Index/L0ex.lean
