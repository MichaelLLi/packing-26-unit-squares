# Overview of the proof for 26 unit squares

This overview is for a reader who wants to follow the argument before reading the specifications and the programs. It is built from `docs/REPORT_2026-11-26.md`, `docs/SPEC.md`, `docs/LEAF_SPEC.md`, `docs/LEMMA.md` and `docs/EXACT_VALUE.md`. Counts that are still moving are those of the report of 26 November 2026, 15:05.

## Question and answer

The question is the value of s(26), the smallest side of a square that holds 26 unit squares whose interiors are pairwise disjoint. Before this work the known bracket was 1111/200 <= s(26) <= U, where U = (7 + 3 sqrt(2))/2 = 5.62132 is the side of Friedman's packing of 1997.

The answer has two parts. First, 26 unit squares do not fit in a square of side 1113/200, 279/50 or 28/5, so s(26) > 5.60; this closes 68 per cent of the published gap. Second, s(26) = U holds if one remaining case closes: on a board of side slightly above U, 13,754 of 13,755 cases are closed, and one case has one of its eight statements unproved. No search found a packing below U.

## Setup

A board is the square [0, L]^2, and a packing on the board is a placement of 26 closed unit squares, each with a centre and an angle, inside the board with pairwise disjoint interiors. The proof works with four boards: the sides 1113/200, 279/50 and 28/5 for the lower bounds, and L0 = 28107/5000 = 5.6214, slightly above U, for the exact value. A lower bound s(26) > L follows when no packing exists on the board of side L.

A packing has a continuum of positions, so the proof first divides all packings into finitely many cases. The tool for this division is a set of marks, described next. Each case is then closed by one of two arguments, and a cover check confirms that no case is missing.

## Step 1: marks divide packings into cases

A mark is a fixed point of the board. Thirty marks are placed in six staggered rows of five, numbered 0 to 29 from the bottom row, left to right; their exact coordinates for each board are in `data/boards.json`. The marks are chosen so that every unit square in the board has a mark at distance at most rho = 99999/200000 = 0.499995 from its centre, where distance is measured in the maximum norm of the square's own frame. This is the mark property. It is proved exactly by computer (`docs/SPEC.md`, Sections 1 and 7), and in Lean by kernel computation for the boards of side 28/5 and 28107/5000 (`cp_rows_560` and `cp_master_L0`).

The mark property gives each square a mark of its own. Specifically, in a packing each square owns the mark nearest to its centre. Because rho is less than 1/2, that mark is an interior point of the square, and since interiors are disjoint, two squares never own the same mark. Consequently at least 26 marks are needed, and with thirty marks exactly four are unowned. Thirty is a number of marks dense enough for the mark property on these boards, with four to spare; each additional mark would multiply the number of cases.

A case is the set of the four unowned marks, taken up to the half turn of the board, which is the only symmetry of the board that maps the marks onto themselves. There are C(30,4) = 27,405 sets of four marks and 13,755 cases. The program `data/recount.py` recomputes both numbers from the coordinates. Thus a proof that no case contains a packing, or that every packing of a case has side at least U, covers every packing.

## Step 2: the exclusion argument

The exclusion argument proves that a case contains no packing on the board. It is a search over the centres and angles of the 26 squares. The angle of each square is cut into small intervals, and for each square and each interval the search keeps a convex polygon that contains every centre still possible. A step removes a piece of a polygon only for a stated reason: the square's mark would be too far from its centre, another mark would be strictly nearer, an assigned mark would lie inside the square, or the square would overlap every remaining position of another square. When no removal applies, the search splits a polygon or a set of angle intervals in two. A branch ends when some square has no polygon left (`docs/SPEC.md`, Sections 2 to 4 and 9).

The search runs in floating point, which is fast but not exact. Consequently its result counts only through a certificate: the search writes every step to a text file, and a separate checker replays the file in exact integer and rational arithmetic, accepting or rejecting it. An accepted certificate proves that its case contains no packing, whatever program wrote it. Three exact checkers exist: the first one, written with the search; an independent one, written from the specification alone; and one in Lean with a proof of soundness. The first checker accepts a false certificate after a split step because of a cache, so the independent checker and the Lean checker are the checkers of record (`docs/INDEPENDENCE.md`).

The exclusion argument settles the three lower boards. On each of the boards of side 1113/200, 279/50 and 28/5, all 13,755 cases have a certificate accepted by the independent checker with the recorded hash, and the accepted cases cover all 27,405 sets. Thus s(26) > 28/5.

## Step 3: why a second argument is needed

On the board of side L0 the exclusion argument cannot close every case. The reason is that some cases do contain packings: the known packing of side U fits on this board, and so do packings slightly larger than U. A case that contains a packing cannot be excluded. Of the 13,755 cases, 13,704 are excluded on this board (12,788 by a first sweep and 916 more with finer angle intervals), and 51 cases need a different argument.

## Step 4: the side argument

The side argument proves that every packing of a case has side at least U. It rests on a lemma about 15 named squares of the known packing (`docs/LEMMA.md`). The lemma states that if these 15 squares lie close to their positions in the known packing, in a sense made precise by explicit inequalities, then the side of the container is at least U. The lemma is proved by hand and in Lean (`core_lemma`). Its hypotheses matter: the lemma is false for the 15 squares alone at a distance of 0.098 from the known family.

The side argument applies the lemma through a search tree, one tree per statement. A case is split into eight statements (four corners of the board and two groups of hypotheses), and each statement is proved by a tree in the same format as an exclusion certificate. A leaf of such a tree either excludes a region, as in Step 2, or verifies on its region the hypotheses of the lemma for a pattern, which assigns the lemma's 15 roles to marks (`docs/LEAF_SPEC.md`). The trees are checked exactly by the independent tree checker, and the leaves that verify the lemma's hypotheses are checked by two separate programs.

The side argument has closed 50 of the 51 cases. For 49 cases the independent tree checker accepted every tree and 3,335 leaves were verified with no failure; case (5,13,14,22) closed at 14:57, with 29 certificates accepted and 148 leaves verified by two programs, and its independent cover check pending.

## Step 5: the irrational side and smaller boards

The exact value needs an argument at the irrational side U, which no rational board can equal. The proof avoids comparing rational numbers with U. The exclusion argument never mentions U, and the side argument ends in the lemma, whose conclusion U <= L is proved for real numbers through the identity 2U - 7 = 3 sqrt(2). A packing on a smaller concentric board is a packing on the board of side L0 after translation, with the same unowned marks (`docs/SPEC.md`, Section 8), so a case closed on L0 is closed on every smaller board. `docs/EXACT_VALUE.md` gives the chain of Lean theorems.

## Step 6: assembly in Lean

The Lean project in `lean/` states the result as `packs_26_iff : forall L, Packs 26 L <-> U <= L` and `s26 : sInf {L | Packs 26 L} = U` in `lean/Final/S26.lean`. The known packing, the lemma, the mark property, the framework and the soundness of both checkers are proved on the three standard axioms. What remains are three hypotheses: checker runs for the exclusion cases without a compiled fact, checker runs for the tree cases without a compiled fact, and the statement for the open cases. At 14:50, 2,435 of 13,704 exclusion facts were compiled with no failure, and the production is expected to finish at about 03:00 on 27 November.

## The open case

One case is open. In case (7,15,16,19), seven of the eight statements are proved, and the accepted pieces of the eighth cover about 31 per cent of its region. The unproved part is a region in which an inner square is tilted by 22 to 34 degrees beside a nearly axis-parallel corner square. One possible explanation is that this region has little slack and needs finer angle intervals; the other is that it contains a packing below U. Until the region is closed, it is the one place where a better packing could sit.

## Limitations

Every program, proof and audit was produced by Claude models working as agents, so the diversity of authorship is low, and no human or outside party has reviewed any of it. The compiled Lean facts use `native_decide`, which trusts the Lean compiler in addition to the kernel, and until the facts are complete the Lean statement rests on runs of the checkers outside Lean. The searches for a better packing are heuristic and do not exclude a packing that is much harder to reach than the calibrated records. The specifications leave some formats to the source files; `docs/PREMISES.md` lists them.
