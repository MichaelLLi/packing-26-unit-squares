# Regenerate and re-check every certificate of one board with both checkers, from a clean checkout (Windows).
#
# Usage: powershell -ExecutionPolicy Bypass -File scripts\reproduce_board.ps1 BOARD [--classes N] [--threads T]
#   BOARD   s565 (side 1113/200), s558 (side 279/50) or s560 (side 28/5)
#   N       process only the classes with index below N (default: all 13,755)
#   T       number of parallel processes (default 2)
#
# Requirements: g++ with C++17 and GMP (tested with the MinGW-w64 GCC 13.2.0 of Strawberry Perl 5.38, which
# ships libgmp), Python 3.9 or later (standard library only). Set $env:CXX or $env:PYTHON to override.
# Expected cost: see reproduce_board.sh and STATUS.md.
$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent $PSScriptRoot
Set-Location $repo
$cxx = $env:CXX
if (-not $cxx) { if (Get-Command g++ -ErrorAction SilentlyContinue) { $cxx = 'g++' } else { $cxx = 'C:\Strawberry\c\bin\g++.exe' } }
$py = $env:PYTHON
if (-not $py) { $py = 'python' }
New-Item -ItemType Directory -Force build\bin | Out-Null
& $cxx -O2 -std=c++17 -o build\bin\engine.exe exclusion\engine_v1.cpp
if ($LASTEXITCODE) { throw 'compiling the engine failed' }
& $cxx -O2 -std=c++17 -o build\bin\checker_fast.exe exclusion\checker_fast.cpp -lgmp
if ($LASTEXITCODE) { throw 'compiling checker_fast failed' }
& $cxx -O2 -std=c++17 -o build\bin\e1check.exe independent_check\e1check.cpp -lgmp
if ($LASTEXITCODE) { throw 'compiling e1check failed' }
& $py scripts\reproduce_board.py @args
if ($LASTEXITCODE) { throw 'reproduce_board.py failed' }
