-- IconMenus.Shop: what Shared/UI/GlowStore draws differently with the bought icons (switch IconShop). Prices, products and the buying stay in StoreClient.
local Shared = script.Parent.Parent.Parent
local M = require(script.Parent)
local IconArt = require(Shared.Config.IconArt)
local C = M.Color
local LEFT = Enum.TextXAlignment.Left
local Shop = {}
Shop.Tab = { Passes = { "Best", "crown" }, Auras = { "Auras", "star_purple" }, Boosts = { "Boosts", "bolt" }, Bundles = { "Packs", "gifts" } }
-- the fewest words: a big one, then a small one (the item's own page says it all)
Shop.Words = { DoubleGains = { "2x", "EXP", C.Sky }, DoubleCoins = { "2x", "Coins", C.Coin }, Pumped = { "Pumped", "+15% EXP" }, AutoLift = { "Auto Rep", "Lifts for you" }, VIP = { "VIP", "+25% coins" } }
-- (bright look) a card's colour (an aura keeps its own colour: it tells which one it is: the rim)
function Shop.Color(entry, other: Color3): Color3 return if entry.isSkin or string.find(entry.item.key or "", "^Aura") then other else M.Of(if M.Knows(entry.item.key) then entry.item.key else "money") end
function Shop.Icon(entry): string? return if entry.isSkin or entry.isAura then nil else IconArt.Store[entry.item.key] or (if entry.item.coins then "coins" else nil) end
-- the picture round (cx, cy); false = the pack has none, the Store's own picture stays
function Shop.Picture(parent: Instance, entry, cx: number, cy: number, box: number): ImageLabel?
	local art = Shop.Icon(entry)
	if not art then return nil end
	if entry.item.key == "VIP" and box > 120 then -- (the big card: your own head; never a flat crown on it, the crown stands on the word)
		local head = M.Icon(parent, "rbxthumb://type=AvatarHeadShot&id=" .. game:GetService("Players").LocalPlayer.UserId .. "&w=420&h=420", cx - box * 0.45, cy - box * 0.4, box * 0.9, { Name = "Picture" })
		require(script.Parent.Parent.Glow).New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.72, 0), NumberSequenceKeypoint.new(1, 1) }) }, head) -- (no hard edge under the shoulders)
		return head
	end
	local image = M.Icon(parent, art, cx - box / 2, cy - box / 2, box, { Name = "Picture" })
	if entry.item.key == "AutoLift" then M.Icon(image, "auto", box * 0.5, box * 0.46, box * 0.48) end
	return image
end
-- head and shoulders fill the picture: your hair (or hat) ends just under its top, a tall one makes you smaller, never cut
local function frame(view: ViewportFrame)
	local copy = (view:FindFirstChildOfClass("WorldModel") :: any):FindFirstChildOfClass("Model")
	local head = copy and copy:FindFirstChild("Head")
	if not head then return end
	local camera = view.CurrentCamera
	local h, at = head.Size.Y, head.Position
	local function topOf(part: BasePart): number
		local c, s = part.CFrame, part.Size
		return part.Position.Y + (math.abs(c.RightVector.Y) * s.X + math.abs(c.UpVector.Y) * s.Y + math.abs(c.LookVector.Y) * s.Z) / 2
	end
	local top, chin = topOf(head), at.Y - h / 2
	for _, item in ipairs(copy:GetChildren()) do
		local handle = item:IsA("Accessory") and item:FindFirstChild("Handle")
		if handle and handle.Position.Y > chin and handle.Size.Y < h * 3 and (handle.Position - at).Magnitude < h * 2 then top = math.max(top, topOf(handle)) end
	end
	local tall = math.max(h * 3, (top - chin) / 0.55) -- (studs from the picture's top to its bottom)
	local up = top + tall * 0.07
	tall *= 278 / 250 -- (the last 28 px run on behind the price button to the card's rim, so big arms never stop in a cut beside it)
	local middle = Vector3.new(at.X, up - tall / 2, at.Z)
	camera.CFrame = CFrame.lookAt(middle + CFrame.Angles(0, math.rad(12), 0) * Vector3.new(0, 0, -tall / 2 / math.tan(math.rad(camera.FieldOfView / 2))), middle)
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
					frame(view)
					instead.Visible = false
				else view:Destroy() end
				return
			end
			task.wait(0.25)
		end
	end)
end
Shop.Live = live -- (IconMenus.ShopPages: the same character on the new BEST page)
-- a skin's picture: your own character wearing it on arms, hands and feet, clothes on, exactly as the game dresses it. badge = what stands there until the skin's pictures have come
local ARMS = { "LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm", "LeftHand", "RightHand", "LeftFoot", "RightFoot" }
local function wear(copy: Model, skin: Instance)
	local BodySkin, Body = require(Shared.VFX.BodySkin) :: any, require(Shared.Config.Body) :: any
	local shirt = copy:FindFirstChildOfClass("Shirt")
	local bare = shirt and Body.BareParts and Body.BareParts[Body.TemplateId(shirt.ShirtTemplate)]
	for _, name in ipairs(ARMS) do
		local part = copy:FindFirstChild(name)
		if part and part:IsA("MeshPart") then
			local covered = shirt ~= nil and string.find(name, "Arm") ~= nil and not (bare and bare[name])
			local stage = if part:GetAttribute("NewBody") then 1 else 0 -- (one sheet fits stages 1 to 25)
			local shape, size = BodySkin.Mesh(name, stage, covered), part.Size
			if shape then
				part:ApplyMesh(shape)
				part.Size = size
			end
			if BodySkin.Dress(skin, part, stage, covered) then part.TextureID = "" end
		end
	end
end
function Shop.Skin(parent: Instance, entry, badge: GuiObject, cx: number, cy: number, box: number)
	local variant = entry.item.variant
	local name = M.On("Live") and variant and require(Shared.Config.Alters).VariantSkinName(variant.id)
	local BodySkin, SkinReady = require(Shared.VFX.BodySkin) :: any, require(Shared.SkinReady) :: any
	if not name or not BodySkin.For(name) then return end
	local Glow = require(script.Parent.Parent.Glow)
	local player = game:GetService("Players").LocalPlayer
	task.spawn(function()
		local since = nil
		pcall(function() game:GetService("ContentProvider"):PreloadAsync(BodySkin.Meshes()) end) -- (a cold shape freezes the game for a moment)
		while badge:IsDescendantOf(game) do
			local character = player.Character
			local ready = SkinReady.Is(name)
			local dressed = character and player:HasAppearanceLoaded() and character:FindFirstChild("Head") and character:FindFirstChildOfClass("Shirt") and character:FindFirstChildOfClass("Pants") and not character:GetAttribute("SkinDrawn")
			since = if dressed then since or os.clock() else nil
			local skin = BodySkin.For(name)
			if ready and skin and since and os.clock() - since > 1 then
				local h = box * 1.06 -- (the last bit runs on behind the button or the rim: no cut edge)
				local view = Glow.New("ViewportFrame", { Name = "Live", Position = UDim2.fromOffset(cx - box * 0.54, cy - box / 2), Size = UDim2.fromOffset(box * 1.08, h), ZIndex = badge.ZIndex }, parent)
				local ok, why = pcall(function()
					Glow.Avatar(view, character, 1, "bust")
					local copy = (view:FindFirstChildOfClass("WorldModel") :: any):FindFirstChildOfClass("Model")
					wear(copy, skin)
					-- from the hair to the hands: that is where the skin is
					local head, hand = copy.Head, copy.LeftHand
					local top, low = head.Position.Y + head.Size.Y * 0.95, hand.Position.Y - hand.Size.Y * 0.75
					local tall = (top - low) * 1.06
					local middle = Vector3.new(head.Position.X, top - tall / 2, head.Position.Z)
					local camera = view.CurrentCamera
					camera.CFrame = CFrame.lookAt(middle + CFrame.Angles(0, math.rad(12), 0) * Vector3.new(0, 0, -tall / 2 / math.tan(math.rad(camera.FieldOfView / 2))), middle)
				end)
				if ok then badge.Visible = false else view:Destroy() warn("[Shop] skin card " .. name .. ": " .. tostring(why)) end
				return
			end
			task.wait(0.25)
		end
	end)
end
-- THE ONE CALL for every offer card (the money session's Purchase funnel, Shared.UI.OfferLog, hangs on it): what = "shown", "card" (opens the item's page) or "buy" (the server opens Roblox's window next).
-- place = ShopBest, ShopAuras, ShopBoosts, ShopPacks or ShopPage (an item's own page). Nothing you own is ever reported
Shop.Place = { Passes = "ShopBest", Auras = "ShopAuras", Boosts = "ShopBoosts", Bundles = "ShopPacks" }
function Shop.Tapped(ctx, entry, what: string)
	if not ctx.offer or ctx.owned(entry) then return end
	ctx.offer(what, entry.isAura and entry.item.pass or entry.item.key, if what ~= "card" and ctx.picked() then "ShopPage" else Shop.Place[ctx.tab()] or "Other")
end
-- (bright look) the VIP card, 306 x 308
function Shop.Vip(card: GuiObject, entry, picture, buy)
	local head = picture(card, entry, 153, 160, 190)
	if M.On("Live") and head then live(card, head, 4, 26, 298, 278) end
	M.Text(card, "VIP", 50, 12, 24, 110, nil, LEFT, { Rotation = -6 })
	M.Icon(card, "crown", 2, -15, 50, { Name = "Crown", Rotation = -16 }) -- (on the V, over the card's edge)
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
