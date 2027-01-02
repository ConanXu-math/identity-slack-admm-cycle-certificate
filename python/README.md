# Python verification programs

Start at the repository root with `python verify.py` for all three journal examples, or `python verify.py --full` for the [complete Python checks](../docs/REPRODUCIBILITY.md#verification-commands). Both use a separate working directory for regenerated data.

## Individual programs

Run the commands below from the repository root. The column on the right identifies files a direct invocation may replace. The [journal driver](../verify.py) passes separate output paths.

| Command | Result | Default destination |
| --- | --- | --- |
| `python supplement/verify_rotation.py --show-data` | Symbolic identities, positive definite Hessians, feasible start and constant squared residual | Terminal |
| `python supplement/verify_rotation.py --step 1/100` | A new problem for a prescribed relative step | Terminal |
| `python python/verify_all.py` | Original period-66 and period-23 checks | Both periodic result sets below |
| `python python/verify_certificate_pair.py` | Compare the [signed](signed_cycle_certificate.py) and [full update](strict_cycle_certificate.py) formulations for period 66 | `certificate_signed.json`, `certificate_raw.json`, `instance_manifest.json` |
| `python python/verify_period23_certificate.py` | Exact replay and a return-invariant ellipsoid for the [rational instance](../certificates/period23_instance.json) | `period23_certificate.json` |
| `python python/export_orbit_66.py` | Exact and decimal coordinates at every phase | `orbit_66.json` |
| `python python/certify_relaxed_multiplier_interval_theory.py` | Local stability and fixed-initialization intervals, using the [half-step certificate](certify_relaxed_multiplier_half_convergence.py) | `relaxed_multiplier_certificate.json`, `relaxed_multiplier_summary.md` |
| `python python/verify_matlab_certificate.py` | Compare the saved MATLAB fields with Python | Terminal |
| `python python/verify_universal_step_obstruction.py --check` | Earlier [step interval](analyze_identity_slack_universal_step_obstruction.py) and [instability](analyze_identity_slack_small_step_local_instability.py) calculations | Terminal |
| `python python/verify_research_process_archive.py` | Check the archived file list and hashes | Terminal |
| `python python/verify_kimi_provenance.py --check` | Check the published Kimi ledger, timing and endpoint evidence | Terminal |

The certificate filenames above are relative to [certificates/](../certificates/). To reproduce the journal rotation use the [rotation program](../supplement/verify_rotation.py). The two files beginning with `analyze_identity_slack_` reproduce the preprint step-size argument.

## Regression tests

```bash
python -m pytest -q
```

The [test suite](../tests/) checks the rotation, three-example driver, period-23 data, earlier step-size calculation and research records. The [interval tests](tests/test_relaxed_multiplier_interval_theory.py) check the period-66 step-size result. See the [proof guide](../supplement/README.md) for the Lean statements and notation.
