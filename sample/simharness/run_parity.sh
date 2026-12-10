#!/bin/sh
# sample/simharness/run_parity.sh -- parity only, via the shared core.
#   sh sample/simharness/run_parity.sh [game_root] [out_dir] [seed] [steps]
# The core resolves relative to the PACKAGE root (see run_scenarios.sh).
set -e
HERE="$(cd "$(dirname "$0")" && pwd)"
CORE="$(cd "$HERE/../.." && pwd)"
ROOT="${1:-$(cd "$HERE/.." && pwd)}"
OUT="${2:-/tmp/sample-parity}"
SEED="${3:-1210}"
STEPS="${4:-12}"
python3 "$CORE/run_battery.py" "$ROOT" "$OUT" --parity-only \
	--seed "$SEED" --steps "$STEPS"
