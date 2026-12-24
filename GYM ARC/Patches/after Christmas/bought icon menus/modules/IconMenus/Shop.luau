-- IconMenus.Shop: what Shared/UI/GlowStore draws differently with the bought icons (switch IconShop). Prices, products and the buying stay in StoreClient.
local Shared = script.Parent.Parent.Parent
local M = require(script.Parent)
local IconArt = require(Shared.Config.IconArt)
local C = M.Color
local LEFT = Enum.TextXAlignment.Left
local Shop = {}
Shop.Tab = { Passes = { "Best", "crown" }, Auras = { "Auras", "star_fire" }, Boosts = { "Boosts", "bolt" }, Bundles = { "Packs", "chest_open" } }
-- the fewest words: a big one, then a small one (the item's own page says it all)
Shop.Words = { DoubleGains = { "2x", "EXP", C.Sky }, DoubleCoins = { "2x", "Coins", C.Coin }, Pumped = { "Pumped", "+15% EXP" }, AutoLift = { "Auto Rep", "Lifts for you" }, VIP = { "VIP", "+25% coins" } }
-- (bright look) a card's colour. Coins are gold, so their cards are purple
Shop.Light = { VIP = C.Gold, DoubleGains = C.Blue, Pumped = C.Orange, AutoLift = C.Red }
function Shop.Color(entry, other: Color3): Color3 return if entry.item.coins or entry.item.key == "DoubleCoins" then C.Purple else Shop.Light[entry.item.key] or other end
function Shop.Icon(entry): string? return if entry.isSkin or entry.isAura then nil else IconArt.Store[entry.item.key] or (if entry.item.coins then "coins" else nil) end
-- the picture round (cx, cy); false = the pack has none, the Store's own picture stays
function Shop.Picture(parent: Instance, entry, cx: number, cy: number, box: number): ImageLabel?
	local art = Shop.Icon(entry)
	if not art then return nil end
	if entry.item.key == "VIP" and box > 120 then -- (the big card: your own head under the crown)
		local head = M.Icon(parent, "rbxthumb://type=AvatarHeadShot&id=" .. game:GetService("Players").LocalPlayer.UserId .. "&w=420&h=420", cx - box * 0.38, cy - box * 0.26, box * 0.76, { Name = "Picture" })
		local crown = M.Icon(head, "crown", box * 0.16, -box * 0.27, box * 0.44, { Name = "Crown", Rotation = -6 })
		require(script.Parent.Parent.Glow).New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.72, 0), NumberSequenceKeypoint.new(1, 1) }) }, head) -- (no hard edge under the shoulders)
		-- (until your face has loaded the crown fills the card, never an empty one)
		if not head.IsLoaded then
			local place, size = crown.Position, crown.Size
			crown.Position, crown.Size = UDim2.fromOffset(-box * 0.02, -box * 0.12), UDim2.fromOffset(box * 0.8, box * 0.8)
			task.spawn(function()
				repeat task.wait(0.2) until head.IsLoaded or not head:IsDescendantOf(game)
				crown.Position, crown.Size = place, size
			end)
		end
		return head
	end
	local image = M.Icon(parent, art, cx - box / 2, cy - box / 2, box, { Name = "Picture" })
	if entry.item.key == "AutoLift" then M.Icon(image, "auto", box * 0.5, box * 0.46, box * 0.48) end
	return image
end
-- your own character, live, with its clothes on (bright look, the VIP card, switch IconLive: the only live 3D picture in the menus). One character, only while the Best tab shows; one idle clip, the same as in My Body. Until its clothes have loaded, and when anything is missing, your head picture stays
local function live(parent: Instance, instead: GuiObject, x: number, y: number, w: number, h: number)
	local Glow = require(script.Parent.Parent.Glow)
	local player = game:GetService("Players").LocalPlayer
	task.spawn(function()
		local since = nil
		while instead:IsDescendantOf(game) do
			local character = player.Character
			local dressed = character and player:HasAppearanceLoaded() and character:FindFirstChild("Head") and character:FindFirstChildOfClass("Shirt") and character:FindFirstChildOfClass("Pants")
			since = if dressed then since or os.clock() else nil
			if since and os.clock() - since > 1 then -- (the muscle parts get their cloth a moment after the shirt arrives)
				local view = Glow.New("ViewportFrame", { Name = "Live", Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), ZIndex = instead.ZIndex }, parent)
				local ok = pcall(Glow.Avatar, view, character, 1, "bust")
				if ok and view:FindFirstChildOfClass("WorldModel") then
					instead.Visible = false
					M.Icon(parent, "crown", x + w / 2 - 32, y - 30, 64, { Name = "Crown", Rotation = -6 })
				else view:Destroy() end
				return
			end
			task.wait(0.25)
		end
	end)
end
-- (bright look) the VIP card, 306 x 308
function Shop.Vip(card: GuiObject, entry, picture, buy)
	local head = picture(card, entry, 153, 160, 190)
	if M.On("Live") and head then live(card, head, 6, 66, 294, 190) end
	M.Text(card, "VIP", 50, 12, 14, 110, nil, LEFT, { Rotation = -6 })
	M.Icon(card, "coins", 222, 8, 58)
	M.Text(card, "+25%", 26, 204, 66, 94, C.Coin)
	if buy then buy(card, 14, 252, 278, 46) else M.Text(card, "Yours!", 32, 14, 256, 278) end
end
-- a small card, drawn 236 x 150 (or higher) and grown to its place. draw(parent, x, y, w, h) puts the Buy button; picture(parent, cx, cy, box)
function Shop.Card(card: GuiObject, entry, name: string, line: string, w: number, h: number, owned: boolean, picture, buy)
	local k = math.min(w / 236, h / 150)
	local more = math.clamp(h / k - 150, 0, 70) -- (a high card: the button sits at the bottom)
	local mid = more * 0.45
	local face = require(script.Parent.Parent.Glow).New("Frame", { Name = "Face", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(236, 150 + more) }, card)
	require(script.Parent.Parent.Glow).New("UIScale", { Scale = k }, face)
	local skin = M.Skin()
	local image = if skin then picture(face, if entry.item.key == "AutoLift" then 48 else 52, 48 + mid, if entry.item.key == "AutoLift" then 92 else 100) else picture(face, 57, 51 + mid, 104)
	if owned and image then image.ImageTransparency = 0.35 end
	local words = Shop.Words[entry.item.key]
	if skin then -- (the picture ends at 102, the words stand in the middle of the rest: 107 to 229)
		if words and words[3] then
			M.Text(face, words[1], 46, 107, 8 + mid, 122)
			M.Text(face, words[2], 24, 107, 60 + mid, 122)
		else
			local first = if words then words[1] else name
			local two = string.find(first, " ", 1, true) ~= nil and #first > 9
			M.Text(face, first, if two then 21 else 23, 108, (if two then 8 else 22) + mid, 116, nil, nil, if two then { TextWrapped = true, Size = UDim2.fromOffset(116, 52) } else nil)
			if words then M.Text(face, words[2], 16, 108, 55 + mid, 116)
			else M.Text(face, line, 14.5, 108, (if two then 60 else 52) + mid, 120, C.White, nil, { TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, Size = UDim2.fromOffset(120, 38) }) end
		end
	elseif words and words[3] then
		M.Text(face, words[1], 46, 108, 8 + mid, 122)
		M.Text(face, words[2], 24, 108, 60 + mid, 122, words[3])
	else
		local two = string.find(if words then words[1] else name, " ", 1, true) ~= nil and #(if words then words[1] else name) > 9
		M.Text(face, if words then words[1] else name, 24, 110, (if two then 8 else 20) + mid, 120, nil, LEFT, if two then { TextWrapped = true, Size = UDim2.fromOffset(120, 50) } else nil)
		M.Text(face, if words then words[2] else line, 16, 114, (if two then 62 else 52) + mid, 114, C.Warm, LEFT, { TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, Size = UDim2.fromOffset(114, 38) })
	end
	if owned then M.Text(face, "Yours!", 24, 12, 110 + more, 212, C.Green) elseif skin then buy(face, 13, 101 + more, 210, 42) else buy(face, 12, 104 + more, 212, 38) end
end
return Shop
