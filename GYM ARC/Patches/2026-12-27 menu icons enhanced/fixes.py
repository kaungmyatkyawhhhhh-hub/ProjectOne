# after v5124 (coordinator's list): X3 off the shaker's label, Auto Rep with its stopwatch in the bundles, one icon style in Settings
R={'IconMenus/ShopPages.luau':[
('			M.Icon(tile, one[1], 9, 4, 88)\n','			if M.A then M.Icon(tile, one[1], 15, 5, 76) else M.Icon(tile, one[1], 9, 4, 88) end -- (the amount stood on the label of the tub)\n'),
('		M.Icon(face, art[1], w / 2 - 160, 14, 132, { Name = "Picture" })\n','		M.Icon(face, art[1], w / 2 - 160, 14, 132, { Name = "Picture" })\n		if M.A and art[1] == "dumbbell" then M.Icon(face, "auto", w / 2 - 92, 78, 62, { Name = "Watch" }) end -- (Auto Rep looks the same as on the first page)\n'),
('	M.Icon(face, art[1], 12, 10, 82, { Name = "Picture" })\n','	M.Icon(face, art[1], 12, 10, 82, { Name = "Picture" })\n	if M.A and art[1] == "dumbbell" then M.Icon(face, "auto", 52, 50, 40, { Name = "Watch" }) end\n'),
],
'IconMenus/Dress.luau':[
('			local function fresh(d: Instance)\n				if known[d] or not (d:IsA("ImageLabel") or d:IsA("ImageButton")) then return end\n				known[d] = true\n				local function look()\n','			local function fresh(d: Instance, lines: boolean?)\n				if known[d] or not (d:IsA("ImageLabel") or d:IsA("ImageButton")) then return end\n				known[d] = true\n				local function look()\n					if lines and d.AbsoluteSize.X < 34 then return end -- (Settings: every row keeps its gold line icon; note, speaker and eye have no 3D one, so the rows were a mix)\n'),
('				for _, d in ipairs(screen:GetDescendants()) do fresh(d) end\n				screen.DescendantAdded:Connect(fresh)\n','				local lines = screen.Name == "Settings"\n				for _, d in ipairs(screen:GetDescendants()) do fresh(d, lines) end\n				screen.DescendantAdded:Connect(function(d) fresh(d, lines) end)\n'),
]}
if __name__=='__main__':
    import sys
    for d in sys.argv[1:]:
        for f,l in R.items():
            p=d+'/'+f;s=open(p,encoding='utf8').read()
            for a,b in l:assert s.count(a)==1,(p,s.count(a),a[:70]);s=s.replace(a,b)
            open(p,'w',encoding='utf8',newline='\n').write(s)
