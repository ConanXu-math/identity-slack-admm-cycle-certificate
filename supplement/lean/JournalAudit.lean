module

import ThreeBlockADMM.Journal

/-!
# 期刊稿证明检查

在工程目录运行 `lake build ThreeBlockADMM.Journal`，再运行
`lake env lean JournalAudit.lean`。本文件只导入已证明的模块。
下列名称按期刊稿的章节排列。第四节与附录的引理仅覆盖其类型中所列条件。
-/

open ThreeBlockADMM ThreeBlockADMM.Journal

#print axioms proposition_2_1
#print axioms theorem_2_2
#print axioms unique_kkt_66
#print axioms Attract.unique_kkt_23
#print axioms Attract.margin_23
#print axioms Attract.proposition_3_1
#print axioms Attract.reconstructed_phase
#print axioms Attract.corollary_3_2
#print axioms residual_error
#print axioms proposition_4_1_from_estimates
#print axioms step_parameter
#print axioms schur_factors
#print axioms stable_endpoint_jury
#print axioms spectral_crossing
#print axioms neutral_orbit
#print axioms transport_witness
#print axioms no_uniform_bound
#print axioms adaptive_gate
#print axioms backtracking
#print axioms corollary_4_3_from_estimates
#print axioms chord_bound
#print axioms local_geometric
#print axioms boundary_root
#print axioms boundary_bracket
#print axioms persist_period
