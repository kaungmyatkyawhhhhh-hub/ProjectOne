--[[ Leaving Studio (26 Dec 2026): the last call of every Studio turn, Edit, Play stopped. Run it, then save_place, then free the turn.
	It puts right what a test leaves behind and says CLEAN, or lists what is still wrong. MODE = "look" on top: only reads (allowed
	while another session has the turn). Before this it was a list of 15 things to check by hand before every save.
	Give the call a timeout of 300: throwing away a long undo list took about 2 minutes the first time (26 Dec: 19.2 GB down to 14.7 GB),
	no time at all when there is none. ]]
local LOOK = MODE == "look"
local RS, SS, SSS, SP = game.ReplicatedStorage, game.ServerStorage, game.ServerScriptService, game.StarterPlayer
local wrong, did = {}, {}
local function bad(ok, what) if not ok then table.insert(wrong, what) end end
if game:GetService("RunService"):IsRunning() then return "WRONG: a Play is running, stop it first" end
if SS:FindFirstChild("_CityKeep") then return "WRONG: a one-button check is going" end

-- the save store
local pd = SSS:FindFirstChild("PlayerData", true)
local LIVE = 'PlayerData.storeName = "CityLegends_v1"'
local TEST = 'PlayerData.storeName = if game:GetService("RunService"):IsStudio() then "CityLegends_test_hand" else "CityLegends_v1"'
if not LOOK and string.find(pd.Source, TEST, 1, true) then
	game:GetService("ScriptEditorService"):UpdateSourceAsync(pd, function(s)
		local i, j = string.find(s, TEST, 1, true)
		return string.sub(s, 1, i - 1) .. LIVE .. string.sub(s, j + 1)
	end)
	table.insert(did, "live store back")
end
bad(string.find(pd.Source, LIVE, 1, true), "store: " .. tostring(string.match(pd.Source, "PlayerData%.storeName = [^\n]*")))

bad(not SS:FindFirstChild("_TestKeep"), "test switches are still on: run _G.testOff() first (tools/test_play.luau)")

-- test parts
local MARKS = { "_PlayKit", "_T27", "_TestNew", "_WhatIf", "_WhatIfMove", "_CityCheck", "_CityCheckServer", "_CityCheckClient", "_CityWire", "_ServerTmp", "ZZ_Test" }
for _, root in { workspace, RS, SS, SSS, SP.StarterPlayerScripts, SP.StarterCharacterScripts, game.StarterGui, game.ReplicatedFirst } do
	for _, n in MARKS do
		local x = root:FindFirstChild(n)
		if x and not LOOK then x:Destroy() table.insert(did, n .. " out") else bad(not x, root.Name .. "." .. n .. " is left") end
	end
end
for _, m in game.MaterialService:GetChildren() do bad(not (string.match(m.Name, "^T_") or string.match(m.Name, "^Tw_")), "test material " .. m.Name) end
for k in workspace:GetAttributes() do
	if k ~= "CustomsBay" and k ~= "MeetSpot" then
		if LOOK then bad(false, "workspace attribute " .. k) else workspace:SetAttribute(k, nil) table.insert(did, k .. " off") end
	end
end

-- settings
local http = game:GetService("HttpService")
if http.HttpEnabled and not LOOK then http.HttpEnabled = false table.insert(did, "HttpEnabled off") end
bad(not http.HttpEnabled, "HttpEnabled is on")
local L = game.Lighting
if not LOOK then
	L.ClockTime = 14
	if workspace.CurrentCamera then workspace.CurrentCamera.FieldOfView = 70 end
	settings().Rendering.QualityLevel = Enum.QualityLevel.Level21
	settings().Rendering.EditQualityLevel = Enum.QualityLevel.Level21
end
bad(math.abs(L.ClockTime - 14) < 0.01, "clock " .. L.ClockTime)
bad(L.GlobalShadows, "GlobalShadows is off")
bad(workspace.StreamingTargetRadius == 2048, "StreamingTargetRadius " .. workspace.StreamingTargetRadius)
local cf = RS.Shared.Config.Source
bad(string.find(cf, "StudioUnlockAll = true", 1, true), "StudioUnlockAll is off")

-- thin parts that vanish from afar, car paint that turns dull. The same thin() as in tools/thin_parts.luau: change both.
-- Only a WARNING until it has run once in Studio and every line was a real fault; then: for _, w in thin() do bad(false, w) end
local function thin()
	local RS, out, seen, n = game.ReplicatedStorage, {}, {}, 0
	local function look(what, root, must, bad)
		local c, names = 0, {}
		seen[what] = 0
		for _, p in root and root:GetDescendants() or {} do
			n += 1
			if n % 20000 == 0 then task.wait() end
			if must(p) then
				seen[what] += 1
				if bad(p) then
					c += 1
					if c <= 3 then table.insert(names, p:GetFullName()) end
				end
			end
		end
		if seen[what] == 0 then table.insert(out, what .. ": none found, so not checked (moved or renamed?)") end
		if c > 0 then table.insert(out, c .. " " .. what .. ", first " .. table.concat(names, ", ")) end
	end
	local function rough(p) return p.RenderFidelity ~= Enum.RenderFidelity.Precise end
	local city, kit = workspace:FindFirstChild("Yangon1to1"), RS:FindFirstChild("YgnKit")
	local roads = city and city:FindFirstChild("Roads")
	local ROAD = { R = true, RC = true, RA = true, RU = true, L = true, LY = true, LZ = true, W = true, B = true }
	look("road meshes not Precise", roads and roads:FindFirstChild("Meshes"), function(p)
		return p:IsA("MeshPart") and ROAD[string.match(p.Name, "^RMesh(%u+)") or ""] == true
	end, rough)
	look("window and railing templates not Precise", kit and kit:FindFirstChild("Templates"), function(p)
		return p:IsA("MeshPart") and (string.find(p.Name, "^KG[RG]_") or string.find(p.Name, "^KWX_")) ~= nil
	end, rough)
	-- the list of 24 Dec: what it does not name was made Precise on all 107 car models
	local INSIDE = { "^Body_Cabin", "^Cabin", "^SteeringWheel", "^Body_Leather", "^Body_Suede", "^Body_Engine", "^Body_Screen", "^Needle", "^Body_Belt",
		"^Body_Carpet", "^Body_JambCover", "Tyre", "Disc", "Brake", "Caliper", "^Body_CUERO", "^Body_Rubber", "Rim", "Hub", "Shield", "Under", "Cap", "^[FR][LR]_" }
	look("outside car parts not Precise", RS:FindFirstChild("CarModels"), function(p)
		if not p:IsA("MeshPart") then return false end
		for _, w in INSIDE do if string.find(p.Name, w) then return false end end
		return true
	end, rough)
	look("car paints with a ColorMap", game:GetService("MaterialService"), function(p)
		return p:IsA("MaterialVariant") and (string.find(p.Name, "^CL_Paint") ~= nil or p.Name == "CL_GlassGloss")
	end, function(p) return p.ColorMap ~= "" end)
	return out, seen
end
local fine, thinOnes = pcall(thin)   -- (a fault in this check must not stop the clean-up)
if not fine then thinOnes = { "the thin parts check broke: " .. tostring(thinOnes) } end

-- memory: tables and the undo list of a finished map job hold thousands of old pieces (26 Dec: 7 million entries after the roads)
if not LOOK then
	local n = 0
	for k in _G do _G[k] = nil n += 1 end
	game:GetService("ChangeHistoryService"):ResetWaypoints()
	if n > 0 then table.insert(did, n .. " old tables out") end
end
local mb = math.floor(game:GetService("Stats"):GetTotalMemoryUsageMb())
return (if #wrong == 0 then "CLEAN" .. (if LOOK then "" else ", save now") else "WRONG:\n  " .. table.concat(wrong, "\n  "))
	.. (if #thinOnes > 0 then "\nWARNING:\n  " .. table.concat(thinOnes, "\n  ") else "")
	.. "\nput right: " .. (if #did > 0 then table.concat(did, ", ") else "nothing")
	.. "\nguns " .. tostring(string.match(cf, "Config%.Guns = [^\n]*")) .. "\ncar jobs " .. tostring(string.match(cf, "Config%.CarJobs = [^\n]*"))
	.. "\nStudio uses " .. mb .. " MB" .. (if mb > 16000 then " (a lot: ask the owner to close and open Studio once when nobody has the turn)" else "")
