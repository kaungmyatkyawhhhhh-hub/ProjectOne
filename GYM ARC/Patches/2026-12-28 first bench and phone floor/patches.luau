-- What was built on 28 Dec 2026 (v5187), in this order. Already in the place: never run it again, it is here to read and to undo.
-- PART 1 as first applied. PART 2 came after the first test failed: the live tutorial is TutorialClient ITSELF
-- (GlowUI "Hud" is off), Round2 is the switched-off half. Both now hold the same block.
local SES=game:GetService("ScriptEditorService") local out={}
local function patch(m,from,to) local src=m.Source local a,b=src:find(from,1,true) if not a then out[#out+1]="NOT FOUND "..m.Name return end if src:find(from,b+1,true) then out[#out+1]="TWICE "..m.Name return end local new=src:sub(1,a-1)..to..src:sub(b+1) SES:UpdateSourceAsync(m,function() return new end) if m.Source~=new then m.Source=new end out[#out+1]=m.Name.." "..#src.." -> "..#m.Source.." editor "..tostring(SES:GetEditorSource(m)==new) end
patch(game.StarterPlayer.StarterPlayerScripts.TutorialClient.Round2,[=====[
		task.wait(0.3)
		local camera = Workspace.CurrentCamera
		if not camera or not rootPart or camera.CameraType ~= Enum.CameraType.Custom then return end
]=====],[=====[
		-- (28 Dec) the menu's camera flight still holds the camera about 1.2 s after the player has landed here: a fixed 0.3 s
		-- found it Scriptable and gave up, so nobody ever got this look and their own back hid the bench
		local t1 = os.clock()
		local camera = Workspace.CurrentCamera
		while (not camera or camera.CameraType ~= Enum.CameraType.Custom) and os.clock() - t1 < 6 do
			task.wait()
			camera = Workspace.CurrentCamera
		end
		if not camera or not rootPart or not rootPart.Parent or camera.CameraType ~= Enum.CameraType.Custom then return end
		if player:GetAttribute("OnMachine") or player:GetAttribute("FirstMinute") then return end -- (already lifting: that camera has its own look)
		if (rootPart.Position * Vector3.new(1, 0, 1) - Onboarding.StartSpot * Vector3.new(1, 0, 1)).Magnitude > 4 then return end -- (walked off)
]=====])
patch(game.StarterPlayer.StarterPlayerScripts.MobilePerfClient,[=====[
local function showBake(d: Instance) if d:IsA("Decal") and d.Name == "Bake" then (d :: Decal).Transparency = (d:GetAttribute("BakeT") or 0) end end
]=====],[=====[
-- (28 Dec, owner: "Yes, build both" to the dark phone floor) four painted layers lay on each other and the floor went white.
-- The FloorLight tiles are the full map of the lamps: the Pool_ pictures under the machines (132) stay off, the rest is weaker
local function showBake(d: Instance)
	if not (d:IsA("Decal") and d.Name == "Bake") then return end
	if d.Parent and string.sub(d.Parent.Name, 1, 5) == "Pool_" then return end
	(d :: Decal).Transparency = (d:GetAttribute("BakeT") or 0)
end
]=====])

do local warm=workspace.Gym.WarmLight local old=warm:FindFirstChild("Floor_goal") if old then old:Destroy() end
local p=warm.Floor_bench:Clone() p.Name,p.Size="Floor_goal",Vector3.new(15,0.05,16) p.CFrame=CFrame.new(-68,0.24,-45)
for k,v in {BaseY=0.24,PhoneY=0.38,BaseT=0.45,PhoneT=0.35} do p:SetAttribute(k,v) end local d=p:FindFirstChildOfClass("Decal") d.Texture,d.Color3,d.Transparency="rbxassetid://108977578380889",Color3.fromHex("#FFE0AE"),0.45 p.Parent=warm
for _,q in warm:GetChildren() do local t=q:GetAttribute("PhoneT") if t and q.Name:find("^Floor_") and q.Name~="Floor_goal" and q:GetAttribute("OldPhoneT")==nil then q:SetAttribute("OldPhoneT",t) q:SetAttribute("PhoneT",math.floor((1-(1-t)*0.35)*100+.5)/100) out[#out+1]=q.Name.." PhoneT "..t.." -> "..q:GetAttribute("PhoneT") end end end
do local n=0 for _,d in workspace:GetDescendants() do if d:IsA("Decal") and d.Name=="Bake" and d.Parent and d.Parent.Parent and (d.Parent.Parent.Name=="BayWash" or d.Parent.Parent.Name=="AisleWash") and d:GetAttribute("OldBakeT")==nil then local t=d:GetAttribute("BakeT") or 0 d:SetAttribute("OldBakeT",t) d:SetAttribute("BakeT",math.floor((1-(1-t)*0.4)*100+.5)/100) n+=1 end end out[#out+1]="washes "..n end
do local club=workspace.Town.MembersGym local n=0 local function set(i,p,v) local k="Old_"..p if i:GetAttribute(k)==nil then i:SetAttribute(k,i[p]) i[p]=v(i[p]) n+=1 end end
for _,l in club.Shell.Lights:GetDescendants() do if l:IsA("Light") then set(l,"Brightness",function(w) return w*0.45 end) end end
for _,p in club.Shell.Front:GetChildren() do if p.Name=="Glass" then set(p,"Transparency",function() return 0.5 end) set(p,"Color",function() return Color3.fromHex("#3B4248") end) end end
for _,t in club.Shell.Front.SignOut:GetDescendants() do if t:IsA("TextLabel") then set(t,"TextColor3",function() return Color3.fromHex("#9C9484") end) end end out[#out+1]="club "..n end
do local n,bad=0,0 for _,d in workspace:GetDescendants() do if d:IsA("Decal") and d.Name=="Bake" and d.Parent and d.Parent.Name:sub(1,5)=="Pool_" then n+=1 if d.Transparency<1 then bad+=1 end end end out[#out+1]="pools "..n..", visible in Edit "..bad end

return table.concat(out,"\n")

-- PART 2 -------------------------------------------------------------------------------------------------------------
-- In TutorialClient AND TutorialClient.Round2 the last line of the block, `camera.CFrame = CFrame.lookAt(...)`, became:
--[=[
		local want = CFrame.lookAt(rootPart.Position - flat * 6 + left * 2.5 + Vector3.new(0, 11, 0), rootPart.Position + flat * 6 - Vector3.new(0, 2.5, 0))
		-- (28 Dec) in the first frames after the menu Roblox's camera turns back to its own look: set again until it stays, 0.5 s at most
		local t2, held = os.clock(), 0
		while os.clock() - t2 < 0.5 and held < 4 and camera.CameraType == Enum.CameraType.Custom do
			if camera.CFrame.LookVector:Dot(want.LookVector) > 0.98 then held += 1 else held = 0 camera.CFrame = want end
			task.wait()
		end
	end)
]=]
-- and TutorialClient got the waiting loop of part 1 too (its old block was the same as Round2's old one).
-- Sizes in v5187: TutorialClient 83671, Round2 84202, MobilePerfClient 9818.

-- UNDO THE LIGHT (scripts: version history, v5168) ---------------------------------------------------------------------
--[=[
workspace.Gym.WarmLight.Floor_goal:Destroy()
for _, p in workspace.Gym.WarmLight:GetChildren() do local o = p:GetAttribute("OldPhoneT") if o then p:SetAttribute("PhoneT", o) p:SetAttribute("OldPhoneT", nil) end end
for _, d in workspace:GetDescendants() do
	local o = d:GetAttribute("OldBakeT") if o then d:SetAttribute("BakeT", o) d:SetAttribute("OldBakeT", nil) end
end
for _, i in workspace.Town.MembersGym.Shell:GetDescendants() do
	for k, v in i:GetAttributes() do local prop = k:match("^Old_(.+)") if prop then i[prop] = v i:SetAttribute(k, nil) end end
end
]=]
