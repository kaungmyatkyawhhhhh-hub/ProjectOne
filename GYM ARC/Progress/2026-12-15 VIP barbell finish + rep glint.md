# 2026-12-15 VIP barbell finish + rep glint (v4062, saved, not published)

VIP is prestige-only (replan). Cosmetic only, keyed on the player attribute `Pass_VIP == true`.

- **Plates:** `GymAssets.PlatePrints.vip_<lb>` for 5/10/25/35/45/100. Satin charcoal `#26272B` with gold print, rim line, insert and code ring. They reuse the free plates' normal maps. Source: `Art/Plates/free/free_tex_vip.py`; ids are in `Art/Plates/free/vip_ids.txt`. `PlateClient` swaps `bumper_<lb>` prints for `vip_<lb>` when the lifter is VIP.
- **Bar:** `PlateClient` `VIP.TintBar` tints the gym bar (T1):
  - shaft, knurl and joints: black chrome `#2C2F35`;
  - sleeves, collars, end caps and clips: gold `#C9A045`.

  Bought bars (T2-T6) keep their own look.
- **Flourish:** `StarterPlayerScripts.VipFlourishClient`. On each counted rep (machine `Reps` attribute), both bar end caps get a gold star glint, gold dust and a warm light pulse. Every 10th rep is a bigger burst. Drawn within 120 studs. The first version's glint was too big and white; it is now gold, size 0.6 (0.95 on the 10th rep), with brightness halved.
- **Blind review** (temporary ChatGPT chat, "a game I found"):
  - plates render: 8.2;
  - in-game bar + flourish: 8/10.

  Its notes for later: more reflective black chrome, four-point glints, a small VIP emblem on the plates.
- The money session has been sent the hook names.
