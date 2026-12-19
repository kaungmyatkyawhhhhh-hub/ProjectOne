--[[ GymArcDoctorBosses (GYM ARC, 19 Dec 2026; parody-bosses session). A CLIENT add-on group for GymArcDoctorClient, kept in
its own module so it never collides with edits to the main file. Read-only. In the place: ReplicatedStorage.Tools.GymArcDoctorBosses.
    return require(game.ReplicatedStorage.Tools.GymArcDoctorBosses).Run()          -- from the Client datamodel
To wire it into GymArcDoctorClient: groups.bosses = function(opts) return require(script.Parent.GymArcDoctorBosses).Check(out, opts) end

Checks (owner bugs, his words):
  NPCHOLD  (17 Dec "i press f and i even click that button, it dont work")  every NPC prompt (tag NpcPrompt) has HoldDuration 0:
           the kit prompt draws no hold ring, and a tap that ends the hold on the next frame never triggers a hold
  NPCPIN   (17 Dec "the F prompt was not on the character and it was somewhere else")  an NPC kit prompt's KitPromptOffset is
           at most 2 studs, and WorldPrompt's drawn billboard (if found) sits on the NPC: SizeOffset zero, Adornee in the NPC
  BOSSSEEN (18 Dec "the bosses also should appear even when they are not near you")  each of the 6 story bosses (BossRoam)
           is streamed in on this client wherever he is (Persistent) and not hidden (LocalTransparencyModifier < 1), unless
           his own stage copy stands at the stage for this player; his name tag reaches 120+ studs
  BOSSHI   (18 Dec "dont make boss disappear after beating ... friendly to the players that beat the boss already")  a boss
           this player has beaten is in the world, visible, with a BossPrompt "Say hi"; an unbeaten one never says "Say hi"

The run that proves BOSSHI (FreshPlayer temp data, Play):
  1. Client: Run()                                 -> BOSSHI: every boss "unbeaten, challenge" (Say hi nowhere)
  2. Server: workspace:SetAttribute("TestStoryBeat", "Benny")   (StoryService's Studio hook: this player beats Benny)
  3. wait ~15 s (his defeat scene), Client: Run()  -> Benny "beaten, Say hi", visible; the other five unchanged
]]
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local Workspace = game:GetService("Workspace")

local B = {}

local function r1(x: number): string return string.format("%.1f", x) end
local function serverData()
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local remote = remotes and remotes:FindFirstChild("GetData")
	if not remote then return nil end
	local ok, data = pcall(function() return remote:InvokeServer() end)
	return if ok then data else nil
end
local function hiddenOnScreen(m: Model): boolean
	-- (19 Dec calibration) the R15 Head is always hidden on GYM ARC bodies (ClassicHead draws it): read the torso first
	for _, name in ipairs({ "UpperTorso", "Torso", "ClassicHead", "Head", "HumanoidRootPart" }) do
		local p = m:FindFirstChild(name)
		if p and p:IsA("BasePart") and name ~= "HumanoidRootPart" then return p.LocalTransparencyModifier >= 0.99 or p.Transparency >= 0.99 end
	end
	return false
end
local function stageCopy(id: string): Model?
	for _, m in ipairs(Workspace:GetDescendants()) do
		if m:IsA("Model") and m:GetAttribute("Bully") == id and not (m.Parent and m.Parent.Name == "NPCs") and not hiddenOnScreen(m) then
			return m
		end
	end
	return nil
end

function B.Check(out, _opts)
	-- NPCHOLD + NPCPIN
	local npcPrompts = 0
	for _, p in ipairs(CollectionService:GetTagged("NpcPrompt")) do
		if not p:IsA("ProximityPrompt") or not p:IsDescendantOf(Workspace) then continue end
		npcPrompts += 1
		local path = p:GetFullName()
		out(if p.HoldDuration == 0 then "PASS" else "FAIL", "NPCHOLD", path, "HoldDuration " .. p.HoldDuration .. " (want 0)")
		local off = p:GetAttribute("KitPromptOffset")
		local mag = if typeof(off) == "Vector3" then off.Magnitude else 0
		out(if mag <= 2 then "PASS" else "FAIL", "NPCPIN", path, "KitPromptOffset " .. r1(mag) .. " studs (max 2)")
	end
	if npcPrompts == 0 then out("SKIP", "NPCHOLD", "workspace", "no NpcPrompt prompts streamed in") end
	-- WorldPrompt's drawn billboards (if any are up now): pinned to their prompt's NPC, no slide-aside
	local pg = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	for _, g in ipairs(pg and pg:GetDescendants() or {}) do
		if g:IsA("BillboardGui") and g.Adornee and g.Adornee:FindFirstAncestorOfClass("Model") then
			local m = g.Adornee:FindFirstAncestorOfClass("Model")
			if m and m:FindFirstChildOfClass("Humanoid") and not Players:GetPlayerFromCharacter(m) and g.Name:find("Prompt") then
				out(if g.SizeOffset.Magnitude < 0.01 then "PASS" else "FAIL", "NPCPIN", g:GetFullName(),
					"on " .. m.Name .. ", SizeOffset " .. tostring(g.SizeOffset) .. " (want 0,0)")
			end
		end
	end

	-- BOSSSEEN + BOSSHI
	local Story = require(ReplicatedStorage.Shared.Config.Story)
	local data = serverData()
	local character = Players.LocalPlayer.Character
	local me = character and character:FindFirstChild("HumanoidRootPart")
	local npcs = Workspace:FindFirstChild("NPCs")
	local roamers = {}
	for _, m in ipairs(npcs and npcs:GetChildren() or {}) do
		local id = m:GetAttribute("BossRoam")
		if id then roamers[id] = m end
	end
	for _, bully in ipairs(Story.Bullies) do
		local id = bully.id
		local m = roamers[id]
		if not m then
			-- only bosses the server builds roaming count (BossRoam); a boss with no roaming model on the server is not ours to judge
			out("FAIL", "BOSSSEEN", "Workspace.NPCs", id .. ": no BossRoam model on this client (not streamed in: Persistent?)")
			continue
		end
		local root = m:FindFirstChild("HumanoidRootPart")
		local dist = if me and root then (root.Position - me.Position).Magnitude else -1
		local hidden = hiddenOnScreen(m)
		local copy = if hidden then stageCopy(id) else nil
		out(if (not hidden) or copy then "PASS" else "FAIL", "BOSSSEEN", m:GetFullName(),
			id .. " at " .. r1(dist) .. " studs: " .. (if not hidden then "visible" elseif copy then "roamer hidden, his stage copy stands at the stage" else "HIDDEN"))
		local tag = m:FindFirstChild("NameTag", true)
		if tag and tag:IsA("BillboardGui") then
			out(if tag.MaxDistance >= 120 then "PASS" else "FAIL", "BOSSSEEN", tag:GetFullName(), "name tag MaxDistance " .. tag.MaxDistance .. " (min 120)")
		end
		local beaten = type(data) == "table" and Story.Beaten(data, id) or false
		local prompt = root and root:FindFirstChild("BossPrompt")
		if beaten then
			local ok = prompt ~= nil and prompt.ActionText == "Say hi" and not hidden
			out(if ok then "PASS" else "FAIL", "BOSSHI", m:GetFullName(),
				id .. " beaten: " .. (if prompt then "prompt \"" .. prompt.ActionText .. "\"" else "NO BossPrompt") .. (if hidden then ", HIDDEN" else ", visible"))
		else
			local ok = prompt == nil or prompt.ActionText ~= "Say hi"
			out(if ok then "PASS" else "FAIL", "BOSSHI", m:GetFullName(),
				id .. " unbeaten: " .. (if prompt then "prompt \"" .. prompt.ActionText .. "\"" else "no prompt yet (made on the roam tick)"))
		end
	end
end

function B.Run(opts)
	local lines, counts = {}, { PASS = 0, FAIL = 0, WARN = 0, SKIP = 0 }
	local function out(status: string, check: string, path: string, detail: string?)
		counts[status] += 1
		table.insert(lines, string.format("%s  %-9s %s  %s", status, check, path, detail or ""))
	end
	local ok, err = pcall(B.Check, out, opts)
	if not ok then out("FAIL", "BOSSES", "(doctor)", "the check itself errored: " .. tostring(err)) end
	table.insert(lines, string.format("GymArcDoctorBosses: %d PASS, %d FAIL, %d WARN, %d SKIP", counts.PASS, counts.FAIL, counts.WARN, counts.SKIP))
	local text = table.concat(lines, "\n")
	print(text)
	return text, counts
end

return B
