-- simharness/direct.lua -- parity path (a): the parity scenario
-- driven with hardcoded bindings (direct references to the built
-- world's prompts, direct signal fires, GameService.tick(1) as the
-- clock), with the final state read straight from DataService. Same
-- boot, same seed, same virtual clock as sim.lua -- the ONLY
-- difference is the driving interface. Writes final.json to <out>.
--
--   lua5.1 simharness/direct.lua --root <game_root> --out <dir>
--       [--seed 1210] [--t0 1700000000] [--steps 12] [--core <dir>]
-- The default core is the package root (this game's parent directory:
-- the tree this sample ships in), not a factory layout path.
local function parseArgs()
	local a = { seed = 1210, t0 = 1700000000, steps = 12 }
	local i = 1
	while arg[i] do
		local k = arg[i]
		if k == "--root" then i = i + 1 a.root = arg[i]
		elseif k == "--out" then i = i + 1 a.out = arg[i]
		elseif k == "--seed" then i = i + 1 a.seed = tonumber(arg[i])
		elseif k == "--t0" then i = i + 1 a.t0 = tonumber(arg[i])
		elseif k == "--steps" then i = i + 1 a.steps = tonumber(arg[i])
		elseif k == "--core" then i = i + 1 a.core = arg[i]
		else error("unknown arg " .. tostring(k)) end
		i = i + 1
	end
	assert(a.root and a.out, "usage: direct.lua --root <game_root> --out <dir>")
	return a
end

local A = parseArgs()
local CORE = A.core or (A.root .. "/..")
package.path = CORE .. "/?.lua;" .. A.root .. "/simharness/?.lua;" .. package.path
local Boot = require("bootcore")
local Json = require("json")

Boot.boot(A.root, A.seed, A.t0, dofile(A.root .. "/simharness/simconfig.lua"))
local S = Boot.S
local GameService = S.GameService
local DataService = S.DataService

local player, _, _, hrp = Boot.makePlayer(9001, "SimBot")
Boot.join(player)

local world = Boot.world
local collectPrompt = world:FindFirstChild("CoinPad"):FindFirstChild("CollectPrompt")
local buyPrompt = world:FindFirstChild("UpgradePad"):FindFirstChild("BuyPrompt")
local ping = Boot.remote("Ping")

-- The parity scenario, hardcoded: the same steps actions_parity.json
-- declares for the sim path (move/collect x4/buy/ping/wait x5).
for step = 1, A.steps do
	local now = A.t0 + step
	Boot.setNow(now)
	if step == 1 then
		hrp.CFrame = CFrame.new(20, 3, 0)
	elseif step >= 2 and step <= 5 then
		collectPrompt.Triggered:Fire(player)
	elseif step == 6 then
		hrp.CFrame = CFrame.new(-20, 3, 0)
		buyPrompt.Triggered:Fire(player)
	elseif step == 7 then
		ping.OnServerEvent:Fire(player)
	end
	GameService.tick(1)
end

-- Canonical final state, read directly from the live profile (no
-- extract.lua -- an independent read of the same underlying state).
local p = DataService.get(player)
local final = {
	coins = p.coins, collected = p.collected,
	upgrades = p.upgrades, pings = p.pings,
}
local f = assert(io.open(A.out .. "/final.json", "w"))
f:write(Json.encode(final))
f:close()
print("DIRECT OK steps=" .. A.steps)
os.exit(0)
