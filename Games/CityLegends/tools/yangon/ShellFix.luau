--[[ (26 Dec 2026, owner: "2 buildings inside each other") swaps the building boxes that stood in the house next door.
Data: tools/yangon/city/shell_overlap.py -> imports/sync/shellfix_26dec.rbxmx, uploaded as a private model (ID below).
Lines: B x,y,z;x,y,z|x,y,z,sx,sy,sz,yaw;...   the old boxes of one house | its new ones
       R x,z|x,y,z,len,high,wide,yaw;...       a pitched roof over a neighbour | one roof for each box of the house
A house of which not every old box is found is left alone. Edit only. DRY = only count.
Undo: the old boxes are in build/city_1to1/buildings_P*/Shell_*.txt and in place version 2913. ]]
local ID, DRY = 104791321218698, true
local Shell = workspace.Yangon1to1.Buildings.Shell
local data = game:GetService("InsertService"):LoadAsset(ID):FindFirstChild("ShellFix", true)
local last = os.clock()
local function breathe()
	if os.clock() - last > 0.2 then
		task.wait()
		last = os.clock()
	end
end
local boxes, roofs = {}, {}
for _, cell in Shell:GetChildren() do
	for _, p in cell:GetChildren() do
		local c = p:IsA("BasePart") and p.Position
		if c then
			local k = math.floor(c.X) .. "_" .. math.floor(c.Z)
			local t = if p.ClassName == "Part" then boxes else roofs
			t[k] = t[k] or {}
			table.insert(t[k], p)
		end
	end
	breathe()
end
local function find(t, x: number, y: number?, z: number)
	local got = {}
	for i = math.floor(x) - 1, math.floor(x) + 1 do
		for j = math.floor(z) - 1, math.floor(z) + 1 do
			for _, p in t[i .. "_" .. j] or {} do
				local c = p.Position
				if math.abs(c.X - x) < 0.02 and math.abs(c.Z - z) < 0.02 and (not y or math.abs(c.Y - y) < 0.02) then
					table.insert(got, p)
				end
			end
		end
	end
	return got
end
local function nums(s: string)
	local r = string.split(s, ",")
	for i, v in r do
		r[i] = tonumber(v) :: any
	end
	return r
end
local done = { houses = 0, left = 0, out = 0, new = 0, roofs = 0, roofsNew = 0, roofLeft = 0 }
local missed = {}
for _, v in data:GetChildren() do
	for line in string.gmatch(v.Value, "[^\n]+") do
		local a, b = string.match(string.sub(line, 3), "^(.-)|(.*)$")
		if string.sub(line, 1, 1) == "B" then
			local old = {}
			for _, s in string.split(a, ";") do
				local n = nums(s)
				local p = find(boxes, n[1], n[2], n[3])[1]
				if p then
					table.insert(old, p)
				else
					old = nil
					if #missed < 12 then
						table.insert(missed, s)
					end
					break
				end
			end
			if old then
				done.houses += 1
				done.out += #old
				for _, s in string.split(b, ";") do
					done.new += 1
					if not DRY then
						local n = nums(s)
						local q = old[1]:Clone()
						q.Size = Vector3.new(n[4], n[5], n[6])
						q.CFrame = CFrame.new(n[1], n[2], n[3]) * CFrame.Angles(0, n[7], 0)
						q.Parent = old[1].Parent
					end
				end
				if not DRY then
					for _, p in old do
						p:Destroy()
					end
				end
			else
				done.left += 1
			end
		else
			local n = nums(a)
			local old = find(roofs, n[1], nil, n[2])
			if #old > 0 then
				done.roofs += 1
				for _, s in string.split(b, ";") do
					local m = nums(s)
					local cf = CFrame.new(m[1], m[2] - m[5] / 2, m[3]) * CFrame.Angles(0, m[7], 0)
					for _, p in old do -- (the roof and, on a gable, its two wall ends: both laid out on 30 x 9 x 18)
						local C, S = p:GetAttribute("C"), p:GetAttribute("S")
						if C and S then
							done.roofsNew += 1
							if not DRY then
								local k = Vector3.new(m[4] / 30, m[5] / 9, m[6] / 18)
								local q = p:Clone()
								q.Size = S * k
								q.CFrame = cf * CFrame.new(C * k)
								q.Parent = p.Parent
							end
						end
					end
				end
				if not DRY then
					for _, p in old do
						p:Destroy()
					end
				end
			else
				done.roofLeft += 1
			end
		end
		breathe()
	end
end
data.Parent:Destroy()
return (if DRY then "DRY " else "DONE ") .. game:GetService("HttpService"):JSONEncode(done) .. " missed: " .. table.concat(missed, " / ")
