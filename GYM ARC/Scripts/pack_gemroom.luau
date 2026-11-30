-- Packs GemRoomDress.luau (ModuleScript) + GemMineLifeClient.luau (LocalScript) into GemRoomScripts.rbxm, so the Studio MCP
-- can bring them in as one Model asset (Open Cloud upload, then insert_asset) instead of pasting source.
-- Run: lune run pack_gemroom
local fs = require("@lune/fs")
local roblox = require("@lune/roblox")
local folder = roblox.Instance.new("Folder")
folder.Name = "GemRoomScripts"
for _, item in { { "ModuleScript", "GemRoomDress" }, { "LocalScript", "GemMineLifeClient" } } do
	local s = roblox.Instance.new(item[1])
	s.Name = item[2]
	s.Source = fs.readFile(item[2] .. ".luau")
	s.Parent = folder
end
fs.writeFile("GemRoomScripts.rbxm", roblox.serializeModel({ folder }))
print("packed", #fs.readFile("GemRoomScripts.rbxm"))
