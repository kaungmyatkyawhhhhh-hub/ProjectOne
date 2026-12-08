-- v7 labels (8 Dec, owner: "it uses the placeholder thing that i dont like"): the AURA / GAUNTLETS pills on the two art
-- boards (Band = dark rounded frame + red UIStroke) become the item NAME written on the art: big white text with a dark
-- outline, on a soft dark fade at the bottom of the art (no plate, no corner, no stroke box). StandV6Client writes the names.
-- Run in Edit. Re-runnable.
local V6 = workspace.Gym.NorthStarStandV6
local out = {}
for _, name in ipairs({ "BoardHero", "BoardLift" }) do
	local b = V6:FindFirstChild(name)
	local g = b and b:FindFirstChild("ArtGui", true)
	local band = g and g:FindFirstChild("Band")
	if band then
		for _, c in ipairs(band:GetChildren()) do
			if c:IsA("UIStroke") or c:IsA("UICorner") or c:IsA("UIPadding") then c:Destroy() end
		end
		band.BackgroundTransparency = 1
		band.AutomaticSize = Enum.AutomaticSize.None
		band.AnchorPoint = Vector2.new(0.5, 1)
		band.Position = UDim2.new(0.5, 0, 1, -18)
		band.Size = UDim2.new(1, -40, 0, 74)
		local tag = band:FindFirstChild("Tag")
		tag.AutomaticSize = Enum.AutomaticSize.None
		tag.Size = UDim2.fromScale(1, 1)
		tag.TextScaled = true
		tag.TextColor3 = Color3.new(1, 1, 1)
		local st = tag:FindFirstChildOfClass("UIStroke") or Instance.new("UIStroke")
		st.Thickness, st.Color, st.Transparency = 5, Color3.fromHex("#1A0508"), 0
		st.LineJoinMode = Enum.LineJoinMode.Round
		st.Parent = tag
		local lim = tag:FindFirstChildOfClass("UITextSizeConstraint") or Instance.new("UITextSizeConstraint")
		lim.MaxTextSize = 60
		lim.Parent = tag
		if name == "BoardHero" then tag.Text = "NORTH STAR" end
		-- the soft fade that keeps the name readable on bright art (a gradient over the art's lower third, no edges)
		local fade = g:FindFirstChild("NameFade") or Instance.new("Frame")
		fade.Name = "NameFade"
		fade.AnchorPoint = Vector2.new(0, 1)
		fade.Position = UDim2.fromScale(0, 1)
		fade.Size = UDim2.fromScale(1, 0.36)
		fade.BackgroundColor3 = Color3.new(0, 0, 0)
		fade.BorderSizePixel = 0
		fade.ZIndex = 2
		local gr = fade:FindFirstChildOfClass("UIGradient") or Instance.new("UIGradient")
		gr.Rotation = 90
		gr.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0.35) })
		gr.Parent = fade
		local cr = fade:FindFirstChildOfClass("UICorner") or Instance.new("UICorner") -- (matches the art's own rounded corners)
		cr.CornerRadius = UDim.new(0.1, 0)
		cr.Parent = fade
		fade.Parent = g
		table.insert(out, name .. ":" .. tag.Text)
	end
end
local lift = V6:FindFirstChild("BoardLift")
if lift then lift:SetAttribute("PackTag", "NORTH STAR GAUNTLETS") lift:SetAttribute("SingleTag", "NORTH STAR LIFT FX") end
return table.concat(out, " | ")
