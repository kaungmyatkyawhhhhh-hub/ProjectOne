# IRON CULTURE motion spec (ChatGPT, 15 Dec 2026)
Asked by owner: "make sure theres motion effects too, ask chatgpt for help in making the best motion effects like interactionables and interactions and more". Chat: https://chatgpt.com/c/6b20cd5e-79d4-83ec-9606-98c18cdef1ad

Identity: mechanical weight, controlled impact, physical resistance. Input feedback 50-80 ms, transitions 120-220 ms, overshoot 1-2%.

| # | Interaction | Spec (S=UIScale, X/Y px, R deg, T transparency) | Gym reason |
|---|---|---|---|
| 1A | Window open | S .96→1.008, Y +18→−2, T 1→0, .18 Quart Out; settle .07 Quad Out; backdrop T→.42 .20 | locker door hits its stop |
| 1B | Window close | S 1→.975, Y +12, T→1, .14 Quad In | faster than opening |
| 2 | Card entrance | Y +12→0, S .98→1, T 1→0, .18 Quart Out, stagger .035 (cap .14), start .06 after open | plates loaded in sequence |
| 3A | Card hover | Y −3, S 1.018, .12 Quart Out; ring T .45→.18; exit .14 Quad Out | lifting a plate off the rack |
| 3B | Card press | S .98, Y +2, .065 Quad Out; release .11 Quart Out | resistance under the finger |
| 4A | Button hover | S 1.015, highlight, Y −1, .10 Quad Out | raised mechanical switch |
| 4B | Button press | S .97, Y +2, .055 Quad Out; release S 1.012 .08 Quart Out, settle .05 | switch compresses, locks back |
| 5A | Equip impact | card S .985 Y +2 .05; back .13 Quart Out; ring R +8°, T→.08 .12, →.25 .20 | plate seating |
| 5B | Tape slap | from X +18 Y −12 R −10° S 1.14 T .25 → rest R +2° S .98, .10 Quart In; settle .08 Quad Out | tape slapped on |
| 5C | Chalk + kick | at contact: 3 sprites 28-40 px, S .45→1.5, T .4→1, ±22 px, Y −12..−20, .30 Quad Out; shell Y +2 .035, back .10; clink at contact | dry tactile impact |
| 6 | Unequip peel | pivot top-left: R +18°, X +8 Y −5, width 75%, .10 Quad In; then X +24 Y −12 R +28° width 55% T→1 .09 Quad In; rack clink on detach | tape pulled away |
| 7A | Tab pin | slide S→.90 .12 Quart Out; S 1.08 .045; settle 1 .055 | selector pin seating |
| 7B | Tab content | old X −14 T→1 .08 Quad In; new X +14→0 .16 Quart Out (reverse when going left); cards Y +8 stagger .025 | drawers sliding |
| 8 | Tooltip | PC hover delay .32; S .98→1, Y +5→0, .12 Quart Out; exit .08 Quad In | spec placard |
| 9 | Count x3→x2 | old Y −9 T→1 .07 Quad In; new Y +9→0 .10 Quart Out (reverse when rising) | counter rolling |
| 10 | Denied | X −3,+3,−1,0 (.035/.045/.04/.045); red overlay T .80 | mechanism blocked |
| 11 | Idle | equipped ring T .25↔.32 2.4 s Sine InOut; knurl glint every 12 s; nothing else | quiet industrial room |
| 12A | ARC mark | X +18→0, .30 Quart Out, delay .05; tab switch nudge ±4 | architectural branding |
| 12B | Knurl | narrow gradient highlight R −25°, Offset −1→1 .42 Quad InOut, on open + every 12 s | light on machined ridges |

**Don't:** Elastic/Bounce, 1.10-1.20 hover scale, floating cards, endlessly spinning rarity rings, rainbow / repeated shine sweeps, full-screen shake, star/confetti bursts, animating every label, 0.5 s+ routine transitions, one sound for everything.
**Reduced motion:** .10 s fades only, no stagger/scale; tape fades; no chalk/kick; denied = red flash, no shake; counts swap; idle off.
**Top 3 per effort:** tape slap + synced clink; pin + directional content swap; heavy window landing + staggered cards.
**Rules:** never tween a UIGridLayout cell's position (animate an inner wrapper); cancel conflicting tweens, animate from current values, never block input; equip effects only after the server confirms.
