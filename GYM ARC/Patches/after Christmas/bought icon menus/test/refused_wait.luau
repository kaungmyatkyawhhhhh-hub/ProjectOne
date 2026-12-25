-- the Starter Pack closes in 0.25 s, the refusal lands after 0.08 s: is the card shown once the window is gone, and never over the Christmas Pass?
local function run(fixed, window, closesAt, boughtPack)
	local now, shown = 0.08, nil
	local function up() return window ~= nil and now < closesAt end
	local current = nil
	local function covered() return current or (fixed and up()) end
	if fixed and covered() and boughtPack then local stop = now + 3 while covered() and now < stop do now += 0.1 end end
	if not covered() then shown = now end
	return shown, shown ~= nil and up()
end
local function say(name, ok) print((if ok then "PASS " else "FAIL ") .. name) end
for _, fixed in { false, true } do
	print(if fixed then "new" else "old")
	local at, under = run(fixed, "StarterPack", 0.25, true) say("Starter Pack: shown after the window is gone", at ~= nil and not under)
	local at2, under2 = run(fixed, "XmasPass", 99, false) say("Christmas Pass: no card under the open window", at2 == nil and not under2)
	local at3 = run(fixed, nil, 0, false) say("no window: shown at once", at3 == 0.08)
end
