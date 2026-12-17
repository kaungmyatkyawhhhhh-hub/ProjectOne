{
  "results": [
    {
      "area": "API",
      "checks": 32,
      "failures": {},
      "id": "API-a",
      "notes": {},
      "status": "PASS",
      "title": "M1 public API exists with the §5b signatures and state fields"
    },
    {
      "area": "AT28",
      "checks": 13,
      "failures": {},
      "id": "AT28-a",
      "notes": [
        "free ring amplitude after the move = 0.2045 rad (linear regime needs a small amplitude)",
        "period 1 = 3.1071 s (error -0.41%)",
        "period 2 = 3.1038 s (error -0.52%)",
        "period 3 = 3.1037 s (error -0.52%)"
      ],
      "status": "PASS",
      "title": "ring-down with the trolley still, loaded L=11: peak-to-peak period 3.12 s +-3%"
    },
    {
      "area": "AT28",
      "checks": 14,
      "failures": {},
      "id": "AT28-b",
      "notes": [
        "free ring amplitude after the move = 0.2711 rad (linear regime needs a small amplitude)",
        "period 1 = 2.7307 s (error -0.34%)",
        "period 2 = 2.7257 s (error -0.52%)",
        "period 3 = 2.7255 s (error -0.53%)"
      ],
      "status": "PASS",
      "title": "ring-down with the trolley still, empty L=8.7: peak-to-peak period 2.74 s +-3%"
    },
    {
      "area": "AT28",
      "checks": 3,
      "failures": {},
      "id": "AT28-c",
      "notes": [
        "max |theta| reached 0.6000; steps pinned at the clamp: 55"
      ],
      "status": "PASS",
      "title": "clamp: |theta| never exceeds 0.6 under hard reversals; at the clamp theta' is not outward (inelastic stop)"
    },
    {
      "area": "AT28",
      "checks": 2,
      "failures": {},
      "id": "AT28-d",
      "notes": {},
      "status": "PASS",
      "title": "damping: ring-down amplitude decays to ~0 (c = 1.4: amplitude factor exp(-14) after 20 s)"
    },
    {
      "area": "AT37",
      "checks": 1409,
      "failures": {},
      "id": "AT37-a",
      "notes": {},
      "status": "PASS",
      "title": "container roll leans toward the rope: theta>0 -> up-vector X<0; theta<0 -> X>0; theta=0 upright"
    },
    {
      "area": "AT37",
      "checks": 817,
      "failures": {},
      "id": "AT37-b",
      "notes": {},
      "status": "PASS",
      "title": "container centre = (x + L sin th, 40 - L cos th, 0) with L loaded and empty"
    },
    {
      "area": "AT37",
      "checks": 2,
      "failures": {},
      "id": "AT37-c",
      "notes": {},
      "status": "PASS",
      "title": "swing direction: accelerating toward +X pushes theta negative (container lags); toward -X positive"
    },
    {
      "area": "AT29",
      "checks": 3,
      "failures": {},
      "id": "AT29-a",
      "notes": {},
      "status": "PASS",
      "title": "SwingEnabled=false: theta = theta' = 0 every step; container X == trolley X; a_t still recorded"
    },
    {
      "area": "AT29",
      "checks": 3,
      "failures": {},
      "id": "AT29-b",
      "notes": {},
      "status": "PASS",
      "title": "trolley timings identical with swing on and off (spec: within 1 frame; tested: exact), peak speed 12"
    },
    {
      "area": "AT29",
      "checks": 6,
      "failures": {},
      "id": "AT29-c",
      "notes": {},
      "status": "PASS",
      "title": "swing off clears theta and theta'; re-enabling starts from rest; setLength carries theta/theta' over"
    },
    {
      "area": "AT29",
      "checks": 32,
      "failures": {},
      "id": "AT29-f",
      "notes": {},
      "status": "PASS",
      "title": "hoist ease: easeToRest() drives theta linearly to 0 in 0.2 s with theta' = -theta0/0.2, easing true until both are exactly 0"
    },
    {
      "area": "AT29",
      "checks": 2,
      "failures": {},
      "id": "AT29-d",
      "notes": {},
      "status": "PASS",
      "title": "setTarget clamps to [-14, 28]"
    },
    {
      "area": "AT29",
      "checks": 3,
      "failures": {},
      "id": "AT29-e",
      "notes": {},
      "status": "PASS",
      "title": "a_t = (v_new - v_old)/dt each step incl. the snap step; theta update is the specified semi-implicit Euler"
    },
    {
      "area": "AT9",
      "checks": 10,
      "failures": {},
      "id": "AT9-a",
      "notes": {},
      "status": "PASS",
      "title": "targeting table: -3.26 off, 3.2499 col 1, 3.25 col 2, 16.5 col 4, 29.25 off; unchanged after the ship rolled"
    },
    {
      "area": "AT9",
      "checks": 19,
      "failures": {},
      "id": "AT9-b",
      "notes": {},
      "status": "PASS",
      "title": "every column edge +-1e-6 and centre; far values"
    },
    {
      "area": "AT18",
      "checks": 4,
      "failures": {},
      "id": "AT18-a",
      "notes": {},
      "status": "PASS",
      "title": "swing shifts the target: trolley at x=13, theta 0.25 -> col 3, theta 0.35 -> col 4; the real crane changes columns vs a rigid one"
    },
    {
      "area": "AT18",
      "checks": 120,
      "failures": {},
      "id": "AT18-b",
      "notes": [
        "worst slotCF deviation from the spec formula: 0.0000019660499219753547"
      ],
      "status": "PASS",
      "title": "shipCF/slotCF follow the spec formula for every col/tier, level and rolled, bobbing"
    },
    {
      "area": "AT18",
      "checks": 180,
      "failures": {},
      "id": "AT18-c",
      "notes": [
        "worst landing error over 60 drops: 0.000e+00"
      ],
      "status": "PASS",
      "title": "a drop lands on the LIVE slot (within 0.01) for every col/tier, with the ship level, tilted and bobbing"
    },
    {
      "area": "AT18",
      "checks": 15,
      "failures": {},
      "id": "AT18-d",
      "notes": {},
      "status": "PASS",
      "title": "drop timing and path (ship frozen): phase 1 = 0.15 s at constant world Y, phase 2 T = sqrt(2*s0/120), s(t) = s0(1-(t/T)^2)"
    },
    {
      "area": "AT18",
      "checks": 1,
      "failures": {},
      "id": "AT18-e",
      "notes": {},
      "status": "PASS",
      "title": "drop is not done early"
    },
    {
      "area": "AT17",
      "checks": 11,
      "failures": {},
      "id": "AT17-a",
      "notes": {},
      "status": "PASS",
      "title": "balance and tilt: M = sum of weights; M=+2 settles to roll -5 deg (clockwise); M=-2 to +5; M=0 to 0; M=+4 to -10 (mean)"
    },
    {
      "area": "AT17",
      "checks": 7,
      "failures": {},
      "id": "AT17-b",
      "notes": {},
      "status": "PASS",
      "title": "M=+2: col 5 tier 1 slot is LOWER than col 1 by about 2.27 (right side down)"
    },
    {
      "area": "AT17",
      "checks": 15,
      "failures": {},
      "id": "AT17-c",
      "notes": {},
      "status": "PASS",
      "title": "topple (Ship owns it): M=+5 -> topple() rolls linearly to -18 deg (clockwise) in 0.6 s and holds; M=-5 mirrors; reset() restores"
    },
    {
      "area": "AT17",
      "checks": 2,
      "failures": {},
      "id": "AT17-d",
      "notes": [
        "overshoot 0.2371 (analytic 0.2538), peak time 0.250 s (analytic 0.273 s)"
      ],
      "status": "PASS",
      "title": "tilt dynamics: step response overshoot ~25.4% and first peak ~0.273 s (natural period 0.5 s, damping ratio 0.4)"
    },
    {
      "area": "AT17",
      "checks": 5,
      "failures": {},
      "id": "AT17-e",
      "notes": {},
      "status": "PASS",
      "title": "bob +-0.15 at 0.25 Hz; warning wobble +-0.5 deg at 1 Hz only when |M| is 3-4"
    },
    {
      "area": "AT31",
      "checks": 3,
      "failures": {},
      "id": "AT31",
      "notes": [
        "lowest carried corner: analytic sweep over |theta|<=0.6 = 26.902; real Crane run = 26.902 (CL-004 review: 26.90)",
        "highest placed corner: steady (wobble+bob) = 24.735 -> clearance 2.167; including the landing transient = 25.143 -> clearance 1.760",
        "MARGIN over the 2.0 floor: steady 0.167; with transient -0.240 (the transient happens while the crane is empty, so it is informational)",
        "AT31 literal parameters from Config: clearance 2.025"
      ],
      "status": "PASS",
      "title": "clearance (lowest carried corner minus highest placed corner) >= 2.0 across the envelope, measured on the real Ship and Crane"
    },
    {
      "area": "AT1",
      "checks": 5,
      "failures": {},
      "id": "AT1",
      "notes": [
        "swing-on columns 4,5,0,4,2 | swing-off columns 3,5,1,4,2"
      ],
      "status": "PASS",
      "title": "same scripted input log twice -> identical drop columns and bit-identical theta series; a different log differs; swing changes landings"
    },
    {
      "area": "CFG",
      "checks": 16,
      "failures": {},
      "id": "CFG-a",
      "notes": {},
      "status": "PASS",
      "title": "Config equals the §5 baseline numbers (mutation gap found: AT28-c used Config's own clamp). Informational gate for tuning: a deliberate tuning change must update this and re-run AT31"
    },
    {
      "area": "D1",
      "checks": 9,
      "failures": [
        "switch off after step 2: max |theta| after the switch = 0.1596 rad, max |theta'| = 1.0641 (must be 0)",
        "switch off after step 5: max |theta| after the switch = 0.1064 rad, max |theta'| = 1.0641 (must be 0)"
      ],
      "id": "D1-a",
      "notes": {},
      "status": "FAIL",
      "title": "swing switched OFF during the hoist ease: theta = theta' = 0 on every remaining step; easing still ends at step 12"
    },
    {
      "area": "D1",
      "checks": 1,
      "failures": {},
      "id": "D1-b",
      "notes": {},
      "status": "PASS",
      "title": "swing off BEFORE the ease (control, known to work): theta stays 0 for the whole ease"
    },
    {
      "area": "D1",
      "checks": 12,
      "failures": {},
      "id": "D1-c",
      "notes": {},
      "status": "PASS",
      "title": "swing ON throughout the ease still follows the linear curve and ends at 0 (regression guard for the D1 fix)"
    },
    {
      "area": "RK",
      "checks": 5,
      "failures": {},
      "id": "RK-a",
      "notes": {},
      "status": "PASS",
      "title": "rockUnsafe: adds 4 deg * sin(2 pi t/0.75) to the spring roll for 1.5 s, then exactly the spring roll again; rocking true meanwhile"
    },
    {
      "area": "RK",
      "checks": 2,
      "failures": {},
      "id": "RK-b",
      "notes": {},
      "status": "PASS",
      "title": "rockUnsafe on a tilted ship (M=+2): rock is added on top of the spring roll (not replacing it); two full rocks"
    },
    {
      "area": "RK",
      "checks": 3,
      "failures": {},
      "id": "RK-c",
      "notes": {},
      "status": "PASS",
      "title": "design decisions accepted by CL-004 (not spec text): rock ignored after topple; reset() cancels rock; restart while rocking"
    }
  ],
  "summary": {
    "ERROR": 0,
    "FAIL": 1,
    "PASS": 34
  }
}