---
tags: [gymarc, publish, owner]
created: 2026-12-26
---
# Publish sheet: October body, fixes, faster on cheap phones

> # Live since 29 Dec, 15:31: v5404. Nothing to publish now
> (29 Dec) **New in it:** the new real gym sounds are switched on (owner: "Yes, use them"). Nothing else changed. Way back: v5401.
> **Checked:** the sound file loads and is on, all 142 clips load, test switches off. **Not checked:** nobody has heard them inside the game; arm wrestling, other machines, hall sounds and phones. No Play was run on v5404.
> **Off switch:** `S.Enabled = false` in SoundStacks.
> 
> # Before that: v5401 (29 Dec, morning)
> (29 Dec) Published by the owner; way back: v5383. No full test was run (the owner stopped testing).
> **Looked at by the coordinator:** lifting screen on the Galaxy A06 and PC; the Shop hides the lifting buttons, X brings them back, and they stay away after getting off with the Shop open.
> **New since v5376:** the phone floor check now acts like a real phone; the pit floor is a bit lighter on phones and no longer turns white if graphics change mid-game; the lifting buttons hide while a window (like the Shop) is open.
> **Checked:** phone floor, place and errors PASS in v5381's code (darkest floor 88, wants 80, no light pictures). SHORT on a PC-size window: 15 pass, 1 fail ("a rival: his line is not in the speech box"; it passed in the run before). Test switches off.
> **Not proven:** a real phone.
> **Seen in a phone-size test window, not looked into:** text spilling on the lifting screen, the Physique window's X off the screen, one Items card (Frost Scarf) without a picture.
> **Never publish or restore v5377 to v5380** (autosaves with test switches on).
> 
> **Also in it, from v5376:** the plate panel like Power Lifters' with Remove Weight always above it, lifting screen lined up, stamina and coins in one card, AUTO button.
> **Checked:** FULL 28 pass, 2 fail (the phone floor check, and my test switches, which are off in the save); separate checker on how the pieces work; then SHORT 16 of 16 and test switches off. The checker saw the layout before it was redrawn.
> **Not proven:** a real phone and touch, the pieces on a large phone and tablet after the redraw, dumbbell and stack panels after the redraw.
> **Never publish or restore v5372 to v5375** (autosaves with test switches on).
> 
> # Before that: v5349
> (29 Dec) Looked at by the coordinator: newest in the Creator Hub list, test switches off.
> **New in it:** the new font in every window, gold rank bar at full size, screen repairs, bigger names and gene line, smaller rank word, "train together" removed, and plate buttons at the side of the lifting screen instead of CHANGE.
> **Checked:** one FULL and a separate checker on v5345 (29 pass, 1 fail that passed when run again). The checker found two faults: with Auto Rep on the plate buttons did nothing, and the new-player guide still said "Tap Change Weight". Both repaired in v5349; short test 16 of 16. FULL not run again after the repair. Test switches are off.
> **Not proven:** a real phone, touch, frame rate there, two players, a real crew, purchases, sound.
>
> **Never publish or restore any number from v5316 to v5348**, or v5275, v5276, v5278, v5279, v5290, v5291, v5292, v5308 to v5312 or v5314: older builds with the two faults above, or automatic saves that may have test switches on.
> **Also never publish or restore v5350 and v5352 to v5355** (29 Dec): automatic saves made while test switches were on. v5356 is the clean one.
> **Also never publish or restore v5357 to v5361** (29 Dec, autosaves with test switches on). **v5362** is clean: phone floor repaired (phone picture before and after waits for your yes).
> **Also never publish or restore v5369 and v5370** (29 Dec, autosaves with test switches on). **v5371** is clean: lag tip removed, walkway lighter on phones, no near name tags while lifting.
>
> **v5366** (29 Dec): v5362 plus the new plate panel and the stamina-and-coins card, both **switched off** until you've seen the pictures, so in the game it looks as before. Short test 16 of 16. **Never publish or restore v5363 to v5365** (autosaves with test switches on).
>
> **v5368** (29 Dec): phone fixes to the new panel and card (still **switched off**). Clean. **Never publish or restore v5367** if it exists (autosave with test switches on).
>
> Known and left for the next update: at growth spurt 25 the hip thrust plate goes through the arm. The next aura offer stays off.

**In short: Publish, Restart Servers, then ADMIN > World > Speed test > Run on the same cheap phone, and send us the card.**

Do the steps from top to bottom. Only you do these.

**What is in it:**
- **The October body** you approved, for you, other players and the North Star stand.
- **Your bug list is fixed.** Look at these when you're in:
    - Skins come off: Items > Skins, tap Take off.
    - No skating indoors: at the gym door the board stops.
    - People in the gym walk properly: not on the spot, not stuck, not inside each other.
    - Physique shows your own body, and the Bag has pictures for decks, wheels and shakers.
    - Ranks: the bar and the numbers agree. The line round your body is faint.
    - North Star set: dragon beside your head, star flat on your back. The belt no longer sinks in, and the shirt covers the shoulders.
    - The North Star offer ends 27 Dec, 08:00 UTC: its stand, page and card go away by themselves. Owners keep theirs.
    - Bicep Curl: the bar is as wide as your hands, also when you are big.
- **Phones draw a lot less.** Whether your phone reaches 30 is **not proven yet**: your test shows it.
- **Speed test** in ADMIN: it tells us what your phone finds heavy.
- **Menus tilt much less** with the mouse, and stand still on phones.

## 1. Publish
1. [ ] Studio, GYM ARC > **File > Version History**. The newest one must be **v5404**. Another number on top? Stop and ask a session.
2. [ ] **File > Publish to Roblox**.
3. [ ] Creator Hub > GYM ARC > Configurations > Server management > **Restart Servers**, with "Restart only servers with outdated versions" on.

## 2. Test on the same cheap phone, 5 minutes
4. [ ] Join with **your own account** (the test is only there for you). Not on a machine.
5. [ ] Open **ADMIN** > the tab **World** > **Speed test** > **Run**. You get moved to a quiet corner first, then to one spot in the hall. Things disappear and come back for **about 2 minutes**: that is right. Don't touch the phone. (STOP ends it.)
6. [ ] A dark card comes up. **Take a screenshot of the whole card** and send it to us. Then CLOSE.
7. [ ] Same place: **FPS counter** > **Run**. A small green number stands at the top.
8. [ ] Take 2 more screenshots with that number: **while you lift** on a bench, and **out on the street**.
9. [ ] Look around: is anything missing or popping up that looks wrong? Screenshot that too.

30 or more on all of them = done. Less = the green lines on the card tell us what to take next.

## 2b. No cheap phone at hand? Your players' phones tell us (28 Dec)
Roblox measures every player. **Creator Hub > GYM ARC > Monitoring > Performance > tab Client.** The charts only show up with 100 or more players a day.
1. [ ] **Just before you publish:** set the dates to the last 7 days and take a screenshot of the four charts below. That is our "before".
2. [ ] **24 hours after Restart Servers**, and again **after 3 days** (weekend against weekend, so same days of the week): the same four charts, with **Breakdown by: Place Version**.

| Chart | Look at | Good sign |
|---|---|---|
| Client frame rate | Android and iPhone lines, Filter By **P50**, then **P10** (the slowest tenth) | both higher than before |
| Client memory usage percentage | Android | lower; close to 100% = phones about to crash |
| Unexpected out-of-memory exits | Android and iPhone | fewer |
| Client crash rate | all devices; a dashed line = too few players to trust | not higher |

Also the tab **Server > Server frame rate**: it should stay at 60. Lower makes people in the game walk in jumps for everybody.
3. [ ] Send us the screenshots. A sudden rise of crashes in the first hours: tell a session at once.

We only say "60 fps on phones" when these charts or the SPEED TEST card show it.

## 2c. Where in our game it stutters: our own fps report (28 Dec; only in a version that has it, ask the session)
The game counts its frames per place and sends the totals to Roblox's own analytics. No names, no ids, nothing a player sees. **Look about 24 hours after publishing.**
1. [ ] **Creator Hub > GYM ARC > Analytics > Custom**, button **View Events**: names that start with `Fps` must be in the list (this works within minutes).
2. [ ] 24 hours later: **Analytics > Explore**. Event **Fps**, aggregation **Average value**, breakdown **Custom field 1** (the place). Screenshot.
3. [ ] The same for **Fps_Slowest1** and **Fps_Under30**. Screenshots.
4. [ ] Once more **Fps_Under30**, breakdown **Custom field 2** (Phone, Tablet, PC, Console). Screenshot.
5. [ ] Event **Left**, aggregation **Count**, breakdown **Custom field 1** (the last place) and once more **Custom field 3**. Screenshots. It shows where people were when they left. "silent" = no sign of life for 20 seconds: a crash, the app closed or put away, or no network. **We can't tell these apart, so don't read it as a crash number.**

| Number | What it says | Good |
|---|---|---|
| Fps | pictures a second at that place | 55 or more |
| Fps_Slowest1 | the hitches: the slowest 1 in 100 pictures | 30 or more |
| Fps_Under30 | percent of the time slower than 30 | under 5 |
| Fps_Under55 | percent of the time that isn't 60 | the lower the better |

Places: Loading, Title, Menu (a window is open), Lifting, Benches, Gym, Street, Beach, Other. Each player visit counts once per place (long visits once per 10 minutes).
A place with few players says little: look at **Count** first, 50 or more.

## Known, not a fault to report
- The benches are the heaviest spot on a phone: just at our limit. First idea for the next version: lighter people there.
- **The black floor from your picture** is the dark rubber just inside the VIP room's door. On low graphics it turns pure black; on high graphics it is dark grey. Nothing is missing there. A lighter floor comes in a next version.
- People's routes in the gym cut close past some machines. Nobody gets stuck.

## If something breaks
Tell a session first. Last way out: Version History > **v5059** > open it, publish it, Restart Servers. Growth and coins stay.

**Don't publish any later version without asking:** the test switch is on in it.
