import Sq26Lean.Checker.TreeInst

/-! The statements and the axioms of the soundness theorems of the checkers (agent L1). -/

#check @Sq26.checkCert_sound
#check @Sq26.checkCertFast_sound
#print axioms Sq26.checkCert_sound
#print axioms Sq26.checkCertFast_sound
#print axioms Sq26.checkCert_sound_of_inj
#print axioms SqCheck.run_sound
#print axioms SqCheck.split_sound
#print axioms SqCheck.leaf_sound
#print axioms SqCheck.stepCut_sound
#print axioms SqCheck.mem_wallBox_of_inBinA
#print axioms SqCheck.checkCertFast_eq_checkCert
#print axioms SqCheck.checkReason_sound
#print axioms SqCheck.treeNeeds_tileFam
#print axioms SqCheck.tileFam_of_classFamily
#print axioms SqCheck.envOK_of_mkCtx
