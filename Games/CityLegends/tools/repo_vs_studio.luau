-- (Edit, execute_luau) every game script with its size and checksum, for tools/repo_vs_studio.py
assert(not game.ServerStorage:FindFirstChild("_CityKeep"), "a one-button check is going or was cut off: its test texts are in the scripts (tools/one_check)")
local function ck(s) local h = 0 for i = 1, #s do h = (h * 31 + string.byte(s, i)) % 2147483647 end return h end
local o = {}
for side, r in { client = game.StarterPlayer.StarterPlayerScripts.Client, server = game.ServerScriptService.Server, shared = game.ReplicatedStorage.Shared } do
	for _, d in r:GetDescendants() do
		if d:IsA("LuaSourceContainer") then
			local p, x = d.Name, d.Parent
			while x ~= r do p = x.Name .. "/" .. p x = x.Parent end
			local s = string.gsub(d.Source, "\r\n", "\n")
			table.insert(o, side .. "/" .. p .. " " .. #s .. " " .. ck(s))
		end
	end
	task.wait()
end
return table.concat(o, ";")
