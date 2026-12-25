-- A small Roblox server for lune: the game's REAL scripts from a folder of copies, a fake DataStore, Players and analytics log.
local fs, luau, task_, roblox = require("@lune/fs"), require("@lune/luau"), require("@lune/task"), require("@lune/roblox")
local files = {} -- (reading a file pauses a coroutine in lune: every small script is read before anything runs)
local function read(path) files[path] = files[path] or fs.readFile(path) return files[path] end
return function(folder: string, studio: boolean?)
	local W = { delays = {}, log = {}, warns = {}, store = {}, clock = 1000, fired = {} }
	local sinkMeta = {}
	local function sink() return setmetatable({}, sinkMeta) end
	sinkMeta.__index = function() return sink() end
	sinkMeta.__call = function() return sink() end
	sinkMeta.__newindex = function() end
	local function signal()
		local s = { fns = {} }
		function s:Connect(f) table.insert(s.fns, f) return { Disconnect = function() end } end
		s.Once = s.Connect
		function s:Fire(...) for _, f in s.fns do f(...) end end
		return s
	end
	local methods = {}
	local node
	node = function(name, parent, class)
		local n = { Name = name, Parent = parent, kids = {}, attr = {}, class = class or "Folder", sig = {} }
		setmetatable(n, { __index = function(t, k)
			if methods[k] then return methods[k] end
			if t.kids[k] then return t.kids[k] end
			if class == "BindableEvent" and k == "Event" then t.ev = rawget(t, "ev") or signal() return t.ev end
			if k == "OnServerEvent" or k == "OnClientEvent" or k == "OnServerInvoke" or k == "CharacterAdded" or k == "AncestryChanged" or (k == "Changed" and class == "NumberValue") or k == "Triggered" then
				local s = rawget(t, k) or signal() rawset(t, k, s) return s
			end
			return nil
		end })
		if parent and rawget(parent, "kids") then parent.kids[name] = n end
		return n
	end
	function methods.FindFirstChild(t, k) return t.kids[k] end
	function methods.WaitForChild(t, k) if not t.kids[k] then t.kids[k] = node(k, nil, "RemoteEvent") t.kids[k].Parent = t end return t.kids[k] end
	function methods.GetAttribute(t, k) return t.attr[k] end
	function methods.SetAttribute(t, k, v) t.attr[k] = v if t.sig[k] then t.sig[k]:Fire() end end
	function methods.GetAttributeChangedSignal(t, k) t.sig[k] = t.sig[k] or signal() return t.sig[k] end
	function methods.IsA(t, c) return t.class == c end
	function methods.GetChildren(t) local o = {} for _, c in t.kids do table.insert(o, c) end return o end
	methods.GetDescendants = function() return {} end
	function methods.FireClient(t, _, ...) table.insert(W.fired, { t.Name, ... }) end
	function methods.FireAllClients(t, ...) table.insert(W.fired, { t.Name, ... }) end
	function methods.Fire(t, ...) if rawget(t, "ev") then rawget(t, "ev"):Fire(...) end end
	function methods.Destroy() end
	local game_ = node("game")
	local RS, SSS, WS = node("ReplicatedStorage", game_), node("ServerScriptService", game_), node("Workspace", game_)
	RS.kids.Remotes = setmetatable({ Name = "Remotes", kids = {} }, { __index = function(t, k)
		if k == "WaitForChild" or k == "FindFirstChild" then return function(_, n) t.kids[n] = t.kids[n] or node(n, nil, "RemoteEvent") return t.kids[n] end end
		t.kids[k] = t.kids[k] or node(k, nil, "RemoteEvent") return t.kids[k] end })
	for _, f in fs.readDir(folder) do
		local parts = string.split((f:gsub("%.luau$", "")), ".")
		if parts[1] ~= "ReplicatedStorage" and parts[1] ~= "ServerScriptService" and f ~= "StarterPlayer.StarterPlayerScripts.TopBarClient.luau" then continue end
		local at = game_
		for _, p in parts do at = at.kids[p] or node(p, at, "ModuleScript") end
		at.file = f
		if f:find("Shared", 1, true) or f:find("ServerScriptService", 1, true) then read(folder .. "/" .. f) end
	end
	function WS.GetServerTimeNow() return W.clock end
	local analytics = setmetatable({}, { __index = function(_, k) return function(_, player, ...) table.insert(W.log, { k, ... }) end end })
	local players = { PlayerAdded = signal(), PlayerRemoving = signal(), list = {}, GetPlayers = function(t) return t.list end, LocalPlayer = nil }
	local datastore = { GetDataStore = function() return {
		UpdateAsync = function(_, key, f) local v = f(W.store[key]) if v ~= nil then W.store[key] = v end return v end,
		GetAsync = function(_, key) return W.store[key] end, SetAsync = function(_, key, v) W.store[key] = v end, RemoveAsync = function() end } end,
		GetOrderedDataStore = function() return sink() end }
	local services = { ReplicatedStorage = RS, ServerScriptService = SSS, Workspace = WS, AnalyticsService = analytics, Players = players, DataStoreService = datastore,
		RunService = { IsStudio = function() return studio == true end, IsServer = function() return true end, IsClient = function() return false end, IsRunning = function() return true end, Heartbeat = signal() },
		HttpService = { GenerateGUID = function() return "guid" .. math.random(1e9) end, JSONEncode = function() return "" end } }
	services.TweenService = { Create = function(_, item, _, goal) return { Play = function() for k, v in goal do item[k] = v end if rawget(item, "class") == "NumberValue" then item.Changed:Fire(item.Value) end end } end }
	function game_.GetService(_, n) return services[n] or sink() end
	game_.PlaceVersion, game_.JobId, game_.BindToClose, game_.PlaceId = 1, "job", function() end, 1
	local E = setmetatable({}, { __index = function(_, k)
		if k == "AnalyticsCustomFieldKeys" then return { CustomField01 = { Name = "f1" }, CustomField02 = { Name = "f2" }, CustomField03 = { Name = "f3" } } end
		local ok, v = pcall(function() return roblox.Enum[k] end)
		return if ok and v then v else sink() end })
	local inst = { new = function(class) return node(class, nil, class) end }
	local env = { game = game_, workspace = WS, Enum = E, Instance = inst, print = function() end, warn = function(...) table.insert(W.warns, table.concat({ ... }, " ", 1, select("#", ...))) end,
		tick = function() return W.clock end, time = function() return W.clock end, shared = {} }
	env.warn = function(...) local p = {} for i = 1, select("#", ...) do p[i] = tostring((select(i, ...))) end table.insert(W.warns, table.concat(p, " ")) end
	for _, k in { "Vector3", "Vector2", "Color3", "CFrame", "UDim2", "UDim", "ColorSequence", "ColorSequenceKeypoint", "NumberSequence", "NumberSequenceKeypoint", "NumberRange", "BrickColor", "Rect", "Font", "Ray", "Region3", "PhysicalProperties" } do env[k] = roblox[k] end
	env.TweenInfo = { new = function() return {} end } env.RaycastParams = { new = sink } env.OverlapParams = { new = sink } env.Random = Random or { new = function() return { NextNumber = function() return 0.5 end, NextInteger = function(_, a) return a end } end }
	env.DateTime = sink()
	env.os = setmetatable({ clock = function() return W.clock end }, { __index = os })
	W.loops = {}
	env.task = setmetatable({ delay = function(t, f, ...) table.insert(W.delays, { t, f, ... }) end, wait = function(t) local co = coroutine.running() if W.loops[co] then coroutine.yield() return t or 0.03 end W.clock += (t or 0.03) if W.onWait then W.onWait() end return t or 0.03 end,
		spawn = function(f, ...) local co co = coroutine.create(function(...) W.loops[co] = true f(...) end) table.insert(W.loops, co) local ok, err = coroutine.resume(co, ...) if not ok then table.insert(W.warns, "spawn: " .. tostring(err)) end end,
		defer = function(f, ...) f(...) end }, { __index = task_ })
	W.stub = {}
	local function flat(own) local e = table.clone(env) for k, v in own do e[k] = v end return e end
	local cache = {}
	env.require = function(n)
		if type(n) ~= "table" then error("require of " .. tostring(n), 2) end
		if W.stub[n.Name] then return W.stub[n.Name] end
		if cache[n] ~= nil then return cache[n] end
		if not rawget(n, "file") then error("no copy of " .. tostring(n.Name), 2) end
		local src = read(folder .. "/" .. n.file)
		local v = luau.load(luau.compile(src), { debugName = n.Name, environment = flat({ script = n }), injectGlobals = true })()
		cache[n] = v
		return v
	end
	W.env, W.Server, W.Shared, W.Config, W.RS, W.WS, W.players, W.node, W.SSS = env, SSS.kids.Server, RS.kids.Shared, RS.kids.Shared.kids.Config, RS, WS, players, node, SSS
	W.req, W.game = env.require, game_
	-- runs every waiting loop once (Analytics looks every 5 s)
	function W.tick(seconds) W.clock += seconds for _, co in ipairs(W.loops) do if coroutine.status(co) == "suspended" then coroutine.resume(co) end end end
	function W.join(id, name)
		local p = node(name or ("P" .. id), players, "Player")
		p.UserId, p.DisplayName, p.Kick = id, "P", function() W.kicked = true end
		table.insert(players.list, p)
		return p
	end
	function W.source(n) return fs.readFile(folder .. "/" .. rawget(n, "file")) end
	function W.run(n, extra) return luau.load(luau.compile(W.source(n)), { debugName = n.Name, environment = flat(extra or { script = n }), injectGlobals = true })() end
	return W
end
