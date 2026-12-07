local s=Instance.new("Script") s.Name="__SkinExport" s.Source=[==[-- skin-textures plan B (7 Dec 2026): EXPORT every MuscleRig body mesh (read-only) for the re-UV.
-- Runs as a TEMPORARY server Script (ServerScriptService.__SkinExport) in Studio Play: MCP's execute_luau may not
-- use HttpService. Delete the Script after the run, never save it. Needs the local receiver (Assets/HallOfFame launch art/blender/
-- receiver.py, port 34998, OUT = Art/SkinTextures/reuv/export). Writes one OBJ per mesh, in MESH space, with:
--   v  = EditableMesh vertex positions in GetVertices() order (so stages can be matched by index)
--   vt = UV ids in GetUVs() order, f = v/vt per face corner, plus a "# vid" list for the index map
-- and index.json-like lines in _index.txt (name, folder, MeshId, Size, vertex/face counts, mesh bounds).
-- Also dumps every ModuleScript under ReplicatedStorage.MuscleData as <name>.luau.
-- Yields after every mesh (task.wait) so Studio never freezes.
local HS = game:GetService("HttpService")
local AS = game:GetService("AssetService")
local RS = game:GetService("ReplicatedStorage")
local URL = "http://127.0.0.1:34998/"
local function post(path, f, body)
	HS:PostAsync(URL .. path .. "?f=" .. HS:UrlEncode(f), body, Enum.HttpContentType.TextPlain)
end
local function send(f, text)
	post("reset", f, "")
	local CH = 60000
	for i = 1, #text, CH do post("append", f, string.sub(text, i, i + CH - 1)) end
end
local FOLDERS = { "LimbStages", "BodyStages" }
local index = {}
local done, fails = 0, {}
for _, fname in ipairs(FOLDERS) do
	local folder = RS:FindFirstChild(fname)
	if not folder then table.insert(fails, "no folder " .. fname) continue end
	for _, mp in ipairs(folder:GetDescendants()) do
		if not mp:IsA("MeshPart") then continue end
		local ok, em = pcall(function() return AS:CreateEditableMeshAsync(Content.fromUri(mp.MeshId)) end)
		if not ok then table.insert(fails, mp:GetFullName() .. ": " .. tostring(em)) task.wait() continue end
		local out = { "# " .. mp:GetFullName(), "# MeshId " .. mp.MeshId, "# Size " .. tostring(mp.Size) }
		local vids = em:GetVertices()
		local vi = {}
		local mn, mx = Vector3.one * 1e9, -Vector3.one * 1e9
		for i, v in ipairs(vids) do
			vi[v] = i
			local p = em:GetPosition(v)
			mn = mn:Min(p); mx = mx:Max(p)
			out[#out + 1] = string.format("v %.6f %.6f %.6f", p.X, p.Y, p.Z)
		end
		local uids = em:GetUVs()
		local ui = {}
		for i, u in ipairs(uids) do
			ui[u] = i
			local t = em:GetUV(u)
			out[#out + 1] = string.format("vt %.6f %.6f", t.X, 1 - t.Y)   -- OBJ/Blender V is up; Roblox V is down
		end
		local faces = em:GetFaces()
		for _, f in ipairs(faces) do
			local fv = em:GetFaceVertices(f)
			local fu = em:GetFaceUVs(f)
			local s = "f"
			for k = 1, #fv do
				local u = fu[k] and ui[fu[k]]
				s ..= " " .. vi[fv[k]] .. (u and ("/" .. u) or "")
			end
			out[#out + 1] = s
		end
		local name = fname .. "__" .. mp.Name .. ".obj"
		send(name, table.concat(out, "\n"))
		table.insert(index, string.format("%s\t%s\t%s\t%s\tV=%d\tUV=%d\tF=%d\tmin=%s\tmax=%s", name, mp:GetFullName(), mp.MeshId,
			tostring(mp.Size), #vids, #uids, #faces, tostring(mn), tostring(mx)))
		em:Destroy()
		done += 1
		task.wait()
	end
end
-- MuscleData (live regions): a server Script can't read .Source, so require each module and JSON-encode it
local md = RS:FindFirstChild("MuscleData")
if md then
	local n = 0
	for _, m in ipairs(md:GetChildren()) do
		if m:IsA("ModuleScript") then
			local ok, data = pcall(require, m)
			if ok then
				local ok2, js = pcall(function() return HS:JSONEncode(data) end)
				if ok2 then send("MD__" .. m.Name .. ".json", js); n += 1 else table.insert(fails, "json " .. m.Name) end
			else table.insert(fails, "require " .. m.Name .. ": " .. tostring(data)) end
			task.wait()
		end
	end
	table.insert(index, "MuscleData modules exported: " .. n)
else
	table.insert(fails, "no MuscleData")
end
send("_index.txt", table.concat(index, "\n"))
send("_done.txt", ("exported %d meshes; fails %d\n%s"):format(done, #fails, table.concat(fails, "\n")))
]==] s.Parent=game.ServerScriptService return #s.Source