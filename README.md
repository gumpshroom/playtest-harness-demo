# Playtest Harness — Deterministic Headless Playtesting for Roblox Games

**An automated playtesting tool for Roblox games: deterministic, headless, and agent-readable.**

Playtest Harness runs your Roblox game's *own shipped code* headless — never a reimplementation — under a seeded clock, so an AI agent or a CI job can playtest your game the same way, every time: act, read the state, decide, act again.

- **JSON actions in** — `move`, `interact`, `touch`, `remote`, `wait`, …
- **Full state JSON out** at every 1-second step, plus rendered top-down frames
- **Seeded clock / deterministic simulation** — same seed + same actions ⇒ byte-identical step files, every run
- **Parity gate** — diffs the simulator against a direct-binding twin of the same scenario

Published by **Gomulonimbus**. Current version: **v1.0**.

> This repository is the public demo: a complete sample game, its full harness configuration, and a recorded run. The harness core ships with the license — see “The boundary” below.

## Who this is for

- Roblox developers and studios who need repeatable playtest coverage without manually replaying the same scenarios
- Indie game developers building on Roblox who want automated game testing they can run headless, in CI, or driven by an AI agent
- Anyone searching for a Roblox playtesting tool, a headless Roblox game-testing setup, or deterministic gameplay simulation

## How it works

1. **Onboard your game with its own shim.** Every onboarded game carries its own engine shim; that is part of the method, and the sample in this repo shows exactly what one looks like.
2. **Drive it with JSON actions.** Scenarios send actions such as `move`, `interact`, `touch`, `remote`, and `wait`.
3. **Read state JSON at every step.** The harness emits full state JSON at every 1-second step, plus rendered top-down frames, so a human, an agent, or a CI job can inspect exactly what happened.
4. **Check the parity gate.** The simulator is diffed against a direct-binding twin of the same scenario; the parity gate reports whether they match.
5. **Re-run deterministically.** Same seed + same actions produces byte-identical step files, so a failing scenario reproduces exactly.

## What is in this repository (the demo)

- `sample/` — **Coin Collector**, a tiny complete game written as the worked example (collect pad, upgrade pad, one RemoteEvent, a 1-second income tick), together with its full harness configuration in `sample/simharness/` (simconfig, extraction, parity twin, action files, invariant assertions, scenarios) and its own engine shim in `sample/tests/`.
- `demo-output/` — a **recorded run of the harness on the sample**: the parity battery output (`battery/parity/`, `battery/a1/`, `battery/a2/` — the second runs are the determinism twins), the battery log, and a rendered frame (`frame-step0012.png`, the parity run's final step). Verdicts in the log: `PARITY VERDICT IDENTICAL`, `DETERMINISM … OK (two runs byte-identical)`, `SCENARIO A ASSERTIONS ALL OK`, `ALL SCENARIOS OK`.
- `DEMO-NOTICE.md` — the terms for this demo content.
- `docs/` — the demo landing page.

The recorded run was produced with the licensed harness v1.0 by:

```
sh sample/simharness/run_scenarios.sh sample demo-output/battery
python3 render.py demo-output/battery/parity/sim/world.json \
    demo-output/battery/parity/sim/step-0012.json demo-output/frame-step0012.png
```

Start by inspecting the sample: read `sample/`, compare the action files and invariant assertions in `sample/simharness/` with the recorded output in `demo-output/`, and check the parity and determinism verdicts in the battery log.

## The boundary — what is NOT in this repository

The harness **core** — the boot/engine (`bootcore.lua`, `sim.lua`), the deterministic JSON codec (`json.lua`), the renderer (`render.py`), the parity comparator (`compare_parity.py`), the battery runner (`run_battery.py`), the generalized starter shim and its coverage checklist, and the full documentation — **ships with the license; it is not published here.** The sample's wrappers resolve the core at the package root, so the battery does not execute from this repository alone: this demo shows the method, a complete real configuration, and a verified recorded run. The publisher's production games are likewise not in this repository — the product is the tooling, never a game.

## The license offer

- **USD 79, one-time, per studio.** A studio = one Roblox development team/group: all its members, all its games.
- 12 months of updates included; the licensed version stays licensed forever after the window.
- Your game code, configurations, and every output the harness produces are yours, unrestricted. The package itself may not be redistributed or resold.
- License key = your Stripe receipt ID; the download is delivered at an unguessable URL presented after payment.
- Support: best-effort via this repository's issue tracker, no SLA.

**Buy a license:** https://buy.stripe.com/6oU3cv1eR8cp4OD9Kb1wY00

Full terms ship in the package as `LICENSE.md`; the summary above is the whole shape of them — one price, one studio, no subscription, no royalties, no per-seat anything.

## Common questions

**How do I automate playtesting for a Roblox game?**
Playtest Harness runs your game's own shipped code headless under a seeded clock. You drive scenarios with JSON actions and read full state JSON back at every 1-second step, so playtests can be scripted, repeated, and run by an AI agent or a CI job.

**What makes this playtesting deterministic?**
The seeded clock and the JSON in / state JSON out loop: same seed + same actions ⇒ byte-identical step files, every run. The recorded run in `demo-output/` includes determinism twins demonstrating this.

**How does the parity gate work?**
The parity gate diffs the simulator against a direct-binding twin of the same scenario. The demo's recorded battery log records the verdict `PARITY VERDICT IDENTICAL` for the sample run.

**What do I get with a license that is not in this demo repo?**
The harness core listed under “The boundary” above — boot/engine, deterministic JSON codec, renderer, parity comparator, battery runner, the generalized starter shim and its coverage checklist, and the full documentation — ships with the license. This repository contains the sample game, its complete harness configuration, and the recorded run.

**How much does it cost?**
USD 79, one-time, per studio (one development team/group, all members, all its games), with 12 months of updates included. Use the buy link in the license offer above.

## Why it exists

The harness was built to run a real factory of Roblox games whose playtests are done by agents, and it is in daily production use there: multi-player scenarios, full input-surface coverage (ProximityPrompt signals, Touched/TouchEnded, RemoteEvents), an interactive step-by-step mode for agent play, and parity gates that have caught real wiring defects in shipped game code (mechanics that existed but were never connected to any input). The demo's sample is deliberately tiny; the method is the product.

---

*Playtest Harness — deterministic headless playtesting, automated game testing, and agent-readable simulation for Roblox games. Sample game + recorded run in this repo; core ships with the $79 per-studio license.*
