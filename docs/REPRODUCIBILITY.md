# Reproducing the three ADMM counterexamples

[Overview](../README.md) · [中文说明](../README.zh-CN.md) · [Python commands](../python/README.md) · [Lean sources](../supplement/README.md)

## Paper versions

The [bundled paper](../paper/slack_admm_arxiv.pdf) is the original preprint. The journal manuscript puts the rotation in Section 2. Some Lean declarations keep their earlier names. Use the statement and hypotheses in the linked file when comparing results.

| Journal manuscript | Result and scope | Verification entry point |
| --- | --- | --- |
| Theorem 2.1 | For every positive relative step, fix the Hessians before choosing the neighborhood of the KKT point. | [`PaperScope.theorem_2_1`](../supplement/lean/Theorem21.lean) |
| Section 2, Lemma 2.3 | Scalar limits determine the parameters. Positive definite extension then gives the Hessians. | [`parameter_choice`, `good_zero`, `forms`](../supplement/lean/Witness.lean) · [`interpolate`](../supplement/lean/Interpolation.lean) |
| Example 2.4 and Appendices A.1–A.2 | Fixed data, exact updates, injectivity of the multiplier and positive squared residual for every completed sweep. | [`aperiodic_ADMM`](../supplement/lean/StandardStep.lean) · [algebraic checks](../supplement/verify_rotation.py) |
| Proposition 3.1 and Corollary B.1 | Convergence for a fixed problem and backtracking, conditional on the paper's descent and error estimates. | [`proposition_4_1_from_estimates`, `corollary_4_3_from_estimates`](../supplement/lean/ThreeBlockADMM/JournalSteps.lean) |
| Proposition 4.1 and Corollary 4.3 | Abstract periodicity and persistence arguments under the stated hypotheses. | [`proposition_2_1`, `persist_period`](../supplement/lean/ThreeBlockADMM/JournalOrbit.lean) |
| Theorem 4.2 | Preprint Theorem 2.1, least period 66. | [`theorem_2_2`](../supplement/lean/ThreeBlockADMM/Journal.lean) · [two independent recurrences](../python/verify_certificate_pair.py) |
| Theorem 4.4 | Period-66 step intervals and a local stability threshold. Lean covers polynomial and interval lemmas. Python checks the specified initial point. | [`boundary_bracket`](../supplement/lean/ThreeBlockADMM/JournalSteps.lean) · [interval computation](../python/certify_relaxed_multiplier_interval_theory.py) |
| Proposition 4.5 and Corollary 4.6 | Preprint Proposition 4.1 and Corollary 4.2, least period 23 and local attraction in block coordinates. | [`Attract.proposition_3_1` and `Attract.corollary_3_2`](../supplement/lean/ThreeBlockADMM/Journal.lean) · [rational replay](../python/verify_period23_certificate.py) |
| Section 5 and Appendix C | Discovery routes, human prompts and comparison endpoints. These records document the process. | [Stage index](../research-process/INDEX.md) · [accounting](../provenance/README.md) · [Kimi ledger check](../python/verify_kimi_provenance.py) |

The [preprint claim index](../provenance/claim_to_artifact.json) and [earlier step-size argument](../python/verify_universal_step_obstruction.py) retain their original scope. Preprint Theorem 3.2 treats $0<\vartheta\le80/119$. Theorem 2.1 of the journal manuscript constructs an example for each $\vartheta>0$, including the standard step.

## Rotation on one projection branch

For $\beta=1$, $\vartheta=\tau/\beta$ and $Ep=(0,p_1,p_2)^\top$, the multiplier displacement is $\vartheta Ep$. The normalized interpolation matrices tend to $(\vartheta/4)I_2$ and $(1/\sqrt3-1/4)\vartheta I_2$ with $\nu=4/3$ and $\alpha=1/4$. The positive angle and the Hessians may depend on the chosen step.

With $\vartheta=1$, $r=1/20$ and $\varepsilon=1/100$, the rotation trace is $798/401$. Each completed sweep has **squared** residual $1/1002500$ and residual norm $1/(50\sqrt{401})$. The multiplier nearly returns after 63 steps. The [integer recurrence](../supplement/lean/Aperiodic.lean) excludes every exact return.

The verifier recomputes the data on demand. Use `python supplement/verify_rotation.py --show-data` for the Hessians and initial point, or `--step 1/100` to construct another instance. The [proof guide](../supplement/README.md) details the difference between checking specific rational inputs and proving the general statement in Lean.

## Frozen periodic data

The two periodic examples have permanent identifiers and reference files in [certificates/](../certificates/).

```text
instance_id = identity_slack_p66_short_v1
dimension   = 2
period      = 66
word        = (00)^2(01)^64
threshold   = 1/1000

instance_id = identity_slack_p23_rational_v1
dimension   = 3
period      = 23
word        = 101^5 011^7 001^2 000 001^8
threshold   = 1/250
basin level = 1/4000
```

The period-66 files also cover three distinct multiplier-step results. The [step-size summary](../certificates/relaxed_multiplier_summary.md) separates the local Lyapunov interval, the interval for a prescribed initial point and the stability boundary.

## Period-66 exact proof obligations

The two independent implementations verify the following properties.

1. `Q1` and `Q2` are positive definite, so the two quadratic subproblems are
   uniquely solvable.
2. The displayed rational primal-dual point satisfies feasibility,
   stationarity, slack signs, complementarity, and multiplier uniqueness.
3. The rational affine period system is nonsingular and determines an exact
   candidate initial state.
4. Applying the original coordinatewise projection at each step produces the branch sequence `(00)^2(01)^64`.
5. All 132 coordinatewise sign inequalities are strict, with minimum margin
   greater than `1/1000`.
6. Every original `x`, `y`, projection, and multiplier update holds over the
   rationals.
7. Phase 66 returns exactly to phase 0 and no phase 1 through 65 returns
   earlier.
8. Every cycle state differs from the unique KKT state.
9. The lag cross term has one exact positive witness and one exact negative
   witness.

The [orbit export](../certificates/orbit_66.json) contains the 66 states computed from the original ADMM recurrence.

## Period-23 exact proof obligations

The verifier recomputes the following properties from the rational input.

1. All 45 entries are reduced fractions with numerator magnitude and denominator at most 100.
2. `F` and `G` are symmetric positive definite and `A` and `B` are
   nonsingular.
3. The affine fixed point in the KKT projection cone is unique, lies in that
   cone, and satisfies primal feasibility, both stationarity equations,
   slack and multiplier signs, and complementarity exactly.
4. The prescribed 23-region word is realized exactly by the reduced `(y,t)`
   map.
5. The certificate records the exact initial state `(x,y,z,lambda)` and a 12-significant-digit display. Its block coordinates `(y,t)` reproduce the phase-zero hash. The verifier checks the entries of the 23-step return map, their hashes and the fixed-point equation.
6. All 69 projection inputs are strict, with minimum margin greater than
   `1/250`.
7. The 23 phase states are pairwise distinct and phase 23 returns exactly to
   phase 0, establishing minimal period 23.
8. The periodic sequence differs from the KKT point.
9. The rational matrix `P` and the Lyapunov gap
   `P - M_per^T P M_per` are positive definite by exact Sylvester tests.
10. All 69 support ratios are positive and exceed
   `29/100000 > 1/4000`.

Thus `e^T P e < 1/4000` defines an open set in the block coordinates `(y,t)` that is invariant under the return map. The local attraction result applies to this set of initial points for a fixed quadratic program.

## Exact multiplier-relaxation obligations

For the period-66 problem, keep the penalty fixed at one and use the update

$$
\lambda^{k+1}=\lambda^k-\tau(x^{k+1}+y^{k+1}+z^{k+1}-\bar b).
$$

The verification establishes the following properties.

1. The parameterized six-dimensional branch maps agree exactly with direct
   basis evaluation of the four original ADMM updates.
2. At `tau = 1/2`, the strict `01` KKT branch admits an exact rational
   discrete Lyapunov matrix `H`.
3. The endpoint residuals at `tau = 49/100` and `tau = 51/100` are positive definite by exact Sylvester tests. The quadratic chord identity extends the result to the entire closed interval.
4. For every `tau in [1/2 - 10^-10, 1/2 + 10^-10]`, componentwise rational
   enclosures preserve the strict source masks for 232 steps from the former
   periodic initialization and place the final state strictly inside the
   common invariant ellipsoid.
5. Exact real Schur recursion and Sturm root counting establish one boundary
   inside `(0,1)`, with
   `0.9366061114 < tau_c < 0.9366061115`.

These obligations do not establish global convergence from arbitrary initial
states or a uniform convergence theorem for the model class.

## Period-66 implementation separation

The signed checker implements the reduced recurrence on `(y,q)`.  The
six-dimensional checker independently reconstructs affine maps on the
unreduced essential state `(y,z,lambda)` by exact basis evaluation of the raw
ADMM update.  Source-import checks in `python/verify_certificate_pair.py` ensure that
neither implementation imports the other.

The driver compares the shared fields and hashes exactly. Agreement helps detect mistakes in implementation, phase indexing and changes of coordinates.

The independent MATLAB checker constructs the rational QP, solves the affine period equation on `(y,z,lambda)` and reruns the original projection updates. The Python comparator reads the saved MATLAB output and checks common rational fields, the KKT point and the initial state.

## Verification commands

From the repository root, install [requirements.txt](../requirements.txt) in a Python 3.13.5 environment. The following commands work in either a checkout or the extracted archive.

```bash
python -m pip install -r requirements.txt
python verify.py
python verify.py --full
python -m pytest -q
```

The first verification runs the standard rotation and both exact periodic replays. Check for `All three examples passed.` and exit code zero. The [driver](../verify.py) creates a unique directory under `outputs/` and removes its temporary files at exit. A failed check stops the run.

The full check includes the three examples and additionally performs the following work.

1. Repeat the rotation construction for steps `1/100` and `3`.
2. Reproduce and compare seven files byte for byte. These are the two period-66 results, their manifest, the period-23 result, the 66-phase export, and the step-interval JSON and Markdown summary.
3. Compare the stored MATLAB result with the newly computed period-66 output.
4. Check both preprint step-size files. Six numerical spectral radii allow absolute error up to `1e-12` across LAPACK implementations. Exact fields and serialization remain byte-strict.
5. Verify the [archive manifest](../research-process/manifest.json) and the [Kimi endpoint records](../provenance/routes/kimi-period23/README.md).

A successful run ends with `Full Python verification passed.` If a byte comparison fails, check the reference environment first. The period-66 manifest embeds the Python version and source hashes. Inspect any differences before regenerating reference files.

The [pytest configuration](../pytest.ini) collects the maintained suites under [tests/](../tests/) and [python/tests/](../python/tests/). The curated research archive contains historical test files that depend on the larger research workspace. Its manifest verifies the archived bytes. A passing manifest alone says nothing about the correctness of an exploratory argument.

## Lean proof checks

With Elan installed, run the following from the repository root. The first build needs the dependencies specified by the [Mathlib lock file](../supplement/lean/lake-manifest.json).

```bash
cd supplement/lean
lake exe cache get
lake build
lake env lean Audit.lean
lake env lean JournalAudit.lean
```

[Audit.lean](../supplement/lean/Audit.lean) covers the rotation. [JournalAudit.lean](../supplement/lean/JournalAudit.lean) covers the periodic examples and the other declarations listed above. Each printed report should list only `propext`, `Classical.choice` and `Quot.sound`. Check the hypotheses of each declaration separately. In particular, the convergence and backtracking results still rely on estimates from the paper.

## MATLAB reproduction

From the repository root use MATLAB R2025a with Symbolic Math Toolbox.

```matlab
addpath("matlab")
result = verify_exact_cycle_matlab();
assert(result.valid)
```

This writes `certificates/certificate_matlab.json`. Compare it with Python by running

```bash
python python/verify_matlab_certificate.py
```

The MATLAB test suite exercises the period-66 verifier.

```matlab
results = runtests("matlab/tests/VerifyExactCycleMatlabTest.m");
assert(all([results.Passed]))
```

The [manual MATLAB workflow](../.github/workflows/matlab-certificate.yml) runs the original MATLAB code. The standard Python workflow only compares the recorded JSON. See [MATLAB setup](../matlab/README.md) for licensing and test instructions.

## Frozen runtime

```text
Python 3.13.5
SymPy  1.13.3
NumPy  2.1.3
pytest 8.3.4
Lean    4.36.0
MATLAB  R2025a (25.1.0.2943329)
Symbolic Math Toolbox 25.1
```

The period-66 checkers use SymPy exact rationals. The period-23 checker parses fractions using `fractions.Fraction` and uses NumPy only for a numerical spectral-radius display. The manifests include runtime metadata, so even mathematically identical results can produce different files across Python versions. All three examples use penalty parameter one.
certified ADMM recurrence uses penalty parameter `1`.

## Artifact meanings

- `certificates/certificate_raw.json`: exact obligations evaluated by the six-dimensional
  checker.
- `certificates/certificate_signed.json`: exact obligations and cross-term witnesses
  evaluated by the signed-state checker.
- `certificates/instance_manifest.json`: common instance record, runtime, agreement checks,
  source hashes, output hashes, and the overall `valid` flag.
- `certificates/certificate_matlab.json` contains the recorded MATLAB result. To verify it independently, run the MATLAB test and the Python comparison.
- `certificates/period23_instance.json`: canonical exact rational input for
  the period-23 instance.
- `certificates/period23_certificate.json`: stable exact replay, strict-sign,
  minimal-period, non-KKT, Lyapunov, and support-radius verdicts.
- `certificates/orbit_66.json`: complete exact and decimal rendering of all
  period-66 cyclic phases.
- `certificates/relaxed_multiplier_certificate.json`: exact common-Lyapunov,
  finite-prefix, and local-Schur predicates for multiplier relaxation.
- `certificates/relaxed_multiplier_summary.md`: human-readable rendering of
  the exact relaxation certificate.

- [identity_slack_small_step_local_instability.json](../certificates/identity_slack_small_step_local_instability.json) and [identity_slack_universal_step_obstruction.json](../certificates/identity_slack_universal_step_obstruction.json) record the preprint argument.

## Release checks

For a release, run the Python and Lean checks above in a fresh checkout, review the [CI results](../.github/workflows/certificate.yml), and check `git diff --exit-code -- certificates/`. Record separately whether the MATLAB code was rerun. Check the file list for sensitive data and confirm that source notices remain intact.

Record the exact source revision or archive checksum used in the paper. Keep [VERSION](../VERSION) and [CITATION.cff](../CITATION.cff) consistent. The nested [Lean citation](../supplement/lean/CITATION.cff) identifies the upstream formalization. Its DOI belongs to that work.
