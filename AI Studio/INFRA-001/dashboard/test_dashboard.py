import json, os, re, subprocess, sys, tempfile, unittest
from pathlib import Path

HERE = Path(__file__).parent
SCRIPT = HERE / "build_dashboard.py"
NOW = "2026-12-17T12:00:00+00:00"
XSS = ['<script>alert(1)</script>', '<img src=x onerror=alert(1)>', '"><svg onload=alert(1)>']
SECRET = "TOP-SECRET-OUTSIDE-MARKER"


def w(p, text):
    p.parent.mkdir(parents=True, exist_ok=True)
    p.write_text(text, encoding="utf-8")


def jl(p, rows, extra=""):
    w(p, "\n".join(json.dumps(r) for r in rows) + "\n" + extra)


def msg(**kw):
    body = kw.pop("body", "hello")
    return "\n".join(f"{k}: {v}" for k, v in kw.items()) + "\n---\n" + body


class T(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.tmp = tempfile.TemporaryDirectory()
        t = Path(cls.tmp.name)
        repo, vault, outside = t / "repo", t / "vault", t / "outside"
        w(outside / "secret.md", f"# D99 {SECRET}\n")
        w(outside / "secret-status.json", json.dumps({"employee": "CL-006", "live": True, "state": SECRET, "at": NOW}))
        emps = [{"id": f"CL-00{i}", "role": "Role %d" % i, "session_name": "S%d" % i, "session_id": "x"} for i in range(1, 7)]
        emps[0]["role"] = XSS[0]
        w(repo / "roster.json", json.dumps({"employees": emps}))
        # statuses: 1 stale, 2 offline, 3 missing, 4 fresh+live, 5 fresh, 6 symlink target (maybe)
        jl(repo / "status/CL-001.json", [])  # overwritten below
        w(repo / "status/CL-001.json", json.dumps({"employee": "CL-001", "live": True, "state": "idle", "at": "2026-12-17T08:00:00+00:00"}))
        w(repo / "status/CL-002.json", json.dumps({"employee": "CL-002", "live": False, "state": "unknown", "at": "2026-12-17T11:55:00+00:00"}))
        w(repo / "status/CL-004.json", json.dumps({"employee": "CL-004", "live": True, "state": "working", "at": "2026-12-17T11:50:00+00:00"}))
        w(repo / "status/CL-005.json", json.dumps({"employee": "CL-005", "live": True, "state": "working", "at": "2026-12-17T11:50:00+00:00"}))
        cls.symlinked = False
        try:
            os.symlink(outside / "secret-status.json", repo / "status/CL-006.json")
            cls.symlinked = True
        except (OSError, NotImplementedError):
            pass
        # inbox
        w(repo / "inbox/CL-001/M-UNREACH.md", msg(msg_id="M-UNREACH", **{"from": "GPT-001"}, to="CL-001", task_id="T1", needs_ceo="false"))
        w(repo / "inbox/CL-002/M-INTENT.md", msg(msg_id="M-INTENT", **{"from": "GPT-001"}, to="CL-002", needs_ceo="false"))
        w(repo / "inbox/CL-004/M-NOREPLY.md", msg(msg_id="M-NOREPLY", **{"from": "GPT-001"}, to="CL-004", needs_ceo="false"))
        w(repo / "inbox/CL-005/M-REPLIED.md", msg(msg_id="M-REPLIED", **{"from": "GPT-001"}, to="CL-005", needs_ceo="false"))
        w(repo / "inbox/CL-004/M-REJ.md", msg(msg_id="M-REJ", **{"from": "GPT-001"}, to="CL-004"))
        w(repo / "inbox/CL-005/M-CEO.md", msg(msg_id="M-CEO", **{"from": "GPT-001"}, to="CL-005", needs_ceo="true", body=XSS[1]))
        w(repo / "inbox/ALL/M-ALL.md", msg(msg_id="M-ALL", **{"from": "GPT-001"}, to="ALL", needs_ceo="false", body=XSS[2]))
        w(repo / "inbox/CL-003/xss-id.md", msg(msg_id=XSS[0], **{"from": "GPT-001"}, to="CL-003"))
        jl(repo / "ledger/dispatch.jsonl", [
            {"msg_id": "M-UNREACH", "to": "CL-001", "state": "intent", "attempt": 1, "note": "", "at": "2026-12-17T09:00:00+00:00"},
            {"msg_id": "M-UNREACH", "to": "CL-001", "state": "unreachable", "attempt": 2, "note": "", "at": "2026-12-17T09:30:00+00:00"},
            {"msg_id": "M-INTENT", "to": "CL-002", "state": "intent", "attempt": 1, "note": "", "at": "2026-12-17T09:00:00+00:00"},
            {"msg_id": "M-REPLIED", "to": "CL-005", "state": "unreachable", "attempt": 3, "note": "", "at": "2026-12-17T09:10:00+00:00"},
        ], extra="{not valid json\n")
        jl(repo / "ledger/seen.jsonl", [{"file": "inbox/CL-001/M-UNREACH.md", "sha": "a", "at": "2026-12-17T09:00:00+00:00"}])
        jl(repo / "ledger/rejections.jsonl", [{"file": "inbox/CL-004/M-REJ.md", "reason": "bad header", "at": "2026-12-17T10:00:00+00:00"}])
        jl(repo / "receipts/CL-004.jsonl", [{"msg_id": "M-NOREPLY", "task_id": None, "at": "2026-12-17T10:00:00+00:00"}])
        jl(repo / "receipts/CL-005.jsonl", [{"msg_id": "M-REPLIED", "task_id": None, "at": "2026-12-17T10:00:00+00:00"}])
        w(repo / "outbox/CL-005/M-REPLIED.report.md", msg(msg_id="M-REPLIED", **{"from": "CL-005"}, kind="report", at="2026-12-17T10:30:00+00:00", body=XSS[0]))
        w(repo / "outbox/CL-006/DIRECT-QA.report.md", msg(msg_id=XSS[1], **{"from": "CL-006"}, kind="report", at="2026-12-17T11:00:00+00:00", body="direct qa"))
        # vault
        w(vault / "Task registry.md", "# R\n\n| ID | Task | Owner | Team | State | Gate / blocker | Updated |\n|---|---|---|---|---|---|---|\n"
          f"| T-1 | {XSS[0]} | CL-004 | B | Started | needs CEO authorization | 2026-12-17 |\n| T-2 | plain | CL-005 | B | Done | none | x |\n")
        w(vault / "CFX/logs/test-results.md", "header\nTotal: 57 passed, 0 failed\n")
        w(vault / "CFX/notes.md", f"## D1 {XSS[2]} heading\ntext\n")
        w(vault / "CFX/defects/some-defect.md", "# Odd defect file\n")
        if cls.symlinked:
            try:
                os.symlink(outside / "secret.md", vault / "CFX/linked.md")
            except OSError:
                pass
        cls.repo, cls.vault, cls.outside = repo, vault, outside
        out = t / "out" / "index.html"
        env = dict(os.environ, ARC_REPO=str(repo), ARC_VAULT_AI=str(vault), ARC_DASH_OUT=str(out), ARC_DASH_NOW=NOW)
        r = subprocess.run([sys.executable, str(SCRIPT)], env=env, capture_output=True, text=True)
        assert r.returncode == 0, r.stderr
        cls.html = out.read_text(encoding="utf-8")

    @classmethod
    def tearDownClass(cls):
        cls.tmp.cleanup()

    def test_escaping(self):
        h = self.html
        self.assertNotIn("<script", h)
        self.assertNotIn("<img", h)
        self.assertNotIn("<svg", h)
        self.assertIsNone(re.search(r"<[^>]*onerror=", h))
        self.assertIsNone(re.search(r"<[^>]*onload=", h))
        self.assertIn("&lt;script&gt;alert(1)&lt;/script&gt;", h)
        self.assertIn("&lt;img src=x onerror=alert(1)&gt;", h)
        self.assertIn("&quot;&gt;&lt;svg onload=alert(1)&gt;", h)

    def test_csp_no_js_no_forms(self):
        self.assertIn("""<meta http-equiv="Content-Security-Policy" content="default-src 'none'; style-src 'unsafe-inline'; img-src 'none'">""", self.html)
        for bad in ("<form", "<button", "<input", "javascript:"):
            self.assertNotIn(bad, self.html)

    def test_employee_labels(self):
        h = self.html
        row = lambda i: re.search(r"<tr[^>]*>(?:(?!</tr>).)*?<td>%s</td>.*?</tr>" % i, h, re.S).group(0)
        self.assertIn("STALE", row("CL-001"))
        self.assertIn("UNREACHABLE", row("CL-001"))
        self.assertIn("OFFLINE", row("CL-002"))
        self.assertIn("NO STATUS", row("CL-003"))
        self.assertNotIn("STALE", row("CL-004"))
        # a stale "unreachable" ledger entry for a message that was answered must not label the employee
        self.assertNotIn("UNREACHABLE", row("CL-005"))
        if self.symlinked:
            self.assertIn("NO STATUS", row("CL-006"))

    def test_delivery_states(self):
        h = self.html
        self.assertIn("QUEUED – UNREACHABLE (attempt 2)", h)
        self.assertIn("DELIVERY UNCERTAIN", h)
        self.assertIn("RECEIVED – NO REPLY YET", h)
        self.assertIn("REPLIED (report)", h)
        self.assertIn("WAITING FOR DISPATCHER", h)

    def test_all_fanout(self):
        self.assertEqual(len(re.findall(r"<td>M-ALL</td>", self.html.split("<h2>4.")[0])), 6)

    def test_rejected(self):
        self.assertRegex(self.html, r"M-REJ</td>.*?REJECTED: bad header")

    def test_unsolicited_flag(self):
        self.assertIn("unsolicited/direct", self.html)
        self.assertIn("direct qa", self.html)

    def test_confinement(self):
        self.assertNotIn(SECRET, self.html)

    def test_dotdot_path_refused(self):
        sys.path.insert(0, str(HERE))
        import build_dashboard as b
        r = b.Reader([str(self.repo)])
        self.assertIsNone(r.text(os.path.join(str(self.repo), "..", "outside", "secret.md")))
        self.assertIsNotNone(r.text(os.path.join(str(self.repo), "roster.json")))

    def test_malformed_counted(self):
        self.assertRegex(self.html, r"Skipped malformed records: 1\b")

    def test_ceo(self):
        h = self.html
        self.assertIn("Action for the CEO – this page cannot approve anything.", h)
        sec = h.split("9. CEO decisions")[1]
        self.assertIn("M-CEO", sec)
        self.assertIn("needs CEO authorization", sec)

    def test_tests_defects_qual(self):
        h = self.html
        self.assertIn("Total: 57 passed, 0 failed", h)
        self.assertIn("D1", h)
        self.assertIn("Odd defect file", h)
        self.assertIn("Not shown: no structured source in the mailbox", h)
        self.assertIn("mailbox data as of 2026-12-17 11:55 UTC", h.replace("Mailbox", "mailbox"))


if __name__ == "__main__":
    unittest.main()
