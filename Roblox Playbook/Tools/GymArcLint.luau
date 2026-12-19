--!nocheck
-- GymArcLint (19 Dec 2026, money-system; coordinator: "build Code.InlineComment now")
-- Edit-time STATIC check. Run the whole file with execute_luau in the Edit DataModel; it only READS sources
-- (ScriptEditorService:GetEditorSource) and changes nothing.
--
-- Code.InlineComment: a `--` comment that swallowed code. Seen twice:
--  * 15 Dec v4049: `{ id = "Silver", price = 6000, -- comment gateExp = ..., color = ... },` silently cut the plate's
--    fields; the game hung on "Getting the gym ready";
--  * 16 Dec: OfferClient `titanCard(..., { title = ..., text = "..." } -- comment, 3)`: a call cut off (only loadstring
--    caught it).
-- Rules, per line, with strings, long strings and --[[ ]] comments skipped by a real tokenizer:
--  FAIL "cut-close"  : the line's CODE opens more { ( [ than it closes, and its comment closes more than it opens
--                      (the close the code needed went into the comment; a "(note)" is balanced and never counts);
--  FAIL "cut-entry"  : the comment ends with a whole table entry, `{ ... },` or `key = value,` (an entry commented out
--                      mid-list, e.g. `{ "A", "B" }, -- note { "C", "D" },`);
--  WARN "open-note"  : the line's code opens a bracket it doesn't close and has a trailing comment with no code in it
--                      (the usual `local t = { -- note`; counted, not failed).
-- Output: "Code.InlineComment PASS|FAIL  fails=N warns=M scanned=K" then one line per FAIL hit.

local SES = game:GetService("ScriptEditorService")

local OPEN = { ["{"] = 1, ["("] = 1, ["["] = 1 }
local CLOSE = { ["}"] = 1, [")"] = 1, ["]"] = 1 }

-- splits one source into lines of { code = string (strings blanked), comment = string? }
local function scan(src: string)
	local lines = {}
	local code, comment = {}, nil
	local i, n = 1, #src
	local function newline()
		table.insert(lines, { code = table.concat(code), comment = comment })
		code, comment = {}, nil
	end
	local function longClose(at: number): (number?, number?)
		local eq = string.match(src, "^%[(=*)%[", at)
		if not eq then return nil end
		local closeAt = string.find(src, "]" .. eq .. "]", at + #eq + 2, true)
		return #eq, closeAt and (closeAt + #eq + 1) or n
	end
	while i <= n do
		local c = string.sub(src, i, i)
		if c == "\n" then
			newline()
			i += 1
		elseif c == "-" and string.sub(src, i + 1, i + 1) == "-" then
			local _, stop = longClose(i + 2)
			if stop then
				-- a --[[ ]] block comment: skip it, keep the line count
				local body = string.sub(src, i, stop)
				for _ in string.gmatch(body, "\n") do newline() end
				i = stop + 1
			else
				local e = string.find(src, "\n", i, true) or (n + 1)
				comment = string.sub(src, i + 2, e - 1)
				i = e
			end
		elseif c == '"' or c == "'" or c == "`" then
			local j = i + 1
			while j <= n do
				local d = string.sub(src, j, j)
				if d == "\\" then j += 2
				elseif d == c or d == "\n" then break
				else j += 1 end
			end
			table.insert(code, '""')
			i = j + 1
		elseif c == "[" and string.match(src, "^%[=*%[", i) then
			local _, stop = longClose(i)
			local body = string.sub(src, i, stop)
			table.insert(code, '""')
			for _ in string.gmatch(body, "\n") do newline() end
			i = stop + 1
		else
			table.insert(code, c)
			i += 1
		end
	end
	newline()
	return lines
end

local function net(s: string): number
	local d = 0
	for ch in string.gmatch(s, "[%{%(%[%}%)%]]") do
		if OPEN[ch] then d += 1 elseif CLOSE[ch] then d -= 1 end
	end
	return d
end

-- the comment holds MORE closing brackets than opening ones (quoted text left out): the close the code needed went in
-- there. A "(note)" in parentheses is balanced, so it never counts.
local function hasClose(s: string): boolean
	local plain = string.gsub(string.gsub(s, '"[^"]*"', ""), "'[^']*'", "")
	return net(plain) < 0
end

local function cutEntry(comment: string): boolean
	local t = string.gsub(comment, "%s+$", "")
	if string.match(t, "%b{}%s*,$") then return true end -- `{ ... },`
	if string.match(t, "[%a_][%w_]*%s*=%s*[^=,]+,$") and string.match(t, ",.*=") then return true end -- `a = 1, b = 2,`
	return false
end

local Lint = {}

function Lint.Run(roots)
	roots = roots or { game }
	local fails, warns, scanned = {}, 0, 0
	for _, root in ipairs(roots) do
		for _, inst in ipairs(root:GetDescendants()) do
			if inst:IsA("LuaSourceContainer") and not inst:IsDescendantOf(game:GetService("CoreGui")) then
				local ok, src = pcall(function() return SES:GetEditorSource(inst) end)
				if ok and type(src) == "string" then
					scanned += 1
					for ln, line in ipairs(scan(src)) do
						local cm = line.comment
						if cm and string.find(line.code, "%S") then
							local open = net(line.code)
							if open > 0 and hasClose(cm) then
								table.insert(fails, inst:GetFullName() .. ":" .. ln .. " cut-close | " .. string.sub(line.code, -50) .. " --" .. string.sub(cm, 1, 70))
							elseif cutEntry(cm) then
								table.insert(fails, inst:GetFullName() .. ":" .. ln .. " cut-entry | --" .. string.sub(cm, 1, 90))
							elseif open > 0 then
								warns += 1
							end
						end
					end
				end
			end
		end
	end
	return fails, warns, scanned
end

-- run (skips the place's own backups: ServerStorage)
local fails, warns, scanned = Lint.Run({ game:GetService("Workspace"), game:GetService("ReplicatedStorage"),
	game:GetService("ReplicatedFirst"), game:GetService("ServerScriptService"), game:GetService("StarterPlayer"),
	game:GetService("StarterGui"), game:GetService("StarterPack") })
local out = { string.format("Code.InlineComment %s  fails=%d warns=%d scanned=%d", if #fails == 0 then "PASS" else "FAIL",
	#fails, warns, scanned) }
for i, f in ipairs(fails) do
	if i > 60 then table.insert(out, "... +" .. (#fails - 60) .. " more") break end
	table.insert(out, f)
end
return table.concat(out, "\n")
