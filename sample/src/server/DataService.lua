-- Coin Collector (the harness sample game) -- per-player profiles,
-- in memory only. The profile shape is the game's canonical state:
-- the sim's extract.lua and direct.lua both read it from here.
local DataService = {}
local profiles = {}

function DataService.create(player)
	local p = { coins = 0, collected = 0, upgrades = 0, pings = 0 }
	profiles[player] = p
	return p
end

function DataService.get(player) return profiles[player] end

function DataService.remove(player) profiles[player] = nil end

function DataService.all() return profiles end

return DataService
