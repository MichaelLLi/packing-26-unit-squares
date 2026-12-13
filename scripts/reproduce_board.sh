#!/usr/bin/env bash
# Regenerate and re-check every certificate of one board with both checkers, from a clean checkout.
#
# Usage: scripts/reproduce_board.sh BOARD [--classes N] [--threads T]
#   BOARD   s565 (side 1113/200), s558 (side 279/50) or s560 (side 28/5)
#   N       process only the classes with index below N (default: all 13,755)
#   T       number of parallel processes (default 2)
#
# Requirements: g++ with C++17 (tested with GCC 13.2), the GMP library and headers, Python 3.9 or later
# (standard library only). Set CXX or PYTHON to override the defaults.
# Expected cost of a full board, from the recorded runs (single cores of a Linux cluster), in hours of summed wall
# time: the records time each single-threaded engine call and checker batch by the wall clock (docs/REPLAY.md):
#   first pipeline (engine + checker_fast)  about 37 (s565), 46 (s558), 112 (s560) hours
#   independent pipeline (engine + e1check) about 15 (s565), 15 (s558), 39 (s560) hours, one record per case
# The tracker's re-review of 11 December 2026 measured 8.7 CPU-hours for the independent pipeline on s565.
# On the Windows PC of the project one level-0 class of s565 took about 12.7 seconds in the first pipeline
# and 7.0 in the independent pipeline in the same measure (test on five classes; see STATUS.md).
set -euo pipefail
cd "$(dirname "$0")/.."
CXX="${CXX:-g++}"
PYTHON="${PYTHON:-python3}"
mkdir -p build/bin
"$CXX" -O2 -std=c++17 -o build/bin/engine exclusion/engine_v1.cpp
"$CXX" -O2 -std=c++17 -o build/bin/checker_fast exclusion/checker_fast.cpp -lgmp
"$CXX" -O2 -std=c++17 -o build/bin/e1check independent_check/e1check.cpp -lgmp
"$PYTHON" scripts/reproduce_board.py "$@"
