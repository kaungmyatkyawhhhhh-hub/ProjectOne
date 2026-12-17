"""Tests for worker.py (INFRA-WORKER-PILOT-001). Throwaway git repos + a fake `claude` program.
Run from this folder: python -m unittest -v test_worker
"""
import json, os, shutil, subprocess, sys, tempfile, time, unittest

HERE = os.path.dirname(os.path.abspath(__file__))
ARC_DIR = os.path.join(HERE, "..", "arc")
sys.path.insert(0, os.path.join(ARC_DIR, "tests"))
from test_arc import Env, sh  # noqa: E402  (reuse the bare-remote fixture)

SID = "11111111-2222-3333-4444-555555555555"
FAKE = r'''
import json, os, sys, time
mode = os.environ.get("FAKE_MODE", "ok")
home = os.environ["FAKE_HOME"]
if sys.argv[1:3] == ["auth", "status"]:
    ok = mode != "auth_bad"
    print(json.dumps({"loggedIn": ok, "authMethod": "claude.ai" if ok else "none", "apiProvider": "firstParty"}))
    sys.exit(0)
stdin = sys.stdin.read()
n = int(open(os.path.join(home, "count")).read()) + 1 if os.path.exists(os.path.join(home, "count")) else 1
open(os.path.join(home, "count"), "w").write(str(n))
open(os.path.join(home, "last_argv.json"), "w").write(json.dumps(sys.argv[1:]))
open(os.path.join(home, "last_stdin.txt"), "w", encoding="utf-8").write(stdin)
open(os.path.join(home, "last_env.json"), "w").write(json.dumps(sorted(k for k in os.environ if k.upper().startswith(("CLAUDE", "ANTHROPIC")))))
sid = sys.argv[sys.argv.index("--resume") + 1]
if mode == "hang": time.sleep(30)
if mode == "crash": sys.exit(3)
res = {"type": "result", "subtype": "success", "is_error": False, "num_turns": 1, "total_cost_usd": 0.01,
       "session_id": sid, "permission_denials": [], "result": "ACK from CL-002: received the harmless test task."}
if mode == "usage":
    res.update(subtype="error_during_execution", is_error=True, result="Claude AI usage limit reached. Your limit resets at 5pm.")
if mode == "deny":
    res.update(permission_denials=[{"tool_name": "Bash"}], result="I needed to run a command but it was denied.")
if mode == "ok_netdown":                      # GitHub drops right after the run: the reply push fails
    os.rename(os.environ["FAKE_REMOTE"], os.environ["FAKE_REMOTE"] + ".off")
if mode == "wrong_sid":
    res["session_id"] = "99999999-2222-3333-4444-555555555555"
print(json.dumps(res))
'''


class W(unittest.TestCase):
    def setUp(self):
        self.e = Env()
        self.home = os.path.join(self.e.d, "tools"); os.makedirs(self.home)
        shutil.copy(os.path.join(ARC_DIR, "arc.py"), os.path.join(self.home, "arc.py"))
        shutil.copy(os.path.join(HERE, "worker.py"), os.path.join(self.home, "worker.py"))
        open(os.path.join(self.home, "fake_claude.py"), "w").write(FAKE)
        self.cwd = os.path.join(self.e.d, "cl002"); os.makedirs(self.cwd)
        self.tr = os.path.join(self.e.d, SID + ".jsonl"); open(self.tr, "w").write("{}\n")
        os.utime(self.tr, (1, 1))                            # quiet for a long time
        json.dump({"CL-002": {"cli_session_id": SID, "cwd": self.cwd, "max_minutes": 0.05, "read_dir": self.e.d,
                              "transcript": self.tr, "quiet_minutes": 15}},
                  open(os.path.join(self.home, "worker_config.json"), "w"))
        json.dump({"CL-002": "worker"}, open(os.path.join(self.home, "owners.json"), "w"))

    def tearDown(self):
        self.e.close()

    def work(self, mode="ok", *extra):
        env = {**os.environ, "ARC_REPO": self.e.arc, "ARC_WORKER_HOME": self.home, "FAKE_MODE": mode, "FAKE_HOME": self.home, "FAKE_REMOTE": self.e.remote,
               "ARC_WORKER_CLAUDE_CMD": json.dumps([sys.executable, os.path.join(self.home, "fake_claude.py")]),
               "CLAUDE_CODE_PARENT_SECRETISH": "x", "ANTHROPIC_API_KEY": "should-not-leak"}
        env.pop("ARC_OWNERS", None)
        return subprocess.run([sys.executable, os.path.join(self.home, "worker.py"), "--once", *extra],
                              capture_output=True, text=True, env=env, timeout=120)

    def count(self):
        f = os.path.join(self.home, "count")
        return int(open(f).read()) if os.path.exists(f) else 0

    def state(self, mid):
        return json.load(open(os.path.join(self.home, "worker_state", "CL-002.json"))).get(mid, {}).get("state")

    def remote_outbox(self):
        sh(self.e.gpt, "pull", "-q", "--rebase")
        d = os.path.join(self.e.gpt, "outbox", "CL-002")
        return sorted(os.listdir(d)) if os.path.isdir(d) else []

    # (1) a queued harmless task runs with no open conversation and returns a genuine reply to the remote
    def test_1_completes_and_replies(self):
        self.e.post("CL-002", "h-1", "Harmless test: acknowledge.")
        self.work()
        self.assertEqual(self.count(), 1); self.assertEqual(self.state("h-1"), "completed")
        self.assertIn("h-1.report.md", self.remote_outbox())
        self.assertIn("ACK from CL-002", open(os.path.join(self.e.gpt, "outbox", "CL-002", "h-1.report.md"), encoding="utf-8").read())
        argv = json.load(open(os.path.join(self.home, "last_argv.json")))
        self.assertIn("--resume", argv); self.assertEqual(argv[argv.index("--resume") + 1], SID)
        self.assertNotIn("bypassPermissions", argv); self.assertNotIn("--dangerously-skip-permissions", argv)
        self.assertEqual(argv[argv.index("--permission-mode") + 1], "default")
        self.assertEqual(json.load(open(os.path.join(self.home, "last_env.json"))), [], "no CLAUDE*/ANTHROPIC* vars reach the child")

    # (2) duplicate polling and restart never execute twice; crash after launch -> uncertain, not rerun
    def test_2_no_double_execution(self):
        self.e.post("CL-002", "h-2")
        self.work(); self.work(); self.work()
        self.assertEqual(self.count(), 1)
        self.e.post("CL-002", "h-3")
        self.work("crash")                                # launched, then crashed: uncertain
        self.assertEqual(self.state("h-3"), "uncertain"); self.assertEqual(self.count(), 2)
        self.work(); self.assertEqual(self.count(), 2, "uncertain is never relaunched")
        # simulated worker death between 'started' and the result
        self.e.post("CL-002", "h-4")
        st = json.load(open(os.path.join(self.home, "worker_state", "CL-002.json")))
        st["h-4"] = {"state": "started", "at": "x"}
        json.dump(st, open(os.path.join(self.home, "worker_state", "CL-002.json"), "w"))
        self.work()
        self.assertEqual(self.state("h-4"), "uncertain"); self.assertEqual(self.count(), 2)
        self.assertIn("h-4.blocked.md", self.remote_outbox())

    def test_2b_receipt_by_someone_else_is_not_executed(self):
        self.e.post("CL-002", "h-5")
        self.e.arc_("receipt", "CL-002", "h-5")           # e.g. the Desktop session already took it
        self.work()
        self.assertEqual(self.count(), 0)

    # (3) usage limit and permission denial block safely and are not retried
    def test_3_usage_and_permission_block(self):
        self.e.post("CL-002", "u-1")
        self.work("usage")
        self.assertEqual(self.state("u-1"), "blocked"); self.assertIn("u-1.blocked.md", self.remote_outbox())
        self.e.post("CL-002", "p-1")
        self.work("deny")
        self.assertEqual(self.state("p-1"), "blocked")
        self.work(); self.assertEqual(self.count(), 2, "blocked messages are not retried")

    def test_3b_timeout_is_uncertain(self):
        self.e.post("CL-002", "t-1")
        self.work("hang")
        self.assertEqual(self.state("t-1"), "uncertain"); self.assertEqual(self.count(), 1)

    def test_3c_auth_failure_launches_nothing_then_retries(self):
        self.e.post("CL-002", "a-1")
        self.work("auth_bad")
        self.assertEqual(self.count(), 0)
        self.assertFalse(os.path.exists(os.path.join(self.home, "worker_state", "CL-002.json")), "nothing claimed")
        self.assertEqual(self.e.arc_("receipt", "CL-003", "zz-1")["result"], "NEW")  # mailbox still healthy
        self.work()
        self.assertEqual(self.count(), 1); self.assertEqual(self.state("a-1"), "completed")

    # (4) identity: a result from another session is never accepted
    def test_4_wrong_session_is_uncertain(self):
        self.e.post("CL-002", "s-1")
        self.work("wrong_sid")
        self.assertEqual(self.state("s-1"), "uncertain")

    def test_4b_recently_active_session_is_not_launched(self):
        os.utime(self.tr, None)                              # Desktop (or anyone) just wrote to CL-002's transcript
        self.e.post("CL-002", "q-1")
        r = self.work()
        self.assertEqual(self.count(), 0); self.assertIn("quiet period", r.stdout)
        self.assertFalse(os.path.exists(os.path.join(self.home, "worker_state", "CL-002.json")), "nothing claimed")
        os.utime(self.tr, (1, 1))
        self.work(); self.assertEqual(self.state("q-1"), "completed")

    def test_5_not_owner_does_nothing(self):
        os.remove(os.path.join(self.home, "owners.json"))
        self.e.post("CL-002", "o-1")
        self.work(); self.assertEqual(self.count(), 0)
        json.dump({"CL-002": "dispatcher"}, open(os.path.join(self.home, "owners.json"), "w"))
        self.work(); self.assertEqual(self.count(), 0)

    def test_6_untrusted_body_only_on_stdin(self):
        evil = 'X"; rm -rf / & calc.exe | $(whoami) `id` --dangerously-skip-permissions'
        self.e.post("CL-002", "x-1", evil)
        self.work()
        argv = json.load(open(os.path.join(self.home, "last_argv.json")))
        self.assertFalse(any("rm -rf" in a or "dangerously" in a for a in argv))
        self.assertIn(evil, open(os.path.join(self.home, "last_stdin.txt"), encoding="utf-8").read())

    def test_7_other_employees_untouched_and_single_instance(self):
        self.e.post("CL-003", "c3-1")
        self.work(); self.assertEqual(self.count(), 0)
        self.assertNotIn("c3-1", [r["msg_id"] for r in self.e.arc_("plan")["actions"] if r["to"] != "CL-003"])
        open(os.path.join(self.home, "worker.lock"), "w").write("1")   # old-style lock: fail closed
        r = self.work(); self.assertIn("old worker.lock present", r.stderr + r.stdout)
        os.remove(os.path.join(self.home, "worker.lock"))

    def loop_proc(self, loop=2):
        env = {**os.environ, "ARC_REPO": self.e.arc, "ARC_WORKER_HOME": self.home, "FAKE_MODE": "ok", "FAKE_HOME": self.home, "FAKE_REMOTE": self.e.remote,
               "ARC_WORKER_CLAUDE_CMD": json.dumps([sys.executable, os.path.join(self.home, "fake_claude.py")])}
        p = subprocess.Popen([sys.executable, os.path.join(self.home, "worker.py"), "--loop", str(loop), "--hours", "1"],
                             stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, env=env)
        pid = os.path.join(self.home, "worker.pid")
        for _ in range(100):
            if os.path.exists(pid) and open(pid).read().split()[0] == str(p.pid): break
            time.sleep(0.1)
        return p

    def test_8_lock_lifecycle(self):
        r = self.work(); self.assertEqual(r.returncode, 0)            # normal exit releases the lock
        r = self.work(); self.assertEqual(r.returncode, 0)
        p = self.loop_proc()                                          # overlapping start is refused
        r = self.work(); self.assertIn("another worker is running", r.stderr + r.stdout)
        p.kill(); p.wait()                                            # abnormal exit (TerminateProcess)
        r = self.work(); self.assertEqual(r.returncode, 0, r.stderr)  # lock freed by the OS at once
        open(os.path.join(self.home, "worker.instance"), "w").write(str(os.getpid()))  # live, unrelated PID
        open(os.path.join(self.home, "worker.pid"), "w").write(str(os.getpid()))      # (PID reuse case)
        r = self.work(); self.assertEqual(r.returncode, 0, "PIDs are never trusted")

    def test_9_restart_mid_task_never_replays(self):
        p = self.loop_proc()
        h = os.path.join(self.home, "worker_health.json")
        for _ in range(150):                                          # kill between polls, not inside git
            if os.path.exists(h): break
            time.sleep(0.2)
        p.kill(); p.wait()
        self.e.post("CL-002", "r-1")
        os.makedirs(os.path.join(self.home, "worker_state"), exist_ok=True)
        st = {"r-1": {"state": "started", "at": "x"}}                 # worker died after launch
        json.dump(st, open(os.path.join(self.home, "worker_state", "CL-002.json"), "w"))
        n = self.count()
        self.work(); self.work()
        self.assertEqual(self.state("r-1"), "uncertain"); self.assertEqual(self.count(), n)


    def net(self, up):
        a, b = (self.e.remote + ".off", self.e.remote) if up else (self.e.remote, self.e.remote + ".off")
        if os.path.exists(a): os.rename(a, b)

    def log_text(self):
        return open(os.path.join(self.home, "worker_logs", "worker.log"), encoding="utf-8").read()

    # GPT-INFRA-NETWORK-FIX-001
    def test_10_fetch_failure_before_claim_retries_safely(self):
        self.e.post("CL-002", "n-1")
        self.net(False)
        r = self.work(); self.assertEqual(r.returncode, 0, r.stderr)     # no crash
        self.assertIn("mailbox unreachable, nothing claimed", self.log_text())
        self.assertEqual(self.count(), 0)
        self.assertFalse(os.path.exists(os.path.join(self.home, "worker_state", "CL-002.json")))
        self.net(True)
        self.work()                                                     # lock was released; runs once now
        self.assertEqual(self.state("n-1"), "completed"); self.assertEqual(self.count(), 1)

    def test_11_push_failure_after_execution_is_delivered_not_rerun(self):
        self.e.post("CL-002", "n-2")
        self.work("ok_netdown")                                         # ran, then the reply push failed
        self.assertEqual(self.count(), 1); self.assertEqual(self.state("n-2"), "completed")
        st = json.load(open(os.path.join(self.home, "worker_state", "CL-002.json")))
        self.assertIn("reply_pending", st["n-2"])
        self.work(); self.assertEqual(self.count(), 1)                  # still offline: nothing re-run
        self.net(True)
        self.work(); self.work()
        self.assertEqual(self.count(), 1, "never re-executed")
        st = json.load(open(os.path.join(self.home, "worker_state", "CL-002.json")))
        self.assertNotIn("reply_pending", st["n-2"])
        self.assertEqual([f for f in self.remote_outbox() if f.startswith("n-2.")], ["n-2.report.md"], "delivered exactly once")

    def test_12_loop_survives_outage_and_resumes(self):
        self.net(False)
        p = self.loop_proc(loop=1)
        try:
            h = os.path.join(self.home, "worker_health.json")
            for _ in range(150):
                if os.path.exists(h) and json.load(open(h))["state"] == "degraded": break
                time.sleep(0.2)
            self.assertEqual(json.load(open(h))["state"], "degraded"); self.assertIsNone(p.poll(), "still running")
            self.net(True); self.e.post("CL-002", "n-3")
            for _ in range(300):
                if os.path.exists(os.path.join(self.home, "worker_state", "CL-002.json")) and self.state("n-3") == "completed": break
                time.sleep(0.2)
            self.assertEqual(self.state("n-3"), "completed"); self.assertIn("connectivity restored", self.log_text())
            r = self.work(); self.assertIn("another worker is running", r.stderr + r.stdout)   # lock kept throughout
        finally:
            p.kill(); p.wait()


if __name__ == "__main__":
    unittest.main()
