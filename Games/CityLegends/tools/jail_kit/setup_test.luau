-- setup_test (26 Dec 2026): Edit, in your Studio turn: puts the helpers of play_test.luau in and the test store on. Runs from the
-- uploaded pack (pack.py): loadstring(game:GetService("InsertService"):LoadAsset(130517977862675):FindFirstChild("setup_test", true).Source)()
-- Afterwards tools/leave_studio.luau takes everything out again.
local f = game:GetService("InsertService"):LoadAsset(130517977862675):FindFirstChild("JailTools", true)
local function put(class, name, parent, src)
	local o = parent:FindFirstChild(name)
	if o then o:Destroy() end
	local s = Instance.new(class)
	s.Name, s.Source, s.Parent = name, src, parent
end
put("ModuleScript", "_PlayKit", game.ReplicatedStorage, f.play_kit.Source)
put("LocalScript", "ZZ_Test", game.StarterPlayer.StarterPlayerScripts, f.play_test.Source)
put("Script", "_ServerTmp", game.ServerScriptService, f.play_server.Source)
local LIVE = 'PlayerData.storeName = "CityLegends_v1"'
local TEST = 'PlayerData.storeName = if game:GetService("RunService"):IsStudio() then "CityLegends_test_hand" else "CityLegends_v1"'
local pd = game.ServerScriptService:FindFirstChild("PlayerData", true)
game:GetService("ScriptEditorService"):UpdateSourceAsync(pd, function(s)
	local i, j = string.find(s, LIVE, 1, true)
	return i and (string.sub(s, 1, i - 1) .. TEST .. string.sub(s, j + 1)) or s
end)
workspace:SetAttribute("PreviewPhone", true)
return string.match(pd.Source, "PlayerData%.storeName = [^\n]*")
