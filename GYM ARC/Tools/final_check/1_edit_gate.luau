-- EDIT, read-only. Lists every switch and flag, and runs D.TestFlags(). Expected on FAIL: Workspace.FreshPlayer only.
assert(not game:GetService("RunService"):IsRunning(), "run this in Edit")
assert(game.PlaceId == 80031260599632, "wrong place: " .. game.PlaceId)
local RS, out = game:GetService("ReplicatedStorage"), { "version " .. game.PlaceVersion }
-- ON = what must be on. The coordinator's last word decides DarkOutfit (true, "top" or nil) and the new lifting screen: fill in before the run.
local WANT = { HeavyLift = true, ColourPlates = true, NorthStarXmas = true }
local OFF = { "BigOutfit", "BigOutfitStripes", "NpcRoamingOff", "DragonAuraOff" }
for k, v in pairs(WANT) do
	local got = RS:GetAttribute(k)
	table.insert(out, (if got == v then "PASS" else "FAIL") .. "  SWITCH  " .. k .. " = " .. tostring(got) .. ", want " .. tostring(v))
end
for _, k in ipairs(OFF) do
	local got = RS:GetAttribute(k)
	table.insert(out, (if got == nil or got == false then "PASS" else "FAIL") .. "  SWITCH  " .. k .. " = " .. tostring(got) .. ", want off")
end
for _, s in ipairs({ workspace, RS }) do
	for k, v in pairs(s:GetAttributes()) do table.insert(out, "all  " .. s.Name .. "." .. k .. " = " .. tostring(v)) end
end
local keeper = RS.Shared:FindFirstChild("BodyMeshKeeper", true)
table.insert(out, (if keeper and keeper:GetAttribute("Off") ~= true then "PASS" else "FAIL") .. "  SWITCH  BodyMeshKeeper is there and on")
-- a fresh copy: require caches the first version it sees in Edit
local m = game.ServerStorage.Tools.GymArcDoctor:Clone()
local ok, text = pcall(function() return require(m).TestFlags() end)
m:Destroy()
table.insert(out, tostring(text))
return (if ok then "" else "DOCTOR ERROR\n") .. table.concat(out, "\n")
