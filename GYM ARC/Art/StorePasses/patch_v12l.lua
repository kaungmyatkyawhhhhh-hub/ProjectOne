-- v12l (8 Dec, store-design; founder: ONE shared NORTH STAR title effect everywhere, world GUIs too)
-- Shared.UI.NorthStarTitle: the peppermint stripes (Kit.FancyTitle) at ~30 deg. NorthStarTitleClient puts it on every
-- TextLabel that reads "NORTH STAR" in the PlayerGui and in the world (SurfaceGui / BillboardGui), now and later.
local SES = game:GetService("ScriptEditorService")
local RS = game:GetService("ReplicatedStorage")
local MOD = [=[-- NORTH STAR title (8 Dec, owner: the stripes ~30 deg, the same everywhere "NORTH STAR" shows)
-- NorthStarTitle.Apply(label, opts?) -> label: white / red peppermint stripes sliding along the words (Kit.FancyTitle).
--   opts.glow = true adds the rainbow ring behind the words (off by default); opts.bands (default 7).
--   Works on any TextLabel in a ScreenGui, SurfaceGui or BillboardGui. Call it from a LocalScript (it animates on
--   RenderStepped, only while the label is on screen; Reduced Motion holds it still).
-- NorthStarTitle.Watch(root): applies it to every TextLabel under root whose text is "NORTH STAR" (now and later).
--   NorthStarTitleClient already watches the PlayerGui and the Workspace; set the attribute NoFancy = true to opt out.
local Kit = require(script.Parent.Kit)

local NorthStarTitle = {}
NorthStarTitle.Rotation = -30
NorthStarTitle.Words = "NORTH STAR"

function NorthStarTitle.Apply(label: TextLabel, opts: { [string]: any }?)
	opts = opts or {}
	return Kit.FancyTitle(label, { style = "peppermint", rotation = NorthStarTitle.Rotation, bands = opts.bands or 7,
		glow = opts.glow == true, slide = opts.slide })
end

local function isTitle(d: Instance): boolean
	if not (d:IsA("TextLabel") or d:IsA("TextButton")) or d:GetAttribute("NoFancy") then return false end
	if d.Name == "Ring12" or d.Name == "GlowCopy" then return false end
	local t = string.upper((string.gsub(d.Text, "<[^>]+>", "")))
	return (string.gsub(t, "^%s*(.-)%s*$", "%1")) == NorthStarTitle.Words
end
local done = setmetatable({}, { __mode = "k" })
local function try(d: Instance)
	if done[d] then return end
	if isTitle(d) then done[d] = true pcall(NorthStarTitle.Apply, d) end
end
function NorthStarTitle.Watch(root: Instance)
	for _, d in ipairs(root:GetDescendants()) do try(d) end
	root.DescendantAdded:Connect(function(d)
		if d:IsA("TextLabel") or d:IsA("TextButton") then
			task.defer(try, d)
			d:GetPropertyChangedSignal("Text"):Connect(function() try(d) end)
		end
	end)
end

return NorthStarTitle
]=]
local CLIENT = [=[-- (8 Dec, store-design) every "NORTH STAR" title gets the one peppermint effect (Shared/UI/NorthStarTitle)
local Players = game:GetService("Players")
local NorthStarTitle = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("NorthStarTitle"))
NorthStarTitle.Watch(Players.LocalPlayer:WaitForChild("PlayerGui"))
NorthStarTitle.Watch(workspace)
]=]
assert(loadstring(MOD) and loadstring(CLIENT), "compile")
local ui = RS.Shared.UI
local m = ui:FindFirstChild("NorthStarTitle") or Instance.new("ModuleScript")
m.Name = "NorthStarTitle"
m.Parent = ui
SES:UpdateSourceAsync(m, function() return MOD end)
local sps = game.StarterPlayer.StarterPlayerScripts
local c = sps:FindFirstChild("NorthStarTitleClient") or Instance.new("LocalScript")
c.Name = "NorthStarTitleClient"
c.Parent = sps
SES:UpdateSourceAsync(c, function() return CLIENT end)
return "v12l applied"
