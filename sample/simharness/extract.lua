-- simharness/extract.lua -- read-only state extraction for the
-- sample game. Reads live profile state (DataService) and character
-- positions into plain tables for the JSON step files. Extraction
-- never mutates game state.
local Extract = {}

local function posOf(inst)
	if not inst then return nil end
	local cf = inst.CFrame
	if cf then return { x = cf.x, z = cf.z } end
	local p = inst.Position
	if p then return { x = p.X, z = p.Z } end
	return nil
end

function Extract.snapshot(Boot, players, step, t, events)
	local S = Boot.S
	local ps = {}
	for i, pl in ipairs(players) do
		local p = S.DataService.get(pl)
		if p then
			local hrp = pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
			ps[i] = {
				userId = pl.UserId, name = pl.Name, pos = posOf(hrp),
				coins = p.coins, collected = p.collected,
				upgrades = p.upgrades, pings = p.pings,
			}
		end
	end
	return { step = step, t = t, players = ps, events = events or {} }
end

-- Static world projection: every BasePart in the built world with its
-- path, class, position and size -- the renderer's ground truth.
function Extract.worldDump(Boot)
	local parts = {}
	local function walk(node, path)
		for _, ch in ipairs(node:GetChildren()) do
			local p = path .. "/" .. ch.Name
			local cf = ch.CFrame
			if cf and (ch:IsA("BasePart")) then
				local size = nil
				local ok, sz = pcall(function() return ch.Size end)
				if ok and type(sz) == "table" and sz.X then size = { x = sz.X, z = sz.Z } end
				parts[#parts + 1] = { path = p, class = rawget(ch, "_class"),
					x = cf.x, z = cf.z, size = size }
			end
			walk(ch, p)
		end
	end
	walk(Boot.world, "")
	return { parts = parts }
end

return Extract
