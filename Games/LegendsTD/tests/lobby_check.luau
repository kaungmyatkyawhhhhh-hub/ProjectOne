-- Lobby check: pick a map in the lobby, travel, pick the gamemode there. Run in Edit with execute_luau. Works on copies, changes nothing. Every line must say PASS.
local LTD = game.ReplicatedStorage.LTD
local L = LTD:Clone()
local C, Art = require(L.Config), require(L.Art)
local out = {}
local function check(name, f)
	local ran, ok, why = pcall(f)
	table.insert(out, `{if ran and ok then "PASS" else "FAIL"}  {name}  ({if ran then why else tostring(ok):match("[^:]*$")})`)
end
local function flat(v)
	return Vector3.new(v.X, 0, v.Z)
end
local hall = LTD.Maps:FindFirstChild("Lobby") or (workspace.Map:GetAttribute("Map") == "Lobby" and workspace.Map) or nil
check("there is a lobby, and it is no map to fight on", function()
	return C.Lobby ~= nil and table.find(C.MapOrder, "Lobby") == nil and hall ~= nil, `{hall and #hall:GetDescendants()} pieces`
end)
check("every map has its own gate, at most 4 seconds from the start", function()
	local far = 0
	for _, m in C.MapOrder do
		far = math.max(far, (flat(C.Lobby.Gates[m]) - flat(C.Lobby.Spawn)).Magnitude / 24)
	end
	return far <= 4, `{math.round(far * 10) / 10} s for the furthest`
end)
check("gates and statues do not touch each other", function()
	local all, near = {}, math.huge
	for _, m in C.MapOrder do
		table.insert(all, C.Lobby.Gates[m])
	end
	for _, s in C.Lobby.Spots do
		table.insert(all, s)
	end
	table.insert(all, C.Lobby.Spawn)
	for i, a in all do
		for k = i + 1, #all do
			near = math.min(near, (flat(a) - flat(all[k])).Magnitude)
		end
	end
	return near > C.PadSize * 2 and #C.Lobby.Spots >= #C.LegendOrder, `closest two are {math.round(near)} studs apart`
end)
check("nothing stands in the way from the start to a gate", function()
	local w = Instance.new("WorldModel")
	w.Parent = game:GetService("ServerStorage")
	local copy = hall:Clone()
	copy.Parent = w
	local hit
	for _, m in C.MapOrder do
		local a, b = flat(C.Lobby.Spawn) + Vector3.new(0, 4.6, 0), flat(C.Lobby.Gates[m]) + Vector3.new(0, 4.6, 0)
		local r = w:Spherecast(a, 1.5, b - a)
		hit = hit or r and `{m}: {r.Instance.Name}`
	end
	w:Destroy()
	return hit == nil, hit or "both free"
end)
check("you can stand on every pad, at the start and in the middle", function()
	local w = Instance.new("WorldModel")
	w.Parent = game:GetService("ServerStorage")
	hall:Clone().Parent = w
	local bad
	local list = { flat(C.Lobby.Spawn), Vector3.zero }
	for _, m in C.MapOrder do
		table.insert(list, flat(C.Lobby.Gates[m]))
	end
	for _, p in list do
		local r = w:Raycast(p + Vector3.new(0, 12, 0), Vector3.new(0, -20, 0))
		bad = bad or (not r or r.Position.Y < -0.5 or r.Position.Y > 2.5) and tostring(p)
	end
	w:Destroy()
	return not bad, bad or #list .. " places"
end)
check("every legend says how hard he is, harder ones pay more", function()
	local last, says = 0, {}
	for _, n in C.LegendOrder do
		local l = C.Legends[n]
		assert(C.Modes[l.Mode], n .. " has no mode")
		C.use(n, false, "Plains")
		local gold = C.gold(true, #C.Waves)
		if gold <= last then
			return false, n .. " pays no more"
		end
		last = gold
		table.insert(says, `{l.Title} {l.Mode} {gold}`)
	end
	return true, table.concat(says, ", ")
end)
check("the lobby can be used like a map (light, start point)", function()
	C.use("Silbon", false, "Lobby")
	return C.Map == "Lobby" and C.Look.Light ~= nil and C.Spawn == C.Lobby.Spawn, "ok"
end)
check("the server sends a party to its own server and asks for the gamemode there", function()
	local s = game.ServerScriptService:FindFirstChild("LTDServer", true).Source
	return s:find("ShouldReserveServer", 1, true) and s:find('"Vote"', 1, true) and s:find("TeleportInitFailed", 1, true) and true or false, "ok"
end)
check("a picture for every map and for the way back", function()
	for _, m in { "Lobby", unpack(C.MapOrder) } do
		if not (Art.Maps[m] or ""):find("rbxassetid://%d+") then
			return false, m
		end
	end
	return true, "ok"
end)
check("units and enemies keep their full shape (no cut-down meshes)", function()
	local bad, n = {}, 0
	for _, f in { "Cast", "Yaga", "Silbon", "SilbonGala" } do
		for _, p in LTD.Models[f]:GetDescendants() do
			if p:IsA("MeshPart") then
				n += 1
				if p.RenderFidelity ~= Enum.RenderFidelity.Precise then
					table.insert(bad, p.Name)
				end
			end
		end
	end
	return #bad == 0, if #bad == 0 then `{n} pieces` else `{#bad} of {n}: {bad[1]}`
end)
L:Destroy()
return table.concat(out, "\n")
