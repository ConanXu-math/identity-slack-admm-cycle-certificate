import argparse
import json
import subprocess
import sys
from pathlib import Path
from tempfile import TemporaryDirectory


ROOT = Path(__file__).resolve().parent
FROZEN = ROOT / "certificates"


def run(script, *args, show=False):
    result = subprocess.run(
        [sys.executable, "-B", ROOT / script, *args], cwd=ROOT,
        stdout=subprocess.PIPE, text=True,
    )
    if result.returncode:
        sys.stderr.write(result.stdout)
        raise SystemExit(f"{script} failed (exit {result.returncode})")
    if show:
        print(result.stdout, end="", flush=True)


def compare_file(generated, expected):
    if generated.read_bytes() != expected.read_bytes():
        raise SystemExit(
            f"Certificate drift: {expected.name}. Check the Python and package "
            "versions in docs/REPRODUCIBILITY.md."
        )


def require_valid(path):
    record = json.loads(path.read_text(encoding="utf-8"))
    if record.get("valid") is not True:
        raise SystemExit(f"Failed certificate: {path.name}")
    return record


def verify_examples(work):
    print("Rotation | Example 2.4", flush=True)
    run("supplement/verify_rotation.py", show=True)

    print("Period 66 | Theorem 4.2", flush=True)
    run("python/verify_certificate_pair.py",
        "--raw-output", work / "certificate_raw.json",
        "--signed-output", work / "certificate_signed.json",
        "--output", work / "instance_manifest.json")
    pair = require_valid(work / "instance_manifest.json")["shared_certificate"]
    print(f"Least period {pair['period']}, minimum sign margin {pair['minimum_margin']['decimal']}.")

    print("Period 23 | Proposition 4.5", flush=True)
    run("python/verify_period23_certificate.py", "--output", work / "period23_certificate.json")
    cycle = require_valid(work / "period23_certificate.json")
    orbit = cycle["periodic_orbit_certificate"]
    radius = cycle["support_radius_certificate"]["certified_radius_squared"]
    print(f"Least period {orbit['phase_state_count']}, invariant ellipsoid e^T P e < {radius}.")
    print("All three examples passed.", flush=True)


def verify_release(work):
    print("Additional rotations, step sizes and frozen files", flush=True)
    for step in ("1/100", "3"):
        run("supplement/verify_rotation.py", "--step", step, show=True)
    run("python/export_orbit_66.py", "--output", work / "orbit_66.json")
    run("python/certify_relaxed_multiplier_interval_theory.py",
        "--output", work / "relaxed_multiplier_certificate.json",
        "--summary", work / "relaxed_multiplier_summary.md")
    require_valid(work / "relaxed_multiplier_certificate.json")
    # 在单独的目录生成文件，保留仓库中供比较的原始版本。
    for name in (
        "certificate_raw.json", "certificate_signed.json", "instance_manifest.json",
        "period23_certificate.json", "orbit_66.json",
        "relaxed_multiplier_certificate.json", "relaxed_multiplier_summary.md",
    ):
        compare_file(work / name, FROZEN / name)
    print("Seven files reproduced byte for byte. Checking the recorded MATLAB output.", flush=True)
    run("python/verify_matlab_certificate.py", "--manifest", work / "instance_manifest.json",
        "--raw", work / "certificate_raw.json")
    run("python/verify_universal_step_obstruction.py", "--check", show=True)
    run("python/verify_research_process_archive.py", show=True)
    run("python/verify_kimi_provenance.py", "--check", show=True)
    print("Full Python verification passed.", flush=True)


def main():
    parser = argparse.ArgumentParser(
        description="Replay the three journal examples without overwriting certificates."
    )
    parser.add_argument("--full", action="store_true",
                        help="also check frozen outputs, step sizes, MATLAB JSON and research records")
    args = parser.parse_args()
    output = ROOT / "outputs"
    output.mkdir(exist_ok=True)
    with TemporaryDirectory(dir=output, prefix="verification-") as name:
        work = Path(name)
        verify_examples(work)
        if args.full:
            verify_release(work)


if __name__ == "__main__":
    main()
