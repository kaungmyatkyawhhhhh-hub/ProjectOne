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
local UI = require(script.Parent:WaitForChild("UI"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local Pack = require(script.Parent:WaitForChild("PackKit"))

local Theme = Config.Theme
local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

local BankClient = {}

local function formatCash(n: number): string
	local s = tostring(math.floor(n))
	local f = s:reverse():gsub("(%d%d%d)", "%1,"):reverse()
	if f:sub(1, 1) == "," then
		f = f:sub(2)
	end
	return "$" .. f
end

function BankClient.init()
	local remotes = ReplicatedStorage:WaitForChild("Remotes")
	local event = remotes:WaitForChild("BankEvent") :: RemoteEvent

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
	Pack.icon("bag", 27, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 5, 0.46, 0), ZIndex = 2, Parent = card })
	local loot = Pack.text("", 15, 0, { TextColor3 = Pack.MONEY, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(40, 2), Size = UDim2.new(1, -56, 0, 18), ZIndex = 2, Parent = card })
	local hint = Pack.text("", 10.5, 0, { FontFace = Pack.FONT_BOLD, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(40, 18), Size = UDim2.new(1, -46, 0, 14), ZIndex = 2, Parent = card })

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
	Pack.icon("up", size, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ZIndex = 2, Parent = arrow })

	local midY, reach = if UI.isTouch then 0.56 else 0.52, if UI.isTouch then 0.13 else 0.2 -- (24 Dec: under the loot card, not across its words)

	-- (owner, 2026-11-21) the drop-off's ring, beam and DROP-OFF text show only while you carry loot
	local marker: Model? = nil
	local markerShown: boolean? = nil
	local markerN = 0
	local function showMarker(on: boolean)
		if not (marker and marker.Parent) then
			local city = workspace:FindFirstChild("City")
			marker = (city and city:FindFirstChild("Dropoff") or workspace:FindFirstChild("Dropoff")) :: Model?
			markerShown = nil
			if not marker then
				return
			end
		end
		-- (parts streamed back in come back visible: the child count tells)
		local n = #(marker :: Model):GetChildren()
		if on == markerShown and n == markerN then
			return
		end
		markerShown, markerN = on, n
		for _, d in (marker :: Model):GetDescendants() do
			if d:IsA("BillboardGui") then
				d.Enabled = on
			elseif d:IsA("BasePart") and (d.Name == "Marker" or d.Name == "Beam") then
				d.LocalTransparencyModifier = if on then 0 else 1
			end
		end
	end

	RunService.RenderStepped:Connect(function()
		local amount = (player:GetAttribute("Loot") :: number?) or 0
		local drop = workspace:GetAttribute("Dropoff") :: Vector3?
		showMarker(amount > 0)
		gui.Enabled = not (UI.modalOpen or Pack.isUp()) and player.PlayerGui:FindFirstChild("PhotoMode") == nil -- (24 Dec: never over an open window)
		if amount <= 0 or not drop then
			card.Visible = false
			arrow.Visible = false
			hidden = false
			return
		end
		card.Visible = not hidden
		loot.Text = "LOOT  " .. formatCash(amount)
		local here = camera.CFrame.Position
		local dist = Vector3.new(drop.X - here.X, 0, drop.Z - here.Z).Magnitude
		hint.Text = (if player:GetAttribute("CopNear") then "Lose the cops, then " else "") .. string.format("drop-off %d m", math.floor(dist / 3))
		-- the arrow: towards the drop-off, around the middle of the screen
		local look = camera.CFrame.LookVector
		local flatLook = Vector3.new(look.X, 0, look.Z).Unit
		local to = Vector3.new(drop.X - here.X, 0, drop.Z - here.Z).Unit
		local ang = math.atan2(flatLook:Cross(to).Y, flatLook:Dot(to))
		arrow.Visible = dist > 30
		arrow.Rotation = -math.deg(ang)
		arrow.Position = UDim2.new(0.5 + math.sin(-ang) * 0.12, 0, midY - math.cos(ang) * reach, 0)
	end)

	event.OnClientEvent:Connect(function(info)
		if type(info) ~= "table" then
			return
		end
		if info.kind == "robbery" then
			UI.toast(`{info.by} is robbing the CB Bank!`, Theme.Danger)
		elseif info.kind == "grab" then
			UI.popup("CASH GRABBED", tonumber(info.amount) or 0, Theme.Money)
			Audio.cutUp(2, "CASH")
		elseif info.kind == "full" then
			UI.toast("Your bag is full: get to the drop-off", Theme.Warning)
		elseif info.kind == "losecops" then
			UI.toast("Lose the cops first!", Theme.Warning)
		elseif info.kind == "paid" then
			UI.popup("HEIST COMPLETE", tonumber(info.amount) or 0, Theme.Money)
			Audio.cutUp(5, "HEIST")
		elseif info.kind == "lost" then
			-- (24 Dec) after the BUSTED banner (client/Police.lua), not on top of it
			task.delay(3.6, UI.toast, "Busted: the loot is gone", Theme.Danger)
		end
	end)
end

return BankClient
