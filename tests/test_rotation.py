import subprocess
import sys
from pathlib import Path
from unittest import TestCase

from sympy import Matrix, Rational, eye

from supplement.verify_rotation import coefficients, select, verify_instance, verify_symbolic


class TestRotation(TestCase):
    def test_unit_multiplier_scale(self):
        verify_symbolic()
        f = coefficients(Rational(1), Rational(1, 20))
        self.assertEqual(f.M, Matrix([[Rational(1, 4), 0], [Rational(4, 3), Rational(1, 4)]]))
        self.assertEqual(f.M + f.N, f.T)
        self.assertEqual(f.Cy, eye(2))

    def test_standard_residual(self):
        self.assertEqual(verify_instance(Rational(1), False), Rational(1, 1002500))

    def test_small_step_halves_angle_parameter(self):
        step = Rational(1, 100)
        self.assertLess(select(step)[0], Rational(1, 20))
        self.assertGreater(verify_instance(step, False), 0)

    def test_large_step(self):
        self.assertGreater(verify_instance(Rational(3), False), 0)

    def test_reject_nonpositive_step(self):
        script = Path(__file__).resolve().parents[1] / "supplement" / "verify_rotation.py"
        for value in ("0", "-1"):
            with self.subTest(value=value):
                result = subprocess.run([sys.executable, str(script), "--step", value],
                                        capture_output=True, text=True)
                self.assertEqual(result.returncode, 2)
                self.assertIn("--step must be positive", result.stderr)
