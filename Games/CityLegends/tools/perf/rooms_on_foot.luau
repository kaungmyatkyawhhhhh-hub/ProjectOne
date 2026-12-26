--[[ (27 Dec 2026) Every lift ride on foot: is the room complete when the player steps out? Play, test store, on foot (after DRIVE:
	ReplicatedStorage.Remotes.ExitCar:InvokeServer()). Two calls:
	1. Server: SIDE = "server"    makes ReplicatedStorage._RoomsGo: puts the character in front of a lift, counts a room on the server
	2. Client: SIDE = "client"    rides lobby > penthouse > roof > lobby in every tower by its real prompts ]]
local RS = game.ReplicatedStorage
if SIDE == "server" then
	local f = RS:FindFirstChild("_RoomsGo") or Instance.new("RemoteFunction")
	f.Name = "_RoomsGo"
	f.OnServerInvoke = function(player, cf) player.Character:PivotTo(cf) return true end
	f.Parent = RS
	local l = {}
	for _, p in workspace.City:GetDescendants() do
		if p:IsA("ProximityPrompt") and p:GetAttribute("Tower") then
			local at = (p.Parent :: BasePart).CFrame
			table.insert(l, string.format("%s %s at %d,%d,%d", p:GetAttribute("Tower"), p.ActionText, at.X, at.Y, at.Z))
		end
	end
	for _, p in game.ServerStorage.RoomsAway:GetDescendants() do
		if p:IsA("ProximityPrompt") and p:GetAttribute("Tower") then table.insert(l, "(away) " .. p:GetAttribute("Tower") .. " " .. p.ActionText) end
	end
	return table.concat(l, "\n")
end
local me = game.Players.LocalPlayer
local out = {}
local function things(at) -- the pieces of the rooms round a place, on this client
	local n = 0
	for _, g in game.CollectionService:GetTagged("LOD") do
		local c = g:GetAttribute("Center")
		if c and (g.Name == "Penthouse" or g.Name == "SuiteDressing" or g.Name == "Lobby") and (c - at).Magnitude < 60 then n += #g:GetDescendants() end
	end
	return n
end
local function ride(tower, word)
	local char = me.Character
	local root = char.HumanoidRootPart
	local p, best = nil, 14
	for _, q in workspace.City:GetDescendants() do
		if q:IsA("ProximityPrompt") and q:GetAttribute("Tower") == tower and string.find(q.ActionText, word, 1, true) then
			local d = (q.Parent.Position - root.Position).Magnitude
			if d < best then p, best = q, d end
		end
	end
	if not p then table.insert(out, tower .. " " .. word .. ": NO PROMPT within 14 studs") return false end
	local from, t = root.Position, os.clock()
	p:InputHoldBegin() task.wait(0.05) p:InputHoldEnd()
	while (root.Position - from).Magnitude < 30 and os.clock() - t < 12 do task.wait() end
	local took = os.clock() - t
	local n0 = things(root.Position)
	task.wait(3)
	local n1 = things(root.Position)
	local fell = root.Position.Y
	table.insert(out, string.format("%s to %s: %.1f s, room %d things on arrival, %d after 3 s%s, feet at %.0f", tower, word, took, n0, n1, if n0 < n1 then "  CAME LATE" else "", fell))
	return true
end
for _, t in TOWERS do -- { id, CFrame in front of its lobby lift, name of its top floor }
	RS._RoomsGo:InvokeServer(t[2])
	task.wait(6)
	local n = things(t[2].Position)
	table.insert(out, t[1] .. " lobby: " .. n .. " things")
	if ride(t[1], t[3]) and ride(t[1], "Roof") then ride(t[1], "Lobby") end
end
return table.concat(out, "\n")
