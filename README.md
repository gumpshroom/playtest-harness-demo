# Playtest Harness — demo

**A deterministic, agent-readable playtest simulator for Roblox games.**
It runs your game's *own shipped code* headless — never a
reimplementation — under a seeded clock: JSON actions in
(`move`, `interact`, `touch`, `remote`, `wait`, …), full state JSON
out at every 1-second step, rendered top-down frames, and a parity
gate that diffs the simulator against a direct-binding twin of the
same scenario. Same seed + same actions ⇒ byte-identical step files,
every run. It is built so an AI agent — or a CI job — can genuinely
playtest a game: act, read the state, decide, act again.

Published by **Gomulonimbus**. Current version: **v1.0**.

## What is in this repository (the demo)

- `sample/` — **Coin Collector**, a tiny complete game written as the
  worked example (collect pad, upgrade pad, one RemoteEvent, a
  1-second income tick), together with its full harness
  configuration in `sample/simharness/` (simconfig, extraction,
  parity twin, action files, invariant assertions, scenarios) and
  its own engine shim in `sample/tests/` — every onboarded game
  carries its own shim; that is part of the method, and the sample
  shows exactly what one looks like.
- `demo-output/` — a **recorded run of the harness on the sample**:
  the parity battery output (`battery/parity/`, `battery/a1/`,
  `battery/a2/` — the second runs are the determinism twins),
  the battery log, and a rendered frame
  (the parity run's final step — the recorded frame is embedded
  in the landing page under `docs/`; regenerate it locally with the
  render command below).
  Verdicts in the log: `PARITY VERDICT IDENTICAL`,
  `DETERMINISM … OK (two runs byte-identical)`,
  `SCENARIO A ASSERTIONS ALL OK`, `ALL SCENARIOS OK`.
- `DEMO-NOTICE.md` — the terms for this demo content.

The recorded run was produced with the licensed harness v1.0 by:

```
sh sample/simharness/run_scenarios.sh sample demo-output/battery
python3 render.py demo-output/battery/parity/sim/world.json \
    demo-output/battery/parity/sim/step-0012.json demo-output/frame-step0012.png
```

## The boundary — what is NOT in this repository

The harness **core** — the boot/engine (`bootcore.lua`, `sim.lua`),
the deterministic JSON codec (`json.lua`), the renderer
(`render.py`), the parity comparator (`compare_parity.py`), the
battery runner (`run_battery.py`), the generalized starter shim and
its coverage checklist, and the full documentation — **ships with
the license; it is not published here.** The sample's wrappers
resolve the core at the package root, so the battery does not
execute from this repository alone: this demo shows the method, a
complete real configuration, and a verified recorded run. The
publisher's production games are likewise not in this repository —
the product is the tooling, never a game.

## The license offer

- **USD 79, one-time, per studio.** A studio = one Roblox
  development team/group: all its members, all its games.
- 12 months of updates included; the licensed version stays
  licensed forever after the window.
- Your game code, configurations, and every output the harness
  produces are yours, unrestricted. The package itself may not be
  redistributed or resold.
- License key = your Stripe receipt ID; the download is delivered
  at an unguessable URL presented after payment.
- Support: best-effort via this repository's issue tracker, no SLA.

**Buy a license:** https://buy.stripe.com/6oU3cv1eR8cp4OD9Kb1wY00

Full terms ship in the package as `LICENSE.md`; the summary above
is the whole shape of them — one price, one studio, no subscription,
no royalties, no per-seat anything.

## Why it exists

The harness was built to run a real factory of Roblox games whose
playtests are done by agents, and it is in daily production use
there: multi-player scenarios, full input-surface coverage
(ProximityPrompt signals, Touched/TouchEnded, RemoteEvents), an
interactive step-by-step mode for agent play, and parity gates that
have caught real wiring defects in shipped game code (mechanics
that existed but were never connected to any input). The demo's
sample is deliberately tiny; the method is the product.
