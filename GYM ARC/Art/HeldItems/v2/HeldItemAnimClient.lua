-- HeldItemAnimClient (16 Dec 2026, owner: "we need animations for the item interactions too like equipping, holding,
-- unequipping, using"). Every client animates every character that holds a boost item (Tool with the BoostItem
-- attribute; ItemService.makeTool), with R15 joint Transforms written in Stepped (the same way as EmoteClient /
-- MachineClient, so it wins over Roblox's raised-arm "toolnone" animation):
--   EQUIP   0.5 s: the hand drops to the hip (grabbing it), then brings the item up into the hold with a small overshoot,
--           eyes on it.
--   HOLD    a relaxed carry in front of the belly (forearm level, the item upright), slow breathing sway.
--   USE     while the player's DrinkUntil runs (server: ItemService.startDrink): drinks (shaker, bottle, serums) = a chug
--           from the hold; tubs = the left hand twists the lid off, then a dry scoop (tub tipped to the mouth, head back),
--           lid back on. Returns to the hold.
--   UNEQUIP 0.4 s: from the hold the arm tucks to the hip and hangs down.
-- EmoteClient skips its own "Chug" for a character holding a boost item (this script does it).
-- Not while a machine, skate or show-off pose owns the body (root anchored / Skating / Pose attribute).
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Boosts = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("Boosts"))
local DRINK_SECONDS = Boosts.DrinkSeconds or 1.4

local rad, Angles = math.rad, CFrame.Angles
local JOINTS = {
	RShoulder = { "RightUpperArm", "RightShoulder" }, RElbow = { "RightLowerArm", "RightElbow" }, RWrist = { "RightHand", "RightWrist" },
	LShoulder = { "LeftUpperArm", "LeftShoulder" }, LElbow = { "LeftLowerArm", "LeftElbow" }, LWrist = { "LeftHand", "LeftWrist" },
	Neck = { "Head", "Neck" }, Waist = { "UpperTorso", "Waist" },
}
local KEYS = { "RShoulder", "RElbow", "RWrist", "LShoulder", "LElbow", "LWrist", "Neck", "Waist" }
local TUBS = { Creatine = true, ProteinPowder = true, Supplements = true, GainsSupp = true, StaminaSupp = true, StarterBoost = true,
	PreWorkout = true, ElitePreWorkout = true, MassGainer = true, WheyIsolate = true, BcaaRecovery = true }

local function smooth(x) x = math.clamp(x, 0, 1) return x * x * (3 - 2 * x) end
local function bump(x, a, b) return smooth((x - a) / (b - a)) end -- 0 before a, 1 after b

local function motor(character, key)
	local spec = JOINTS[key]
	local part = character:FindFirstChild(spec[1])
	local m = part and part:FindFirstChild(spec[2])
	return (m and (m:IsA("Motor6D") or m:IsA("AnimationConstraint"))) and m or nil
end

-- a pose = { key = {x, y, z} degrees }; missing keys = 0
local function pose(t) return t end
local function mix(a, b, w)
	local out = {}
	for _, k in ipairs(KEYS) do
		local p, q = a[k] or { 0, 0, 0 }, b[k] or { 0, 0, 0 }
		out[k] = { p[1] + (q[1] - p[1]) * w, p[2] + (q[2] - p[2]) * w, p[3] + (q[3] - p[3]) * w }
	end
	return out
end
local REST = pose({})
local function hold(now)
	local b = math.sin(now * 1.7)
	return pose({ RShoulder = { 24 + 1.5 * b, 0, -8 }, RElbow = { 66 + 2 * b, 0, 0 }, RWrist = { -6, 0, 4 }, Waist = { 0, -4, 0 } })
end
local GRAB = pose({ RShoulder = { -14, 0, 6 }, RElbow = { 28, 0, 0 }, RWrist = { 10, 0, 0 }, Neck = { -10, -12, 0 }, Waist = { 0, -6, 0 } })
local CHUG = function(tip, gulp)
	return pose({ RShoulder = { 85, 0, -50 }, RElbow = { 115, 0, 0 }, RWrist = { -(20 + 35 * tip), 0, 25 + 20 * tip },
		Neck = { 8 + 20 * tip + 4 * gulp, 0, 0 } })
end
-- tub: both hands at the chest, the left twists the lid
local TWIST = function(k)
	return pose({ RShoulder = { 48, 0, -22 }, RElbow = { 92, 0, 0 }, RWrist = { -4, 0, 0 },
		LShoulder = { 58, 0, 26 }, LElbow = { 104, 0, 0 }, LWrist = { 0, 28 * k, 0 }, Neck = { -14, 0, 0 } })
end
local SCOOP = function(tip, gulp)
	return pose({ RShoulder = { 92, 0, -48 }, RElbow = { 118, 0, 0 }, RWrist = { -(30 + 45 * tip), 0, 30 + 20 * tip },
		LShoulder = { 30, 0, 14 }, LElbow = { 70, 0, 0 }, Neck = { 10 + 24 * tip + 4 * gulp, 0, 0 } })
end

local function usePose(isTub, p, now)
	local h = hold(now)
	if not isTub then
		local up = smooth(p / 0.22) * smooth((1 - p) / 0.16)
		local tip = bump(p, 0.2, 0.62)
		local gulp = (math.sin(p * math.pi * 8) * 0.5 + 0.5) * tip
		return mix(h, CHUG(tip, gulp), up)
	end
	-- tub: 0-0.18 to the chest, 0.18-0.42 twist the lid (3 small turns), 0.42-0.82 the scoop, 0.82-1 back to the hold
	local chest = smooth(p / 0.18) * (1 - bump(p, 0.82, 1))
	local twist = math.sin(math.clamp((p - 0.18) / 0.24, 0, 1) * math.pi * 3)
	local scoop = bump(p, 0.4, 0.5) * (1 - bump(p, 0.76, 0.84))
	local tip = bump(p, 0.48, 0.7)
	local gulp = (math.sin(p * math.pi * 10) * 0.5 + 0.5) * tip
	local a = mix(h, TWIST(twist), chest)
	return mix(a, SCOOP(tip, gulp), scoop)
end

local states = {} -- [character] = { tool, isTub, phase, start, from }

local function boostTool(character)
	for _, c in ipairs(character:GetChildren()) do
		if c:IsA("Tool") and c:GetAttribute("BoostItem") then return c end
	end
	return nil
end

local function busy(character)
	local root = character:FindFirstChild("HumanoidRootPart")
	local who = Players:GetPlayerFromCharacter(character)
	return (root and root.Anchored) or character:GetAttribute("Pose") ~= nil or (who and who:GetAttribute("Skating") == true)
end

local function write(character, p)
	for _, k in ipairs(KEYS) do
		local m = motor(character, k)
		local v = p[k]
		if m and v then m.Transform = Angles(rad(v[1]), rad(v[2]), rad(v[3])) end
	end
end
local function release(character)
	for _, k in ipairs(KEYS) do local m = motor(character, k) if m then m.Transform = CFrame.identity end end
end

local function drinkProgress(character)
	local who = Players:GetPlayerFromCharacter(character)
	local untilT = who and who:GetAttribute("DrinkUntil")
	if type(untilT) ~= "number" then return nil end
	local left = untilT - Workspace:GetServerTimeNow()
	if left <= 0 or left > DRINK_SECONDS + 0.5 then return nil end
	return 1 - left / DRINK_SECONDS
end

local last = {} -- [character] = last pose written (for blends out)

RunService.Stepped:Connect(function()
	local now = os.clock()
	for _, plr in ipairs(Players:GetPlayers()) do
		local character = plr.Character
		if character and character.Parent then
			local st = states[character]
			local tool = boostTool(character)
			if tool and (not st or st.tool ~= tool) then
				st = { tool = tool, isTub = TUBS[tool:GetAttribute("BoostItem")] == true, phase = "equip", start = now }
				states[character] = st
			elseif not tool and st and st.phase ~= "unequip" then
				st.phase, st.start, st.from, st.tool = "unequip", now, last[character] or hold(now), nil
			end
			if st and busy(character) then
				states[character] = nil
				last[character] = nil
			elseif st then
				local t = now - st.start
				local p
				if st.phase == "equip" then
					if t < 0.18 then p = mix(REST, GRAB, smooth(t / 0.18))
					elseif t < 0.5 then
						local k = (t - 0.18) / 0.32
						local over = math.sin(k * math.pi) * 0.12 -- a small lift past the hold
						p = mix(GRAB, hold(now), smooth(k) + over)
					else st.phase, st.start = "hold", now; p = hold(now) end
				elseif st.phase == "unequip" then
					local k = t / 0.4
					if k >= 1 then
						states[character] = nil; last[character] = nil; release(character)
					else
						p = k < 0.45 and mix(st.from, GRAB, smooth(k / 0.45)) or mix(GRAB, REST, smooth((k - 0.45) / 0.55))
					end
				else
					local prog = drinkProgress(character)
					p = prog and usePose(st.isTub, prog, now) or hold(now)
				end
				if p then write(character, p); last[character] = p end
			end
		end
	end
	for character in pairs(states) do
		if not character.Parent then states[character] = nil; last[character] = nil end
	end
end)
