---
tags: [city-legends, jobs, economy, build]
created: 2026-11-18
---
# City Legends: jobs (ranks, paychecks, JOBS tab, vehicles, AFK posts)

Built 18-19 Nov 2026. Modelled on Roblox Southwest Florida (owner: "study roblox southwest florida's jobs and tell me what it is. and i will approve if its good"; approved 18 Nov; 19 Nov: "u should make jobs like in roblox southwest florida" and, approved, "make the POST jobs proper AFK jobs, like Southwest Florida"). Targets from [[2026-11-17 Car economy and Skyfreight crate design]]. Place saved (not published).

## What players get
- **JOBS tab** in the main menu (CAMPAIGN / CARS / HOUSES / JOBS / STORE), also from the HUD JOBS icon (briefcase, PC and phone), the job bar, and the Job Center kiosk on Myanmar Plaza's forecourt (Kabar Aye Pagoda Road, by spawn; E opens the tab). Take or quit **from anywhere**; 8 tiles with rank (R2/5 + title), pay per paycheck (x2 with Double Pay), workplace and one line. A post job closes the menu and points the gold ring + waypoint; a field job shows **GET <VEHICLE>**.
- **Job bar** under the level bar: job, rank title, R2/5, gold fill, "$X in 0:42"; "Off duty" otherwise. Posts: "ON DUTY · $200 in 0:42" / "Go to your post" / "Off duty: keep working?".
- **Job over your head and car** ("YBS Bus Driver · R2", gold; attribute `JobTag`; the driver doesn't see their car's).
- **Active (field) jobs** (stop in the gold ring): Delivery (old dispatch rings + rank pay and XP); Taxi (pickup, then fare); YBS Bus Driver (7 stops loop: Myanmar Plaza, Inya Lake, 9 Mile, Tea Shop Corner, Kamayut Flats, Mayangone, Pyay Road); Traffic Police (patrol points, hold 3 s radar; ticket when a real player speeds past, no fine for them).
- **Posts:** Tea Shop (Shwe Lahpet Tea Shop, Inya Lake), Fuel Station (Kabar Aye Fuel, the real Myawady station), Dealership Staff (Legends Motors), Mall Shop (Golden Thread Boutique, Myanmar Plaza).
- 5 ranks per job with Yangon titles (Spare Boy, Table Boy, Night Cabbie, Cadet ... YBS Legend, Tea House Owner); "PROMOTED: <title>".
- **Double Pay pass** (499 R$): x2 on all job pay (`DoublePay` attribute, id `Config.Passes.DoublePay`). The 2x Cash pass also multiplies job pay, so both = x4 (intended, per the store session).
- **Job vehicles:** YBS = Apex Grand Lounge van white and red, plate "YBS 36" (shortcut: no bus model); Taxi = Apex JZX100 Tourer yellow, plate "TAXI"; Police = same car white, plate "POLICE". Spawns in front of you (or swaps with your car), own slot so only you drive it; goes on quit / job change and your car returns if you were driving. Rule: a job vehicle's car must have `Body_Paint*` parts (the Regent Sport failed: no paint parts, shows maker's badge and "CROWN" / "Athlete").

## Posts are AFK jobs
- No daily cap (old: 2 h/day). Paid every paycheck while standing at the post. After 2 h in a row: "Still on shift? [KEEP WORKING]"; no tap in 5 min = off duty until tapped (leaving the post resets).
- **Serve prompt** (E, hold 0.6 s): Serve tea / Fill a tank / Help a buyer / Serve a shopper. Tip $40 x rank pay x Double Pay, +5 job XP, once per 20 s, on duty only. At fuel, a real player's car stopped within 40 studs is the customer: double tip, tank filled free.
- **Auto-rejoin before the 20-min idle kick** (**not officially approved by Roblox: watch moderation**): only for a player on duty at a post; client reports `Players.LocalPlayer.Idled`, server acts at 18 idle minutes (Idled fires about every 2 min), saves, `TeleportService:TeleportAsync` to the same server (`TeleportOptions.ServerInstanceId = game.JobId`), 3 tries, last to any server. Data: job, shift seconds, time, car id. On arrival only the saved job counts; stood at the post, on duty, shift carried over, no start menu; car comes from the garage.
- Owner decision (19 Nov, "ok sure"): post pay stays about 1/3 of active jobs; active jobs keep the no-AFK rule.

## Numbers (Config.Jobs)
| | Rank 1 | Rank 5 |
|---|---|---|
| Active paycheck / min | $100 | $270 |
| Active total / min (tasks + paycheck, test model) | bus ~$645, police ~$750, taxi ~$730 | ~x2.7 (about $100k/h) |
| Post paycheck / min | $200 | $540 |
- Rank multiplier 1 / 1.3 / 1.65 / 2.1 / 2.7. XP to rank 0 / 250 / 800 / 2,000 / 4,500. Duty 6 XP a minute; bus stop 6, police check 8, fare 20, delivery 25, ticket 10. Active: rank 2 in ~15 min, rank 5 in ~4 h (posts were ~6 days under the old cap).
- Task pay = (base + per stud) x rank: Bus 50 + 0.12; Police 80 + 0.15; Taxi 100 + 0.22 (fare leg only); Ticket 250.

## Anti-exploit
Server decides all pay; a stop counts only within 30 studs, nearly stopped, leg time at least distance / 300 studs/s; active pay stops after 150 s without a task; posts checked every second within 12 studs; remotes limited to 1 per 0.2 s; wanted players aren't on duty; saved in `profile.Activities.jobs` (`cur`, `xp`, `day`, `post`), cleaned on load. (Old rule, taking a job within 26 studs of the kiosk, is gone: `CenterRange` removed.)

Daily task "Earn 5 job paychecks"; stats `paychecks`, `promotions`, `jobtasks`.

## Code
- `src/shared/JobsData.lua` (Config.lua was 198,898 bytes, limit 199,000 in `pack_sync.py`): job texts, `Vehicles`, `Serve`, tips, `ShiftCheck` 2 h, `ShiftAnswer` 5 min, `RejoinIdle` 18 min, `RejoinTries`, `RejoinMaxAge`.
- `server/Jobs.lua` (take/quit, `vehicle`, `keep`, `idle`, `dropJobCar`, `tags`, shift check, `serve` + `buildServePrompts`, `restore` from `GetJoinData().TeleportData`); `server/Main.server.lua` `spawnFor` `opts.job` / `opts.look` (attribute `JobCar`, spawned `stolen` to skip wear / parts).
- `client/MainMenu.lua` `buildJobs`, `MainMenu.show(<tab>)`; `client/JobsClient.lua` (`open` -> `UI.onJobsButton`, `getState`, `call`, shift card, `Idled`); `client/UI.lua` JOBS button (LayoutOrder -1, icon "jobs"); `client/Main.client.lua` `rejoinedAtPost` (`JobRejoined`); `shared/JobRules.lua` (`postLeft`, `PostCapSeconds` removed).
- Studio hooks: `TestShiftSeconds`, `TestRejoin`.

## Testing
Studio, test save CityLegends_test, 19 Nov: kiosk and tab take, paychecks, promotions, vehicles, tags, posts, shift card, serve tip, idle rejoin via hook, PC and phone size; `jobs_test` OK (no Lune / luau-lsp on that PC); no script errors; store switched back to `CityLegends_v1`.

## Left to do
- Not tested: the live teleport, a 2-player test (police tickets, fuel customer, others' tags), a real phone, phone screenshot of the first build, post ring spots by eye (tea shop and dealership from data).
- A real bus body. No radar gun, cones or taser, no police-gear gamepass. No team colour in the player list (Teams not used). No fast travel to a workplace.
- Tea shop post is on the pavement in front of a shop (no interior; nearest real tea set prop 86 studs north by "Tea Shop Corner"). The 24-stud post ring is big on screen.
- Taxi uses its own fares (Chauffeur is a driver for you). Speed cameras off (owner, 3 Nov), so tickets only from real players.
- Badges on the van and Regent Sport: fixed 19 Nov, [[2026-11-19 Badge removal - van and Regent Sport]].
- Phone HUD icon column ran into steering: fixed the same night (grid: column 1 Dealer, Shop, Jobs, Menu, Cars; column 2 Goals, Chauffeur, House); not re-shot.

## Research: Southwest Florida jobs (18 Nov)
Pick a job (team change); paycheck on a timer (about once a minute) while on duty, by rank; most jobs 5 ranks (FinTech 10, Intern $125 to CEO $2,500); workplace jobs (Starblocks cafe, Dealership, Automart, Pharmacy, Club: must stay inside and roleplay) and earn-anywhere jobs (Police with PVP at robberies, Community Service Aide); Double Job Earnings pass (stacks to x4). Pay per paycheck: Barista $250 -> Owner $1,750; Police $220 -> $1,375; Dealership $250 -> $1,750; Southwest Speed up to $1,875.
- Copy: promotions as a long goal, paid time at a post, the 2x pass. Don't copy: active jobs paying no more than AFK ones, hidden promotion speed.
- Sources: [Wiki: Police](https://strigid.miraheze.org/wiki/Police), [Cafe Worker](https://strigid.miraheze.org/wiki/Cafe_Worker), [Dealership Employee](https://strigid.miraheze.org/wiki/Dealership_Employee), [Fintech Employee](https://strigid.miraheze.org/wiki/Fintech_Employee), [RobloxDen](https://robloxden.com/game-codes/southwest-florida/guides/southwest-florida-best-paying-jobs), [GamerJournalist](https://gamerjournalist.com/roblox-southwest-florida-best-paying-jobs/)

## Screenshots
![[2026-11-18 Jobs - HUD bar and Job Center kiosk.jpg]]
![[2026-11-18 Jobs - Job Center screen.jpg]]
![[2026-11-18 Jobs - promoted.jpg]]
![[2026-11-18 Jobs - bus stop target.jpg]]
![[2026-11-18 Jobs - tea shop paycheck.jpg]]
![[2026-11-19 Jobs SWFL - JOBS tab phone.jpg]]
![[2026-11-19 Jobs SWFL - JOBS tab PC (first build).jpg]]
![[2026-11-19 Jobs SWFL - YBS van on duty.jpg]]
![[2026-11-19 Jobs SWFL - taxi and overhead tag.jpg]]
![[2026-11-19 Jobs SWFL - overhead tag and patrol car.jpg]]
![[2026-11-19 Jobs SWFL - tea shop post on duty.jpg]]
![[2026-11-19 Jobs SWFL - post still on shift card.jpg]]
![[2026-11-19 Jobs SWFL - phone HUD JOBS icon (before the column wrap).jpg]]
