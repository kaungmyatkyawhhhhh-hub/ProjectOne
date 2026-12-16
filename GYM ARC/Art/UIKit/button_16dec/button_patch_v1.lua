local SES = game:GetService("ScriptEditorService")
local UI = game.ReplicatedStorage.Shared.UI
local backup = game.ServerStorage:FindFirstChild("ButtonFinish_Before16Dec") or Instance.new("Folder")
backup.Name = "ButtonFinish_Before16Dec"; backup.Parent = game.ServerStorage
local log = {}
local function patch(sc, edits)
	if not backup:FindFirstChild(sc.Name) then sc:Clone().Parent = backup end
	local src = sc.Source
	for _, e in ipairs(edits) do
		local a, b = src:find(e[1], 1, true)
		assert(a, sc.Name .. ": not found: " .. e[1]:sub(1, 70))
		assert(not src:find(e[1], b + 1, true), sc.Name .. ": not unique: " .. e[1]:sub(1, 70))
		src = src:sub(1, a - 1) .. e[2] .. src:sub(b + 1)
	end
	local f, err = loadstring(src)
	assert(f, sc.Name .. " compile: " .. tostring(err))
	SES:UpdateSourceAsync(sc, function() return src end)
	table.insert(log, sc:GetFullName())
end

patch(UI.Loadline, {
{ [==[function Loadline.SetButton(button: GuiButton, kind: string, text: string?)]==], [==[-- (16 Dec, owner on the TRAIN button: "This looks so low effort and low quality") a FINISHED slab, the same for every
-- button kind, in LOADLINE's own shape (one clipped bottom-right corner): a darker lip under the face, a 3-stop face lit
-- from above (rich ember, deeper at the bottom), a soft painted sheen in the top band, a painted inner rim light (bright
-- along the top, faint down the sides), one ~2.5 px dark outline round face and lip together; bold white words with a
-- dark stroke. Pressing sinks the face (and the words) into the lip, hover lights the rim, and the one main call to
-- action (attribute MainCTA, or the tutorial's GoTo) gets a slow idle shine. Art: vault GYM ARC/Art/UIKit/button_16dec.
-- The layers are sized to the button's REAL edges: Kit.Button pads its content (12 px sides, the lip at the bottom) and a
-- full-size layer inside that padding came out inset (the v4217 TRAIN slab was 50x33 inside a 74x40 button).
local FINISH_ART = { Outline = "rbxassetid://140521866876023", Rim = "rbxassetid://134564293617836", Sheen = "rbxassetid://136523223708895" }
Loadline.FinishArt = FINISH_ART
local FINISH_KINDS = {
	primary = { face = { hex("#FF9F78"), hex("#F17852"), hex("#D2583A") }, lip = hex("#8C3420"), outline = hex("#230F09"),
		rim = hex("#FFDCCB"), rimA = 0.05, sheenA = 0.15, text = hex("#FFFFFF"), stroke = hex("#4A1A0C") },
	secondary = { face = { hex("#4E5660"), hex("#3B424B"), hex("#2B3138") }, lip = hex("#14171A"), outline = hex("#07080A"),
		rim = hex("#DCE3EA"), rimA = 0.3, sheenA = 0.5, text = hex("#F4F5F1"), stroke = hex("#0A0B0D") },
	disabled = { face = { hex("#2A2F35"), hex("#23272C"), hex("#1D2024") }, lip = hex("#0E1012"), outline = hex("#07080A"),
		rim = hex("#8A9199"), rimA = 0.8, sheenA = 0.85, text = hex("#7A8088"), stroke = nil },
}
Loadline.FinishKinds = FINISH_KINDS
local FINISH_NAMES = { "BtnLip", "BtnFace", "BtnSheen", "BtnRim", "BtnOutline", "BtnShine" }
local finishState = setmetatable({}, { __mode = "k" })
local function finishIsPress(input: InputObject): boolean
	local t = input.UserInputType
	return t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch or input.KeyCode == Enum.KeyCode.ButtonA
end
-- kind = "primary" | "secondary" | "disabled"; home = where the layers live (a Folder when the button has a list layout)
function Loadline.Finish(button: GuiObject, kind: string, home: Instance?)
	local spec = FINISH_KINDS[kind] or FINISH_KINDS.secondary
	home = home or button
	for _, name in ipairs(FINISH_NAMES) do
		for _, parent in ipairs({ home, button }) do
			local old = parent:FindFirstChild(name)
			if old then old:Destroy() end
		end
	end
	local function layer(name: string, image: string, color: Color3, alpha: number?)
		local l = New("ImageLabel", { Name = name, BackgroundTransparency = 1, Image = image, ImageColor3 = color, ImageTransparency = alpha or 0,
			ScaleType = Enum.ScaleType.Slice, SliceCenter = CLIP.Slice, SliceScale = CLIP.Scale, ZIndex = button.ZIndex, Parent = home })
		underContent(l, button)
		return l
	end
	local lip = layer("BtnLip", CLIP.Fill, spec.lip)
	local face = layer("BtnFace", CLIP.Fill, Color3.new(1, 1, 1))
	New("UIGradient", { Name = "Light", Rotation = 90, Color = faceSeq(spec.face), Parent = face })
	local sheen = layer("BtnSheen", FINISH_ART.Sheen, Color3.new(1, 1, 1), spec.sheenA)
	local rim = layer("BtnRim", FINISH_ART.Rim, spec.rim, spec.rimA)
	local outline = layer("BtnOutline", FINISH_ART.Outline, spec.outline)
	local shine = nil
	if kind == "primary" and (button:GetAttribute("MainCTA") or button.Name == "GoTo") then
		shine = layer("BtnShine", CLIP.Fill, Color3.new(1, 1, 1), 0)
		local band = New("UIGradient", { Rotation = 18, Offset = Vector2.new(-1.2, 0), Parent = shine, Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.4, 1), NumberSequenceKeypoint.new(0.5, 0.74),
			NumberSequenceKeypoint.new(0.6, 1), NumberSequenceKeypoint.new(1, 1) }) })
		local myShine = shine
		task.spawn(function()
			while myShine.Parent do
				task.wait(3.4)
				if not myShine.Parent then break end
				if button.Visible and not Loadline.Reduced() then
					band.Offset = Vector2.new(-1.2, 0)
					Loadline.Tween(band, 0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut, { Offset = Vector2.new(1.2, 0) })
				end
			end
		end)
	end
	local pad = button:FindFirstChildOfClass("UIPadding")
	if pad and button:GetAttribute("FinishPadT") == nil then
		button:SetAttribute("FinishPadT", pad.PaddingTop.Offset)
		button:SetAttribute("FinishPadB", pad.PaddingBottom.Offset)
	end
	local function refit(dy: number)
		local pl, pr, pt, pb = 0, 0, 0, 0
		if pad then
			pl, pr = pad.PaddingLeft.Offset, pad.PaddingRight.Offset
			pt, pb = button:GetAttribute("FinishPadT") or 0, button:GetAttribute("FinishPadB") or 0
		end
		local lipPx = if pb > 2 then pb else 4
		local curT, curB = pt + dy, pb - dy
		if pad then
			pad.PaddingTop = UDim.new(0, curT)
			pad.PaddingBottom = UDim.new(0, curB)
		end
		local fullPos, fullSize = UDim2.fromOffset(-pl, -curT), UDim2.new(1, pl + pr, 1, curT + curB)
		lip.Position, lip.Size = fullPos, fullSize
		outline.Position, outline.Size = fullPos, fullSize
		local facePos, faceSize = UDim2.fromOffset(-pl, -curT + dy), UDim2.new(1, pl + pr, 1, curT + curB - lipPx)
		for _, l in ipairs({ face, sheen, rim, shine }) do
			if l then l.Position, l.Size = facePos, faceSize end
		end
		return lipPx
	end
	local lipPx = refit(0)
	finishState[button] = { refit = refit, rim = rim, spec = spec, kind = kind, sink = math.max(2, math.floor(lipPx * 0.6)) }
	button:SetAttribute("FinishKind", kind)
	if not button:GetAttribute("FinishWired") then
		button:SetAttribute("FinishWired", true)
		local down = false
		local function press(on: boolean)
			local st = finishState[button]
			if not st or (on and st.kind == "disabled") or down == on then return end
			down = on
			st.refit(if on then st.sink else 0)
		end
		local function hover(on: boolean)
			local st = finishState[button]
			if not st or st.kind == "disabled" then return end
			st.rim.ImageTransparency = if on then 0 else st.spec.rimA
		end
		if button:IsA("GuiButton") then
			button.InputBegan:Connect(function(input) if finishIsPress(input) then press(true) end end)
			button.InputEnded:Connect(function(input) if finishIsPress(input) then press(false) end end)
		end
		button.MouseEnter:Connect(function() hover(true) end)
		button.MouseLeave:Connect(function() hover(false) press(false) end)
		button:GetPropertyChangedSignal("BackgroundTransparency"):Connect(function()
			if button:GetAttribute("FinishKind") and button.BackgroundTransparency < 1 then button.BackgroundTransparency = 1 end
		end)
	end
	button.BackgroundTransparency = 1
	return spec
end
-- the words on a finished button: bold white Montserrat with a dark stroke (sized from the text)
function Loadline.FinishWords(label: TextLabel, spec)
	label.TextColor3 = spec.text
	label.FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Heavy)
	local stroke = label:FindFirstChild("TextStroke") or label:FindFirstChildOfClass("UIStroke")
	if spec.stroke then
		if not stroke then stroke = New("UIStroke", { Name = "TextStroke", ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual, Parent = label }) end
		stroke.Enabled = true
		stroke.Color = spec.stroke
		stroke.Thickness = math.max(1.5, label.TextSize * 0.1)
		stroke.Transparency = 0
		stroke.LineJoinMode = Enum.LineJoinMode.Round
	elseif stroke then
		stroke.Enabled = false
	end
end

function Loadline.SetButton(button: GuiButton, kind: string, text: string?)]==] },
{ [==[	-- (LOADLINE 2.0 "load slabs") a button has a face lit from above and a visible depth under it; pressing drops the face
	if kind == "primary" then]==], [==[	-- (16 Dec) every kind is the finished slab now (Loadline.Finish); the old branches below are kept for reference only
	if kind == "primary" or kind == "secondary" or kind == "disabled" then
		local spec = Loadline.Finish(button, kind, button)
		if label then
			Loadline.FinishWords(label, spec)
			label.Size = UDim2.new(1, -12, 1, -4)
		end
	elseif kind == "primary" then]==] },
})

patch(UI.Theme, {
{ [==[			local kind = kindOf(button, style)
			local words
			if kind == "primary" then
				dress(button, L.Ember, false)
				clipOn(button, L.Ember)
				words = L.Carbon
			else]==], [==[			local kind = kindOf(button, style)
			local words
			local finish = nil
			if kind == "primary" or kind == "secondary" or kind == "disabled" then
				-- (16 Dec, owner on TRAIN: "This looks so low effort and low quality") the finished slab (Loadline.Finish):
				-- lip, lit ember face, sheen, rim light, dark outline, white words with a dark stroke, press sink, hover rim
				clipOff(button)
				for _, child in ipairs(button:GetChildren()) do
					if child:IsA("UIStroke") or child:IsA("UIGradient") then child.Enabled = false end
				end
				finish = Loadline.Finish(button, kind, layersHome(button))
				words = finish.text
			else]==] },
{ [==[			for _, item in ipairs(button:GetDescendants()) do
				if item:IsA("TextLabel") and not item:GetAttribute("KeepColor") then
					item.TextColor3 = words
					local shadow = item:FindFirstChildOfClass("UIStroke")
					if shadow then shadow.Enabled = false end
				end]==], [==[			for _, item in ipairs(button:GetDescendants()) do
				if item:IsA("TextLabel") and not item:GetAttribute("KeepColor") then
					item.TextColor3 = words
					local shadow = item:FindFirstChildOfClass("UIStroke")
					if finish then
						Loadline.FinishWords(item, finish)
					elseif shadow then shadow.Enabled = false end
				end]==] },
})

-- Kit.Button: after SetButtonStyle it thinned the stroke of Red/Go/Quiet words; keep the finished stroke
patch(UI.Kit, {
{ [==[	if not opts.tab and (style == "Red" or style == "Go" or style == "Quiet" or style == "Primary" or style == "Main") then]==],
  [==[	if not opts.tab and not button:GetAttribute("FinishKind") and (style == "Red" or style == "Go" or style == "Quiet" or style == "Primary" or style == "Main") then]==] },
})
return table.concat(log, "\n")
