-- starter/RobloxShim.lua -- the STARTER engine-semantics shim for the
-- playtest harness. Copy this file into your game's tests/ (or tools/)
-- directory and configure Shim.install from your simconfig.lua (see
-- starter/SHIM.md for the per-member contract and the coverage
-- checklist; the bundled sample game is the worked example).
--
-- What a shim is: the harness runs your SHIPPED game code headless
-- under stock Lua 5.1. The shim models the slice of the Roblox engine
-- your code touches -- the instance tree, signals, value types,
-- services, and instance-path require -- so the game cannot tell it is
-- not in the engine. It is deliberately a starting point: it covers
-- the surface the harness core itself requires plus the common engine
-- semantics factory-style games use, and SHIM.md lists what it does
-- NOT model so you can extend exactly where your game needs more.
--
-- Game specifics do NOT live here. Which modules your game has is
-- declared in the install call (opts.folders), never edited into this
-- file -- the same starter serves every game unchanged.
local Shim = {}

-- ---------- value types ----------
local Vector3 = {}
Vector3.__index = Vector3
function Vector3.new(x, y, z) return setmetatable({ X = x or 0, Y = y or 0, Z = z or 0 }, Vector3) end
local CFrame = {}
CFrame.__index = CFrame
function CFrame.new(x, y, z) return setmetatable({ x = x or 0, y = y or 0, z = z or 0, yaw = 0 }, CFrame) end
function CFrame.Angles(rx, ry, rz)
	local cf = CFrame.new(0, 0, 0) cf.yaw = ry or 0 cf.pitch = rx or 0 return cf
end
function CFrame.__mul(a, b)
	local c = math.cos(a.yaw or 0) local s = math.sin(a.yaw or 0)
	local out = CFrame.new(a.x + b.x * c + b.z * s, a.y + b.y, a.z - b.x * s + b.z * c)
	out.yaw = (a.yaw or 0) + (b.yaw or 0)
	return out
end
local Color3 = {}
function Color3.new(r, g, b) return { r = r, g = g, b = b } end
function Color3.fromRGB(r, g, b) return { r = r / 255, g = g / 255, b = b / 255 } end
function Color3.fromHex(h) return { r = tonumber(string.sub(h, 2, 3), 16) / 255, g = tonumber(string.sub(h, 4, 5), 16) / 255, b = tonumber(string.sub(h, 6, 7), 16) / 255 } end
local function UDim2new(a, b, c, d) return { a = a, b = b, c = c, d = d } end
local function UDimnew(a, b) return { a = a, b = b } end
local NumberRange = {}
function NumberRange.new(min, max) return { Min = min or 0, Max = max or min or 0 } end
local NumberSequence = {}
function NumberSequence.new(v) return { _value = v or 0, Keypoints = { { Time = 0, Value = v or 0 }, { Time = 1, Value = v or 0 } } } end
local ColorSequence = {}
function ColorSequence.new(c) return { _color = c, Keypoints = { { Time = 0, Color = c }, { Time = 1, Color = c } } } end

-- Enum: auto-vivifying sentinel tables (identity-compared within a run).
local Enum = setmetatable({}, { __index = function(t, k)
	local fam = setmetatable({}, { __index = function(ft, key)
		local v = { enumFamily = k, enumKey = key } rawset(ft, key, v) return v
	end })
	rawset(t, k, fam) return fam
end })

-- ---------- signals ----------
local Signal = {}
Signal.__index = Signal
local function newSignal() return setmetatable({ handlers = {} }, Signal) end
function Signal:Connect(fn) self.handlers[#self.handlers + 1] = fn return { Disconnect = function() end } end
function Signal:Fire(...)
	for _, fn in ipairs(self.handlers) do fn(...) end
end

-- ---------- instances ----------
-- Properties the real engine refuses to write from a normal script
-- context; writing one errors with the engine's capability message.
local CAPABILITY_GATED = { MeshId = "NotAccessible", TextureID = "NotAccessible", TextureId = "NotAccessible", MeshContent = "NotAccessible", TextureContent = "NotAccessible", CollisionFidelity = "PluginOrOpenCloud" }
local GATED = CAPABILITY_GATED
local InstanceMT = {}
local Methods = {}

local function isInstance(v) return type(v) == "table" and rawget(v, "_isInstance") == true end

-- Signal properties auto-vivify on first read. The first six are the
-- ones the harness engine itself fires (sim.lua's verbs + bootcore's
-- join/leave); the rest are common game surface.
local SIGNAL_PROPS = { Touched = true, TouchEnded = true, Triggered = true,
	PromptButtonHoldBegan = true, PromptButtonHoldEnded = true,
	OnServerEvent = true, OnClientEvent = true, Activated = true,
	CharacterAdded = true, PlayerAdded = true, PlayerRemoving = true }

function InstanceMT.__index(t, k)
	local raw = rawget(t, "_props")
	if raw and raw[k] ~= nil then return raw[k] end
	if Methods[k] then return Methods[k] end
	if k == "Parent" then return rawget(t, "_parent") end
	if k == "Position" then
		local cf = raw and raw.CFrame
		if cf then return Vector3.new(cf.x, cf.y, cf.z) end
		return Vector3.new(0, 0, 0)
	end
	local sig = rawget(t, "_signals")
	if sig and sig[k] then return sig[k] end
	if SIGNAL_PROPS[k] then
		local s = newSignal() sig[k] = s return s
	end
	-- child access by name (Roblox style)
	for _, ch in ipairs(rawget(t, "_children")) do if ch.Name == k then return ch end end
	return nil
end

function InstanceMT.__newindex(t, k, v)
	if GATED[k] then
		error("The current thread cannot write '" .. k .. "' (lacking capability " .. GATED[k] .. ")", 2)
	end
	if k == "Parent" then
		local old = rawget(t, "_parent")
		if old then
			local oc = rawget(old, "_children")
			for i, ch in ipairs(oc) do if ch == t then table.remove(oc, i) break end end
		end
		rawset(t, "_parent", v)
		if v then local nc = rawget(v, "_children") nc[#nc + 1] = t end
		return
	end
	rawget(t, "_props")[k] = v
end

local function newInstance(className)
	local t = { _isInstance = true, _class = className, _children = {}, _props = { Name = className }, _attrs = {}, _signals = {} }
	return setmetatable(t, InstanceMT)
end

function Methods.FindFirstChild(t, name)
	for _, ch in ipairs(rawget(t, "_children")) do if ch.Name == name then return ch end end
	return nil
end
Methods.WaitForChild = Methods.FindFirstChild
function Methods.FindFirstChildOfClass(t, className)
	for _, ch in ipairs(rawget(t, "_children")) do if rawget(ch, "_class") == className then return ch end end
	return nil
end
Methods.FindFirstChildWhichIsA = Methods.FindFirstChildOfClass
function Methods.GetChildren(t)
	local out = {}
	for i, ch in ipairs(rawget(t, "_children")) do out[i] = ch end
	return out
end
function Methods.GetDescendants(t)
	local out = {}
	local function walk(n) for _, ch in ipairs(rawget(n, "_children")) do out[#out + 1] = ch walk(ch) end end
	walk(t) return out
end
function Methods.IsA(t, className)
	local c = rawget(t, "_class")
	if c == className then return true end
	if className == "BasePart" then return c == "Part" or c == "MeshPart" or c == "SpawnLocation" end
	if className == "GuiObject" then return c == "Frame" or c == "TextLabel" or c == "TextButton" or c == "TextBox" end
	return false
end
function Methods.SetAttribute(t, k, v) rawget(t, "_attrs")[k] = v end
function Methods.GetAttribute(t, k) return rawget(t, "_attrs")[k] end
function Methods.Clone(t)
	local copy = newInstance(rawget(t, "_class"))
	for k, v in pairs(rawget(t, "_props")) do rawget(copy, "_props")[k] = v end
	for k, v in pairs(rawget(t, "_attrs")) do rawget(copy, "_attrs")[k] = v end
	for _, ch in ipairs(rawget(t, "_children")) do
		local cc = Methods.Clone(ch) cc.Parent = copy
	end
	return copy
end
function Methods.Destroy(t) t.Parent = nil end
function Methods.FireAllClients(t, ...) end
function Methods.FireClient(t, ...) end
function Methods.Kick(t, ...) end
-- Sound playback state (mirrors the engine's Sound model).
function Methods.Play(t)
	if rawget(t, "_class") ~= "Sound" then error("Play is only a Sound method") end
	rawget(t, "_props").Playing = true
	rawget(t, "_props").PlayCount = (rawget(t, "_props").PlayCount or 0) + 1
end
function Methods.Stop(t)
	if rawget(t, "_class") ~= "Sound" then error("Stop is only a Sound method") end
	rawget(t, "_props").Playing = false
end

local Instance = {}
function Instance.new(className) return newInstance(className) end

-- ---------- services ----------
local function mockStore()
	return { _data = {},
		UpdateAsync = function(self, key, fn) local v = fn(self._data[key]) self._data[key] = v return v end,
		GetAsync = function(self, key) return self._data[key] end,
		SetAsync = function(self, key, v) self._data[key] = v end,
		GetSortedAsync = function(self, asc, n) return { GetCurrentPage = function() return {} end } end }
end

local services = {}
local function service(name)
	if services[name] then return services[name] end
	local s = newInstance(name)
	if name == "DataStoreService" then
		rawset(s, "GetDataStore", function(self, n) return mockStore() end)
		rawset(s, "GetOrderedDataStore", function(self, n) return mockStore() end)
	end
	if name == "Players" then
		-- The roster is a RAW field on purpose: bootcore reads and
		-- mutates it directly (rawget(Players, "_players")) around the
		-- PlayerAdded / PlayerRemoving fires, mirroring how the real
		-- service's roster exists independently of the signals.
		rawset(s, "_players", {})
		rawset(s, "GetPlayers", function(self) return rawget(self, "_players") end)
		rawset(s, "GetPlayerByUserId", function(self, id)
			for _, p in ipairs(rawget(self, "_players")) do if p.UserId == id then return p end end return nil
		end)
		rawset(s, "GetPlayerFromCharacter", function(self, ch)
			for _, p in ipairs(rawget(self, "_players")) do if p.Character == ch then return p end end return nil
		end)
		rawset(s, "LocalPlayer", nil)
	end
	services[name] = s
	return s
end

-- ---------- module refs + loader ----------
-- Game code requires modules the engine way: by instance path
-- (require(game.ReplicatedStorage.Shared.Config)) or relative to the
-- requiring module (require(script.Parent.DataService)). A folder ref
-- stands in for a Folder of ModuleScripts; reading a name off it
-- yields a memoized module ref, and Shim.require loads the file
-- behind it exactly once (the engine returns the same module table
-- for every require of one ModuleScript -- an unmemoized loader would
-- silently split stateful modules between requirers).
local moduleCache = {}
local function makeFolderRef(name, manifest)
	local ref = { _isFolderRef = true, Name = name, _manifest = manifest }
	local cache = {}
	return setmetatable(ref, { __index = function(t, k)
		local path = manifest[k]
		if path then
			if not cache[k] then cache[k] = Shim._moduleRef(k, path, t) end
			return cache[k]
		end
		return nil
	end })
end
function Shim._moduleRef(name, path, parent)
	local ref = { _isModuleRef = true, Name = name, _path = path, Parent = parent }
	return ref
end

function Shim.requireRef(ref)
	if moduleCache[ref] then return moduleCache[ref] end
	local chunk, err = loadfile(ref._path)
	if not chunk then error("cannot load " .. ref._path .. ": " .. tostring(err)) end
	local env = setmetatable({ script = ref, require = Shim.require }, { __index = _G })
	setfenv(chunk, env)
	local result = chunk()
	moduleCache[ref] = result
	return result
end

-- The engine refuses unprefixed string requires; so does this shim.
function Shim.require(arg)
	if type(arg) == "string" then
		error('error requiring "' .. arg .. '": require path must start with a valid prefix: ./, ../, or @')
	end
	if type(arg) == "table" and arg._isModuleRef then return Shim.requireRef(arg) end
	if type(arg) == "table" and arg._isInstance then error("require of non-module instance") end
	error("invalid require argument")
end

-- Shim.install(opts) -- install the DataModel + globals.
--   opts.root     game root path (default "."); module file paths in
--                 opts.folders are root-relative.
--   opts.folders  array of module-folder declarations:
--                   { key = "shared",          -- Shim.folders[key]
--                     name = "Shared",         -- folder Name; reachable
--                                              -- as game.<service>.<name>
--                     service = "ReplicatedStorage",
--                     dir = "src/shared",      -- root-relative
--                     modules = { "Config", ... } }
--                 Each module name N loads <root>/<dir>/<N>.lua.
--                 With no folders, install still provides the whole
--                 DataModel (services, instances, value types).
function Shim.install(opts)
	opts = opts or {}
	local root = opts.root or "."
	Shim.folders = {}
	for _, f in ipairs(opts.folders or {}) do
		local manifest = {}
		for _, n in ipairs(f.modules or {}) do
			manifest[n] = root .. "/" .. f.dir .. "/" .. n .. ".lua"
		end
		local ref = makeFolderRef(f.name, manifest)
		-- Seed the folder ref as a property of its service so game
		-- code finds it at game.<service>.<name>, the engine path.
		rawget(service(f.service), "_props")[f.name] = ref
		Shim.folders[f.key] = ref
		Shim[f.key] = ref
	end

	local gameObj = { _services = services }
	rawset(gameObj, "GetService", function(self, name) return service(name) end)
	setmetatable(gameObj, { __index = function(t, k) return service(k) end })

	_G.game = gameObj
	_G.Instance = Instance
	_G.Vector3 = Vector3
	_G.CFrame = CFrame
	_G.Color3 = Color3
	_G.UDim2 = { new = UDim2new }
	_G.UDim = { new = UDimnew }
	_G.Enum = Enum
	_G.NumberRange = NumberRange
	_G.NumberSequence = NumberSequence
	_G.ColorSequence = ColorSequence
	-- task.* are no-ops: the harness owns time (fixed 1s steps on a
	-- virtual clock), so spawned/delayed work never runs. If your game
	-- depends on task.spawn'd code executing, see SHIM.md's checklist.
	_G.task = { spawn = function(f, ...) end, wait = function() end, delay = function() end, defer = function() end }
	_G.warn = function(...) print("warn:", ...) end
	if not math.clamp then math.clamp = function(v, a, b) return math.max(a, math.min(b, v)) end end
	Shim.services = services
	return Shim
end

function Shim.resetModules() moduleCache = {} end

return Shim
