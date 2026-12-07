-- ZeroHaloClient (LocalScript, StarterPlayer.StarterPlayerScripts.ZeroHaloClient). 8 Dec 2026, worker absolute-zero.
-- Shows the ABSOLUTE ZERO HALO (Shared/VFX/ZeroHaloFX) on every player who owns it (player attribute
-- "Limited_AbsoluteZeroHalo" = their serial, set by LimitedService). Worn whenever owned, like the North Star Gauntlets
-- (its perks are on whenever owned; a wearable with no slot). LOD by distance; flares on that player's CRITICAL rep.
-- Studio test: workspace attribute TestZeroHalo = true shows it on you without owning it (cleared after tests).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local ZeroHaloFX = require(Shared.VFX:WaitForChild("ZeroHaloFX"))
local me = Players.LocalPlayer

local ATTR = "Limited_AbsoluteZeroHalo"
local FULL, MID = 60, 140
local live = {} -- [player] = { handle, char }

local function wants(p: Player): boolean
	if p:GetAttribute(ATTR) ~= nil then return true end
	return p == me and RunService:IsStudio() and workspace:GetAttribute("TestZeroHalo") == true
end
local function drop(p)
	local e = live[p]
	if e then if e.handle then e.handle:Destroy() end; live[p] = nil end
end
local function refresh(p: Player)
	local char = p.Character
	if not wants(p) or not char then return drop(p) end
	local e = live[p]
	if e and e.char == char and e.handle and e.handle._model then return end
	drop(p)
	local head = char:FindFirstChild("Head") or char:WaitForChild("Head", 5)
	if not head or p.Character ~= char or not wants(p) then return end
	local ok, h = pcall(ZeroHaloFX.Build, char, { others = p ~= me })
	if ok and h then live[p] = { handle = h, char = char } elseif not ok then warn("[ZeroHalo] " .. tostring(h)) end
end
local function watch(p: Player)
	p:GetAttributeChangedSignal(ATTR):Connect(function() refresh(p) end)
	p.CharacterAdded:Connect(function() task.wait(0.5); refresh(p) end)
	p.CharacterRemoving:Connect(function() drop(p) end)
	task.spawn(refresh, p)
end
for _, p in ipairs(Players:GetPlayers()) do watch(p) end
Players.PlayerAdded:Connect(watch)
Players.PlayerRemoving:Connect(drop)
if RunService:IsStudio() then workspace:GetAttributeChangedSignal("TestZeroHalo"):Connect(function() refresh(me) end) end

-- LOD every 0.5 s
task.spawn(function()
	while true do
		task.wait(0.5)
		local cam = workspace.CurrentCamera
		for p, e in pairs(live) do
			local head = e.char and e.char:FindFirstChild("Head")
			if head and cam then
				local d = (head.Position - cam.CFrame.Position).Magnitude
				e.handle:SetLOD(if p == me or d < FULL then 0 elseif d < MID then 1 else 2)
			end
		end
	end
end)

-- the flare on a CRITICAL rep: wrap Shared.VFX.LiftFX.Critical (one shared module table on this client)
task.spawn(function()
	local ok, LiftFX = pcall(require, Shared.VFX:WaitForChild("LiftFX", 10))
	if not ok or type(LiftFX) ~= "table" or type(LiftFX.Critical) ~= "function" or LiftFX._zeroHaloHooked then return end
	LiftFX._zeroHaloHooked = true
	local orig = LiftFX.Critical
	LiftFX.Critical = function(character, ...)
		local p = character and Players:GetPlayerFromCharacter(character)
		local e = p and live[p]
		if e and e.handle then e.handle:Flare() end
		return orig(character, ...)
	end
end)
