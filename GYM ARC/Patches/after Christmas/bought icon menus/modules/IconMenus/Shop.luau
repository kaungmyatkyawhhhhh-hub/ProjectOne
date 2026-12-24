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
-- a small card, drawn 236 x 150 (or higher) and grown to its place. draw(parent, x, y, w, h) puts the Buy button; picture(parent, cx, cy, box)
function Shop.Card(card: GuiObject, entry, name: string, line: string, w: number, h: number, owned: boolean, picture, buy)
	local k = math.min(w / 236, h / 150)
	local more = math.clamp(h / k - 150, 0, 70) -- (a high card: the button sits at the bottom)
	local mid = more * 0.45
	local face = require(script.Parent.Parent.Glow).New("Frame", { Name = "Face", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(236, 150 + more) }, card)
	require(script.Parent.Parent.Glow).New("UIScale", { Scale = k }, face)
	local image = picture(face, 57, 51 + mid, 104)
	if owned and image then image.ImageTransparency = 0.35 end
	local words = Shop.Words[entry.item.key]
	if words and words[3] then
		M.Text(face, words[1], 46, 108, 8 + mid, 122)
		M.Text(face, words[2], 24, 108, 60 + mid, 122, words[3])
	else
		local two = string.find(if words then words[1] else name, " ", 1, true) ~= nil and #(if words then words[1] else name) > 9
		M.Text(face, if words then words[1] else name, 24, 110, (if two then 8 else 20) + mid, 120, nil, LEFT, if two then { TextWrapped = true, Size = UDim2.fromOffset(120, 50) } else nil)
		M.Text(face, if words then words[2] else line, 16, 114, (if two then 62 else 52) + mid, 114, C.Warm, LEFT, { TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, Size = UDim2.fromOffset(114, 38) })
	end
	if owned then M.Text(face, "Yours!", 24, 12, 110 + more, 212, C.Green) else buy(face, 12, 104 + more, 212, 38) end
end
return Shop
