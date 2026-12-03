import json
import os
from pathlib import Path
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]

class SetupTests(unittest.TestCase):
    def test_apply_and_undo(self):
        for natural in ("0", "1"):
            for existing in (False, True):
                for legacy in (False, True):
                    with self.subTest(natural=natural, existing=existing, legacy=legacy), tempfile.TemporaryDirectory() as td:
                        home = Path(td)
                        (home / "Applications/LinearMouse.app").mkdir(parents=True)
                        bindir = home / "bin"
                        bindir.mkdir()
                        for name, body in {"uname": "echo Darwin", "pgrep": "exit 1", "open": "exit 0", "defaults": "echo " + natural}.items():
                            f = bindir / name
                            f.write_text("#!/bin/sh\n" + body + "\n")
                            f.chmod(0o755)
                        cfg = home / (".config/linearmouse/linearmouse.json" if legacy and existing else "Library/Application Support/linearmouse/linearmouse.json")
                        original = '{"schemes": []}\n'
                        if existing:
                            cfg.parent.mkdir(parents=True)
                            cfg.write_text(original)
                        env = dict(os.environ, HOME=str(home), PATH=str(bindir) + ":" + os.environ["PATH"])
                        def run(script):
                            subprocess.run(["bash", str(ROOT / script)], env=env, input="\n", text=True, capture_output=True, check=True)
                        run("Apply.command")
                        run("Apply.command")
                        data = json.loads(cfg.read_text())
                        self.assertEqual(len(data["schemes"]), 1)
                        rule = data["schemes"][0]
                        self.assertEqual(rule["if"], {"device": {"category": "mouse"}})
                        self.assertEqual(rule["scrolling"]["reverse"]["vertical"], natural == "1")
                        self.assertTrue(rule["pointer"]["disableAcceleration"])
                        run("Undo.command")
                        if existing:
                            self.assertEqual(cfg.read_text(), original)
                        else:
                            self.assertFalse(cfg.exists())

if __name__ == "__main__":
    unittest.main()
