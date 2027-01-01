# Join crashes on phones (2 Jan 2027)

v5583, saved clean, not published. Goal: fewer crashes in the first 1-2 minutes on Android. Same look.

## Causes found (simulated phone in Studio)
- Up to 139 pictures fetched at once in the seconds the menus and the gym come in: 200-330 MB extra for a moment.
- One heavy window script (shop 0.4 s on a PC) still froze the phone, StartGate only spread whole scripts.
- MobilePerfClient + PhoneWorldClient looked at every arriving map piece in the same moment (0.3 s per 5,000 pieces on a PC; the map has about 20,000).
- 2,300 pieces of the old body set (BodyStagesR15 GS1-25) were sent to every player; nobody wears them.

## Changes
- `Shared.PhoneFetch`: phones only, pictures 6 at a time, after the menu. `Shared.Arrivals`: map pieces a few ms a frame.
- `StartGate.Breathe` (called by Theme.New): a heavy window lets frames through while it builds.
- Old body set moved to `ServerStorage.JoinMemory_Before2Jan.BodyStagesR15_GS1to25` (GS0 stays: stock hands and feet).
- `[Join]` log lines now also say pictures MB, scripts MB and how many downloads wait.
- Way back: scripts in `ServerStorage.JoinMemory_Before2Jan`.

## Before and after (single runs in Studio, they vary)
- Biggest freeze while the menus build: 1.3 s -> 0.3 s. Pictures waiting: 139 -> 71. Picture peak: +203 MB (one run +333) -> +174 MB.
- NOT better: 1-2 s freezes in the first 7 s (in Studio part of it is the server on the same PC).
- FULL 28 PASS, 1 FAIL = own test flag, 1 SKIP. Real phone not tested. Proof = live crash rate (was 9.9-13.9 %).

## Mistake
PhoneFetch first required LowEnd while LowEnd was still loading: one of the test joins never reached the menu. Fixed: PhoneFetch, Arrivals and StartGate require nothing.
