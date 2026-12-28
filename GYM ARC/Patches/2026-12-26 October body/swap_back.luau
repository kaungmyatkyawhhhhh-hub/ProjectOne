-- 28 Dec 2026: October's back put back. Swaps the 50 torsos (full and light, 25 sizes) in the BodyStagesV19 that is in the place; everything else in it stays.
-- IDS = the 25 new uploads, size 1 to 25. TRY = true: only in memory. Same result as build_back.luau (test_swap.luau). Then ../2026-12-26 three fixes/stand.luau.
local TRY = true
local IDS = { 112910876868971, 115042979145484, 99257236655268, 93014659561715, 135745122939139, 125091645394747, 105278350806498, 119822397645276, 79313154236327, 89339823315441, 102546514161041, 91329619399112, 124445192171355, 127104410594433, 138234574688580, 127318440128416, 125089784309868, 74699692418982, 81436219377728, 135338671727800, 120261026182274, 106174134901398, 83956435241138, 86825551954449, 85575025688207 }
local T = {{4.1443,-0.0112,3.3755,2.4264,1.6334,3.3755,2.4131,1.8842}, {4.1497,-0.0127,3.3539,2.4352,1.6687,3.3539,2.4023,1.8977}, {4.1552,-0.0143,3.3362,2.4442,1.7055,3.3362,2.3914,1.9201}, {4.1609,-0.0159,3.3574,2.4536,1.7438,3.3574,2.3801,1.9444}, {4.1665,-0.0175,3.4082,2.4631,1.7837,3.4082,2.3687,1.9699}, {4.1722,-0.0192,3.4662,2.4727,1.8263,3.4662,2.3573,1.9975}, {4.1779,-0.0209,3.5157,2.4822,1.8692,3.5157,2.346,2.0253}, {4.1836,-0.0226,3.563,2.4917,1.9137,3.563,2.3346,2.0543}, {4.1893,-0.0244,3.611,2.5013,1.9607,3.611,2.3232,2.0853}, {4.195,-0.0265,3.6639,2.5108,2.009,3.6639,2.3118,2.1165}, {4.2007,-0.0288,3.7089,2.5203,2.0599,3.7089,2.3004,2.1495}, {4.2063,-0.0309,3.7691,2.5298,2.1112,3.7691,2.2891,2.1831}, {4.212,-0.033,3.8181,2.5394,2.1647,3.8181,2.2777,2.2183}, {4.2177,-0.0351,3.8661,2.5489,2.219,3.8661,2.2663,2.2543}, {4.2234,-0.0372,3.9103,2.5584,2.2754,3.9103,2.2549,2.2917}, {4.2291,-0.0308,3.952,2.568,2.3505,3.952,2.2436,2.3172}, {4.2348,-0.024,3.9684,2.5775,2.428,3.9684,2.2322,2.3419}, {4.2405,-0.0172,3.9806,2.587,2.5074,3.9806,2.2208,2.3676}, {4.2462,-0.0107,4.0039,2.5965,2.5899,4.0039,2.2094,2.3946}, {4.2519,-0.0042,4.0271,2.6061,2.6747,4.0271,2.198,2.4306}, {4.2535,0.0029,4.0423,2.6071,2.7836,4.0423,2.1948,2.4966}, {4.2551,0.0102,4.0781,2.608,2.8956,4.0781,2.1916,2.5667}, {4.2567,0.0175,4.1387,2.609,3.0105,4.1387,2.1884,2.6393}, {4.2583,0.0251,4.2007,2.61,3.1282,4.2007,2.1852,2.7138}, {4.2599,0.0329,4.2628,2.611,3.2488,4.2628,2.1821,2.7903}} -- middle y z, size x y z, ShoulderSize x y z
local RS = game.ReplicatedStorage
local now = RS.BodyStagesV19
assert(now:GetAttribute("Look") == "October" and #IDS == 25, "wrong set or not 25 ids")
local set = now:Clone()
local bad, n = {}, 0
for g, t in ipairs(T) do
	local model = game:GetObjects("rbxassetid://" .. IDS[g])[1]
	local rig = set["GS" .. g]
	for _, two in ipairs({ { rig.UpperTorso, "UpperTorso" }, { rig.Light.UpperTorso, "UpperTorso_L" } }) do
		local part = two[1]
		local mesh = model:FindFirstChild(string.format("s%02d_%s", g, two[2]), true)
		assert(mesh and mesh:IsA("MeshPart") and mesh.CFrame.Rotation:FuzzyEq(CFrame.identity, 1e-3), g .. two[2])
		local size, at = Vector3.new(t[3], t[4], t[5]), Vector3.new(0, t[1], t[2])
		if (mesh.MeshSize.Unit - size.Unit).Magnitude > 2e-3 then table.insert(bad, g .. " shape size " .. tostring(mesh.MeshSize)) end
		local d = part.CFrame.Position - at -- joints and attachments stay where they were in the body
		for _, a in ipairs(part:GetChildren()) do if a:IsA("Attachment") then a.Position += d end end
		for _, m in ipairs(rig:GetDescendants()) do
			if m:IsA("Motor6D") then
				if m.Part0 == part then m.C0 += d end
				if m.Part1 == part then m.C1 += d end
			end
		end
		part:ApplyMesh(mesh)
		part.TextureID = ""
		part.Size, part.CFrame = size, CFrame.new(at)
		part:SetAttribute("ShoulderSize", Vector3.new(t[6], t[7], t[8]))
		assert(part.MeshId == mesh.MeshId, part.Name)
		n += 1
	end
	for _, m in ipairs(rig:GetDescendants()) do
		if m:IsA("Motor6D") and ((m.Part0.CFrame * m.C0).Position - (m.Part1.CFrame * m.C1).Position).Magnitude > 2e-3 then table.insert(bad, g .. " " .. m.Name) end
	end
	model:Destroy()
	task.wait()
end
assert(#bad == 0 and n == 50, table.concat(bad, ", "))
if not TRY then now:Destroy() set.Parent = RS end
return n .. " torsos, joints meet, FreshPlayer " .. tostring(workspace:GetAttribute("FreshPlayer")) .. (if TRY then " (in memory only)" else " (in the place)")
