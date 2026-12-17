-- NpcPromptGate (16 Dec, owner on Benny's prompt over the flat bench: "His proximityprompt is showing from very far away").
-- Boss / rival / Noodle Ned prompts are short-range (NpcPromptGate.Distance = 8 studs, set where each is made) and step
-- aside here, on this client only:
--   * a machine's prompt is in range -> the NPC prompt hides (the player came to lift; machines win)
--   * hide() says so (a LOCKED boss while the tutorial runs: NpcPromptGate.Tutorial())
--   NpcPromptGate.Add(prompt, hide?)   register once; a prompt that leaves the game is dropped
-- It only ever turns a prompt OFF and gives back what it took (other code's own Enabled = false stays).
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local Gate = {}
Gate.Distance = 8

local player = Players.LocalPlayer
local tracked = {} -- [prompt] = hide fn | false
local took = {} -- [prompt] = true while WE turned it off
local machines = {} -- other prompts (machines, stations), refreshed every few seconds
local lastScan = -math.huge

local okBus, UIBus = pcall(require, script.Parent.UIBus)
function Gate.Tutorial(): boolean
	return okBus and UIBus ~= nil and UIBus.TutorialTarget ~= nil
end

local function where(p: ProximityPrompt): Vector3?
	local parent = p.Parent
	if not parent then return nil end
	if parent:IsA("Attachment") then return parent.WorldPosition end
	if parent:IsA("BasePart") then return parent.Position end
	if parent:IsA("Model") then return parent:GetPivot().Position end
	return nil
end

local function scan()
	lastScan = os.clock()
	table.clear(machines)
	local npcs = Workspace:FindFirstChild("NPCs")
	for _, d in ipairs(Workspace:GetDescendants()) do
		if d:IsA("ProximityPrompt") and tracked[d] == nil and not (npcs and d:IsDescendantOf(npcs)) then
			local m = d:FindFirstAncestorOfClass("Model")
			if not (m and Players:GetPlayerFromCharacter(m)) then table.insert(machines, d) end
		end
	end
end

local function machineNear(at: Vector3): boolean
	for _, p in ipairs(machines) do
		if p.Parent and p.Enabled then
			local pos = where(p)
			if pos and (pos - at).Magnitude <= p.MaxActivationDistance then return true end
		end
	end
	return false
end

function Gate.Add(prompt: ProximityPrompt, hide: (() -> boolean)?)
	if tracked[prompt] ~= nil then return end
	tracked[prompt] = hide or false
end

task.spawn(function()
	while true do
		task.wait(0.25)
		if next(tracked) ~= nil then
			if os.clock() - lastScan > 4 then pcall(scan) end
			local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
			local near = root ~= nil and machineNear(root.Position)
			for prompt, hide in pairs(tracked) do
				if not prompt.Parent then
					tracked[prompt], took[prompt] = nil, nil
					continue
				end
				local block = near
				if not block and hide then
					local ok, v = pcall(hide)
					block = ok and v == true
				end
				if block and prompt.Enabled then
					prompt.Enabled = false
					took[prompt] = true
				elseif not block and took[prompt] then
					took[prompt] = nil
					prompt.Enabled = true
				end
			end
		end
	end
end)

return Gate
