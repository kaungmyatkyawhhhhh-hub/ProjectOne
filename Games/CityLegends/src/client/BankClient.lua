--[[
	BankClient
	The robbery on screen: the bag you carry ("LOOT $45,000"), an arrow and distance to the
	drop-off, and the messages (robbery in progress, bag full, lose the cops first, paid, lost).
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local BaseData = require(Shared:WaitForChild("BaseData"))
local Ask = require(script.Parent:WaitForChild("Ask"))
local UI = require(script.Parent:WaitForChild("UI"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local Pack = require(script.Parent:WaitForChild("PackKit"))
local TopRow = require(script.Parent:WaitForChild("TopRow"))
local GoalLight = require(script.Parent:WaitForChild("GoalLight"))
local RobClient = require(script.Parent:WaitForChild("RobClient"))
local RobCards = require(script.Parent:WaitForChild("RobCards"))

local Theme = Config.Theme
local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

local BankClient = {}

local formatCash = UI.formatCash

function BankClient.init()
	local event = Ask.remote("BankEvent")
	if not event then
		return
	end

	local gui = Instance.new("ScreenGui")
	gui.Name = "BankHUD"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 11
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = player:WaitForChild("PlayerGui")

	-- (24 Dec, the Myanmar City look) the same tile as the daily streak: bag, cash, how far. Under the police bar and
	-- scaled like it (client/Police.lua: stars, clock and catch bar take the top 92)
	local top = Pack.scaled({ Name = "Top", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = UDim2.fromOffset(340, 140), Parent = gui }, if UI.isTouch then 1 else 1.7)
	-- (a small phone: a little to the right, or its left end lies on the MENU tile, which ends at 254)
	local cam = workspace.CurrentCamera
	local aside = if UI.isTouch and cam then math.clamp(254 + 140 - cam.ViewportSize.X / Pack.scaleNow() / 2, 0, 60) else 0
	local card = Pack.piece("tile", 2.5, { Name = "Loot", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, aside, 0, 104), Size = UDim2.fromOffset(280, 36), Visible = false, Parent = top })
	TopRow.add("Loot", card)
	Pack.icon("bag", 27, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 5, 0.46, 0), ZIndex = 2, Parent = card })
	local loot = Pack.text("", 15, 0, { TextColor3 = Pack.MONEY, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(40, 2), Size = UDim2.new(1, -56, 0, 18), ZIndex = 2, Parent = card })
	local hint = Pack.text("", 10.5, 0, { FontFace = Pack.FONT_BOLD, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(40, 18), Size = UDim2.new(1, -46, 0, 14), ZIndex = 2, Parent = card })

	-- (26 Dec) the clock: until the shutter is down, then until the bag loses value (green, red at the end; it flashes while
	-- the bag runs empty)
	local clock = Pack.text("", 21, 4, { Name = "Clock", TextXAlignment = Enum.TextXAlignment.Right, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -20, 0, 0), Size = UDim2.new(0, 70, 0.92, 0), Visible = false, ZIndex = 2, Parent = card })
	Pack.fitLine(hint, function()
		return Pack.textSize(10.5)
	end)
	local function timeLeft(): (number?, boolean) -- (seconds, the shutter's?)
		local now = workspace:GetServerTimeNow()
		for _, id in { "bank", "gems" } do
			local ends = workspace:GetAttribute("Shutter_" .. id)
			if type(ends) == "number" and player:GetAttribute("Trapped") == id then -- (inside: server/Rob)
				return ends - now, true
			end
		end
		local melt = if player:GetAttribute("InTrolley") or player:GetAttribute("InBlackout") then nil else player:GetAttribute("LootMelt") -- (the drive begins outside)
		return if type(melt) == "number" then melt - now else nil, false
	end

	-- closeable (owner, 2026-10-23): hidden until the next haul; the arrow still points the way
	local hidden = false
	local close = Pack.new("TextButton", { Name = "Close", BackgroundTransparency = 1, Text = "", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -2, 0, 2), Size = UDim2.fromOffset(34, 34), ZIndex = 4, Parent = card })
	Pack.piece("x", nil, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(17, 17), ZIndex = 5, Parent = close })
	close.Activated:Connect(function()
		hidden = true
	end)

	-- an arrow at the screen edge pointing to the drop-off
	-- (24 Dec: white on a dark one a little bigger, like the race's)
	local size = if UI.isTouch then 32 else 54
	local arrow = Pack.icon("up", size * 1.34, { Name = "Way", AnchorPoint = Vector2.new(0.5, 0.5), ImageColor3 = Pack.INK, ImageTransparency = 0.25, Visible = false, Parent = gui })
	Pack.icon("up", size, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ImageColor3 = if GoalLight.On then GoalLight.COLOR else Pack.WHITE, ZIndex = 2, Parent = arrow })

	local midY, reach = if UI.isTouch then 0.56 else 0.52, if UI.isTouch then 0.13 else 0.2 -- (24 Dec: under the loot card, not across its words)

	-- (owner, 2026-11-21) the drop-off's ring, beam and DROP-OFF text show only while you carry loot
	local markers: { [string]: { model: Instance?, shown: boolean?, n: number } } = { Dropoff = { n = 0 }, Dropoff2 = { n = 0 }, Dropoff3 = { n = 0 } } -- (3 = the base: no marker of its own)
	local function showMarker(name: string, on: boolean)
		local mk = markers[name]
		if not (mk.model and mk.model.Parent) then
			local city = workspace:FindFirstChild("City")
			mk.model = city and city:FindFirstChild(name) or workspace:FindFirstChild(name)
			mk.shown = nil
			if not mk.model then
				return
			end
		end
		-- (parts streamed back in come back visible: the child count tells)
		local n = #(mk.model :: Instance):GetChildren()
		if on == mk.shown and n == mk.n then
			return
		end
		mk.shown, mk.n = on, n
		for _, d in (mk.model :: Instance):GetDescendants() do
			if d:IsA("BillboardGui") then
				d.Enabled = on
			elseif d:IsA("BasePart") and (d.Name == "Marker" or d.Name == "Beam") then
				d.LocalTransparencyModifier = if on and not (d.Name == "Beam" and GoalLight.On) then 0 else 1
			end
		end
	end

	-- (26 Dec) two of them: the nearer one, and it stays that one until the other is a good deal nearer
	-- (1 Jan 2027) a first bag goes to the base, if that isn't too far: he sees the place once
	local function nearest(here: Vector3): Vector3?
		local base = workspace:GetAttribute("Dropoff3")
		if typeof(base) == "Vector3" and player:GetAttribute("BaseNew") and Vector3.new(base.X - here.X, 0, base.Z - here.Z).Magnitude < BaseData.FirstFar then
			return base
		end
		local best, bestD = nil, math.huge
		for name in markers do
			local p = workspace:GetAttribute(name)
			if typeof(p) == "Vector3" then
				local d = Vector3.new(p.X - here.X, 0, p.Z - here.Z).Magnitude * (if p == UI.dropAt then 0.8 else 1)
				if d < bestD then
					best, bestD = p, d
				end
			end
		end
		return best
	end

	local lastAmount = 0
	RunService.RenderStepped:Connect(function()
		local amount = (player:GetAttribute("Loot") :: number?) or 0
		local here = camera.CFrame.Position
		local drop = if amount > 0 then nearest(here) else nil
		UI.dropAt = drop -- (the map's green $: client/Minimap)
		if drop then
			GoalLight.set("dropoff", drop) -- (the same place again costs nothing)
		else
			GoalLight.clear("dropoff")
		end
		for name in markers do
			showMarker(name, drop ~= nil and workspace:GetAttribute(name) == drop)
		end
		if amount < lastAmount and amount > 0 then
			loot.TextColor3 = Pack.RED
			UI.kit.tween(loot, 0.8, { TextColor3 = Pack.MONEY })
		end
		lastAmount = amount
		gui.Enabled = not (UI.modalOpen or Pack.isUp()) and player.PlayerGui:FindFirstChild("PhotoMode") == nil -- (24 Dec: never over an open window)
		if (not drop and not player:GetAttribute("Trapped")) or player:GetAttribute("Lockup") then -- (27 Dec: it stood under BUSTED)
			card.Visible = false
			arrow.Visible = false
			hidden = false
			return
		end
		card.Visible = not hidden
		loot.Text = "LOOT  " .. formatCash(amount)
		local left, shutter = timeLeft()
		if clock.Visible ~= (left ~= nil) then
			clock.Visible = left ~= nil
			hint.Size = UDim2.new(1, if left then -104 else -46, 0, 14) -- (its words end before the clock)
		end
		if left then
			local s = math.max(0, math.ceil(left))
			clock.Text = string.format("%d:%02d", s // 60, s % 60)
			clock.TextColor3 = if left > 15 then Pack.MONEY else Pack.RED
			clock.TextTransparency = if left <= 0 and os.clock() % 0.8 > 0.5 then 0.7 else 0
		end
		if not drop then -- (inside with an empty bag: the shutter's clock runs already)
			hint.Text = "Out before the shutter is down"
			arrow.Visible = false
			return
		end
		local dist = Vector3.new(drop.X - here.X, 0, drop.Z - here.Z).Magnitude
		hint.Text = if shutter then "Out before the shutter is down" else (if player:GetAttribute("CopNear") then "Lose the cops, then " else "") .. (if drop == workspace:GetAttribute("Dropoff3") then "hideout " else "drop-off ") .. UI.distText(dist)
		-- the arrow: towards the drop-off, around the middle of the screen
		local look = camera.CFrame.LookVector
		local flatLook = Vector3.new(look.X, 0, look.Z).Unit
		local to = Vector3.new(drop.X - here.X, 0, drop.Z - here.Z).Unit
		local ang = math.atan2(flatLook:Cross(to).Y, flatLook:Dot(to))
		arrow.Visible = dist > 30 and not RobCards.hands -- (not over what his hands do)
		arrow.Rotation = -math.deg(ang)
		arrow.Position = UDim2.new(0.5 + math.sin(-ang) * 0.12, 0, midY - math.cos(ang) * reach, 0)
	end)

	event.OnClientEvent:Connect(function(info)
		if type(info) ~= "table" then
			return
		end
		if info.kind == "robbery" then
			if info.by ~= player.DisplayName then -- (not over his own hands)
				UI.toast(`{info.by} is robbing the CB Bank!`, Theme.Danger)
			end
		elseif info.kind == "grab" then
			UI.gotLoot(tonumber(info.amount) or 0)
			Audio.cutUp(2, "CASH")
		elseif info.kind == "full" then
			UI.toast("Your bag is full: get to the drop-off", Theme.Warning)
			Audio.play("RobFull", 0.8)
		elseif info.kind == "losecops" then
			UI.toast("Lose the cops first!", Theme.Warning)
		elseif info.kind == "paid" then
			if type(info.lines) == "table" then
				RobClient.paid(tonumber(info.amount) or 0, info.lines)
			else
				UI.popup("HEIST COMPLETE", tonumber(info.amount) or 0, Theme.Money)
			end
			Audio.cutUp(5, "HEIST")
		elseif info.kind == "lost" then
			-- (24 Dec) after the BUSTED banner (client/Police.lua), not on top of it
			task.delay(3.6, UI.toast, "Busted: the loot is gone", Theme.Danger)
		end
	end)
end

return BankClient
