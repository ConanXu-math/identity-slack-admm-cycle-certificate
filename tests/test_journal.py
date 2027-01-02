import subprocess
import sys
from pathlib import Path
from unittest import TestCase


ROOT = Path(__file__).resolve().parents[1]


class TestJournal(TestCase):
    def test_three_examples_from_another_working_directory(self):
        folder = ROOT / "certificates"
        original = {file.name: file.read_bytes() for file in folder.iterdir() if file.is_file()}
        result = subprocess.run(
            [sys.executable, "-B", str(ROOT / "verify.py")],
            cwd=ROOT / "tests",
            capture_output=True,
            text=True,
            check=True,
        )
        self.assertIn("Squared residual after every sweep = 1/1002500", result.stdout)
        self.assertIn("Period 66", result.stdout)
        self.assertIn("Period 23", result.stdout)
        self.assertIn("All three examples passed", result.stdout)
        self.assertEqual(original, {f.name: f.read_bytes() for f in folder.iterdir() if f.is_file()})

    def test_different_certificates_are_rejected(self):
        from verify import compare_file

        folder = ROOT / "certificates"
        with self.assertRaisesRegex(SystemExit, "certificate_raw.json"):
            compare_file(folder / "certificate_signed.json", folder / "certificate_raw.json")
