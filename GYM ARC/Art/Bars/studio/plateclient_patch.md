PlateClient patch (bar-redesign, 15 Dec 2026), applied with multi_edit:

1. after `local LEGEND = HallOfFame.LegendBar`:
local BarMesh = (function() local m = Shared:FindFirstChild("BarMesh") if not m then return nil end local ok, r = pcall(require, m) return ok and r or nil end)()

2. build(): mesh tier = 6 for the LEGEND look, 1 + bought bar tier for Bars.List looks, else 1 (GYM BAR);
   if BarMesh.Ready(t): shaft mesh + per side BarMesh.Side (collar/sleeve/cap, clip after the last plate),
   plates unchanged; the machine's Bar part hidden with LocalTransparencyModifier = 1 (client only).
   Else: the old cylinders (fallback).
3. step(): out of range -> Bar part LocalTransparencyModifier back to 0.
