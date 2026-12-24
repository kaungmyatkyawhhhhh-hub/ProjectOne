local SWITCH = "GlowUI.Switch = {\n"
local NEW = [[GlowUI.Switch = {
	-- (after Christmas) the menus with the owner's bought icons: Shared/UI/IconMenus. One switch a screen, each works alone. Studio: workspace attribute TestIconMore = true ...
	IconMore = false,
	IconDaily = false,
	IconItems = false,
	IconShop = false,
	IconXmas = false,
	IconWalk = false, -- not together with Hud
	Tilt3D = false, -- the windows above hang in 3D and turn towards the mouse
]]
local ON = "function GlowUI.On(screen: string): boolean\n	if GlowUI.Switch[screen] == true then return true end\n"
local ON_NEW = ON .. "	if string.sub(screen, 1, 4) == \"Icon\" or screen == \"Tilt3D\" then return game:GetService(\"RunService\"):IsStudio() and workspace:GetAttribute(\"Test\" .. screen) == true end\n"
local config = S.Config.GlowUI
local src = config.Source
if not string.find(src, "IconMore", 1, true) then
	for _, p in ipairs({ { SWITCH, NEW }, { ON, ON_NEW } }) do
		local a, b = string.find(src, p[1], 1, true)
		if not a or string.find(src, p[1], b + 1, true) then return "NOTHING WRITTEN: GlowUI is not the one of v4828" end
		src = string.sub(src, 1, a - 1) .. p[2] .. string.sub(src, b + 1)
	end
end
for _, m in ipairs(MODULES) do
	local ok, err = loadstring(m[3])
	if not ok then return "NOTHING WRITTEN: " .. m[2] .. ": " .. tostring(err) end
end
for _, m in ipairs(MODULES) do
	local parent = m[1]()
	local item = parent:FindFirstChild(m[2]) or Instance.new("ModuleScript")
	item.Name, item.Source, item.Parent = m[2], m[3], parent
end
config.Source = src
return "wrote " .. #MODULES .. " modules, switches in, all off"
