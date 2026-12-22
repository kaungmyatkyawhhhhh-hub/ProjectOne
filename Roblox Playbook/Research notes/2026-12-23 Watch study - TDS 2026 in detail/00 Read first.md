# TDS 2026 in detail: what to take for LegendsTD

25 videos from 2026, watched 23 Dec 2026 by six watchers, one topic each. 24 are TDS, one is TDS Reforged (a different game, for its endless mode). Not all were watched whole: one lobby "video" was a single still picture with music, and each note lists what was really looked at. Sound was measured, never heard. Owner: "watch like 15 videos from 2026", "Study every details, including microdetails and tiny details", "we are missing the entire tds lobby too".

| Note | Topic |
|---|---|
| [[A Towers]] | towers, upgrades, shots, kills, panel |
| [[B Bosses]] | arrivals, deaths, boss bar, win card |
| [[C Why players stay]] | goals, payouts, quests, modes |
| [[D Shop and menus]] | battle pass, skins, prices, buttons |
| [[E Sound and complaints]] | sounds, music, what players hate |
| [[F Lobby]] | the whole lobby, and whether we need one |

Tool used: `Roblox Playbook/Tools/Video kit/youtube_quick_watch.js`. Game: [[Games/LegendsTD/README|LegendsTD]].

## What to build, in this order

1. **The boss fight.** TDS bosses stagger, hold still about half a second, drop in 0.15 to 0.45 s and mostly stay lying there, 3 to 5.5 s in all. Ours tips over in 0.9 s and is a puff at 1.5 s, and on a first win he lies on the road again two seconds later. Build: a 3 s death for both legends, the body stays; the boss bar gets a mark where a power fires, a short health number and a bright piece that shrinks after a big hit; the last wave in red. Also: one normal enemy per legend gets a trick you can see (the Goose sprints after its first hit), because all six of ours only walk and that is just what a TDS critic calls filler between cutscenes; a 3, 2, 1 with a tick before the first wave; the hint "The hut can jump!" comes every fight again (bug: `LTDClient.luau` sets `told` above its own `local told`).
2. **Home.** No walking lobby. Your won legends stand beside you, alive, at your size or bigger; the next one is a dark statue; tap to pick. On the first visit only PLAY shows. The result card gets a star bar ("2 of 5 stars, sure in 2 wins"), also after a loss.
3. **HARD El Silbón.** Same body, a gold look, one new power, one sure prize the first time. Not only more health.
4. **Units that change when you upgrade.** One new part per level, a glow only at the top. Try two units and look at them at phone size before making the rest. With it: a coin number at each kill, near ones joined together.
5. **Goals with a CLAIM button, then three daily goals.** Each needs a match. No login streak.
6. **A third legend.** Then the first thing to sell: one full skin for El Silbón. Endless mode last, paid only for a new best wave.

**This changes my earlier plan.** I had endless mode first. Nobody in the progress videos plays or mentions it, and a mode that always ends in a loss is close to TDS's "lose on purpose" grind, which both players hated. Against this: only two YouTubers, no player numbers, and nobody opened the Arcade tab.

**Why number 5 and 6 cannot wait for ever.** By our own odds (25%, sure on the third win) a player owns both legends after about 4.6 wins, roughly 30 minutes of won matches.

## Checked by a second pair of eyes
- Frames looked at again by the main session, not by the watchers: Brute and Grave Digger deaths (`boss death.jpg`), hard Krampus card, exact number and bright piece on the boss bar, red "20 / 20" (`hard card and boss bar.jpg`). All as reported.
- Checked in our code: boss powers at 66/33% and 75/50/25% with no mark on the bar, 6 s countdown, 25% and sure on the third win, team change refused during a match.
- **Two watchers disagreed** about boss deaths: A called ours better because of the win scene, B called it too quick. The win scene only plays the first time, so B is right for every other win.

## Sound
- TDS shots sit inside the music: 2 to 3 clear sounds a second, however many towers fire. Ours: two sounds a shot, no total limit. **Measured from files, not from a running match: record a late wave first,** then turn shots down if it is true.
- Four ticks, exactly 1.00 s apart, before each wave. Menu sounds never change pitch.
- About 4 s of near silence after the boss dies, before the win scene.
- Already equal: music steps back about 10 dB under voices, bass booms, stereo width.

## Keep ours, TDS is worse here
- 6 s from PLAY to wave 1. A TDS expert needs 22 s from lobby to map; a new player needed 2 min 23 s to his first defence.
- Boss entrances and name titles, the upgrade burst, the unit drop, the grey "too expensive" card, a clean picture late in the match. TDS late in a match is money numbers, red text and smoke.
- Big phone-size buttons. Never copy TDS sizes.

## Do not copy
Skill tree, third currency, adverts on the result card, 28-day login streak, level gates, 20 to 40 minute matches, "while supplies last", paid level skips, selling a legend you can win for free.

## Not known
- Price of the battle pass, of any skin or crate: never shown. No loss screen, no phone screen, no player numbers.
- Everything about "why they stay" comes from a few YouTubers who live from TDS views.
- None of this replaces real kids playing our game. That test has not happened.
