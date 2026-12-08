# Research - Running a fair Roblox tournament (4 videos watched + tools)

Date: 2026-12-06
For: the 16-player skill tournament. Pink hosts, the owner plays. Doc: https://claude.ai/artifact/T1U7C4jdJCBzjgQTHAGyRb
Background: the owner's group ran 10 tournaments before, and they kept getting called rigged and messy.

## Videos watched (transcripts + frames, in Chrome, by 4 parallel forks)

| Video | Format | What went wrong |
| --- | --- | --- |
| SlingshotBwai - $20K YouTuber-only Rivals tournament (https://www.youtube.com/watch?v=WqbitHhxg2M) | 16 players, seeded 1v16, upper/lower bracket, semis best-of-3 | Host's own son and daughter in the bracket; players picked maps; one player had a random loadout; host lagged with no replay rule |
| MiniBloxia - $100,000 YouTuber tournament in Rivals (https://www.youtube.com/watch?v=rhHKuHWHovc) | Single elimination in one server, losers kicked | Someone played the whole event on another YouTuber's account and was disqualified at the end; map and loadout argued mid-match; no bracket graphic |
| SSundee - I Played in a Roblox 1v1 Tournament (https://www.youtube.com/watch?v=bLNFL9O53DU) | 6 friends, single elimination, first to 3 kills, "no class twice" rule | Host used a class he bought with Robux; "that's cheating" complaints with nobody ruling; bracket only said out loud |
| Vindooly - I Hosted a Roblox Rivals Tournament (https://www.youtube.com/watch?v=Xx1IzAJC94I) | 4 players, single elimination, each player bans 1 map and 1 weapon | Ping decided games; host gave "freebies" with no rule; host played in his own bracket; a finalist banned his own best weapon by mistake; surprise players and double-or-nothing added mid-event |

## Patterns (why tournaments look rigged)
1. The host also plays, or the host's family or friends play.
2. Rules are made up mid-event (lag freebies, map arguments, prize changes).
3. The bracket only lives in the host's head or voice, not shown to everyone.
4. Nobody checks who is behind each account.
5. Paid items or classes give an edge.

## Fixes used in our tournament
- Pink (not playing) makes every call. The owner plays, so has no say.
- Rules and game list sent to everyone at once, a week before. Nothing changes after the bracket is out.
- Maps by random wheel on camera. Same free weapons for all, no paid items.
- Account check: the person playing must own the account, or they're out.
- Bracket screenshot sent to everyone after every round.
- Lag: one replay per player per match, nothing else.

## Tools
- Challonge: free bracket site (Standard plan up to 256 players), shareable bracket page, score reporting, check-in.
- start.gg: check-in, score reporting with screenshots, auto bracket progression.
- Pick: Challonge for our size (16 players); fastest and simplest for one host.

## Games picked (niche, so nobody has a head start)
- Seeding and semis: Obby Trials (https://www.roblox.com/games/16952725324) - check private servers first
- Round of 16: classic sword 1v1 baseplate (https://www.roblox.com/games/5365215822) - free private servers, default sword only
- Quarters: Doomspire 1v1 (https://www.roblox.com/games/4745155478) - no gamepasses, free private servers

## Playtest on the owner's PC (6 Dec 2026, computer use)
- Obby Trials did not come up in Roblox search for "obby trials" - treat as dead. REPLACED by Obby Duels (2.4M visits, about 3-7 playing).
- Obby Duels: Race button opens "Create match" with 1v1 Bot, Classic (first to finish), Escalator, Time Trial (fastest time), Practice. Description also lists Randomized (random map) - don't use that one, it's luck.
- Obby Duels store: VIP gamepass, 2x Luck, 2x Exp, 2x Credits. In-game shop = effects, titles, crates. All cosmetic or XP - no speed or jump boosts seen. OK for a skill tournament.
- PING: the server was in the United States and ping showed 420-580 ms while JumpJumpVPN was running. Rule added: VPN off, both players show ping before each fight.
- Sword baseplate and Doomspire 1v1 NOT tested: clicks and typing in the Roblox app kept dropping, so I couldn't reach them. Test them by hand or in a second session.
- Clicking in the Roblox game: plain left_click often did nothing; mouse_move + left_mouse_down + left_mouse_up worked. Typing in the Roblox app search dropped "a" and spaces - send them with key presses.
