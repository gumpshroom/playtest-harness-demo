-- Coin Collector (the harness sample game) -- world build, input
-- wiring, and the 1s tick. Modules are required the engine way: by
-- instance path (game.ReplicatedStorage.Shared.Config) and relative
-- to the requiring module (script.Parent.DataService) -- the starter
-- shim's loader serves both.
local Players = game:GetService("Players")
local Config = require(game.ReplicatedStorage.Shared.Config)
local DataService = require(script.Parent.DataService)

local GameService = {}

local function makePart(name, x, z, sx, sz)
	local part = Instance.new("Part")
	part.Name = name
	part.CFrame = CFrame.new(x, 3, z)
	part.Size = Vector3.new(sx, 1, sz)
	return part
end

local function makePrompt(parent, name)
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = name
	prompt.Parent = parent
	return prompt
end

-- The world: three pads in a row. Prompts are children of their pads,
-- so scenario actions address them as "CoinPad/CollectPrompt" and
-- "UpgradePad/BuyPrompt" from the world root.
function GameService.buildWorld()
	local world = Instance.new("Folder")
	world.Name = "World"
	local spawn = makePart("SpawnPad", 0, 0, 8, 8)
	spawn.Parent = world
	local coin = makePart("CoinPad", 20, 0, 6, 6)
	coin.Parent = world
	makePrompt(coin, "CollectPrompt")
	local up = makePart("UpgradePad", -20, 0, 6, 6)
	up.Parent = world
	makePrompt(up, "BuyPrompt")
	return world
end

function GameService.init(remotes, world)
	Players.PlayerAdded:Connect(function(player)
		DataService.create(player)
	end)
	Players.PlayerRemoving:Connect(function(player)
		DataService.remove(player)
	end)

	local coinPad = world:FindFirstChild("CoinPad")
	coinPad:FindFirstChild("CollectPrompt").Triggered:Connect(function(player)
		local p = DataService.get(player)
		if not p then return end
		p.coins = p.coins + Config.COIN_VALUE
		p.collected = p.collected + 1
	end)

	local upPad = world:FindFirstChild("UpgradePad")
	upPad:FindFirstChild("BuyPrompt").Triggered:Connect(function(player)
		local p = DataService.get(player)
		if not p then return end
		if p.coins >= Config.UPGRADE_COST then
			p.coins = p.coins - Config.UPGRADE_COST
			p.upgrades = p.upgrades + 1
		end
	end)

	remotes:FindFirstChild("Ping").OnServerEvent:Connect(function(player)
		local p = DataService.get(player)
		if not p then return end
		p.pings = p.pings + 1
		p.coins = p.coins + Config.PING_TIP
	end)
end

-- One second of game time: every profile earns its upgrade count in
-- passive income. (Additive per profile, so iteration order cannot
-- affect the result.)
function GameService.tick(dt)
	for _, p in pairs(DataService.all()) do
		p.coins = p.coins + p.upgrades
	end
end

return GameService
