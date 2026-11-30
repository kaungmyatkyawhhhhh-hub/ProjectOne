"""Trainer cutscene voices, made on this PC with Kokoro-82M (Apache 2.0, free for commercial use).

    <kokoro venv>/python make_voices.py <folder with kokoro-v1.0.onnx and voices-v1.0.bin> [trainer ids]

Writes raw/<TrainerId>_<slot>_<take>.wav: 3 takes per line, each a bit faster, so process_voices.py can keep
the slowest one that fits the slot. Pitch is shifted per trainer (giants lower) without changing the length.
Only trainers whose roll plays RollCinematic are here (Sam and Nia never get it; Atlas and Solaris have their own story).
"""
import sys
from pathlib import Path

import numpy as np
import soundfile as sf
from kokoro_onnx import Kokoro
from pedalboard import Pedalboard, PitchShift

HERE = Path(__file__).parent
# id: (name, Kokoro voice, pitch in semitones, base speed, line a, line b)
LINES = {
    "MoneyCoach": ("Coach Lou", "am_michael", 0, 1.0, "Time is money, kid.", "Cha-ching."),
    "PumpCoach": ("Coach Rex", "am_fenrir", -1, 1.0, "Who wants a pump?", "Yeah!"),
    "AtlasCoach": ("Duke Ironside", "bm_george", -3, 0.9, "No excuses.", "Lock in."),
    "BlazeCoach": ("Volta", "af_bella", 1, 1.15, "I am the storm!", "Zap!"),
    "ShadeCoach": ("The Shadow", "am_onyx", -4, 0.9, "I was watching.", "Begin."),
    "PLGus": ("Big Gus", "am_santa", -1, 1.0, "Big weights, big Gus!", "Ha ha!"),
    "PLCarla": ("Carla Chalk", "af_kore", -1, 1.0, "Chalk up. Lift heavy.", "Easy."),
    "PLViktor": ("Viktor Steel", "bm_daniel", -2, 0.95, "Steel never bends.", "Now lift."),
    "PLBull": ("The Bull", "am_eric", -3, 1.0, "Here comes The Bull!", "Stampede!"),
    "PLGoliath": ("Goliath", "bm_lewis", -5, 0.9, "Nothing's too heavy.", "Too easy."),
    "GEGino": ("Gym Rat Gino", "am_puck", 1, 1.0, "Pump it up, baby!", "Oh yeah!"),
    "GESunny": ("Sunny Marino", "am_liam", 0, 1.0, "Sun, sand, squats!", "Surf's up!"),
    "GEFrankie": ("Frankie Bronze", "am_adam", -2, 1.0, "Old school rules!", "Classic."),
    "GEMax": ("Max Olympus", "am_echo", -2, 1.0, "Feel the pump!", "Massive!"),
    "GEApollo": ("The Golden Apollo", "bm_fable", -1, 0.95, "Be the statue.", "Golden."),
    "HFMarcus": ("Champ Marcus", "am_eric", 0, 1.0, "Champs never rest.", "Number one!"),
    "HFReyes": ("Olympian Reyes", "am_michael", 1, 1.05, "Go for gold!", "Gold!"),
    "HFTitan": ("The Bronze Titan", "am_adam", -5, 0.9, "Cast in bronze.", "Solid."),
    "HFHeracles": ("Heracles", "am_onyx", -1, 1.0, "One more rep!", "More!"),
}

if __name__ == "__main__":
    models = Path(sys.argv[1])
    kokoro = Kokoro(str(models / "kokoro-v1.0.onnx"), str(models / "voices-v1.0.bin"))
    raw = HERE / "raw"
    raw.mkdir(exist_ok=True)
    for tid, (name, voice, pitch, speed, a, b) in LINES.items():
        if sys.argv[2:] and tid not in sys.argv[2:]:
            continue
        for slot, text in (("a", a), ("b", b)):
            for take in range(3):
                y, sr = kokoro.create(text, voice=voice, speed=speed + 0.15 * take, lang="en-gb" if voice[0] == "b" else "en-us")
                assert len(y) > sr * 0.15, (tid, slot, "empty take")
                if pitch:
                    y = Pedalboard([PitchShift(semitones=pitch)])(y.astype(np.float32), sr)
                sf.write(raw / f"{tid}_{slot}_{take + 1}.wav", y, sr)
        print(tid, name, voice, "ok")
