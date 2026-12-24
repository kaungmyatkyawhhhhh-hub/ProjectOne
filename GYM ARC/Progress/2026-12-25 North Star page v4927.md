# North Star page, v4927 (gui-modern + lifting, 25 Dec 2026)
**v4927, saved, not published.** Owner on the old page: "so ugly"; on the drawing: "Yes, build it".

- **Left:** your own character wearing the item you tapped, "This is you!".
- **Middle:** what it gives. **Right:** Dragon, Fists, Both, each with its own price button.
- Names, pictures and numbers come from `Config/Limiteds` and `Config/Auras`, so the next set works the same way (`page = { name, title, snow }` on the item).
- Window: `UI/IconMenus/Limited`. Character: `UI/LimitedLive` + `VFX/DragonAura` (lifting's, commit 5645c86d3). `UI/LimitedShop` keeps the server's rules and the buying. Way back: switch `IconLimited` = false in `Config/GlowUI`.

## Seen in Play (temporary data)
- 667x375: small, middle and biggest body, tall hat (traffic cone); dragon, fists, both. PC window: small and middle body, from the Shop's own North Star card with real clicks, dragon owned, X.
- Prices 799 / 799 / 1,299 and "Save 299" came from Roblox. All numbers match the perk table. No word is cut. X removes the character. No script errors.

## v4928 (saved, not published)
- If your character can't be drawn, even a moment later, the frame shows the item's own picture instead of staying empty. Forced in Play: picture shown.
- Dragon worn in the gym, seen on the bench: it rests beside the head and does not circle during reps. Not from these edits: told about a rep by hand (`TestDragon`), it rises and circles. Nothing sends that signal since the calmer lift of 15 Dec, on purpose (too many flashes). See `Progress/2026-12-22 Lift VFX inventory (keep, fix, redo).md`, point 4.

## Not seen
- A purchase (no Robux prompt was opened), sold out / price not loaded / time over in the game (offline only), a phone with a notch in the game (offline only), a real phone, Both owned.

## Good to know
- EXP says "+100% EXP", not the drawing's "2x EXP": EXP is added to other boosts, only coins really double.
- The "red bits" beside the hands are the aura's own `NSB_Vortex` swirls in the gym. The page does not show them.

Goal: a kid sees in 2 seconds what the North Star is, what it gives and what each part costs | Check: first Play opened an EMPTY window, passes from a clean start after the fix; every state passes in `test/limited.sh` | Verified by: NOT YET, coordinator looks at the pictures, lifting at its half, then onboarding | Buffer: two lines | 3D gate: no new 3D
