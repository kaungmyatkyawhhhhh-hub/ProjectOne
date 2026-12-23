-- Order check: no script uses a name before the line that makes it (the script would stop there, and the other checks do not start the scripts). Run in Edit. Every line must say PASS.
local list = { game.ServerScriptService:FindFirstChild("LTDServer", true), game:GetService("StarterPlayer"):FindFirstChild("LTDClient", true) }
for _, m in game.ReplicatedStorage.LTD:GetChildren() do
	if m:IsA("ModuleScript") then
		table.insert(list, m)
	end
end
for _, m in list[1]:GetDescendants() do
	if m:IsA("ModuleScript") then
		table.insert(list, m)
	end
end
local bad, seen = {}, 0
for _, s in list do
	local made, uses, n = {}, {}, 0
	for line in (s.Source .. "\n"):gmatch("(.-)\n") do
		n += 1
		line = line:gsub('"[^"]*"', '""'):gsub("%-%-.*", ""):gsub(":+%s*any", "")
		local fn = line:match("^local function ([%w_]+)")
		if fn then
			made[fn] = made[fn] or n
		elseif line:match("^[%a_]") and not line:match("^function") then
			local names, rest = line:match("^local ([%w_,: ]-)%s*=(.*)$")
			for w in (names and names:gsub(":%s*[%w_]+", "") or line:match("^local ([%w_,: ]+)$") or ""):gmatch("[%w_]+") do
				made[w] = made[w] or n
			end
			if not (rest or line):find("function", 1, true) then -- what is inside a function runs later
				for before, w in (" " .. (rest or line)):gmatch("([^%w_])([%a_][%w_]*)") do
					if before ~= "." and before ~= ":" then
						table.insert(uses, { w, n })
					end
				end
			end
		end
	end
	for _, u in uses do
		seen += 1
		if made[u[1]] and made[u[1]] > u[2] then
			table.insert(bad, `{s.Name}:{u[2]} uses {u[1]}, made at {made[u[1]]}`)
		end
	end
end
return `{if #bad == 0 and seen > 200 then "PASS" else "FAIL"}  nothing is used before it is made  ({if #bad > 0 then table.concat(bad, "; ") else `{#list} scripts, {seen} uses`})`
