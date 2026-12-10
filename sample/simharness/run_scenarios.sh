#!/bin/sh
# sample/simharness/run_scenarios.sh -- the sample game's full battery.
#   sh sample/simharness/run_scenarios.sh [game_root] [out_dir]
# Parity + scenario A (each twice, byte-identical, with invariant
# assertions). The core resolves relative to the PACKAGE root:
# this wrapper lives at <pkg>/sample/simharness/, so the core is
# <pkg> itself -- no factory layout is assumed.
set -e
HERE="$(cd "$(dirname "$0")" && pwd)"
CORE="$(cd "$HERE/../.." && pwd)"
ROOT="${1:-$(cd "$HERE/.." && pwd)}"
OUT="${2:-/tmp/sample-battery}"
python3 "$CORE/run_battery.py" "$ROOT" "$OUT"
