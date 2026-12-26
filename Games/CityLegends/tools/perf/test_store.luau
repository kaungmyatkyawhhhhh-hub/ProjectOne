--[[ The only way to switch the save store for a test Play by hand (26 Dec 2026). Studio, Edit: run with MODE = "on" or "off" on top.
	Why: Roblox saves by itself while you test. On 26 Dec ten such versions (2931 to 2940) had a test store NAME in PlayerData:
	published, every player would have started from zero. This line keeps the real store for the live game even then. ]]
local LIVE = 'PlayerData.storeName = "CityLegends_v1"'
local TEST = 'PlayerData.storeName = if game:GetService("RunService"):IsStudio() then "CityLegends_test_hand" else "CityLegends_v1"'
local pd = game.ServerScriptService:FindFirstChild("PlayerData", true)
local a, b = LIVE, TEST
if MODE == "off" then a, b = TEST, LIVE end
local n = 0
game:GetService("ScriptEditorService"):UpdateSourceAsync(pd, function(s)
	local i, j = string.find(s, a, 1, true)
	if not i then return s end
	n = 1
	return string.sub(s, 1, i - 1) .. b .. string.sub(s, j + 1)
end)
return (n == 1 and "switched " or "NOT switched ") .. tostring(MODE) .. ": " .. tostring(string.match(pd.Source, "PlayerData%.storeName = [^\n]*"))
