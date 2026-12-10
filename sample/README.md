# Coin Collector — the harness sample game

A tiny game written for this package as the worked example: one
collect pad (a ProximityPrompt granting coins), one upgrade pad
(buy passive income), one RemoteEvent, and a 1-second tick. It is
original code, deliberately small — its job is to show a complete
onboarding, not to be a game.

Layout, mirroring what the harness expects of any game:

- `src/shared/Config.lua`, `src/server/{DataService,GameService}.lua`
  — the game itself, requiring modules the engine way (instance
  paths and `script.Parent`).
- `tests/RobloxShim.lua` — the starter shim, copied **unmodified**
  from `../starter/RobloxShim.lua`. The game's only shim fact is the
  module-folder declaration in its `installShim` hook
  (`simharness/simconfig.lua`).
- `simharness/` — the game's harness configuration: `simconfig.lua`,
  `extract.lua`, `direct.lua` (the parity twin), `parity_fields.json`,
  the parity scenario + scenario A action files, its invariant
  assertions, `scenarios.json`, and thin battery wrappers.

Run it (from the package root, with Lua 5.1 available as `lua5.1`
on PATH or via `$LUA51`):

```
sh sample/simharness/run_scenarios.sh
python3 render.py /tmp/sample-battery/parity/sim/world.json \
    /tmp/sample-battery/parity/sim/step-0012.json /tmp/sample-frame.png
```

The battery proves the sim path and the direct path agree on the
canonical fields (parity), that runs are byte-identical
(determinism), and that scenario A's invariants hold. The render
command draws the final parity frame with the renderer's neutral
built-in default — this game ships no `render.json`.
