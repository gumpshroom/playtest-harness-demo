-- simharness/simconfig.lua -- coin-collector's configuration of the
-- playtest harness (the template core this sample ships beside). This
-- file is the ONLY boot/sim wiring the game owns; the engine, boot
-- core, JSON codec, renderer, comparator and battery driver are the
-- shared core. Written by following the core README's 8 onboarding
-- steps against the starter shim -- no core change was needed.
local Extract = require("extract")

return {
	-- shim: the starter shim (starter/RobloxShim.lua), copied
	-- unmodified into this game's tests/. Its install takes the
	-- game's module-folder declaration as configuration: two folders,
	-- Shared (src/shared) and Server (src/server). This installShim
	-- hook is the only game-specific shim fact.
	installShim = function(Shim, root)
		Shim.install({ root = root, folders = {
			{ key = "shared", name = "Shared", service = "ReplicatedStorage",
			  dir = "src/shared", modules = { "Config" } },
			{ key = "server", name = "Server", service = "ServerScriptService",
			  dir = "src/server", modules = { "DataService", "GameService" } },
		} })
	end,

	loadModules = function(Shim, root)
		local function req(folder, name) return Shim.require(folder[name]) end
		return {
			Config = req(Shim.folders.shared, "Config"),
			DataService = req(Shim.folders.server, "DataService"),
			GameService = req(Shim.folders.server, "GameService"),
		}
	end,

	bootWorld = function(Boot, S, Shim)
		local world = S.GameService.buildWorld()
		local remotes = Instance.new("Folder")
		remotes.Name = "SampleRemotes"
		local ping = Instance.new("RemoteEvent")
		ping.Name = "Ping"
		ping.Parent = remotes
		remotes.Parent = game:GetService("ReplicatedStorage")
		return world, remotes
	end,

	init = function(Boot, S)
		S.GameService.init(Boot.remotes, Boot.world)
	end,

	tick = function(Boot, S)
		S.GameService.tick(1)
	end,

	snapshot = function(Boot, players, step, now, events)
		return Extract.snapshot(Boot, players, step, now, events)
	end,

	worldDump = function(Boot)
		return Extract.worldDump(Boot)
	end,

	-- per-player transition events, in emission order.
	transitions = {
		{ name = "coins", field = "coins" },
		{ name = "upgrades", field = "upgrades" },
	},
}
