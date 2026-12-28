"""make_trailer.py: writes the two Studio texts of the 30 s trailer (README.md beside it).
  python tools/trailer/make_trailer.py          trailer.json + film.json + *.src.luau -> stage_server.luau, film_client.luau
trailer.json is the storyboard as it was planned (don't edit it here), film.json is what the builder added.
(27 Dec: shots 3 and 12 of trailer.json were written anew for the big prison, build/swarm27/trailer.json is older: never copy it over)"""
import json, os, re

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, "..", ".."))
LIMIT = 150000  # (it travels in the tool pack now, not by paste; Studio refuses 200,000)


def read(name):
    return open(os.path.join(HERE, name), encoding="utf-8").read()


def lua(v):
    """a Python value as a Luau table"""
    if v is None:
        return "nil"
    if isinstance(v, bool):
        return "true" if v else "false"
    if isinstance(v, (int, float)):
        return f"{v:.6g}" if abs(v) < 1000 else f"{v:.7g}"
    if isinstance(v, str):
        return json.dumps(v, ensure_ascii=False)
    if isinstance(v, dict):
        return "{" + ",".join((k if re.fullmatch(r"[A-Za-z_]\w*", k) else f'["{k}"]') + "=" + lua(x) for k, x in v.items() if x is not None) + "}"
    return "{" + ",".join(lua(x) for x in v) + "}"


def path(keys):
    return [[k["t"], *k["pos"]] for k in keys]


def prison():
    """the prison's own plan -> the world: PrisonData.Frame, which is JailData's"""
    text = open(ROOT + "/src/shared/JailData.lua", encoding="utf-8").read()
    n = [float(x) for x in re.findall(r"-?\d+(?:\.\d+)?", re.search(r"Frame = CFrame\.fromMatrix\(v\((.*)\)\),", text)[1].replace("Vector3.yAxis", "0, 1, 0"))]
    at, axes = n[:3], (n[3:6], n[6:9], n[9:12])
    return lambda p, way=False: [(0 if way else at[i]) + sum(p[k] * axes[k][i] for k in range(3)) for i in range(3)]


def car_def(c):
    out = {"id": c["id"]}
    if "accent" in c:  # (the hero drives in its own paint: nothing to set)
        out["look"] = {"paint": c["paint"], "accent": c["accent"], "finish": "gloss", "plate": c["plate"]}
        out["job"] = "police" if c["plate"] == "POLICE" else "taxi"
    return out


def data():
    plan, film = json.loads(read("trailer.json")), json.loads(read("film.json"))
    cars, shots, world = {}, [], prison()
    for s in plan["shots"]:
        x = film["shots"][str(s["n"])]
        if s.get("frame") == "prison":  # (its points are in the prison's own plan)
            for k in [k for part in (s.get("car_path"), s.get("camera"), *(p.get("path") or [p] for p in s.get("people") or [])) for k in part or []]:
                k.update({c: world(k[c]) for c in ("pos", "look") if c in k})
            for c in [x.get("hero"), *(x.get("people") or [])]:
                if c and "face" in c:
                    f = world([c["face"][0], 0, c["face"][1]], True)
                    c["face"] = [f[0], f[2]]
        o = {"n": s["n"], "from": s["from"], "to": s["to"], "hour": s["hour"], "kind": x.get("kind"), "place": x.get("place"),
             "traffic": x.get("traffic"), "lamp": x.get("lamp"), "expo": x.get("expo"), "glare": x.get("glare"), "low": x.get("low"), "shake": x.get("shake"), "sine": x.get("sine"), "roll": s.get("roll_deg"), "prison": x.get("prison"), "cars": [], "props": [], "people": []}
        if s.get("camera"):
            o["cam"] = [[k["t"], *k["pos"], *k["look"], k["fov"]] for k in s["camera"]]
        o["cam"] = x.get("cam") or o.get("cam")
        rig = s.get("camera_rig") or {}
        if "pos_from_eye" in rig:
            o["rig"] = x.get("rig") or {"eye": rig["pos_from_eye"], "fov": rig["fov"]}
        if o["kind"] != "crate" and s.get("car"):
            who = "taxi" if s["car"].get("plate") == "TAXI" else "hero"
            cars[who] = car_def(s["car"])
            o["cars"].append({"who": who, "path": path(s["car_path"]), **x["hero"]})
        for p in s.get("props") or []:
            if "car" in p:
                cars["patrol"] = car_def(p["car"])
                o["cars"].append({"who": "patrol", "path": path(p["path"]), **x["patrol"]})
            else:
                what = next(k for k in film["props"] if p["what"].startswith(k))
                o["props"].append({"who": film["props"][what], "white": what.startswith("white") or None, "path": path(p["path"]), **x.get(what, {})})
        for i, p in enumerate(x.get("people") or []):
            j = s["people"][i]
            keys = [k for k in j["path"] if k["pos"] != "driver seat (Eye)"] if "path" in j else [{"t": s["from"], "pos": j["pos"]}]
            o["people"].append({**p, "path": path(keys)})
        if o["kind"] == "crate":
            o.update(start=s["scene_start_t"], reveal=s["events_t"]["reveal"], crate=x["crate"], rarity=x["rarity"], car=s["car"]["id"])
        if o["kind"] == "atm":
            o.update(atm=x["atm"], lead=x["lead"], catch=x["catch"])
        if o["kind"] == "logo":
            o.update(wide=s["overlay"]["width_of_frame"], scale=s["overlay"]["scale"])
            logo = re.search(r"UI\.LOGO_WORDS (rbxassetid://\d+)", s["image_other"])[1]
            assert f'UI.LOGO_WORDS = "{logo}"' in open(ROOT + "/src/client/UI.lua", encoding="utf-8").read(), "UI.LOGO_WORDS is another picture now"
            o["image"] = logo
        shots.append(o)
    anims = {k: {"length": a["length"], "keys": a.get("keys"), "steer": a.get("steer"), "root": [[c if c != "seat" else None for c in r] for r in a.get("root_in_car", [])[:-1]] or None}
             for k, a in {**plan["animations"], **film.get("anims", {})}.items()}
    return {"cars": cars, "rest": plan["animation_format"]["defaults"], "anims": anims, "places": film["places"], "shots": shots}


def main():
    d = data()
    for name, part in (("film_client", d), ("stage_server", {"cars": d["cars"], "places": d["places"]})):
        src = read(name + ".src.luau")
        assert src.count("--[[DATA]] {}") == 1, name + ": where does the data go?"
        # (the notes stay in the .src files: the pasted text keeps its first lines and loses the other comments
        # and the indents, or it is too long for one paste)
        head, body = src.split("\nlocal ", 1)
        body = "\n".join(re.sub(r"\s+-- [^\"]*$", "", ln).strip() for ln in body.split("\n") if ln.strip() and not re.match(r"\s*--", ln))
        text = (head + "\nlocal " + body + "\n").replace("--[[DATA]] {}", lua(part))
        assert len(text) < LIMIT, f"{name}.luau has {len(text)} characters, the limit is {LIMIT}"
        open(os.path.join(HERE, name + ".luau"), "w", encoding="utf-8", newline="\n").write(text)
        print(f"{name}.luau: {len(text)} characters")


if __name__ == "__main__":
    main()
