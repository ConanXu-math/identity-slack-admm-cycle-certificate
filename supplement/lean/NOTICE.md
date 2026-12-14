# Source and attribution

The periodic examples in this directory build on David I. Goldstick's *Lean 4 Verification of Xu and Wang's Counterexample to the Convergence of Three-Block ADMM with an Identity Third Block*, [v1.1.0](https://github.com/innov8ion/three-block-admm-cycle/tree/38db56e62400b62b39570967f8669c511bdf34a8). The upstream [Apache 2.0 license](LICENSE) and [citation metadata](CITATION.cff) are retained. The citation file describes the upstream release. Its DOI identifies the collection of versions.

The journal adaptation modifies `ThreeBlockADMM/Main.lean` and `ThreeBlockADMM/Attract/Main.lean` to share the periodicity arguments in `ThreeBlockADMM/Periodic.lean`. The `Journal*` modules and `JournalAudit.lean` address the journal statements. The Lake configuration builds the proof modules without the upstream challenge template.

The independent rotation proof, imported by `Audit.lean`, has no dependency on the periodic examples. Its namespace is `Slack42`. See [the supplement index](../README.md) for authorship, statement coverage and commands.
