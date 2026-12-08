-- 8 Dec 2026 plates-vip: PLATES tab cards lose the weight pill (owner: "i dont think we need 2 labels ... looks placeholder"),
-- PlateArt pill optional + no double outline, requirement ticks = drawn kit icons (sweep rows plates-vip 1 + 3).
local SES = game:GetService("ScriptEditorService")
local function patch(s, pairs_)
	local src = SES:GetEditorSource(s)
	for _, p in ipairs(pairs_) do
		local a, b = src:find(p[1], 1, true)
		assert(a, s.Name .. ": anchor missing: " .. p[1]:sub(1, 60))
		src = src:sub(1, a - 1) .. p[2] .. src:sub(b + 1)
	end
	SES:UpdateSourceAsync(s, function() return src end)
end

-- PlateArt: opts.number = false skips the pill; the hand-rolled UIStroke under Kit.Badge goes (double outline)
patch(game.ReplicatedStorage.Shared.UI.PlateArt, {
	{ [[function PlateArt.Draw(parent: GuiObject, size: number, z: number)]],
	  [[function PlateArt.Draw(parent: GuiObject, size: number, z: number, opts: { number: boolean? }?)]] },
	{ [[	local pill = New("Frame", { Name = "WeightPill", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 1.02),
		Size = UDim2.fromScale(0.74, 0.24), BackgroundColor3 = Color3.fromHex("#0E1322"), BackgroundTransparency = 0.12, ZIndex = z + 2, Parent = holder }, {
		New("UICorner", { CornerRadius = UDim.new(1, 0) }),
		New("UIStroke", { Color = Color3.fromHex("#6F7FA8"), Transparency = 0.35, Thickness = math.max(1, size / 70), ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
	})]],
	  [[	-- (8 Dec, owner on the PLATES tab card: "i dont think we need 2 labels, also the bottom 45lb label looks placeholder") a
	-- card that names the weight itself draws the plate without the pill (opts.number = false); the rack keeps it (its only
	-- weight label). The pill's own UIStroke went: Kit.Badge is its frame (it was a double outline).
	if opts and opts.number == false then
		return function(plate, dark: boolean?)
			art.Image = PlateArt.ImageFor(plate)
			art.ImageColor3 = if dark then Color3.fromRGB(74, 79, 94) else Color3.new(1, 1, 1)
		end
	end
	local pill = New("Frame", { Name = "WeightPill", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 1.02),
		Size = UDim2.fromScale(0.74, 0.24), BackgroundColor3 = Color3.fromHex("#0E1322"), BackgroundTransparency = 0.12, ZIndex = z + 2, Parent = holder }, {
		New("UICorner", { CornerRadius = UDim.new(1, 0) }),
	})]] },
})

-- PlateForgeUI: no pill on any plate, card plates 42 -> 48, requirement rows with drawn check / lock icons
patch(game.StarterPlayer.StarterPlayerScripts.PlateForgeUI, {
	{ [[	local paint = PlateArt.Draw(parent, size, z)]],
	  [[	local paint = PlateArt.Draw(parent, size, z, { number = false }) -- (8 Dec: the card title is the one weight label)]] },
	{ [[Position = UDim2.new(0.5, 0, 0, 19),
		Size = UDim2.fromOffset(44, 44), ZIndex = 3, Parent = card })
	local paint = drawPlate(plateHolder, 42, 4)]],
	  [[Position = UDim2.new(0.5, 0, 0, 18),
		Size = UDim2.fromOffset(48, 48), ZIndex = 3, Parent = card })
	local paint = drawPlate(plateHolder, 48, 4) -- (8 Dec: no pill under it, so the plate fills the space)]] },
	{ [[local dReqExp = Kit.Text({ Name = "NeedExp", Text = "", Font = "Strong", TextSize = 15, TextXAlignment = Enum.TextXAlignment.Left,
	Position = UDim2.fromOffset(12, 120), Size = UDim2.new(1, -24, 0, 20), Parent = detail })]],
	  [[-- (8 Dec, placeholder sweep: font tick / bullet glyphs) each requirement row has a drawn kit icon: a green check when met,
-- a grey lock when not
local Pieces = require(Shared.UI.Pieces)
local function reqIcons(y: number)
	local ok = Pieces.Icon("check", Colors.Green, { Name = "Met", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromOffset(12, y + 10), Size = UDim2.fromOffset(16, 16), Parent = detail })
	local no = Pieces.Icon("lock", LOCKED_GREY, { Name = "NotMet", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromOffset(12, y + 10), Size = UDim2.fromOffset(16, 16), Parent = detail })
	ok:SetAttribute("KeepColor", true) no:SetAttribute("KeepColor", true)
	return function(met: boolean, shown: boolean) ok.Visible = shown and met no.Visible = shown and not met end
end
local expIcon, coinIcon = reqIcons(120), reqIcons(144)
local dReqExp = Kit.Text({ Name = "NeedExp", Text = "", Font = "Strong", TextSize = 15, TextXAlignment = Enum.TextXAlignment.Left,
	Position = UDim2.fromOffset(34, 120), Size = UDim2.new(1, -46, 0, 20), Parent = detail })]] },
	{ [[	Position = UDim2.fromOffset(12, 144), Size = UDim2.new(1, -24, 0, 20), Parent = detail })]],
	  [[	Position = UDim2.fromOffset(34, 144), Size = UDim2.new(1, -46, 0, 20), Parent = detail })]] },
	{ [[		dReqHead.Visible, dReqExp.Visible, dReqCoins.Visible = false, false, false]],
	  [[		dReqHead.Visible, dReqExp.Visible, dReqCoins.Visible = false, false, false
		expIcon(false, false) coinIcon(false, false)]] },
	{ [[		dReqExp.Text = string.format("%s %s EXP", if expOk then "✓" else "•", Muscles.FormatExpShort(need, 3))]],
	  [[		dReqExp.Text = Muscles.FormatExpShort(need, 3) .. " EXP"
		expIcon(k <= have or expOk, true)
		coinIcon(k <= have or coinsOk or tier.price <= 0, true)]] },
	{ [[		dReqCoins.Text = if tier.price <= 0 then "✓ FREE" else string.format("%s %s coins", if coinsOk then "✓" else "•", commas(tier.price))]],
	  [[		dReqCoins.Text = if tier.price <= 0 then "FREE" else commas(tier.price) .. " coins"]] },
})
return "patched"
