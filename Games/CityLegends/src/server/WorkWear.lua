--!strict
--[[
	WorkWear (server, 1 Jan 2027; Southwest Florida's workers are seen from far by their clothes): the work clothes of the hands-on
	jobs on the player's own character, for everybody to see: our own shirt and trousers pictures (WorkData.Wear, tools/jobs/
	work_wear.py) and a hat from ReplicatedStorage.WorkKit. His own shirt, trousers, layered clothes and hats wait in `kept` and
	come back after work; face, skin and bags stay his, hair too but under a helmet. Nothing here is saved. No picture yet: plain colours.
]]
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Data = require(Shared:WaitForChild("WorkData"))
local Outfits = require(Shared:WaitForChild("Outfits"))

local Wear = {}
type Kept = { id: string, look: any, body: Model, old: { Instance }, new: { Instance }, colors: { any }, rank: any? }
local kept: { [Player]: Kept } = {}
local BODY = { "TorsoColor3", "LeftLegColor3", "RightLegColor3" }

-- the shirt and trousers of his rank (player attribute DeptRank, server/Departments); without a rank the job's own
local function lookOf(player: Player, W: any): any
	return Data.clothes(W, player:GetAttribute("DeptRank"))
end
-- promoted into other clothes: on with them (server/Work.lua asks five times a second)
function Wear.stale(player: Player, id: string): boolean
	local k, W = kept[player], Data.Wear[id]
	return k ~= nil and W ~= nil and k.look ~= lookOf(player, W)
end

function Wear.off(player: Player)
	local k = kept[player]
	kept[player] = nil
	if not k then
		return
	end
	for _, x in k.new do
		x:Destroy()
	end
	Outfits.remove(k.body)
	local there = k.body.Parent ~= nil and player.Character == k.body
	for _, x in k.old do
		if there then
			x.Parent = k.body
		else
			x:Destroy()
		end
	end
	local colors = if there and #k.colors > 0 then k.body:FindFirstChildOfClass("BodyColors") :: any else nil
	if colors then
		for i, name in BODY do
			colors[name] = k.colors[i]
		end
	end
end

function Wear.on(player: Player, id: string)
	local body = player.Character
	local W = Data.Wear[id]
	Wear.off(player)
	if not body or not W then
		return
	end
	local look = lookOf(player, W)
	local k: Kept = { id = id, look = look, body = body, old = {}, new = {}, colors = {} }
	kept[player] = k
	for _, x in body:GetChildren() do
		local away = x:IsA("Shirt") or x:IsA("Pants") or x:IsA("ShirtGraphic")
		if x:IsA("Accessory") then
			local handle = x:FindFirstChild("Handle")
			local cloth = handle ~= nil and handle:FindFirstChildOfClass("WrapLayer") ~= nil and x.AccessoryType ~= Enum.AccessoryType.Hair
			away = cloth or (W.hat ~= nil and x.AccessoryType == Enum.AccessoryType.Hat)
				or ((W.hat == "FireHelmet" or W.hat == "HardHat") and x.AccessoryType == Enum.AccessoryType.Hair) -- (it came through the shell)
		end
		if away then
			x.Parent = nil
			table.insert(k.old, x)
		end
	end
	if look.shirt ~= 0 and look.pants ~= 0 then
		local shirt, pants = Instance.new("Shirt"), Instance.new("Pants")
		shirt.ShirtTemplate, pants.PantsTemplate = "rbxassetid://" .. look.shirt, "rbxassetid://" .. look.pants
		shirt.Name, pants.Name = "WorkShirt", "WorkPants"
		shirt.Parent, pants.Parent = body, body
		table.insert(k.new, shirt)
		table.insert(k.new, pants)
	else
		local colors = body:FindFirstChildOfClass("BodyColors") :: any
		if colors then
			for i, name in BODY do
				k.colors[i] = colors[name]
				colors[name] = if i == 1 then W.top else W.legs
			end
		end
	end
	local kit = ReplicatedStorage:FindFirstChild("WorkKit")
	local src = if W.hat and kit then kit:FindFirstChild(W.hat) else nil
	local head = body:FindFirstChild("Head")
	if src and src:IsA("BasePart") and head and head:IsA("BasePart") then
		local hat = src:Clone()
		local size = math.clamp(head.Size.X / 1.2, 0.7, 1.5)
		hat.Name, hat.Size = "WorkHat", src.Size * size
		hat.Anchored, hat.CanCollide, hat.CanQuery, hat.CanTouch, hat.Massless = false, false, false, false, true
		local w = Instance.new("Weld")
		w.Part0, w.Part1 = head, hat
		-- (the kit's hat: its rim a little over the brow; `at` = the middle of its box from the top of the head)
		w.C0 = CFrame.new(0, head.Size.Y / 2, 0) * CFrame.new(W.at * size)
		w.Parent = hat
		hat.Parent = body
		table.insert(k.new, hat)
	end
	if W.gear then
		Outfits.wear(body, (player:GetAttribute("DeptRank") :: number?) or 1)
	end
end

-- the police have no shifts (server/Work): dressed as long as he is police, by his rank (attributes of server/Departments)
local function police(player: Player)
	local is = player:GetAttribute("Dept") == "police"
	local k = kept[player]
	if is and player.Character then
		if not k or k.id ~= "police" or k.body ~= player.Character or k.rank ~= player:GetAttribute("DeptRank") then
			Wear.on(player, "police")
			if kept[player] then
				kept[player].rank = player:GetAttribute("DeptRank")
			end
		end
	elseif k and k.id == "police" then
		Wear.off(player)
	end
end
function Wear.start()
	local function add(player: Player)
		local waits = false
		local function soon()
			if not waits then -- (Departments sets several attributes in a row; a new body still gets its clothes)
				waits = true
				task.delay(0.6, function()
					waits = false
					if player.Parent then
						police(player)
					end
				end)
			end
		end
		player:GetAttributeChangedSignal("Dept"):Connect(soon)
		player:GetAttributeChangedSignal("DeptRank"):Connect(soon)
		player.CharacterAppearanceLoaded:Connect(soon)
		soon()
	end
	Players.PlayerAdded:Connect(add)
	for _, player in Players:GetPlayers() do
		add(player)
	end
end

function Wear.forget(player: Player)
	local k = kept[player]
	kept[player] = nil
	if k then
		for _, x in k.old do
			x:Destroy()
		end
	end
end

return Wear
