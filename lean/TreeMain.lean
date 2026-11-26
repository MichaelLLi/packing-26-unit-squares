/- sqtree: the checker for statement trees as an executable (pure Lean, no Mathlib). -/
import SqTreeCli

def main (args : List String) : IO UInt32 := treeMain args
