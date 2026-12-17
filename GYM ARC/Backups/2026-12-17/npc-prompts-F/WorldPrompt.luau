-- WorldPrompt (6 Dec, owner: "i want it to be our own prompt system where a custom thing in our style like proximity prompt
-- shows up on coach dex shop"): the kit's in-world prompt. Every ProximityPrompt with Style = Custom and the attribute
-- KitPrompt = true gets it (KitPromptClient starts it). Its look is the machine signs' prompt (MachineSignsClient) with the
-- arm-wrestling table's label above it: the name in gold on a dark pill with a thin gold edge, a square dark-glass key with
-- a white edge ("E", the gamepad button, or a tap dot on a touch screen) and the action word in white under it.
--   * Roblox still decides when it shows (distance, line of sight, one prompt at a time) and handles E / the gamepad
--     button; a tap (or click) on the key presses it.
--   * Sized in pixels (the same size at any distance: a thumb-sized key on a phone), drawn on top like Roblox's own prompts
--     (6 Dec test: a big player's own body hid it from the follow camera), a little below the part's centre so an NPC's
--     face and the sign above him stay clear.
--   * Hidden while a window is open (Kit.ModalOpen) and during cutscenes (Scriptable camera).
--   * Per prompt: attribute KitPromptOffset (Vector3) = its StudsOffset (default 0, -0.6, 1.5).
-- Use it for new prompts: prompt.Style = Custom + prompt:SetAttribute("KitPrompt", true) (on the server is fine).
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ProximityPromptService = game:GetService("ProximityPromptService")
local Workspace = game:GetService("Workspace")

local Theme = require(script.Parent.Theme)
local New = Theme.New

local WorldPrompt = {}

local GLASS = Color3.fromRGB(22, 22, 25)
local WIDTH, HEIGHT = 170, 108 -- px: the name pill (30), the key (46), the word (24)
local DEFAULT_OFFSET = Vector3.new(0, -0.6, 1.5)

local function stroked(label: TextLabel): TextLabel
	New("UIStroke", { Color = Color3.fromHex("#080C14"), Transparency = 0.1, Thickness = 2, LineJoinMode = Enum.LineJoinMode.Round,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual, Parent = label })
	return label
end

-- one prompt's look: a BillboardGui (in `parent`); returns { gui, key, set(prompt, inputType), pop() }
function WorldPrompt.Build(parent: Instance)
	local gui = New("BillboardGui", { Name = "KitPrompt", Size = UDim2.fromOffset(WIDTH, HEIGHT), LightInfluence = 0, AlwaysOnTop = true,
		MaxDistance = 40, Active = true, Enabled = false, ResetOnSpawn = false, StudsOffset = DEFAULT_OFFSET, Parent = parent })
	local holder = New("Frame", { Name = "Holder", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = gui })
	local pop = New("UIScale", { Parent = holder })
	local pill = New("Frame", { Name = "Name", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = UDim2.fromOffset(0, 30),
		AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = Theme.Colors.Pill, BackgroundTransparency = 0.12, Parent = holder }, {
		New("UICorner", { CornerRadius = UDim.new(1, 0) }),
		New("UIStroke", { Color = Theme.Colors.Gold, Thickness = 1.5, Transparency = 0.35, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
		New("UIPadding", { PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14) }),
	})
	local name = New("TextLabel", { Name = "Text", BackgroundTransparency = 1, Size = UDim2.fromOffset(0, 30), AutomaticSize = Enum.AutomaticSize.X,
		Text = "", TextSize = 17, FontFace = Theme.Fonts.Bold, TextColor3 = Color3.new(1, 1, 1), Parent = pill }, {
		New("UIGradient", { Rotation = 90, Color = Theme.GoldSequence }),
	})
	local key = New("TextButton", { Name = "Key", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 35), Size = UDim2.fromOffset(46, 46),
		BackgroundColor3 = GLASS, BackgroundTransparency = 0.25, AutoButtonColor = false, Text = "", Parent = holder }, {
		New("UICorner", { CornerRadius = UDim.new(0.18, 0) }),
		New("UIStroke", { Color = Color3.new(1, 1, 1), Transparency = 0.25, Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
	})
	local keyLabel = stroked(New("TextLabel", { Name = "Label", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Text = "E", TextSize = 24,
		FontFace = Theme.Fonts.Bold, TextColor3 = Color3.new(1, 1, 1), Parent = key }))
	local tapDot = New("Frame", { Name = "Tap", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(18, 18),
		BackgroundColor3 = Color3.new(1, 1, 1), Visible = false, Parent = key }, { New("UICorner", { CornerRadius = UDim.new(1, 0) }) })
	local action = stroked(New("TextLabel", { Name = "Action", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 84),
		Size = UDim2.new(1, 0, 0, 24), Text = "", TextSize = 19, FontFace = Theme.Fonts.Bold, TextColor3 = Color3.new(1, 1, 1), Parent = holder }))
	local ui = { gui = gui, key = key }
	function ui.set(prompt: ProximityPrompt, inputType: Enum.ProximityPromptInputType?)
		local touch = inputType == Enum.ProximityPromptInputType.Touch
		local gamepad = inputType == Enum.ProximityPromptInputType.Gamepad
		name.Text = string.upper(prompt.ObjectText)
		pill.Visible = prompt.ObjectText ~= ""
		action.Text = string.upper(prompt.ActionText)
		tapDot.Visible = touch
		keyLabel.Visible = not touch
		keyLabel.Text = if gamepad then (string.gsub(prompt.GamepadKeyCode.Name, "^Button", "")) else prompt.KeyboardKeyCode.Name
		local offset = prompt:GetAttribute("KitPromptOffset")
		gui.StudsOffset = if typeof(offset) == "Vector3" then offset else DEFAULT_OFFSET
		gui.Adornee = prompt.Parent
	end
	function ui.pop()
		pop.Scale = 0.8
		Theme.Tween(pop, { Scale = 1 }, 0.15)
	end
	return ui
end

local started = false
function WorldPrompt.Start()
	if started then return end
	started = true
	local player = Players.LocalPlayer
	local playerGui = player:WaitForChild("PlayerGui")
	local Kit = require(script.Parent.Kit)
	local entries = {} -- [prompt] = { ui, on }
	local function isKit(prompt: ProximityPrompt): boolean
		return prompt.Style == Enum.ProximityPromptStyle.Custom and prompt:GetAttribute("KitPrompt") == true
	end
	ProximityPromptService.PromptShown:Connect(function(prompt, inputType)
		if not isKit(prompt) then return end
		local entry = entries[prompt]
		if not entry then
			entry = { ui = WorldPrompt.Build(playerGui), on = false }
			entries[prompt] = entry
			entry.ui.key.Activated:Connect(function()
				if not prompt.Enabled or not entry.on then return end
				prompt:InputHoldBegin()
				task.defer(function() prompt:InputHoldEnd() end)
			end)
			prompt.Destroying:Once(function()
				entry.ui.gui:Destroy()
				entries[prompt] = nil
			end)
		end
		entry.on = true
		entry.ui.set(prompt, inputType)
		entry.ui.pop()
	end)
	ProximityPromptService.PromptHidden:Connect(function(prompt)
		local entry = entries[prompt]
		if entry then
			entry.on = false
			entry.ui.gui.Enabled = false
		end
	end)
	-- under a window or in a cutscene it hides (Roblox still counts it as shown)
	RunService.RenderStepped:Connect(function()
		if next(entries) == nil then return end
		local camera = Workspace.CurrentCamera
		local blocked = Kit.ModalOpen() or (camera ~= nil and camera.CameraType == Enum.CameraType.Scriptable)
		for prompt, entry in pairs(entries) do
			local want = entry.on and not blocked and prompt.Enabled
			if entry.ui.gui.Enabled ~= want then entry.ui.gui.Enabled = want end
		end
	end)
end

return WorldPrompt
