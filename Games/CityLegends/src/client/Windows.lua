--[[
	Windows (client, 31 Dec 2026): which big window is open. The only owner of that: whoever opens one holds it and calls
	the result to let go, so nobody can close somebody else's or put back an old state.
	Read it as UI.modalOpen (driving and walking keys are off) and UI.overlayOpen (the screen under it leaves the keys
	alone); UI copies both through Windows.changed. Requires nothing, draws nothing, knows no window by itself.
]]
local Windows = {}

export type LetGo = (delay: number?) -> ()

-- (one listener: client/UI)
Windows.changed = nil :: ((open: boolean, covered: boolean) -> ())?

-- (2 Jan 2027) called before a window takes the screen: the film ends and gives every screen back (client/PhotoMode)
Windows.opening = nil :: (() -> ())?

-- when the last window let go (os.clock()): the key that closed it is no key for the car (Driving's Backspace)
Windows.freedAt = -1e9

local holds: { [LetGo]: string } = {}
local covers: { [LetGo]: string } = {}

local function take(list: { [LetGo]: string }, name: string): LetGo
	local function tell(change: () -> ())
		local open, covered = Windows.isOpen(), Windows.isCovered()
		change()
		if open and not Windows.isOpen() then
			Windows.freedAt = os.clock()
		end
		local f = Windows.changed
		if f and (open ~= Windows.isOpen() or covered ~= Windows.isCovered()) then
			f(Windows.isOpen(), Windows.isCovered())
		end
	end
	local asked = false
	local letGo: LetGo
	local function drop()
		tell(function()
			list[letGo] = nil
		end)
	end
	-- delay: the key that closed this window must not reach what lies under it. A second call does nothing
	letGo = function(delay: number?)
		if asked then
			return
		end
		asked = true
		if delay and delay > 0 then
			task.delay(delay, drop)
		else
			drop()
		end
	end
	tell(function()
		list[letGo] = name
	end)
	return letGo
end

-- a window is open: keys stay off until the result is called
function Windows.hold(name: string): LetGo
	if Windows.opening then
		Windows.opening()
	end
	return take(holds, name)
end

-- a window lies over another screen, which leaves the keys alone until the result is called
function Windows.cover(name: string): LetGo
	return take(covers, name)
end

function Windows.isOpen(): boolean
	return next(holds) ~= nil
end

function Windows.isCovered(): boolean
	return next(covers) ~= nil
end

return Windows
