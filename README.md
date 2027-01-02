# Counterexamples for direct three-block ADMM

**English** · [简体中文](README.zh-CN.md) · [Verification guide](docs/REPRODUCIBILITY.md) · [Lean proofs](supplement/README.md) · [Citation](CITATION.cff)

This repository accompanies Kenan Xu and Xiangfeng Wang's study of direct three-block ADMM with a nonnegative slack variable. It provides the code for three constructions in the journal manuscript *AI-Assisted Discovery of Counterexamples for Direct Three-Block ADMM with an Identity Third Constraint Block*.

**For every prescribed positive relative multiplier step, there is a strongly convex quadratic example with bounded, nonconvergent iterates.** The Hessians can depend on the step. For a fixed problem satisfying the hypotheses of Proposition 3.1, sufficiently small steps still give convergence.

## Independent verification

In Example 2.4 the multiplier nearly returns to its starting point after 63 steps. A finite run can make this look like a cycle. The exact calculation gives a constant positive squared feasibility residual of `1/1002500` after every sweep. A separate integer recurrence proves that the multiplier never repeats.

We publish the construction, the two periodic examples and the proof sources so readers can check each claim independently, change the step size and examine the role of AI in proposing the examples. The checks run locally without a model account or an API key.

## Reproduce the three examples

Run these commands from the repository root or the extracted supplement. The reference environment uses Python 3.13.5 and the pinned packages in [requirements.txt](requirements.txt).

```bash
python3.13 -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements.txt
python verify.py
```

On Windows, use `py -3.13 -m venv .venv` and activate with `.venv\Scripts\Activate.ps1` in PowerShell. The last command prints `All three examples passed.` on success. It writes temporary results under `outputs/` and leaves the published certificates unchanged.

| Journal result | What to check | Evidence |
| --- | --- | --- |
| Theorem 2.1 and Example 2.4 | A rotation on one projection branch for each prescribed step. At the standard step the multiplier never repeats. | [Construction](supplement/verify_rotation.py) · [General theorem](supplement/lean/Theorem21.lean) · [Standard step](supplement/lean/StandardStep.lean) |
| Theorem 4.2 and Corollary 4.3 | Least period 66, with 132 strict sign inequalities. The cycle persists under sufficiently small data perturbations, allowing its initial point to change. | [Two implementations](python/verify_certificate_pair.py) · [Orbit](certificates/orbit_66.json) · [Proof scope](supplement/README.md) |
| Proposition 4.5 and Corollary 4.6 | Least period 23, with 69 strict signs. Starts in the open ellipsoid $e^\top P e < 1/4000$ in block coordinates converge phasewise to the cycle. | [Rational input](certificates/period23_instance.json) · [Verifier](python/verify_period23_certificate.py) · [Certificate](certificates/period23_certificate.json) |
| Theorem 4.4 | The local stability interval and the interval for a specified start in the period-66 problem are different. | [Step-size analysis](python/certify_relaxed_multiplier_interval_theory.py) · [Bounds](certificates/relaxed_multiplier_summary.md) |

## Further checks

```bash
python supplement/verify_rotation.py --show-data
python supplement/verify_rotation.py --step 1/100
python verify.py --full
python -m pytest -q
```

The first command prints both Hessians and a feasible start. The second constructs a problem for a different step. The full Python check also regenerates seven files for byte comparison, checks the recorded MATLAB result, verifies the earlier step-size calculation and checks the research records. It ends with `Full Python verification passed.`

For the general proof, follow the [Lean 4 instructions](supplement/README.md#machine-checked-proof). [Theorem21.lean](supplement/lean/Theorem21.lean) quantifies over every positive real step. The Python examples instantiate specific rational steps. [MATLAB](matlab/README.md) is optional and covers period 66.

## Paper versions and research records

The [archived PDF](paper/slack_admm_arxiv.pdf) is the [original preprint](https://arxiv.org/abs/2608.14396v1). Its Theorem 3.2 treats $0<\vartheta\le 80/119$. The rotation in Section 2 of the journal manuscript covers all $\vartheta>0$. See the [numbering and verification table](docs/REPRODUCIBILITY.md#paper-versions) for the correspondence. The original [two-cycle driver](python/verify_all.py) remains available.

Codex prescribed projection branches for the period-66 search. Kimi Code inferred a period-23 pattern from iterates. During Lean formalization the strategy changed to prescribing the multiplier motion and solving for the Hessians. The initial data, human guidance and resource accounting differed across runs. These differences limit the comparison to the methods used in each search.

| Directory or file | Contents |
| --- | --- |
| [supplement/](supplement/README.md) | Rotation construction, Lean theorem statements, proof scope and upstream attribution |
| [python/](python/README.md) · [matlab/](matlab/README.md) · [certificates/](certificates/) | Exact computations, original inputs and reference results |
| [research-process/](research-process/INDEX.md) | Selected experiments, unsuccessful attempts and the two search histories |
| [provenance/](provenance/README.md) · [redacted interactions](INTERACTION_TRANSCRIPT.md) | Human inputs, accounting rules, endpoint records and user-visible exchanges |
| [tests/](tests/) · [python/tests/](python/tests/) · [CI](.github/workflows/certificate.yml) | Maintained tests and the commands checked in automation |

## Citation and reuse

Cite the [preprint](https://arxiv.org/abs/2608.14396) for the original results. When using this revision, record the commit or archive checksum alongside the [software citation](CITATION.cff). The [changelog](CHANGELOG.md) distinguishes development work from past releases.

The [MIT license](LICENSE) covers the project's code and machine-readable certificate data, subject to the notices in individual files. The periodic Lean proofs build on David I. Goldstick's [v1.1.0 formalization](https://doi.org/10.5281/zenodo.24658161). Its [Apache 2.0 license](supplement/lean/LICENSE), [attribution](supplement/lean/NOTICE.md) and [citation](supplement/lean/CITATION.cff) are retained. The manuscript and prose research materials are excluded from the MIT grant.
