"""Fix a Bot - impatient kid simulation (14 Dec 2026).

Step timings were measured in Studio Play on version 42 (walk distance in studs,
wait = server animation time until the next action is possible).
The kid starts blind: they only see the arrow, the 2-4 word goal and what moves.

Run: python kidsim.py
"""
import math
import random

WALK_SPEED = 16 * 0.65  # studs/s incl. turning, overshooting, camera fiddling

# (label, walk studs, wait s, reward kind, confusion chance, what the kid sees)
# reward kinds: step = small "it worked", new = something new happens,
# cash = money pop (value in the 4th slot of reward), tier = new area/tier
LIVE = [
    ("test lift",      13, 1.2, ("new", 0),     .10, "arrow on bot + 'Test the bot'; lift stalls, battery smokes red"),
    ("pick battery",    4, 0.8, ("step", 0),    .15, "green glowing battery + 'Dead battery! Swap it'"),
    ("fit battery",    10, 1.0, ("step", 0),    .25, "carrying, arrow on slot + 'Fit the new battery'"),
    ("retest",          7, 1.1, ("step", 0),    .05, "'Test it again'"),
    ("send",           11, 7.3, ("cash", 420),  .10, "'Fixed! Send it out', bot drives off, +$420"),
    ("open wheel job",  3, 0.5, ("new", 0),     .20, "'New job!' arrow on a ticket"),
    ("test drive",      7, 2.8, ("new", 0),     .10, "'Test drive the bot', veers left, wheel smokes"),
    ("grab wheel",      8, 0.5, ("step", 0),    .10, "green wheel + 'Bad wheel! Grab a new one'"),
    ("fit wheel",       6, 0.5, ("step", 0),    .20, "'Fit the new wheel'"),
    ("test drive 2",    7, 2.8, ("cash", 300),  .05, "drives straight, FIXED!, +$300"),
    ("buy shop pad",   62, 0.5, ("tier", 0),    .10, "'Buy the small shop!' green pad, SHOP OPEN"),
    ("dock test",      31, 1.9, ("new", 0),     .15, "'Fix the dock sensor', red dot beside target"),
    ("trim",            3, 0.5, ("step", 0),    .25, "big arrow buttons, dot slides onto target"),
    ("dock retest",     3, 1.4, ("cash", 210),  .10, "check mark, +$210"),
    ("local trial",    21, 2.7, ("new", 0),     .10, "'Try local'; Bot A starts earning +$9 pops"),
    ("wet trial",       4, 5.8, ("new", 0),     .10, "'Try the wet slope'; bot slips"),
    ("rain kit pad",    6, 0.5, ("new", 0),     .10, "'Buy the rain kit' pad, charging bar appears"),
    ("storm offer",     0, 3.0, ("new", 0),     .45, "'Bonus job' button, text card with two choices"),
    ("storm lever",    20, 12.0, ("cash", 60),  .25, "'Flip the lever', shuttle runs, +$60"),
    ("storm 2nd",       0, 2.0, ("step", 0),    .30, "'Send it' / 'Skip' card"),
    ("storm lever 2",   0, 12.0, ("cash", 20),  .10, "shuttle again, +$20"),
]
CHARGE_LEFT_AFTER = 12 * 60  # rain kit charge, starts at "rain kit pad"
ROUTE_EVERY, ROUTE_PAY = 30, 9  # Bot A after the local trial


# v50: the shop and the rain kit are bought on the shop computer (screen opens, tiles, orange callout)
COMPUTER_SHOP = [
    ("walk to computer", 24, 0.5, ("step", 0),  .20, "'Hire a builder!' arrow on the computer monitor, 'Use'"),
    ("builders tile",     0, 0.8, ("new", 0),   .10, "desktop, orange 'Open me!' over Builders"),
    ("hire button",       0, 0.5, ("step", 0),  .10, "website, orange 'Hire the builder!' over the green button"),
    ("watch builder",    10, 7.5, ("tier", 0),  .05, "builder walks in, hammers the wall, SHOP OPEN"),
]
COMPUTER_RAIN = [
    ("walk to computer 2", 12, 0.5, ("step", 0), .15, "'Order the rain kit' arrow on the computer"),
    ("botmart tile",       0, 0.8, ("new", 0),  .10, "'Open me!' over BotMart"),
    ("order button",       0, 0.5, ("step", 0), .10, "'Order it!' over the rain kit card"),
    ("delivery wait",     10, 8.0, ("step", 0), .05, "tracker counts 8 s, box bounces onto the pad"),
    ("open box",           2, 0.6, ("new", 0),  .05, "'Open the delivery', charging bar appears"),
]


def with_computer(steps):
    out = []
    for s in steps:
        if s[0] == "buy shop pad":
            out += COMPUTER_SHOP
        elif s[0] == "rain kit pad":
            out += COMPUTER_RAIN
        else:
            out.append(s)
    return out


def v55(steps):
    """v55: send drive 6 s -> 2.4 s, battery outline always in the slot while carrying,
    storm on a phone (rings only when it is the goal, two picture buttons), shuttle ~3 s,
    computer opens on the right page."""
    out = []
    for s in steps:
        name = s[0]
        if name in ("builders tile", "botmart tile"):
            continue
        if name == "send":
            s = ("send", 11, 3.1, ("cash", 420), .10, s[5])
        elif name == "fit battery":
            s = (name, s[1], s[2], s[3], .08, "pulsing see-through battery in the slot")
        elif name == "storm offer":
            s = ("storm offer", 0, 2.0, ("new", 0), .12, "phone rings: Dispatch is calling, Answer; MEDICINE / TV picture buttons")
        elif name == "storm 2nd":
            s = ("storm 2nd", 0, 1.5, ("step", 0), .08, "phone: One more parcel! SEND IT / SKIP")
        elif name.startswith("storm lever"):
            s = (name, s[1], 3.0, s[3], s[4], s[5])
        out.append(s)
    return out


def v58(steps):
    """v58: wheel job opens by itself 1.5 s after the payout (no ticket click), 'Dead battery! Grab the
    new one', wheel slot outline (already in v55, sim was stale), builder 7.5 s -> 3.7 s, dock goal says
    'Move the dot onto the target' and the arrow points only at the right trim button."""
    out = []
    for s in v55(steps):
        name = s[0]
        if name == "open wheel job":
            s = (name, 0, 1.5, ("new", 0), 0.0, "next job opens by itself")
        elif name == "pick battery":
            s = (name, s[1], s[2], s[3], .08, "'Dead battery! Grab the new one', green battery")
        elif name == "fit wheel":
            s = (name, s[1], s[2], s[3], .08, "pulsing see-through wheel in the slot")
        elif name == "watch builder":
            s = (name, s[1], 3.7, s[3], s[4], s[5])
        elif name == "trim":
            s = (name, s[1], s[2], s[3], .10, "'Move the dot onto the target', arrow on one button")
        out.append(s)
    return out


def v59(steps):
    """v59: computer desk moved from the far left wall to the front-right corner (by the fleet signs).
    Measured: wheel job -> computer 27 -> 14 studs, wet slope sign -> computer 24 -> 5,
    queue pad -> computer 41 -> 21; computer -> delivery pad 9 -> 20 (pad not moved: it is also
    the old walk-on shop pad)."""
    out = []
    for s in v58(steps):
        name = s[0]
        if name == "walk to computer":
            s = (name, 12, s[2], s[3], s[4], s[5])
        elif name == "walk to computer 2":
            s = (name, 5, s[2], s[3], s[4], s[5])
        elif name == "delivery wait":
            s = (name, 20, s[2], s[3], s[4], s[5])
        out.append(s)
    return out


# after the rain kit: (cash earned since the rain kit, reward kind, seconds spent on it)
# helper bot $900, turbo $1,800 (both via computer + delivery box), rival passes by lifetime cash
LADDER = [(900, "tier", 20), (2700, "tier", 20)]
RIVALS = [900, 2500, 6000, 15000]


def kid(steps, patience, rng, repeat_job=None, charge=CHARGE_LEFT_AFTER, horizon=600, graded=False, breakdown=None,
        ladder=None, rivals=None, unlock_every=None, unlock_max=12):
    """Returns the second the kid quits (or horizon)."""
    t = 0.0
    bored = 0.0
    seen = 0  # habituation: rewards wear off
    events = []  # (time, kind) for route pops
    route_start = None
    charge_end = None
    lifetime, since_rain, rival_i, ladder_i, turbo = 0, None, 0, 0, 1
    fixes = 0

    def earn(amount):
        nonlocal lifetime, since_rain, rival_i
        lifetime += amount
        if since_rain is not None:
            since_rain += amount
        while rivals and rival_i < len(rivals) and lifetime >= rivals[rival_i]:
            reward("new")  # "You passed Rusty Repairs!" pop + rank change
            rival_i += 1

    def tick(seconds, rate):
        nonlocal t, bored
        while seconds > 0:
            dt = min(1.0, seconds)
            # route pops land while the kid is busy too
            if route_start is not None and int((t + dt - route_start) // ROUTE_EVERY) > int((t - route_start) // ROUTE_EVERY):
                reward("route")
                earn(ROUTE_PAY * turbo)
            if charge_end is not None and t < charge_end <= t + dt:
                reward("tier")
            bored += dt * rate
            t += dt
            seconds -= dt
            if bored >= patience:
                return False
        return True

    def reward(kind, cash=0):
        nonlocal bored, seen
        base = {"step": 4, "new": 8, "tier": 16, "route": 1.5}.get(kind, 0)
        if kind == "cash":
            base = 4 + math.log10(max(cash, 1)) * 3
        bored = max(0.0, bored - base / (1 + seen * 0.03))
        seen += 1

    for label, walk, wait, (kind, cash), confuse, _ in steps:
        react = rng.uniform(0.6, 2.2)
        lost = rng.uniform(3, 10) if rng.random() < confuse else 0
        where[0] = label
        if not tick(react, 0.2):
            return t
        if lost and not tick(lost, 1.4):  # standing there not knowing what to do
            return t
        if not tick(walk / WALK_SPEED, 0.0):  # walking to the arrow = doing something
            return t
        if not tick(wait, 0.0 if wait < 4 else 0.7):  # watching something move
            return t
        reward(kind, cash)
        if kind == "cash":
            earn(cash)
        if label == "local trial":
            route_start = t
        if label in ("rain kit pad", "open box"):  # "open box" = rain kit via the computer (fixed 14 Dec)
            charge_end = t + charge
            since_rain = 0
    # after the scripted content: only route pops and the charging bar (or a repeat job)
    where[0] = "after content (waiting on charge)"
    while t < horizon:
        if repeat_job:
            every, work, pay = repeat_job
            if not tick(rng.uniform(0.6, 2.2) + every - work, 0.9):
                return t
            if not tick(work, 0.0):
                return t
            reward("new" if rng.random() < .5 else "cash", pay)  # a different broken part each time
            earn(pay)
            fixes += 1
            if unlock_every and fixes % unlock_every == 0 and fixes // unlock_every <= unlock_max:
                reward("new")  # v57: "NEW CUSTOMER: Pizza bot!" and that bot joins the line
            if ladder and ladder_i < len(ladder) and since_rain is not None and since_rain >= ladder[ladder_i][0]:
                where[0] = f"buying ladder item {ladder_i + 1}"
                if not tick(ladder[ladder_i][2], 0.0):  # walk to the computer, order, wait for the box, open it
                    return t
                reward(ladder[ladder_i][1])
                if ladder_i == 1:
                    turbo = 2
                ladder_i += 1
                where[0] = "after content (waiting on charge)"
            if graded:  # 3-tick test + star grade reveal after each fix
                if not tick(2.0, 0.0):
                    return t
                reward("step")
            if breakdown and rng.random() < 17 / breakdown:  # a route bot stops and smokes: a fresh errand
                if not tick(rng.uniform(4, 8), 0.0):
                    return t
                reward("new")
        else:
            if not tick(1, 1.4 if (charge_end is None or charge_end - t > 30) else 0.7):
                return t
    return horizon


where = [""]
LAST_PLACES = {}


def run(name, steps, n=3000, median=11, **kw):
    rng = random.Random(7)
    quits = []
    places = {}
    for _ in range(n):
        patience = math.exp(rng.gauss(math.log(median), 0.45))
        q = kid(steps, patience, rng, **kw)
        quits.append(q)
        if q < 600:
            places[where[0]] = places.get(where[0], 0) + 1
    LAST_PLACES[name] = places
    marks = [15, 30, 60, 120, 180, 300, 600]
    stay = {m: sum(q >= m for q in quits) / n for m in marks}
    return name, stay, sorted(quits)[n // 2]


def content_end(steps):
    return sum(2 + w / WALK_SPEED + wait for _, w, wait, *_ in steps)


if __name__ == "__main__":
    fast_send = [s if s[0] != "send" else ("send", 11, 3.0, ("cash", 420), .10, s[5]) for s in LIVE]
    closer_pad = [s if s[0] != "buy shop pad" else ("buy shop pad", 20, 0.5, ("tier", 0), .10, s[5]) for s in fast_send]
    phone_storm = [s if not s[0].startswith("storm offer") else ("storm offer", 0, 2.0, ("new", 0), .15, "phone rings: 'Medicine! Urgent!' two big buttons") for s in closer_pad]
    phone_storm = [s if s[0] != "storm 2nd" else ("storm 2nd", 0, 1.5, ("step", 0), .10, s[5]) for s in phone_storm]
    # clearer cue = confusion chance cut to 0.05 (e.g. ghost outline where the part goes)
    CONFUSING = {"fit battery", "open wheel job", "fit wheel", "trim"}
    clear = [s if s[0] not in CONFUSING else (s[0], s[1], s[2], s[3], .05, s[5]) for s in phone_storm]
    short_storm = [s if not s[0].startswith("storm lever") else (s[0], s[1], 6.0, s[3], s[4], s[5]) for s in clear]
    versions = [
        ("A live (v42)", LIVE, {}),
        ("B delivery wait 7.3s -> 3s", fast_send, {}),
        ("C + shop pad 62 -> 20 studs", closer_pad, {}),
        ("D + storm on the phone (less reading)", phone_storm, {}),
        ("E + repeat repair jobs (new bot every 25s, 15s work, $40)", phone_storm, {"repeat_job": (25, 15, 40)}),
        ("F + rain charge 12 -> 3 min", phone_storm, {"repeat_job": (25, 15, 40), "charge": 180}),
        ("G repeat jobs as a queue (next bot already waiting)", phone_storm, {"repeat_job": (17, 15, 40)}),
        ("H + clearer cues on the 4 confusing steps", clear, {"repeat_job": (17, 15, 40)}),
        ("I + shorter storm shuttle 12s -> 6s", short_storm, {"repeat_job": (17, 15, 40)}),
        ("J live v50 (queue + shop computer)", with_computer(LIVE), {"repeat_job": (17, 15, 40)}),
        ("K + graded repairs", with_computer(LIVE), {"repeat_job": (17, 15, 40), "graded": True}),
        ("L + route breakdowns every ~90s", with_computer(LIVE), {"repeat_job": (17, 15, 40), "graded": True, "breakdown": 90}),
        ("M + shuttle 6s, charge 12 -> 4 min", [s if not s[0].startswith("storm lever") else (s[0], s[1], 6.0, s[3], s[4], s[5]) for s in with_computer(LIVE)],
         {"repeat_job": (17, 15, 40), "graded": True, "breakdown": 90, "charge": 240}),
    ]
    print(f"scripted content ends around {content_end(LIVE):.0f}s for a kid who never hesitates\n")
    print(f"{'version':58} " + " ".join(f"{m:>5}s" for m in [15, 30, 60, 120, 180, 300, 600]) + "  median quit")
    for label, steps, kw in versions:
        for med in (11,):
            name, stay, mq = run(label, steps, median=med, **kw)
            print(f"{name:58} " + " ".join(f"{stay[m]*100:5.0f}%" for m in stay) + f"  {mq:6.0f}s")
    for key in (versions[0][0], versions[-1][0]):
        top = sorted(LAST_PLACES[key].items(), key=lambda kv: -kv[1])[:6]
        print(f"\nwhere kids quit, {key}: " + ", ".join(f"{k} {v/30:.0f}%" for k, v in top))
    print("\nsensitivity (live vs E):")
    for med in (7, 11, 16):
        for label, steps, kw in (versions[0], versions[-1]):
            name, stay, mq = run(label, steps, median=med, **kw)
            print(f"patience {med:2}s  {name:58} " + " ".join(f"{stay[m]*100:5.0f}%" for m in stay))
