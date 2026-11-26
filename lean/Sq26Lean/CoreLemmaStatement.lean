/-
The Core Lemma (Theorem 1 of `sq26/b2_core_lemma/LEMMA.md`), proved version of the interface
file.

The definitions are in `Sq26Lean/CoreLemma/Defs.lean` (namespace `Sq26.CoreLemma`) and the theorem
`Sq26.core_lemma` is proved in `Sq26Lean/CoreLemma/Main.lean`, without `sorry`.  This file
replaces the earlier `CoreLemmaStatement.lean`, which stated the theorem with `sorry`; the
definitions and the statement are unchanged, so files that import `Sq26Lean.CoreLemmaStatement`
compile as before.
-/
import Sq26Lean.CoreLemma.Main
