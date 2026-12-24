-- the edits in scripts that are in the place: { module path, { old, new }, ... }. Read by install.luau and by check.luau
return {
	{ "ReplicatedStorage.Shared.VFX.DragonAura", {
		{ [[		local hx = math.max(shX * 1.38, r.headH * 0.5 + br * 1.1 + 0.3)
]], [[		local hx = math.max(shX * 1.38, r.headH * 0.5 + br * 1.1 + 0.3)
		if (r :: any).still then hx = math.max(hx + 0.65, (r :: any).hatOut + 1.05 * r.scale + 0.25) end -- (25 Dec, the shop picture) beside a wide hat too; 1.05 x scale = from the neck to the cheek
]] },
		{ [[	workspace:BulkMoveTo(parts, cfs, Enum.BulkMoveMode.FireCFrameChanged)
end

-- v3: a client-made folder]], [[	if (r :: any).still then for k, p in parts do p.CFrame = cfs[k] end return end -- (a ViewportFrame's own world)
	workspace:BulkMoveTo(parts, cfs, Enum.BulkMoveMode.FireCFrameChanged)
end

-- v3: a client-made folder]] },
		{ [[function DragonAura.Attach(character: Model, isLocal: boolean?)
]], [[function DragonAura.Attach(character: Model, isLocal: boolean?, still: { world: Instance, hat: number }?): any
]] },
		{ [[	measure(r)
	preroll(r)
	rigs[character] = r
]], [[	if still then
		local ra: any = r
		ra.still, ra.hatOut = true, still.hat
		measure(r)
		model.Parent = still.world
		return { model = model, rig = r, step = function(h: number) r.t += h place(r, h) end }
	end
	measure(r)
	preroll(r)
	rigs[character] = r
]] },
		{ [[function DragonAura.Detach(character: Model)
]], [[-- (25 Dec, the North Star shop page) the dragon at rest on the shoulders of a body in `world` (a WorldModel): it breathes and looks
-- about, never wakes, is not one of the live dragons. hat = half the width of hair and hat. { model, step(seconds) }; model:Destroy() ends it
function DragonAura.Still(body: Model, world: Instance, hat: number): any
	return DragonAura.Attach(body, false, { world = world, hat = hat })
end

function DragonAura.Detach(character: Model)
]] },
	} },
}
