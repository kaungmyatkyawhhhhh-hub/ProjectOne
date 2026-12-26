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

-- test parts
local MARKS = { "_PlayKit", "_WhatIf", "_WhatIfMove", "_CityCheck", "_CityCheckServer", "_CityCheckClient", "_CityWire", "_ServerTmp", "ZZ_Test" }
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

-- memory: tables and the undo list of a finished map job hold thousands of old pieces (26 Dec: 7 million entries after the roads)
if not LOOK then
	local n = 0
	for k in _G do _G[k] = nil n += 1 end
	game:GetService("ChangeHistoryService"):ResetWaypoints()
	if n > 0 then table.insert(did, n .. " old tables out") end
end
local mb = math.floor(game:GetService("Stats"):GetTotalMemoryUsageMb())
return (if #wrong == 0 then "CLEAN" .. (if LOOK then "" else ", save now") else "WRONG:\n  " .. table.concat(wrong, "\n  "))
	.. "\nput right: " .. (if #did > 0 then table.concat(did, ", ") else "nothing")
	.. "\nguns " .. tostring(string.match(cf, "Config%.Guns = [^\n]*")) .. "\ncar jobs " .. tostring(string.match(cf, "Config%.CarJobs = [^\n]*"))
	.. "\nStudio uses " .. mb .. " MB" .. (if mb > 16000 then " (a lot: ask the owner to close and open Studio once when nobody has the turn)" else "")
