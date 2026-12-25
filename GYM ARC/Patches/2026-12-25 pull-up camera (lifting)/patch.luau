-- Pull-up bar, two fixes (25 Dec 2026). Run in Edit. MODE = "dry" (nothing written), "apply" or "undo".
-- "apply" writes only the BW line. CAMERA = true also installs OwnBodyCameraClient (on hold, see README): put its text in
-- _G.OWNBODY first (same Edit command bar / execute_luau).
local MODE = MODE or "dry"
local CAMERA = CAMERA or false
local RS, SP = game:GetService("ReplicatedStorage"), game:GetService("StarterPlayer").StarterPlayerScripts
local OLD = [[ui.weight.Text, ui.unit.Text = hud.weightNumber.Text, string.lower(hud.weightUnit.Text)]]
local NEW = [[local shown, unit = hud.weightNumber.Text, string.lower(hud.weightUnit.Text)
	if shown == "0" and (unit == "" or unit == "lb") then shown, unit = "BW", "" end -- (25 Dec) no plates on a pull-up = your own weight
	ui.weight.Text, ui.unit.Text = shown, unit]]
if MODE == "undo" then OLD, NEW = NEW, OLD end
local soul = RS.Shared.UI:FindFirstChild("LiftSoul") or RS:FindFirstChild("LiftSoul", true)
assert(soul, "LiftSoul not found")
local src = soul.Source
local a, b = string.find(src, OLD, 1, true)
assert(a, "LiftSoul: text not found")
assert(not string.find(src, OLD, b + 1, true), "LiftSoul: text found twice")
local new = string.sub(src, 1, a - 1) .. NEW .. string.sub(src, b + 1)
assert(loadstring(new), "LiftSoul does not compile")
if MODE == "dry" then return "dry: LiftSoul ok " .. #src .. " -> " .. #new end
local S = game:GetService("ScriptEditorService")
if MODE == "apply" and CAMERA then
	assert(type(_G.OWNBODY) == "string" and loadstring(_G.OWNBODY), "put OwnBodyCameraClient in _G.OWNBODY")
	local x = SP:FindFirstChild("OwnBodyCameraClient") or Instance.new("LocalScript")
	x.Name = "OwnBodyCameraClient"
	x.Parent = SP
	S:UpdateSourceAsync(x, function() return _G.OWNBODY end)
	RS:SetAttribute("OwnBodyClear", true)
elseif MODE == "undo" then
	local x = SP:FindFirstChild("OwnBodyCameraClient")
	if x then x:Destroy() end
	RS:SetAttribute("OwnBodyClear", nil)
end
S:UpdateSourceAsync(soul, function() return new end)
return MODE .. " done"
