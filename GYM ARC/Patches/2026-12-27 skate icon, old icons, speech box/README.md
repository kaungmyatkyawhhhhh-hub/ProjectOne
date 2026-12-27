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

## Speech box: WAITS FOR THE OWNER
- One shared piece: `Shared/UI/IconMenus/Speech` (copy: `Speech.luau`). `Speech.New(host).say(name, text, model)`. Switch `IconSpeech` in Config/GlowUI = **false**; Studio: workspace attribute `TestIconSpeech` before Play; `TestCaption` = "Hank|the line" shows a line.
- Only the story caption uses it so far (StoryClient). His face = his own 3D model (`IconMenus.First.Head`), no upload.
- `KeepLook` on the host keeps Dress away: without it the words turned into capitals with a thick outline and stuck out of the box.
- After the yes: `IconSpeech = true`, then the others: `StoryBubble` (StoryClient), `TrainerBubble` (TrainerFollowClient), `RivalBubble` (RivalClient), `RivalNedBubble` (BossGateClient), `CoachDialog` (Coach Dex and the tour), `CoachLine` (TutorialClient + Round2), `CoachSpeech` (QuestClient), film lines at the bottom: `CineSubtitle` (VFX/Cine), IntroCutscene, TrainerStories.

## The box steps aside, never a tag (v5146)
`Speech` measures every name tag and rank over a head on the screen and picks the nearest free place at the top, on the speaker's side; it looks again every 0.3 s. Seen free on PC and phone size.
Open: a line that starts within 0.2 s of a side step can keep the old place for a moment (stop the running tween in `say`). Do it when the switch goes on.

## Offer page stayed open after its end: fixed (v5146)
The page listened for the end only from inside its first `Open`, so the listener belonged to the script that opened it and was gone with that script. The check opens the page from its own short-lived script, so its second run always failed; in the live game the scripts that open the page stay, so real players probably never had it. `LimitedShop` now listens from the start and also looks every 0.5 s. Check `offer`: failed 3 times in a row before (each time after a first good run), passed 4 of 4 after, also right behind windows and christmas.

## Seen, not changed
The muscle card over a machine (Front Delts 53%) and the old story bubble can cover a name tag. The Pump Shop board says GYM MEAL +50% EXP, Config.Meals gives +10%.
