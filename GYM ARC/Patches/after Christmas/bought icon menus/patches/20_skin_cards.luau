-- ONE screen of the icon menus. Run in Studio (Edit) through MCP execute_luau after 0_modules.luau. Every piece must be found exactly once, else nothing is written.
local S = game:GetService("ReplicatedStorage").Shared
local C = game:GetService("StarterPlayer").StarterPlayerScripts
-- (25 Dec) SKIN CARDS + TRAINERS WINDOW, on v4994. Inferno, Frostbite, Black Marble: the old body pictures go; the card shows your own character wearing the skin (Shared.VFX.BodySkin, as in the game).
-- Until the skin's pictures are here, or when anything is missing, the skin's round badge stays. Switch: IconLive
local PATCH = {
	{ S.UI.IconMenus.Shop, { { "Shop.Live = live -- (IconMenus.ShopPages: the same character on the new BEST page)\n", [[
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
]] } } },
	{ S.UI.GlowStore, { { "			New(\"UICorner\", { CornerRadius = UDim.new(1, 0) }, image)\n		end\n		return image\n", "			New(\"UICorner\", { CornerRadius = UDim.new(1, 0) }, image)\n		end\n		if entry.isSkin and icons and icons.Skin then icons.Skin(parent, entry, image, cx, cy, box) end\n		return image\n" } } },
	-- the old pictures: gone for these three (they showed the skin on bare legs); without one the Store draws the skin's badge
	{ C.StoreClient, { { "local SKIN_CARD = { Inferno = \"rbxassetid://100983068841764\", Frostbite = \"rbxassetid://79280639481520\", BlackMarble = \"rbxassetid://116392075663245\",\n", "local SKIN_CARD = { -- (25 Dec) Inferno, Frostbite and Black Marble have none any more: the skin sits on arms, hands and feet now (IconMenus.Shop.Skin)\n" } } },
	-- the Trainers window: TrainerClient puts the panel back on its top left corner whenever it lays itself out, so it grew off the screen. Only a window whose middle was taken away is touched
	{ S.UI.IconMenus.Dress, { { "		if not Kit then Kit = require(script.Parent.Parent.Kit) end\n		local k, screen = if rootScale then rootScale.Scale else 1, Layout.Screen()\n", [[
		if not Kit then Kit = require(script.Parent.Parent.Kit) end
		if panel.AnchorPoint.Y < 0.5 then
			if panel.Size ~= UDim2.fromScale(1, 1) then scale.Scale = 1 return end -- (the Agency: buttons hang under its panel)
			panel.AnchorPoint, panel.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
		end
		local k, screen = if rootScale then rootScale.Scale else 1, Layout.Screen()
]] }, { "	root:GetPropertyChangedSignal(\"AbsoluteSize\"):Connect(fit)\n	modal.gui:GetPropertyChangedSignal(\"Enabled\"):Connect(fit)\n", "	panel:GetPropertyChangedSignal(\"AnchorPoint\"):Connect(fit)\n	root:GetPropertyChangedSignal(\"AbsoluteSize\"):Connect(fit)\n	modal.gui:GetPropertyChangedSignal(\"Enabled\"):Connect(fit)\n" } } },
}
local bad, ready = {}, {}
for _, item in ipairs(PATCH) do
	local where, src = item[1], item[1].Source
	for i, p in ipairs(item[2]) do
		local a, b = string.find(src, p[1], 1, true)
		if not a then table.insert(bad, where:GetFullName() .. " piece " .. i .. ": not found")
		elseif string.find(src, p[2], 1, true) then table.insert(bad, where:GetFullName() .. " piece " .. i .. ": already in")
		elseif string.find(src, p[1], b + 1, true) then table.insert(bad, where:GetFullName() .. " piece " .. i .. ": found twice")
		else src = string.sub(src, 1, a - 1) .. p[2] .. string.sub(src, b + 1) end
	end
	local ok, err = loadstring(src)
	if not ok then table.insert(bad, where:GetFullName() .. ": " .. tostring(err)) end
	table.insert(ready, { where, src })
end
if #bad > 0 then return "NOTHING WRITTEN\n" .. table.concat(bad, "\n") end
for _, r in ipairs(ready) do
	-- (a script over 200,000 letters cannot be set through .Source)
	if #r[2] >= 200000 then game:GetService("ScriptEditorService"):UpdateSourceAsync(r[1], function() return r[2] end) else r[1].Source = r[2] end
end
return "patched " .. #ready .. " scripts"
