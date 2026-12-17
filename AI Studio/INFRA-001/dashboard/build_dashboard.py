"""ARC COMMAND read-only dashboard. Reads the mailbox clone + vault folder, writes ONE static index.html.
stdlib only. No JS, no network, never writes into the mailbox. All file text is escaped."""
import html, json, os, re, sys
from datetime import datetime, timezone
from urllib.parse import quote

MAX_BYTES = 1_000_000
BODY_CAP = 20_000
FALLBACK_IDS = [f"CL-00{i}" for i in range(1, 7)]
CSP = "default-src 'none'; style-src 'unsafe-inline'; img-src 'none'"


def e(x):
    return html.escape("" if x is None else str(x), quote=True)


def parse_ts(s):
    try:
        d = datetime.fromisoformat(str(s).replace("Z", "+00:00"))
        return d if d.tzinfo else d.replace(tzinfo=timezone.utc)
    except Exception:
        return None


def fmt_ts(d):
    return d.astimezone(timezone.utc).strftime("%Y-%m-%d %H:%M UTC") if d else "—"


def fmt_age(delta):
    m = int(delta.total_seconds() // 60)
    if m < 0:
        return "in the future"
    return f"{m} min" if m < 120 else (f"{m // 60} h" if m < 2880 else f"{m // 1440} d")


class Reader:
    """Confined, read-only file access."""

    def __init__(self, roots):
        self.roots = [os.path.realpath(r) for r in roots if r]
        self.malformed = 0

    def ok(self, path):
        try:
            rp = os.path.realpath(path)
            if not any(rp == r or rp.startswith(r + os.sep) for r in self.roots):
                return False
            return os.path.isfile(rp) and os.path.getsize(rp) <= MAX_BYTES
        except OSError:
            return False

    def text(self, path):
        if not self.ok(path):
            return None
        try:
            with open(os.path.realpath(path), "rb") as f:
                return f.read().decode("utf-8", errors="replace")
        except OSError:
            return None

    def jsonl(self, path):
        out = []
        for line in (self.text(path) or "").splitlines():
            if not line.strip():
                continue
            try:
                o = json.loads(line)
                if isinstance(o, dict):
                    out.append(o)
                else:
                    self.malformed += 1
            except ValueError:
                self.malformed += 1
        return out

    def json(self, path):
        t = self.text(path)
        if t is None:
            return None
        try:
            o = json.loads(t)
            return o if isinstance(o, dict) else None
        except ValueError:
            self.malformed += 1
            return None

    def walk(self, base, suffix):
        res = []
        if not os.path.isdir(base):
            return res
        for dp, dn, fn in os.walk(base, followlinks=False):
            dn.sort()
            for f in sorted(fn):
                if f.lower().endswith(suffix):
                    p = os.path.join(dp, f)
                    if self.ok(p):
                        res.append(p)
        return res


def split_msg(text):
    """header lines 'key: value' until a line '---', then body."""
    hdr, body, lines = {}, "", (text or "").replace("\r\n", "\n").split("\n")
    for i, ln in enumerate(lines):
        if ln.strip() == "---":
            body = "\n".join(lines[i + 1:])
            break
        if ":" in ln:
            k, v = ln.split(":", 1)
            hdr[k.strip().lower()] = v.strip()
    return hdr, body


def file_link(path):
    return "file:///" + quote(os.path.realpath(path).replace("\\", "/"), safe="/:")


def table(headers, rows, cls=""):
    h = "".join(f"<th>{e(x)}</th>" for x in headers)
    b = "".join("<tr%s>%s</tr>" % (f' class="{r[0]}"' if r[0] else "",
                "".join(f"<td>{c}</td>" for c in r[1])) for r in rows)
    return f'<table class="{cls}"><tr>{h}</tr>{b}</table>' if rows else "<p>none</p>"


def body_details(body):
    b = body if len(body) <= BODY_CAP else body[:BODY_CAP] + "\n[truncated at 20000 chars]"
    return f"<details><summary>show body</summary><pre>{e(b)}</pre></details>"


def build(env=os.environ):
    repo = env.get("ARC_REPO", "C:/ARC-COMMAND")
    vault = env.get("ARC_VAULT_AI", "C:/ObsidianOne/Claude+Obsidian/AI Studio")
    stale_min = float(env.get("ARC_STALE_MIN", "45"))
    now = parse_ts(env.get("ARC_DASH_NOW", "")) or datetime.now(timezone.utc)
    R = Reader([repo, vault])
    j = lambda *p: os.path.join(repo, *p)

    # roster
    ros = R.json(j("roster.json")) or {}
    emps = [x for x in ros.get("employees", []) if isinstance(x, dict) and x.get("id")]
    roster_note = ""
    if not emps:
        emps = [{"id": i} for i in FALLBACK_IDS]
        roster_note = "roster.json missing or unreadable: showing fallback ids CL-001..CL-006 only."
    ids = [x["id"] for x in emps]

    # ledgers
    disp = {}
    all_ts = []
    for r in R.jsonl(j("ledger", "dispatch.jsonl")):
        disp[(r.get("msg_id"), r.get("to"))] = r
        all_ts.append(r.get("at"))
    seen = {}
    for r in R.jsonl(j("ledger", "seen.jsonl")):
        seen.setdefault(r.get("file"), r.get("at"))
        all_ts.append(r.get("at"))
    rej = {}
    for r in R.jsonl(j("ledger", "rejections.jsonl")):
        rej[r.get("file")] = r
        all_ts.append(r.get("at"))
    receipts = {}
    for emp in ids:
        for r in R.jsonl(j("receipts", emp + ".jsonl")):
            receipts[(r.get("msg_id"), emp)] = r
    status = {}
    for emp in ids:
        s = R.json(j("status", emp + ".json"))
        if s:
            status[emp] = s
            all_ts.append(s.get("at"))

    # inbox
    inbox = []
    for p in R.walk(j("inbox"), ".md"):
        rel = os.path.relpath(p, repo).replace("\\", "/")
        hdr, body = split_msg(R.text(p))
        d = os.path.basename(os.path.dirname(p))
        mid = hdr.get("msg_id") or os.path.splitext(os.path.basename(p))[0]
        to = hdr.get("to") or d
        inbox.append(dict(path=p, rel=rel, hdr=hdr, body=body, mid=mid, to=to, seen=seen.get(rel)))
    # outbox
    outbox = []
    for p in R.walk(j("outbox"), ".md"):
        hdr, body = split_msg(R.text(p))
        emp = os.path.basename(os.path.dirname(p))
        stem = os.path.splitext(os.path.basename(p))[0]
        m = re.match(r"^(.*?)\.(ack|report|duplicate|blocked|question)(?:\.\d+)?$", stem)
        mid = hdr.get("msg_id") or (m.group(1) if m else stem)
        kind = hdr.get("kind") or (m.group(2) if m else "—")
        at = hdr.get("at")
        all_ts.append(at)
        outbox.append(dict(path=p, hdr=hdr, body=body, mid=mid, kind=kind, at=at,
                           emp=hdr.get("from") or emp))
    inbox_ids = {m["mid"] for m in inbox}
    replies = {}
    for o in outbox:
        replies.setdefault((o["mid"], o["emp"]), []).append(o["kind"])

    newest = max((d for d in map(parse_ts, all_ts) if d), default=None)
    out = []
    A = out.append

    rows, unreach = [], {}
    for m in inbox:
        recips = ids if m["to"] == "ALL" else [m["to"]]
        for rc in recips:
            k = (m["mid"], rc)
            led = disp.get(k)
            if m["rel"] in rej:
                st, cls = "REJECTED: " + str(rej[m["rel"]].get("reason", "")), "bad"
            elif k in replies:
                st, cls = "REPLIED (%s)" % ", ".join(sorted(set(replies[k]))), ""
            elif k in receipts:
                st, cls = "RECEIVED – NO REPLY YET", "warn"
            elif led and led.get("state") in ("unreachable", "failed"):
                st, cls = "QUEUED – UNREACHABLE (attempt %s)" % led.get("attempt", "?"), "bad"
                unreach[rc] = unreach.get(rc, 0) + 1   # only messages not yet received or answered
            elif led and led.get("state") in ("intent", "sent_unconfirmed"):
                st, cls = "DELIVERY UNCERTAIN", "warn"
            else:
                st, cls = "WAITING FOR DISPATCHER", ""
            rows.append((cls, [e(m["mid"]), e(m["hdr"].get("from", "—")), e(rc),
                               e(m["hdr"].get("task_id") or "—"), e(m["hdr"].get("needs_ceo", "—")),
                               e(fmt_ts(parse_ts(m["seen"]))), e(st)]))

    A("<!DOCTYPE html><html><head><meta charset='utf-8'>"
      f'<meta http-equiv="Content-Security-Policy" content="{CSP}">'
      "<title>ARC COMMAND dashboard</title><style>"
      "body{font:14px sans-serif;margin:1.5em;max-width:1300px}table{border-collapse:collapse;width:100%;margin:.5em 0}"
      "td,th{border:1px solid #bbb;padding:3px 6px;text-align:left;vertical-align:top}th{background:#eee}"
      ".bad td{background:#fdd}.warn td{background:#ffe9b3}.tag{font-weight:bold;color:#a00}"
      "pre{white-space:pre-wrap;word-break:break-word;background:#f6f6f6;padding:6px}h2{margin-top:1.6em}</style></head><body>")
    A("<h1>ARC COMMAND – read-only dashboard</h1>")
    A(f"<p>Generated {e(fmt_ts(now))}. Mailbox data as of {e(fmt_ts(newest))} "
      "(newest timestamp in ledger/status/outbox).</p>")

    A("<h2>2. Employees</h2>")
    if roster_note:
        A(f"<p>{e(roster_note)}</p>")
    erows = []
    for x in emps:
        i, s, labels = x["id"], status.get(x["id"]), []
        if s is None:
            labels.append("NO STATUS")
            stxt = "—"
        else:
            at = parse_ts(s.get("at"))
            if s.get("live") is False:
                labels.append("OFFLINE")
            if at is None or (now - at).total_seconds() > stale_min * 60:
                labels.append("STALE")
            stxt = "%s, state: %s, at %s (age %s)" % (
                "live" if s.get("live") else "offline", s.get("state", "—"), fmt_ts(at),
                fmt_age(now - at) if at else "—")
        if i in unreach:
            labels.append("UNREACHABLE (%d queued)" % unreach[i])
        erows.append(("bad" if labels else "", [e(i), e(x.get("role", "—")), e(x.get("session_name", "—")),
                      e(stxt), "".join(f'<span class="tag">{e(l)}</span> ' for l in labels) or "ok"]))
    A(table(["ID", "Role", "Session name", "Last status", "Labels"], erows))
    A(f"<p>Staleness threshold: {e(stale_min)} min. UNREACHABLE = at least one message to this employee is still undelivered (no receipt, no reply) and the dispatcher's last attempt found the session not live.</p>")

    A("<h2>3. Messages (inbox x recipient)</h2>")
    A(table(["msg_id", "from", "to", "task_id", "needs_ceo", "first seen", "delivery state"], rows))
    A(f"<p>{len(rows)} rows from {len(inbox)} inbox files.</p>")

    hist = []
    for m in inbox:
        hist.append((parse_ts(m["seen"]), "inbox", m["mid"], m["hdr"].get("from", "—"), m["to"], "message", "",
                     m["path"], m["body"]))
    for o in outbox:
        direct = "unsolicited/direct" if o["mid"] not in inbox_ids else ""
        hist.append((parse_ts(o["at"]), "outbox", o["mid"], o["emp"], o["hdr"].get("to", "—"), o["kind"],
                     direct, o["path"], o["body"]))
    hist.sort(key=lambda h: h[0].timestamp() if h[0] else float("-inf"), reverse=True)
    lnk = lambda p: f'<a href="{e(file_link(p))}">{e(os.path.basename(p))}</a>'
    A("<h2>4. Communication history (newest first; inbox time = first seen)</h2>")
    A(table(["time", "dir", "msg_id", "from", "to", "kind", "flag", "file", "body"],
            [("", [e(fmt_ts(h[0])), e(h[1]), e(h[2]), e(h[3]), e(h[4]), e(h[5]),
                   f'<span class="tag">{e(h[6])}</span>' if h[6] else "", lnk(h[7]), body_details(h[8])])
             for h in hist]))
    A("<h2>5. Unsolicited / direct outbox reports (not tied to an inbox message)</h2>")
    un = [h for h in hist if h[6]]
    A(table(["time", "msg_id", "from", "kind", "file"],
            [("", [e(fmt_ts(h[0])), e(h[2]), e(h[3]), e(h[5]), lnk(h[7])]) for h in un]))

    A("<h2>6. Tasks &amp; milestone progress (Task registry, as written)</h2>")
    reg_rows = []
    rt = R.text(os.path.join(vault, "Task registry.md"))
    if rt is None:
        A("<p>Task registry.md not found or not readable.</p>")
    else:
        for ln in rt.splitlines():
            if ln.strip().startswith("|"):
                cells = [c.strip() for c in ln.strip().strip("|").split("|")]
                if all(re.fullmatch(r":?-{2,}:?", c) for c in cells if c):
                    continue
                reg_rows.append(cells)
        if reg_rows:
            A("<table>" + "".join("<tr>" + "".join(("<th>%s</th>" if n == 0 else "<td>%s</td>") % e(c)
                                                   for c in r) + "</tr>" for n, r in enumerate(reg_rows)) + "</table>")
            A(f"<p>{len(reg_rows) - 1} task rows.</p>")
        else:
            A("<p>none</p>")

    A("<h2>7. Test results (as written in test-results.md)</h2>")
    trs = [p for p in R.walk(vault, ".md") if os.path.basename(p).lower() == "test-results.md"]
    trow = []
    for p in trs:
        first = next((ln.strip() for ln in (R.text(p) or "").splitlines() if re.search(r"\d+ passed", ln)), "—")
        trow.append(("", [f'<a href="{e(file_link(p))}">{e(os.path.relpath(p, vault))}</a>', e(first)]))
    A(table(["file", "first line matching '\\d+ passed'"], trow))

    A("<h2>8. Outstanding defects (as written in source; fixed/open NOT inferred)</h2>")
    defs = []
    for p in R.walk(vault, ".md"):
        txt = R.text(p) or ""
        inside = "defects" in [c.lower() for c in os.path.relpath(p, vault).split(os.sep)[:-1]]
        hit = False
        for ln in txt.splitlines():
            m = re.match(r"^#+\s*(D\d+)\b(.*)", ln)
            if m:
                hit = True
                defs.append((m.group(1), ln.lstrip("# ").strip(), p))
        if inside and not hit:
            h1 = next((ln.lstrip("# ").strip() for ln in txt.splitlines() if ln.strip()), "—")
            defs.append(("—", h1, p))
    A(table(["id", "heading", "source"],
            [("", [e(d[0]), e(d[1]), f'<a href="{e(file_link(d[2]))}">{e(os.path.relpath(d[2], vault))}</a>'])
             for d in defs]))

    A("<h2>9. CEO decisions requiring approval</h2>")
    A("<p><b>Action for the CEO – this page cannot approve anything.</b></p>")
    ceo = [r for r in reg_rows[1:] if any("CEO" in c for c in r)]
    A("<h3>Registry rows mentioning CEO</h3>")
    A(table(["row (cells)"], [("", [e(" | ".join(r))]) for r in ceo]))
    A("<h3>Inbox messages with needs_ceo: true</h3>")
    nc = [m for m in inbox if m["hdr"].get("needs_ceo", "").lower() == "true"]
    A(table(["msg_id", "from", "to", "task_id", "file"],
            [("", [e(m["mid"]), e(m["hdr"].get("from", "—")), e(m["to"]),
                   e(m["hdr"].get("task_id") or "—"), lnk(m["path"])]) for m in nc]))

    A("<h2>10. Qualification records</h2><p>Not shown: no structured source in the mailbox.</p>")
    A("<h2>Notes and limitations</h2><ul>"
      f"<li>Skipped malformed records: {R.malformed}.</li>"
      "<li>Static snapshot: regenerate to refresh. Shows only the local clone (may lag GitHub) and the vault.</li>"
      "<li>Status and ledger reflect the last write by the dispatcher, not real-time session activity.</li>"
      "<li>Registry, tests and defects are shown as written in sources; nothing is verified or inferred.</li>"
      "<li>Files over 1 MB or outside the mailbox/vault roots are skipped. Some browsers block file:/// links from other origins.</li>"
      "<li>No JavaScript, forms, buttons or network access; this page cannot approve or send anything.</li></ul>")
    A("</body></html>")
    return "\n".join(out), dict(rows=len(rows), inbox=len(inbox), outbox=len(outbox), hist=len(hist),
                                unsolicited=len(un), registry=max(len(reg_rows) - 1, 0), tests=len(trow),
                                defects=len(defs), ceo_rows=len(ceo), ceo_msgs=len(nc), malformed=R.malformed)


def main():
    page, stats = build()
    dest = os.environ.get("ARC_DASH_OUT", "C:/ARC-COMMAND-tools/dashboard/index.html")
    os.makedirs(os.path.dirname(os.path.abspath(dest)), exist_ok=True)
    with open(dest, "w", encoding="utf-8") as f:
        f.write(page)
    print("wrote", dest)
    print(json.dumps(stats))


if __name__ == "__main__":
    main()
