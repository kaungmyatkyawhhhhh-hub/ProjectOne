# Only-light auras (26 Dec 2026)

**27 Dec: this LOOK is REJECTED, do not install `patch.luau`.** Owner on Elemental: "These look bad and theyre with the muscles that i dont like". "Only light, no props" still stands. Next: Elemental alone, 3 different versions from real particles and beams that rise off the whole body, shown as pictures from inside the game on the October body (3 moments, front and back). What may stay: the switch, the show / hide dragon button, no floor light. The Candy Cane menu picture is now slanted stripes (turning arms could be read as a forbidden sign).
Owner: "Yes, only light". Six auras had solid parts: North Star, Elemental, Living Legend, Candy Cane, Blizzard, Fairy Lights. They become light behind the body. Built and tested offline, NOT in the game yet.

**Rules:** no solid object; nothing on the floor or under the feet; light behind the body, slow, no flicker; face, chest and back stay visible; rarer = richer light; perks unchanged.

**Switch:** `Config/GlowUI.Switch.AuraLight` (off = exactly the old auras). Studio only: Workspace attribute `TestAuraLight`. Also off by itself while a picture has no id.

**How:** `Shared/VFX/LightAura` = 1 to 3 flat cards that face the camera and sit behind the body + 1 slow spark emitter (3 a second, others 1.5, phones none). No parts, no light source, one shared loop. The old scripts stay and hand over to it.

**North Star buyers:** dragon and star stay as their own show / hide button in Items > Auras; default = shown. The gold and red floor ring and the floor rings of the lift effect go.

| File | What |
|---|---|
| patch.luau | the install (21 pieces + 1 module); writes nothing if one piece does not fit; safe to run twice |
| mk.py, LightAura.luau | make the patch |
| pt.luau | offline test (Lune): right result, second run, spoiled base, all six built and removed on stand-ins |
| light.py + aura2d.py, tex/ | the light pictures (10) |
| portrait/ | pictures for the menus (6), light only |
| put_ids.py | ids after the upload |

**Order in Studio:** upload tex + portrait (fresh eyes first, a rejection stops all) > patch.luau > put_ids > TestAuraLight > front and back pictures, lifting, 1 and 6 wearers measured old and new > switch on.
**Check there first:** cards must sit BEHIND the body from front and back (sign of StudsOffset.Z).
**Fresh look 26 Dec:** first candy picture had hooked arms (looked like a forbidden sign): redrawn as ten thin ribbons. Never four hooked arms. Rays and curtains were cut at the top: fixed.
