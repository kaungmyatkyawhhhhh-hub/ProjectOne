"""ARC COMMAND status for the private Studio panel (GPT-ARC-STUDIO-APPROVAL-001).

Read-only: reads the local ARC-COMMAND clone, the worker's health/state files and the vault decision logs,
and prints one JSON document to stdout. No git commands, no network, no writes. ai-feed.js runs it and
pushes the result (arc.json) to the PRIVATE repository only.

Every value carries its own source timestamp; the page shows freshness and never infers activity
from stale records.
"""
import json, os, re, sys
from datetime import datetime, timezone

TOOLS = os.path.dirname(os.path.abspath(__file__))
REPO = os.environ.get("ARC_REPO", "C:/ARC-COMMAND")
VAULT = os.environ.get("ARC_VAULT", "C:/ObsidianOne/Claude+Obsidian")
EMPLOYEES = ["CL-001", "CL-002", "CL-003", "CL-004", "CL-005", "CL-006"]
ROLES = {"CL-001": "Market research", "CL-002": "Lead game designer", "CL-003": "Economy",
         "CL-004": "Lead programmer / technical director", "CL-005": "Gameplay implementation", "CL-006": "Independent QA"}
# Each employee's Desktop working folder (as the AI feed names projects), to match activity in ai.json.
# CL-004 shares its folder with the dispatcher session, told apart by the dispatcher's session title.
FOLDERS = {"CL-001": "scratch-2026-12-16-ef48f5", "CL-002": "scratch-2026-12-16-28edaa", "CL-003": "scratch-2026-12-16-535fb1",
           "CL-004": "scratch-2026-12-16-cbe153", "CL-005": "scratch-2026-12-16-cabb87", "CL-006": "scratch-2026-12-16-5bbb9a"}
DISPATCHER_TITLE = "run one arc command"
SAFE = re.compile(r"[^\w .,:;!?()/'\"+&%#@=-]")


def now():
    return datetime.now(timezone.utc).isoformat()


def short(s, n=140):
    s = SAFE.sub(" ", " ".join(str(s).split()))
    return s if len(s) <= n else s[: n - 1] + "…"


def jsonl(*p):
    out = []
    try:
        for line in open(os.path.join(REPO, *p), encoding="utf-8"):
            try:
                out.append(json.loads(line))
            except ValueError:
                pass
    except OSError:
        pass
    return out


def load(path, default=None):
    try:
        return json.load(open(path, encoding="utf-8"))
    except (OSError, ValueError):
        return default


def header(path):
    h, body = {}, []
    try:
        text = open(path, encoding="utf-8").read()
    except OSError:
        return h, ""
    head, _, rest = text.partition("\n---\n")
    for line in head.splitlines():
        k, _, v = line.partition(":")
        if k.strip():
            h[k.strip()] = v.strip()
    return h, rest


def subject(body):
    for line in body.splitlines():
        if line.strip():
            return short(line.strip(" #*"), 140)
    return ""


def decisions(rel, n):
    out = []
    try:
        lines = open(os.path.join(VAULT, rel), encoding="utf-8").read().splitlines()
    except OSError:
        return out
    for line in lines:
        m = re.match(r"^- \*\*(\d{4}-\d{2}-\d{2})\*\*\s*(.*)", line)
        if m:
            out.append({"date": m.group(1), "text": short(m.group(2), 220), "log": os.path.basename(rel)})
    return out[-n:]


def main():
    owners = load(os.path.join(TOOLS, "owners.json"), {}) or {}
    receipts = {e: jsonl("receipts", f"{e}.jsonl") for e in EMPLOYEES}
    got = {e: {r.get("msg_id") for r in receipts[e]} for e in EMPLOYEES}
    disp = {}
    for r in jsonl("ledger", "dispatch.jsonl"):
        disp[(r.get("msg_id"), r.get("to"))] = r
    inbox = []
    for root, _, files in os.walk(os.path.join(REPO, "inbox")):
        for fn in files:
            if fn.endswith(".md"):
                h, body = header(os.path.join(root, fn))
                if h.get("msg_id") and h.get("to"):
                    inbox.append({"msg_id": h["msg_id"], "to": h["to"], "from": h.get("from", ""), "subject": subject(body),
                                  "needs_ceo": h.get("needs_ceo") == "true"})
    replies = []
    for e in EMPLOYEES:
        d = os.path.join(REPO, "outbox", e)
        for fn in (os.listdir(d) if os.path.isdir(d) else []):
            h, body = header(os.path.join(d, fn))
            if h.get("msg_id"):
                replies.append({"who": e, "msg_id": h["msg_id"], "kind": h.get("kind", ""), "at": h.get("at", ""),
                                "subject": subject(body)})
    replies.sort(key=lambda r: r["at"])
    health = load(os.path.join(TOOLS, "worker_health.json"))
    wstate = load(os.path.join(TOOLS, "worker_state", "CL-002.json"), {}) or {}
    emps = []
    for e in EMPLOYEES:
        mine = [m for m in inbox if m["to"] in (e, "ALL")]
        queued = [m for m in mine if m["msg_id"] not in got[e]]
        last_rec = max(receipts[e], key=lambda r: r.get("at", ""), default=None)
        mine_rep = [r for r in replies if r["who"] == e]
        last_rep = mine_rep[-1] if mine_rep else None
        unreachable = [m["msg_id"] for m in queued if (disp.get((m["msg_id"], e)) or {}).get("state") == "unreachable"]
        open_tasks = []                                 # received, no reply yet: what they are on
        replied = {r["msg_id"] for r in mine_rep}
        for r in sorted(receipts[e], key=lambda r: r.get("at", "")):
            if r.get("msg_id") not in replied:
                m = next((x for x in inbox if x["msg_id"] == r.get("msg_id")), {})
                open_tasks.append({"msg_id": r.get("msg_id"), "since": r.get("at"), "subject": m.get("subject", "")})
        mode = "cli-worker" if owners.get(e) == "worker" else "desktop"
        running = [{"msg_id": k, "since": v.get("at")} for k, v in wstate.items() if v.get("state") == "started"] if mode == "cli-worker" else []
        emps.append({
            "id": e, "role": ROLES[e], "mode": mode, "project": FOLDERS[e],
            "title_not": DISPATCHER_TITLE if e == "CL-004" else None,
            "queued": [{"msg_id": m["msg_id"], "subject": m["subject"]} for m in queued],
            "unreachable": unreachable,
            "open": open_tasks[-3:],
            "running": running,
            "last_receipt": last_rec and {"msg_id": last_rec.get("msg_id"), "at": last_rec.get("at")},
            "last_reply": last_rep,
            "blocked": bool(last_rep and last_rep["kind"] == "blocked" and not open_tasks),
            "dispatcher_status": load(os.path.join(REPO, "status", f"{e}.json")),
        })
    ledger = jsonl("ledger", "dispatch.jsonl")
    events = [{"at": r["at"], "who": r["who"], "msg_id": r["msg_id"], "what": r["kind"]} for r in replies]
    for e in EMPLOYEES:
        events += [{"at": r.get("at", ""), "who": e, "msg_id": r.get("msg_id"), "what": "received"} for r in receipts[e]]
    events += [{"at": r.get("at", ""), "who": r.get("to"), "msg_id": r.get("msg_id"), "what": f"dispatcher: {r.get('state')}"}
               for r in ledger[-30:]]
    events.sort(key=lambda r: r["at"], reverse=True)
    print(json.dumps({
        "generatedAt": now(),
        "employees": emps,
        "worker": {"health": health, "owns": sorted(k for k, v in owners.items() if v == "worker")},
        "dispatcher": {"last_entry_at": ledger[-1].get("at") if ledger else None,
                       "project": FOLDERS["CL-004"], "title": DISPATCHER_TITLE},
        "events": events[:25],
        "decisions": decisions("AI Studio/Decision log.md", 6) + decisions("AI Studio/CFX-001/CFX-001 decision log.md", 4),
    }))


if __name__ == "__main__":
    sys.exit(main())
