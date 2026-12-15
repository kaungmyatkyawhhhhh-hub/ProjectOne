# GYM ARC free plate set (15 Dec 2026, owner: "are these even using the new plate models?" -> realistic premium, no candy):
# the free bumpers 45 / 35 / 25 / 10 (+ the 100 bumper) = dense black rubber, a stainless insert with 6 bolts, a raised
# collar, a recessed face with raised lettering, a stepped outer band and a rounded rim; colour is only a MUTED code (the
# weight label + a thin ring on the step). The 5 = a small machined steel change plate. Shared by free_*.py.
KIND = {45: "bumper", 35: "bumper", 25: "bumper", 10: "bumper", 100: "bumper", 5: "steel"}
LABEL = {45: "45 LB", 35: "35 LB", 25: "25 LB", 10: "10 LB", 100: "100 LB", 5: "5 LB"}
GAME_T = {45: 0.175, 35: 0.155, 25: 0.14, 10: 0.12, 100: 0.175, 5: 0.175}   # PlateLook.Thickness (r2: thinner change bumpers)
DIA = {45: 2.7, 35: 2.7, 25: 2.7, 10: 2.7, 100: 2.86, 5: 0.95}
RATIO = {lb: GAME_T[lb] * 1.5 / DIA[lb] for lb in GAME_T}   # mesh t/d = what the game draws (VisualStretch 1.5)
CODE = {45: "#557BA6", 35: "#B07A38", 25: "#B9A245", 10: "#568764", 100: "#B4B9C0", 5: "#C9CDD3"}   # muted ID colours
# bumper profile, front half (x = thickness fraction, r = radius fraction), bore -> rim
BUMPER = [
    (0.47, 0.056), (0.50, 0.064), (0.50, 0.122), (0.48, 0.130), (0.45, 0.134),     # stainless insert (raised, chamfered)
    (0.45, 0.150), (0.48, 0.160), (0.48, 0.182), (0.44, 0.192),                    # rubber collar round the insert
    (0.37, 0.200), (0.36, 0.206),                                                  # down to the face
    (0.36, 0.396), (0.40, 0.404), (0.46, 0.414), (0.49, 0.426),                    # recessed face, step up
    (0.50, 0.436), (0.50, 0.452), (0.475, 0.456), (0.475, 0.462), (0.50, 0.466),  # outer band, a shallow groove
    (0.50, 0.476), (0.49, 0.488), (0.46, 0.497), (0.42, 0.5),                     # protective rim, crisp chamfer
]
BUMPER_LET = (0.355, 0.375)       # r2: shallow moulded letters        # letter base / top (x)
BUMPER_OUTER_FROM = 9             # rings from here on get the fine segment count
# steel change plate profile (bore fits the sleeve on a 0.95 plate)
STEEL = [
    (0.44, 0.165), (0.50, 0.175), (0.50, 0.255), (0.46, 0.265), (0.40, 0.272),     # hub boss
    (0.36, 0.282), (0.36, 0.400), (0.42, 0.410), (0.48, 0.420), (0.50, 0.432),     # field, step up
    (0.50, 0.475), (0.47, 0.492), (0.42, 0.5),                                      # rim lip, chamfer
]
STEEL_LET = (0.355, 0.38)
STEEL_OUTER_FROM = 5
def text_for(lb):   # (text, radius, cap height, top?)
    if KIND[lb] == "steel":
        return [("GYM ARC", 0.345, 0.046, True), ("5 LB", 0.335, 0.068, False)]
    return [("GYM ARC", 0.318, 0.056, True), (LABEL[lb], 0.300, 0.083, False)]
