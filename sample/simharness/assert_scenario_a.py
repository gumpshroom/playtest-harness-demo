#!/usr/bin/env python3
"""sample/simharness/assert_scenario_a.py -- scenario A invariants.

  assert_scenario_a.py <sim_out_dir>

Scenario A: collect x4, buy upgrade 1, collect x4, buy upgrade 2,
then 18 idle steps. Expected final state, derived from Config by
hand (COIN_VALUE 5, UPGRADE_COST 20, income = upgrades per tick,
one tick per step, actions before the tick):
  coins 44, collected 8, upgrades 2, pings 0
Also requires the two upgrade transition events (0->1 and 1->2) to
appear in the step files -- the economy actually moved, not just
the totals.
"""
import json
import os
import sys

out = sys.argv[1]
with open(os.path.join(out, "step-0030.json")) as f:
    final = json.load(f)["players"][0]

expected = {"coins": 44, "collected": 8, "upgrades": 2, "pings": 0}
fails = []
for k, v in expected.items():
    if final.get(k) != v:
        fails.append(f"{k}: expected {v}, got {final.get(k)!r}")

upgrades_seen = []
for n in range(1, 31):
    with open(os.path.join(out, f"step-{n:04d}.json")) as f:
        step = json.load(f)
    for e in step.get("events", []):
        if e.get("type") == "upgrades":
            upgrades_seen.append((e.get("from"), e.get("to")))
if (0, 1) not in upgrades_seen or (1, 2) not in upgrades_seen:
    fails.append(f"upgrade transitions missing: saw {upgrades_seen}")

if fails:
    print("SCENARIO A ASSERTIONS FAILED")
    for f_ in fails:
        print("  FAIL:", f_)
    sys.exit(1)
print("SCENARIO A ASSERTIONS ALL OK (30 steps)")
