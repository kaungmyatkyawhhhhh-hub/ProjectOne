--[[
	GunShop (client, 27 Dec 2026): the ladder's storefront, the same page in the gun store (both sides) and in the station's locker
	room (police). A rack of the guns down the left, the one you look at big in the middle, what it can do and its price on
	the right. Game cash only, never Robux. Bought once, then TAKE as often as you like. The server decides (GunCall "pick", "all").
	  open(ask, state, locker, onTaken): state.own / state.has = { [id] = true } owned / carried now; onTaken(id, res, bought) after a buy
	  or a take (id "" = TAKE ALL)
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local G = require(Shared:WaitForChild("GunData"))
local UI = require(script.Parent:WaitForChild("UI"))
local Pack = require(script.Parent:WaitForChild("PackKit"))
local Audio = require(script.Parent:WaitForChild("Audio"))

local GunShop = {}
local player = Players.LocalPlayer
local new = Pack.new

local function q(pc: number, ph: number): number
	return if Pack.phone then ph else pc
end

-- its picture in the middle of `parent` (square with air above and below the gun, so it may be higher than its place), or its
-- name while there is none
local function picture(id: string, size: number, words: number, parent: Instance)
	local icon = G.Icons[id] or ""
	if icon ~= "" then
		new("ImageLabel", { Name = "Picture", BackgroundTransparency = 1, Image = icon, ScaleType = Enum.ScaleType.Fit, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(size, size), ZIndex = 5, Parent = parent })
	else
		Pack.text(G.Guns[id].name, words, 0, { Name = "Picture", ZIndex = 5, Parent = parent })
	end
end

function GunShop.open(ask: (string, any) -> any, state: any, locker: boolean, onTaken: (string, any, boolean) -> ())
	local police = player:GetAttribute("Officer") ~= nil
	local own: { [string]: boolean } = {}
	for id, yes in state.own do
		own[id] = yes
	end
	local order = G.shop(police)
	-- (TAKE ALL: only when two or more of his own lie here)
	local lying = 0
	for id, yes in own do
		if yes and not (state.has and state.has[id]) then
			lying += 1
		end
	end
	-- (first look: the cheapest one you don't have; all bought: the best)
	local look = order[#order]
	for _, id in order do
		if not own[id] then
			look = id
			break
		end
	end

	local win: any = nil
	local changed: RBXScriptConnection? = nil
	local busy = false
	local function close()
		if changed then
			changed:Disconnect()
			changed = nil
		end
		if win then
			win.back:Destroy()
			win = nil
		end
	end
	win = Pack.open(UI.screen(), if locker then "LOCKER ROOM" else "GUN STORE", close, { w = q(1080, 610), h = q(640, 330) }, { Icon = "bag" })
	local page = win.page
	local cash = Pack.text(UI.formatCash(UI.getCash()), q(32, 16), q(6, 3), { Name = "Cash", TextColor3 = Config.Theme.Money, TextXAlignment = Enum.TextXAlignment.Right, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -q(124, 56), 0, q(26, 10)), Size = UDim2.fromOffset(q(260, 130), q(50, 24)), ZIndex = 3, Parent = win.frame })

	-- the rack
	local rackW = q(236, 122)
	local each = 1 / #order
	local rack: { [string]: { glow: any, stroke: any, tag: any } } = {}
	local stage: any = nil
	local paint: () -> ()
	for i, id in order do
		local card = Pack.card(Pack.LOOK.grey, { Name = id, Position = UDim2.new(0, 0, (i - 1) * each, 0), Size = UDim2.new(0, rackW, each, -q(12, 6)), ZIndex = 3, Parent = page }, "TextButton")
		local e = q(3, 2)
		local glow = new("Frame", { Name = "Glow", BackgroundColor3 = Pack.PICKED, BorderSizePixel = 0, Position = UDim2.fromOffset(e, e), Size = UDim2.new(1, -2 * e, 1, -2 * e), Visible = false, ZIndex = 4, Parent = card })
		new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0.5), Parent = glow })
		picture(id, q(164, 86) * (if #order <= 4 then 1 elseif id == "kite" or id == "stungun" then 0.6 else 0.8), q(24, 14), card) -- (five cards are lower, and those two are high)
		local stroke = new("UIStroke", { Color = Pack.WHITE, Thickness = q(3, 2), Enabled = false, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = card })
		local tag = Pack.icon("check", q(30, 17), { Name = "Owned", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -q(8, 4), 1, -q(6, 3)), Visible = false, ZIndex = 6, Parent = card })
		rack[id] = { glow = glow, stroke = stroke, tag = tag }
		card.Activated:Connect(function()
			if look ~= id then
				look = id
				Audio.play("GunRack", 0.5)
				paint()
			end
		end)
	end

	-- id = "": everything of his own
	local function press(id: string)
		if busy then
			return
		end
		local bought = id ~= "" and not own[id]
		if bought and UI.getCash() < G.Guns[id].price then
			Audio.ui("Error")
			UI.toast("Not enough cash", Config.Theme.Warning)
			return
		end
		busy = true
		local res = if id == "" then ask("all", nil) else ask("pick", id)
		busy = false
		if type(res) == "table" and res.ok then
			close()
			onTaken(id, res, bought)
		else
			Audio.ui("Error")
			UI.toast(if type(res) == "table" and res.why == "cash" then "Not enough cash" else "Not here", Config.Theme.Warning)
		end
	end

	-- the big picture, the numbers, the button: made again for each gun
	paint = function()
		if not win then
			return
		end
		cash.Text = UI.formatCash(UI.getCash())
		for id, r in rack do
			r.stroke.Enabled, r.glow.Visible = id == look, id == look
			r.tag.Visible = own[id] == true
		end
		if stage then
			stage:Destroy()
		end
		local gun = G.Guns[look]
		local left = rackW + q(30, 14)
		stage = new("Frame", { Name = "Stage", BackgroundTransparency = 1, Position = UDim2.fromOffset(left, 0), Size = UDim2.new(1, -left, 1, 0), ZIndex = 3, Parent = page })
		Pack.text(gun.name, q(46, 25), q(9, 5), { Name = "Title", TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.new(0.55, 0, 0, q(54, 29)), ZIndex = 5, Parent = stage })
		Pack.text(gun.line, q(22, 12.5), 0, { Name = "Line", TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(0, q(54, 28)), Size = UDim2.new(1, 0, 0, q(32, 18)), ZIndex = 5, Parent = stage })
		-- (a soft light behind it, as behind the cars)
		local high = q(300, 152)
		local light = Pack.piece("shadow", nil, { Name = "Light", ImageColor3 = Color3.fromRGB(176, 186, 200), ImageTransparency = 0.6, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, q(68, 34)), Size = UDim2.fromOffset(high * 2, high), ZIndex = 3, Parent = stage })
		light.SliceScale = high / 114
		local place = new("Frame", { Name = "Big", BackgroundTransparency = 1, Position = UDim2.fromOffset(0, q(68, 34)), Size = UDim2.new(1, 0, 0, high), ZIndex = 5, Parent = stage })
		picture(look, q(400, 208), q(64, 34), place)
		local a, b, c = G.stats(look)
		local barsW = 0.5
		for i, row in { { "POWER", a }, { "SPEED", b }, { "RANGE", c } } do
			local y = -q(150, 78) + (i - 1) * q(52, 27)
			Pack.text(row[1] :: string, q(20, 11.5), 0, { TextXAlignment = Enum.TextXAlignment.Left, AnchorPoint = Vector2.new(0, 0), Position = UDim2.new(0, 0, 1, y), Size = UDim2.fromOffset(q(104, 58), q(34, 20)), ZIndex = 5, Parent = stage })
			local _, fill = Pack.bar({ Accent = "green", Name = "Bar" .. i, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, q(108, 60), 1, y + q(17, 10)), Size = UDim2.new(barsW, -q(108, 60), 0, q(18, 10)), ZIndex = 5, Parent = stage })
			fill.Size = UDim2.fromScale((row[2] :: number) / 10, 1)
		end
		local mine = own[look] == true
		local short = not mine and UI.getCash() < gun.price
		local x = barsW + 0.05
		Pack.text(if mine then "OWNED" else UI.formatCash(gun.price), q(38, 21), q(8, 4.5), { Name = "Price", TextColor3 = if mine then Pack.WHITE else Config.Theme.Money, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(x, 0, 1, -q(96, 52)), Size = UDim2.new(1 - x, 0, 0, q(48, 26)), ZIndex = 5, Parent = stage })
		local both = mine and lying > 1
		local wide, gap = (1 - x) / (if both then 2 else 1), if both then q(6, 3) else 0
		local button = Pack.button(if short then "off" else "go", if mine then "TAKE" else "BUY", q(32, 18), { Name = "Take", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(x, 0, 1, -q(8, 4)), Size = UDim2.new(wide, -gap, 0, q(80, 46)), ZIndex = 5, Parent = stage })
		if both then
			local all = Pack.button("go", "TAKE ALL", q(25, 14), { Name = "TakeAll", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(x + wide, gap, 1, -q(8, 4)), Size = UDim2.new(wide, -gap, 0, q(80, 46)), ZIndex = 5, Parent = stage })
			all.Activated:Connect(function()
				press("")
			end)
		end
		local id = look
		button.Activated:Connect(function()
			press(id)
		end)
	end
	paint()
	Audio.play("GunLocker", 0.6)
	changed = UI.cashChanged.Event:Connect(paint)
end

return GunShop
