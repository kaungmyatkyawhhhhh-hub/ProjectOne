-- APPLIED 25 Dec, v4946. Edit mode, FOUNDER LOCK held. DRY = true only checks that it fits and compiles.
-- Bug (onboarding, v4826): after a respawn the Frost Titan ice effects stay gone. refresh() ran on CharacterAdded before the root part existed, gave up, and nothing called it again.
local DRY = true
local OLD = [=[
	local character = other.Character
	local wearing = other:GetAttribute("Alter") == SKIN and character and character:FindFirstChild("HumanoidRootPart")
	local e = handles[other]
	if not wearing then drop(other) return end
	if e and e.model == character then return end
	task.delay(1.2, function() -- the skin's body meshes arrive a moment after the attribute / spawn
		if other:GetAttribute("Alter") == SKIN and other.Character == character and character.Parent then
			build(other, character, { others = other ~= player })
		end
	end)
]=]
local NEW = [=[
	local character = other.Character
	if other:GetAttribute("Alter") ~= SKIN or not character then drop(other) return end
	local e = handles[other]
	if (e and e.model == character) or waiting[other] == character then return end
	waiting[other] = character
	task.spawn(function()
		local function still() return other.Parent and other:GetAttribute("Alter") == SKIN and other.Character == character end
		-- (after a respawn, or far away with streaming, the root part comes later than the character)
		while still() and not (character.Parent and character:FindFirstChild("HumanoidRootPart")) do task.wait(0.25) end
		if still() then task.wait(1.2) end -- the skin's body meshes arrive a moment after the attribute / spawn
		if waiting[other] == character then waiting[other] = nil end
		if still() and character.Parent then build(other, character, { others = other ~= player }) end
	end)
]=]
local HEAD = "local function refresh(other: Player)\n"
if not game then return { OLD, NEW, HEAD } end
local s = game:GetService("StarterPlayer").StarterPlayerScripts.FrostTitanClient
local src = s.Source:gsub("\r\n", "\n")
local function swap(a, b)
	local i, j = src:find(a, 1, true)
	assert(i and not src:find(a, j + 1, true), "text not found exactly once: the live script changed, read it first")
	src = src:sub(1, i - 1) .. b .. src:sub(j + 1)
end
swap(OLD, NEW)
swap(HEAD, "local waiting = {} -- [Player] = the character whose effects are on their way\n" .. HEAD)
assert(loadstring(src))
if not DRY then game:GetService("ScriptEditorService"):UpdateSourceAsync(s, function() return src end) end
return (if DRY then "fits, nothing changed" else "patched") .. ", " .. #src .. " chars"
