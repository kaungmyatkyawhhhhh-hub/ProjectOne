# SKATE icon, every old icon, the speech box (27 Dec, owner)
**In the place, saved v5146, not published (v5142 + the offer page fix + the speech box beside the name tags).** Owner: "u forgot this icon" (SKATE), and about the speech box: "this is so ugly".

## SKATE
- `skate = "rbxassetid://140370906257815"` in `IconArt.Real`. Approved by Roblox, no warning. Seen on the PC and at phone size.
- Our render: `Art/UIKit/look_a_26dec/skateboard.py`; ChatGPT's version `enhance/enh_T.png`; the 256 px picture `ready_enh/skate.png`. Picture only: a thing in the world needs the 3D skill + model_gate.py.

## Why it was forgotten, and the check
`IconArt` lets the older picture stand in when a name has no real object, and nothing said so. `GymArcCheck` now has the block **icons** (SHORT and FULL): it notes every picture drawn during the whole run, on the screen and on signs, and FAILS on an old one and on a name without a real picture. Shown to fail: with an old picture put back on a shop sign. (`icon_hunt.luau` here was the first draft: replaced by the block.)

## Swapped (a picture of the set fits)
Pump Shop menu board and shelf signs (PUMP, GAINS, RECOVERY, MEAL) | candy cane: Frost Titan sign, AdventClient, its Round2, XmasPassClient, MegaLiftClient | the flame of the Inferno skin

## Still old: a new object is needed (list with crops went to the coordinator; no upload without the owner's yes)
Pumpkin (Zombie), snowflake (Frostbite), diamond (Black Marble) | Star, Pro and Diamond belt and wraps | small white signs: heart and tick (trainer card), lock (rank)
Frost Titan and Gingerbread: a body in the picture, never an upload: show the live 3D one instead.
Not a fault, kept: aura pictures, trainer names and portraits, floor and wall textures.

## Speech box: ON for every character (v5156)
Owner, 27 Dec: "Yes, use it" to "Use the new speech box for every character?".
- One shared piece: `Shared/UI/IconMenus/Speech` (copy: `Speech.luau`). Switch `IconSpeech` in Config/GlowUI = **true** (false = all the old bubbles come back). `TestCaption` = "Hank|the line" shows a line in Studio.
- One door: `UIBus.SayLine(name, text, seconds, model, soft?, near?)` (StoryClient). Story lines, trainers (TrainerFollowClient), rivals (RivalClient), Noodle Ned (BossGateClient) and Coach Dex (QuestClient) go through it. A line waits up to 12 s for a story talk or the record banner. `soft` = a trainer's cheer: skipped when anything else is on, at most one in 10 s.
- Film lines: `Speech.Film(gui, bar, z)`: StoryClient's shots, VFX/Cine (`Say(name, color, text, model)`), IntroCutscene. TrainerStories keeps its film captions: a narrator speaks there, nobody with a face.
- Coach Dex's tap-through talk (CoachDialog): same plate, letters and live face; taps, pages and places as before.
- Name = the name on his own tag (`Speech.NameOf`). Coach Dex too far away to be loaded = the face of his ready copy (CoachPortrait).
- **A picture of a character must lose its tags** (`IconMenus.First`, still3D). Dex's portraits kept the tag "Coach", so the game found a portrait instead of the man.
- `KeepLook` on the host keeps Dress away: without it the words turned into capitals with a thick outline.
- Check block `speech` (GymArcCheck, in SHORT): the line is in the box, with name and face, no old bubble, no tagged portrait. Failed with the switch off and before the tag fix, passes now.
- Not seen: Dex's window tours. None started in five windows (TestTours on). Probably they wait for a button of the old, hidden window (older than this change, cause not proven).

## The box steps aside, never a tag (v5146)
`Speech` measures every name tag and rank over a head on the screen and picks the nearest free place at the top, on the speaker's side; it looks again every 0.3 s. Seen free on PC and phone size.
A new line stops a running side step first (v5156).

## Offer page stayed open after its end: fixed (v5146)
The page listened for the end only from inside its first `Open`, so the listener belonged to the script that opened it and was gone with that script. The check opens the page from its own short-lived script, so its second run always failed; in the live game the scripts that open the page stay, so real players probably never had it. `LimitedShop` now listens from the start and also looks every 0.5 s. Check `offer`: failed 3 times in a row before (each time after a first good run), passed 4 of 4 after, also right behind windows and christmas.

## Seen, not changed
The muscle card over a machine (Front Delts 53%) can cover a name tag. The Pump Shop board says GYM MEAL +50% EXP, Config.Meals gives +10%.
