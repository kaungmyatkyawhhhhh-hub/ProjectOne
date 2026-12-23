-- Best list check: the best Endless players. Run in Edit with execute_luau. Works on copies, changes nothing. Every line must say PASS.
local out = {}
local function check(name, f)
	local ran, ok, why = pcall(f)
	table.insert(out, `{if ran and ok then "PASS" else "FAIL"}  {name}  ({if ran then why else tostring(ok):match("[^:]*$")})`)
end
local place = game.ServerScriptService:FindFirstChild("LTDServer", true)
local B = place:FindFirstChild("Best") and require(place.Best:Clone())
-- an ordered store in memory. down = it does not answer
local function shop()
	local d, s = {}, { down = false, writes = 0 }
	function s:UpdateAsync(k, f)
		assert(not s.down, "no answer")
		local v = f(d[k])
		if v ~= nil then
			d[k] = v
			s.writes += 1
		end
	end
	function s:GetSortedAsync(up, size)
		assert(not s.down, "no answer")
		local l = {}
		for k, v in d do
			table.insert(l, { key = k, value = v })
		end
		table.sort(l, function(a, b)
			return a.value > b.value
		end)
		return { GetCurrentPage = function()
			return table.move(l, 1, math.min(size, #l), 1, {})
		end }
	end
	return s
end
local function name(id)
	assert(id ~= 13, "gone")
	return "Player" .. id
end
check("a worse run never replaces a better one", function()
	local s = shop()
	B.post(s, 7, 15)
	B.post(s, 7, 9)
	return B.read(s, 10, name)[1].w == 15, "15 stays after a 9"
end)
check("best first, never more than asked for", function()
	local s = shop()
	for i = 20, 40 do
		B.post(s, i, i)
	end
	local l = B.read(s, 8, name)
	return #l == 8 and l[1].w == 40 and l[8].w == 33 and l[1].n == "Player40", `{l[1].n} with {l[1].w}`
end)
check("a player without a name does not break the list", function()
	local s = shop()
	B.post(s, 13, 30)
	B.post(s, 14, 20)
	local l = B.read(s, 8, name)
	return #l == 2 and l[1].n == "Player" and l[2].n == "Player14", "shown as Player"
end)
check("no answer from the store: nil, nothing breaks", function()
	local s = shop()
	s.down = true
	B.post(s, 7, 15)
	return B.read(s, 8, name) == nil, "the old list stays"
end)
check("only whole waves above zero are written", function()
	local s = shop()
	B.post(s, 7, 0)
	B.post(s, 7, 0 / 0)
	return s.writes == 0, "0 writes"
end)
check("the list travels as text and comes back the same", function()
	local s = shop()
	B.post(s, 7, 15)
	local l = game:GetService("HttpService"):JSONDecode(B.pack(B.read(s, 8, name)))
	return l[1].n == "Player7" and l[1].w == 15 and l[1].id == 7, "name, wave, id"
end)
return table.concat(out, "\n")
