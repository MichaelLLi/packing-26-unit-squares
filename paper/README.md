# Manuscript

`s26.pdf` is the manuscript "The smallest square containing 26 unit squares" by Michael Lingzhi Li, in the version of 27 November 2026. It presents the proof of s(26) = (7 + 3 sqrt(2))/2 that this repository contains: the case decomposition by marks, the exclusion argument, the side argument with the lemma on 15 squares, and the verification in Lean.

The sources are `s26.tex` (main text), `s26_appendix.tex` (proofs, the tables of the marks and of the 51 cases of the side argument, and the correspondence with the Lean files), `refs.bib`, `s26.bbl` and the figures and tables in `figures/`. To build the PDF, run `pdflatex s26`, `bibtex s26`, and `pdflatex s26` twice. The sources use the INFORMS class `informs3noheader.cls` and the bibliography style `informs2014.bst`, which INFORMS distributes and which are not included here.

The manuscript is not covered by the MIT licence of this repository. Its copyright remains with the author, and all rights are reserved.
