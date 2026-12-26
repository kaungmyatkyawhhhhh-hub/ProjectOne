--[[
	CrimeClient (24 Dec 2026; see server/Crime.lua): the lockup on your screen and the crime messages.
	  * attribute Lockup (server time of release): the screen fades, you stand in the lockup, a card shows the time left,
	    the lock you are picking (attribute Picks) and the bail button (attribute Bail)
	  * CrimeEvent: free / spotted / atm (you), robbery (police players: where to go)
	The catch bar, police lights and sirens are in client/Police.lua.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local CD = require(Shared:WaitForChild("CrimeData"))
local UI = require(script.Parent:WaitForChild("UI"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local Driving = require(script.Parent:WaitForChild("Driving"))
local OnFoot = require(script.Parent:WaitForChild("OnFoot"))
local Minimap = require(script.Parent:WaitForChild("Minimap"))
local DayCycle = require(script.Parent:WaitForChild("DayCycle"))
local Pack = require(script.Parent:WaitForChild("PackKit"))
local StreetLife = require(script.Parent:WaitForChild("YangonStreetLife"))

local Theme = Config.Theme
local player = Players.LocalPlayer

local CrimeClient = {}

local call: RemoteFunction
local card: Frame? = nil
local inside = false -- (on your feet in the lockup: not yet while the BUSTED words are up)
local timeText: TextLabel
local pickText: TextLabel
local bailText: TextLabel
local pips: { any } = {}

-- (24 Dec, the Myanmar City look) the time big, one bar per pick, bail in green; away while a window is open
local function buildCard(): Frame
	local at = if UI.isTouch then (Pack.mid(320)) else 0
	local c = Pack.scaled({ Name = "LockupCard", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, at, 0, 8), Size = UDim2.fromOffset(300, 84), Visible = false, Parent = UI.screen() }, if UI.isTouch then 1 else 1.7)
	local tile = Pack.piece("tile", 2.5, { Name = "Tile", Size = UDim2.fromScale(1, 1), ZIndex = 20, Parent = c })
	timeText = Pack.text("", 19, 0, { TextColor3 = Pack.WHITE, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(12, 5), Size = UDim2.new(1, -24, 0, 22), ZIndex = 21, Parent = tile })
	Pack.text("Hold the back door while the lamp is green", 11.5, 0, { FontFace = Pack.FONT_BOLD, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(12, 27), Size = UDim2.new(1, -24, 0, 16), ZIndex = 21, Parent = tile })
	pickText = Pack.text("", 14, 0, { TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(12, 47), Size = UDim2.fromOffset(110, 16), ZIndex = 21, Parent = tile })
	for i = 1, CD.Lockup.Picks do
		local _, fill = Pack.bar({ Position = UDim2.fromOffset(14 + (i - 1) * 34, 67), Size = UDim2.fromOffset(28, 7), ZIndex = 21, Parent = tile }, 2)
		fill.ZIndex = 22
		pips[i] = fill
	end
	local bailButton, word = Pack.button("green", "", 14, { Name = "Bail", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -8, 1, -7), Size = UDim2.fromOffset(166, 33), ZIndex = 21, Parent = tile })
	Pack.paint(bailButton, "green", 2.5)
	bailText = word
	local asking = false
	bailButton.Activated:Connect(function()
		if asking then
			return
		end
		asking = true
		local ok, res = pcall(function()
			return call:InvokeServer("bail")
		end)
		if ok and type(res) == "table" and res.ok then
			Audio.ui("Confirm")
		else
			Audio.ui("Error")
			UI.toast("Not enough cash", Theme.Warning)
		end
		task.wait(0.5)
		asking = false
	end)
	return c
end

local function refresh()
	local free = player:GetAttribute("Lockup")
	local c = card
	if type(free) ~= "number" then
		inside = false
		if c then
			c.Visible = false
		end
		return
	end
	if not c then
		c = buildCard()
		card = c
	end
	local left = math.max(0, math.ceil(free - workspace:GetServerTimeNow()))
	timeText.Text = string.format("LOCKUP: OUT IN %d:%02d", left // 60, left % 60)
	pickText.Text = string.format("LOCK %d/%d", (player:GetAttribute("Picks") :: number?) or 0, CD.Lockup.Picks)
	for i, fill in pips do
		fill.Size = UDim2.fromScale(if i <= ((player:GetAttribute("Picks") :: number?) or 0) then 1 else 0, 1)
	end
	bailText.Text = "PAY BAIL " .. UI.formatCash((player:GetAttribute("Bail") :: number?) or 0)
	c.Visible = inside and not (UI.modalOpen or Pack.isUp())
end

-- the room is lit for the night, and the camera stays inside it
local zoomBefore: number? = nil
local function inRoom(on: boolean)
	if on and not zoomBefore then
		zoomBefore = player.CameraMaxZoomDistance
		player.CameraMaxZoomDistance = 7
		DayCycle.override = 22
	elseif not on and zoomBefore then
		player.CameraMaxZoomDistance = zoomBefore :: number
		zoomBefore = nil
		DayCycle.override = nil
	end
end

-- arrested: the BUSTED banner over the street, then black, then on your feet in the lockup
local entering = 0
local function enter()
	entering += 1
	local my = entering
	task.wait(1)
	UI.fade(true, 0.35)
	local deadline = os.clock() + 9
	local there = false
	while not there and os.clock() < deadline and player:GetAttribute("Lockup") do
		task.wait(0.1)
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
		there = root ~= nil and (root.Position - CD.Lockup.At.Position).Magnitude < CD.Lockup.Leash
	end
	if my ~= entering or not player:GetAttribute("Lockup") then
		return
	end
	if Driving.isDriving() then
		Driving.park()
	end
	OnFoot.footMode()
	inRoom(true)
	inside = true
	refresh()
	UI.fade(false, 0.4)
end

local function onEvent(info: any)
	if type(info) ~= "table" then
		return
	end
	if info.kind == "free" then
		entering += 1
		refresh()
		-- (Main.client's tryAttach puts you in the car and fades back in; this is only for when no car comes)
		UI.fade(true, 0.3)
		inRoom(false)
		if info.how == "bail" then
			UI.toast("Bail paid: you're out", Theme.Money)
		elseif info.how == "time" then
			UI.toast("You're out: drive safe", Theme.Money)
		end
		task.delay(14, function()
			if not player:GetAttribute("Lockup") then
				UI.fade(false, 0.3)
			end
		end)
	elseif info.kind == "spotted" then
		Audio.ui("Error")
		UI.toast("The guard saw you: start again", Theme.Danger)
	elseif info.kind == "atm" then
		UI.gotLoot(tonumber(info.amount) or 0)
		if info.quiet then
			UI.popup("NO ALARM", 0, Theme.Money)
		end
		Audio.cutUp(2, "CASH")
	elseif info.kind == "alarm" then
		-- (26 Dec) an ATM's alarm: the people near it run
		if typeof(info.pos) == "Vector3" and (workspace.CurrentCamera.CFrame.Position - info.pos).Magnitude < 300 then
			pcall(StreetLife.scare, info.pos, 90, Vector3.xAxis)
		end
	elseif info.kind == "robbery" then
		UI.toast("ROBBERY: " .. tostring(info.name), Theme.Danger)
		Audio.play("CameraFlash", 0.4)
		if typeof(info.pos) == "Vector3" then
			Minimap.setWaypoint(info.pos, true)
		end
	end
end

function CrimeClient.init()
	if Config.activeMap() ~= "Yangon" then
		return
	end
	local remotes = ReplicatedStorage:WaitForChild("Remotes")
	call = remotes:WaitForChild("CrimeCall", 20) :: RemoteFunction
	local event = remotes:WaitForChild("CrimeEvent", 20) :: RemoteEvent
	event.OnClientEvent:Connect(onEvent)
	player:GetAttributeChangedSignal("Lockup"):Connect(function()
		if player:GetAttribute("Lockup") then
			enter()
		else
			refresh()
		end
	end)
	player:GetAttributeChangedSignal("Picks"):Connect(function()
		if ((player:GetAttribute("Picks") :: number?) or 0) > 0 then
			Audio.ui("Confirm")
		end
		if card then
			refresh()
		end
	end)
	task.spawn(function()
		while true do
			task.wait(0.5)
			if card then
				refresh()
			end
		end
	end)
end

return CrimeClient
