#!/bin/bash
# Compile the listed modules in order with lean.exe directly (no lake lock); oleans go to obuild2/.
# Usage: bash mk.sh Module.Name [...]
cd /d/square_packing/lean_L3 || exit 1
P=D:/square_packing/lean_L3/.lake/packages
OB=D:/square_packing/lean_L3/obuild2
export LEAN_PATH="$OB;$P/Cli/.lake/build/lib/lean;$P/batteries/.lake/build/lib/lean;$P/Qq/.lake/build/lib/lean;$P/aesop/.lake/build/lib/lean;$P/proofwidgets/.lake/build/lib/lean;$P/importGraph/.lake/build/lib/lean;$P/LeanSearchClient/.lake/build/lib/lean;$P/plausible/.lake/build/lib/lean;$P/mathlib/.lake/build/lib/lean"
LEAN="$HOME/.elan/toolchains/leanprover--lean4---v4.36.0/bin/lean.exe"
for m in "$@"; do
  f="${m//.//}.lean"; o="obuild2/${m//.//}.olean"; i="obuild2/${m//.//}.ilean"
  mkdir -p "$(dirname "$o")"
  if [ "$o" -nt "$f" ] && [ -z "$FORCE" ]; then echo "up to date: $m"; continue; fi
  s=$(date +%s)
  "$LEAN" -j 1 -DrelaxedAutoImplicit=false -DmaxSynthPendingDepth=3 -o "$o" -i "$i" "$f"
  rc=$?
  echo "== $m exit $rc ($(( $(date +%s) - s )) s)"
  if [ $rc -ne 0 ]; then rm -f "$o"; exit $rc; fi
done
