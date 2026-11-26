/- sqclasstree: the checker for a class closed by lemma trees as an executable (pure Lean, no
Mathlib). -/
import SqClassTree

def main (args : List String) : IO UInt32 := classTreeMain args
