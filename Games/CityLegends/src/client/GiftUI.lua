--[[
	GiftUI (client): a pass for another player in this server, from the small gift button on the shop's pass cards (MenuShop).
	Pick who, then Roblox's buy window. The server (Store.giftCall) says who can get it and hands it over; a paid gift that
	found nobody (the friend had it already) is kept, and the next pick here sends it without paying again.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Pack = require(script.Parent:WaitForChild("PackKit"))
local UI = require(script.Parent:WaitForChild("UI"))
local Items = require(script.Parent:WaitForChild("ShopItems"))

local GiftUI = {}
local player = Players.LocalPlayer
GiftUI.back = nil :: ((any) -> ())? -- (the shop: set by MenuShop)

local function q(pc: number, ph: number): number
	return if Pack.phone then ph else pc
end

-- M = the menu, key = "cash2x" ...
function GiftUI.open(M: any, key: string)
	local item, own = Items.of("gift_" .. key), Items.of(key)
	if not (item and own and item.pass) then
		return
	end
	local pass = item.pass :: string
	local win = M.window("GIFT", function()
		if GiftUI.back then
			GiftUI.back(M)
		end
	end)
	local new = Pack.new
	local page = win.page
	local paid = ((player:GetAttribute("GiftCredit" .. pass) :: number?) or 0) > 0
	local head = Pack.text(own.name .. (if paid then ": your gift is paid, pick who gets it" else ": pick who gets it"), q(30, 15), q(7, 4), { Name = "Head", TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.new(1, 0, 0, q(48, 24)), Parent = page })
	Pack.fitLine(head, function()
		return Pack.textSize(q(30, 15))
	end, 9)
	local edge, gap, top = q(6, 3), q(16, 8), q(60, 32)
	local cols = 3
	local w, h = math.floor((win.w - gap * (cols - 1) - q(16, 8)) / cols), q(150, 78)
	local list = new("ScrollingFrame", { Name = "Players", BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(-edge, top - edge), Size = UDim2.new(1, 2 * edge, 1, 2 * edge - top), ScrollBarThickness = q(8, 4), ScrollBarImageColor3 = Pack.SCROLL, ZIndex = 2, Parent = page })
	local n = 0
	for _, p in Players:GetPlayers() do
		if p == player then
			continue
		end
		local c = Pack.card(Pack.LOOK.grey, { Name = "P" .. p.UserId, Position = UDim2.fromOffset(edge + (n % cols) * (w + gap), edge + math.floor(n / cols) * (h + gap)), Size = UDim2.fromOffset(w, h), ZIndex = 2, Parent = list })
		n += 1
		local face = h - q(24, 12)
		new("ImageLabel", { Name = "Face", BackgroundTransparency = 1, Image = "rbxthumb://type=AvatarHeadShot&id=" .. p.UserId .. "&w=150&h=150", Position = UDim2.fromOffset(q(12, 6), q(12, 6)), Size = UDim2.fromOffset(face, face), ZIndex = 3, Parent = c })
		local x = face + q(28, 14)
		local name = Pack.text(p.DisplayName, q(26, 13.5), q(6, 3.4), { Name = "Who", TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(x, q(12, 5)), Size = UDim2.fromOffset(w - x - q(12, 6), q(38, 20)), ZIndex = 3, Parent = c })
		Pack.fitLine(name, function()
			return Pack.textSize(q(26, 13.5))
		end, 8)
		local b, word = Pack.button("go", if paid then "SEND" else "...", q(28, 16), { Name = "Send", Position = UDim2.fromOffset(x, h - q(78, 48)), Size = UDim2.fromOffset(w - x - q(14, 7), q(64, 42)), ZIndex = 3, Parent = c })
		if not paid then
			Items.price(item, function(price)
				if b.Parent then
					word.Text = if price then Items.ROBUX .. " " .. M.comma(price) else "UNAVAILABLE"
				end
			end)
		end
		M.focus(b, function()
			if not paid and not Items.known(item) then
				return
			end
			local ok, r = pcall(function()
				return ReplicatedStorage.Remotes.GiftCall:InvokeServer(if paid then "send" else "choose", pass, p.UserId)
			end)
			if not (ok and type(r) == "table" and r.ok) then
				UI.toast(if ok and type(r) == "table" and r.message then r.message else "Try again", Pack.RED)
			elseif paid then
				UI.toast("Gift sent. Thank you!", Pack.MONEY)
				if page.Parent and GiftUI.back then
					GiftUI.back(M)
				end
			else
				Items.buy(item, "gift")
			end
		end)
	end
	if n == 0 then
		Pack.text("Nobody else is here right now. Play with a friend, then gift it.", q(28, 14), 0, { Name = "Nobody", TextWrapped = true, Size = UDim2.new(1, 0, 0.6, 0), Parent = page })
	end
	list.CanvasSize = UDim2.fromOffset(0, math.ceil(n / cols) * (h + gap) - gap + 2 * edge)
end

return GiftUI
