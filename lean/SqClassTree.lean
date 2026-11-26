/-
sqclasstree -- command line front end of the checker for a class closed by lemma trees
(helper H23 of agent L1).  No Mathlib.

Reads a class description (one item per line)

  CLASS a b c d
  PATTERN sw fx fy m0 ... m14      the pattern symmetry and the marks of the fifteen roles in the
                                   order of `Sq26.Tree.PatTrees.marks`
  TREE k g muNum muDen <path>      a statement tree of the last PATTERN: corner k (0 SW, 1 SE,
                                   2 NW, 3 NE), group g (1 or 2), margin muNum/muDen
  EXCL <path>                      an exclusion tree
  # ...                            comment

parses every certificate with `TParse.parseTCert` (agent L5) and calls the functions of
`SqCheck/ClassTrees.lean`.  All decisions are made in `SqCheck/*.lean`; this file contains IO and
the parser of the description only.

Usage:
  sqclasstree desc.txt list        the trees of the description with their numbers (from 0, in
                                   the order of the file; TREE and EXCL lines are both counted)
  sqclasstree desc.txt shape       number of trees, cells of `mkCells`, atoms of `mkAtoms`, the
                                   Boolean `classShapeOK2 masterBoard (a,b,c,d) D`, its parts, and
                                   the milliseconds for parsing and for the test
  sqclasstree desc.txt tree N      `treeCheckFast` (for a TREE line) or `exclCheckFast` (for an
                                   EXCL line) on tree number N: ACCEPT or REJECT with milliseconds
Exit code 0 only if the Boolean is true.
-/
import SqTreeCli
import SqCheck.ClassTrees

open SqCheck Sq26.Tree

/-- The tree certificate without tiles and without steps; no checker accepts it. -/
def emptyTCert : TCert :=
  { cert := { L := ⟨0, 1⟩, rho := ⟨0, 1⟩, marks := [], grid := [], tiles := [], assigned := [],
              steps := [] },
    rhalf := [], rbins := [], steps := [] }

instance : Inhabited TCert := ⟨emptyTCert⟩

/-- The parsed tree certificate, or the empty one when parsing fails. -/
def tcOfBytes (b : ByteArray) : TCert :=
  match TParse.parseTCert b with
  | .ok tc => tc
  | .error _ => emptyTCert

/-- The parsed tree certificate of a text (for `include_str`). -/
def tcOfStr (s : String) : TCert := tcOfBytes s.toUTF8

namespace ClassDesc

/-- One tree of the description: `pat = none` for an exclusion tree, otherwise the number of its
pattern. -/
structure DTree where
  pat : Option Nat
  k : Nat
  g : Nat
  mu : Rat
  path : String
deriving Inhabited

/-- A pattern of the description. -/
structure DPat where
  sw : Bool
  fx : Bool
  fy : Bool
  marks : List Nat

/-- A class description. -/
structure Desc where
  q : Nat × Nat × Nat × Nat
  pats : Array DPat
  trees : Array DTree

def words (s : String) : List String :=
  let step (acc : List String × List Char) (c : Char) : List String × List Char :=
    if c == ' ' || c == '\t' || c == '\r' then
      (if acc.2.isEmpty then acc.1 else String.ofList acc.2.reverse :: acc.1, [])
    else (acc.1, c :: acc.2)
  let r := s.toList.foldl step ([], [])
  (if r.2.isEmpty then r.1 else String.ofList r.2.reverse :: r.1).reverse

def nats? (ws : List String) : Option (List Nat) := ws.mapM fun w => w.toNat?

/-- Parse the description; an error carries the 1-based line number. -/
def parse (text : String) : Except String Desc := do
  let mut q : Option (Nat × Nat × Nat × Nat) := none
  let mut pats : Array DPat := #[]
  let mut trees : Array DTree := #[]
  let mut ln := 0
  for line in text.splitOn "\n" do
    ln := ln + 1
    match words line with
    | [] => pure ()
    | key :: rest =>
      if key.startsWith "#" then pure ()
      else if key == "CLASS" then
        match nats? rest with
        | some [a, b, c, d] => q := some (a, b, c, d)
        | _ => throw s!"line {ln}: CLASS a b c d"
      else if key == "PATTERN" then
        match nats? rest with
        | some (sw :: fx :: fy :: ms) =>
          if ms.length != 15 then throw s!"line {ln}: PATTERN needs fifteen marks"
          pats := pats.push ⟨sw == 1, fx == 1, fy == 1, ms⟩
        | _ => throw s!"line {ln}: PATTERN sw fx fy m0 ... m14"
      else if key == "TREE" then
        match rest with
        | k :: g :: mn :: md :: p :: more =>
          match k.toNat?, g.toNat?, mn.toInt?, md.toNat? with
          | some k, some g, some mn, some md =>
            if pats.size == 0 then throw s!"line {ln}: TREE before PATTERN"
            if !(k < 4 && (g == 1 || g == 2)) then throw s!"line {ln}: TREE corner or group"
            if md == 0 then throw s!"line {ln}: TREE margin"
            trees := trees.push ⟨some (pats.size - 1), k, g, (mn : Rat) / (md : Rat),
              " ".intercalate (p :: more)⟩
          | _, _, _, _ => throw s!"line {ln}: TREE k g muNum muDen path"
        | _ => throw s!"line {ln}: TREE k g muNum muDen path"
      else if key == "EXCL" then
        match rest with
        | p :: more => trees := trees.push ⟨none, 0, 0, 0, " ".intercalate (p :: more)⟩
        | _ => throw s!"line {ln}: EXCL path"
      else throw s!"line {ln}: unknown key {key}"
  match q with
  | some q4 => return ⟨q4, pats, trees⟩
  | none => throw "no CLASS line"

/-- The pattern number `i` with the trees `items` (in the order of the description). -/
def mkPat (p : DPat) (i : Nat) (items : Array (DTree × TCert)) : PatTrees :=
  let pick (k g : Nat) : List TItem :=
    (items.toList.filter fun e => e.1.pat == some i && e.1.k == k && e.1.g == g).map
      fun e => ⟨e.2, e.1.mu⟩
  { sw := p.sw, fx := p.fx, fy := p.fy, marks := p.marks,
    sw1 := pick 0 1, sw2 := pick 0 2, se1 := pick 1 1, se2 := pick 1 2,
    nw1 := pick 2 1, nw2 := pick 2 2, ne1 := pick 3 1, ne2 := pick 3 2 }

/-- The class data of a description whose certificates are `items`. -/
def mkData (d : Desc) (items : Array (DTree × TCert)) : ClassData :=
  { pats := (List.range d.pats.size).map fun i =>
      mkPat (d.pats.getD i ⟨false, false, false, []⟩) i items,
    excl := (items.toList.filter fun e => e.1.pat.isNone).map fun e => e.2 }

def cornerName (k : Nat) : String :=
  if k == 0 then "SW" else if k == 1 then "SE" else if k == 2 then "NW" else "NE"

def treeLabel (t : DTree) : String :=
  match t.pat with
  | none => s!"EXCL {t.path}"
  | some i => s!"TREE pattern={i} k={t.k}({cornerName t.k}) g={t.g} mu={t.mu} {t.path}"

end ClassDesc

open ClassDesc

/-- The first signature that neither an exclusion tree nor a pattern admits. -/
def firstBadSig (cells : List (Nat × List (Int × Int))) (atoms : List (Int × Int × Int × Int))
    (ex : List TView) (ps : List PatViews) :
    Option (List (Nat × (Int × Int) × (Int × Int)) × List Bool) :=
  (allCellAsg cells).findSome? fun asg =>
    ((allBits atoms.length).find? fun bits => !sigOK2 ex ps atoms bits asg).map fun bits =>
      (asg, bits)

def classTreeMain (args : List String) : IO UInt32 := do
  match args with
  | descPath :: cmd :: rest =>
    let text ← IO.FS.readFile descPath
    match ClassDesc.parse text with
    | .error e =>
      IO.println s!"sqclasstree: {descPath}: {e}"
      return 2
    | .ok d =>
      let (a, b, c, e) := d.q
      if cmd == "list" then
        IO.println s!"CLASS {a} {b} {c} {e} patterns={d.pats.size} trees={d.trees.size}"
        for i in [0:d.trees.size] do
          IO.println s!"{i} {treeLabel d.trees[i]!}"
        return 0
      else if cmd == "shape" then
        let t0 ← IO.monoMsNow
        let mut items : Array (DTree × TCert) := #[]
        let mut nfail := 0
        for i in [0:d.trees.size] do
          let t := d.trees[i]!
          let u0 ← IO.monoMsNow
          let exists_ ← System.FilePath.pathExists t.path
          if !exists_ then
            IO.println s!"MISSING {i} {t.path}"
            nfail := nfail + 1
            items := items.push (t, emptyTCert)
          else
            let bytes ← IO.FS.readBinFile t.path
            match TParse.parseTCert bytes with
            | .error (step, msg) =>
              IO.println s!"PARSE ERROR {i} {t.path} step {step}: {msg}"
              nfail := nfail + 1
              items := items.push (t, emptyTCert)
            | .ok tc =>
              let u1 ← IO.monoMsNow
              IO.println s!"PARSED {i} steps={tc.steps.length} tiles={tc.cert.tiles.length} rbins={tc.rbins} rhalf={tc.rhalf.length} parse_ms={u1 - u0} {t.path}"
              items := items.push (t, tc)
          (← IO.getStdout).flush
        let t1 ← IO.monoMsNow
        let D := mkData d items
        let views := D.views
        let cells := mkCells views
        let atoms := mkAtoms views
        IO.println s!"CLASS {a} {b} {c} {e}"
        IO.println s!"TREES {d.trees.size} patterns={D.pats.length} exclusion={D.excl.length} not_read={nfail}"
        IO.println s!"CELLS {cells}"
        IO.println s!"ATOMS {atoms}"
        (← IO.getStdout).flush
        let t2 ← IO.monoMsNow
        let ok ← IO.lazyPure fun _ => classShapeOK2 masterBoard d.q D
        let t3 ← IO.monoMsNow
        IO.println s!"SHAPE classShapeOK2={ok} parse_ms={t1 - t0} test_ms={t3 - t2}"
        -- the parts of the test, with the same functions
        for i in [0:items.size] do
          let (t, tc) := items[i]!
          let head := headerOK masterBoard d.q tc.cert
          let ctxOk := match mkCtx tc.cert with | .ok _ => true | .error _ => false
          let role := match t.pat with
            | none => true
            | some j => roleOK ((d.pats.getD j ⟨false, false, false, []⟩).marks) tc
          IO.println s!"PART tree {i} headerOK={head} mkCtx={ctxOk} roleOK={role}"
        for p in D.pats do
          IO.println s!"PART pattern marks={p.marks} fifteen={p.marks.length == 15} distinct={distinctNats p.marks} lists={[p.sw1.length, p.sw2.length, p.se1.length, p.se2.length, p.nw1.length, p.nw2.length, p.ne1.length, p.ne2.length]} patShapeOK={patShapeOK masterBoard d.q p}"
        let ex := D.excl.map viewD
        let ps := D.pats.map PatTrees.views
        let nsig := (allCellAsg cells).length * (allBits atoms.length).length
        IO.println s!"PART exclHeads={D.excl.all (treeHeadOK masterBoard d.q)} cellsOK={cellsOK cells} signatures={nsig} coverOK2={coverOK2 cells atoms ex ps}"
        match firstBadSig cells atoms ex ps with
        | none => pure ()
        | some (asg, bits) => IO.println s!"PART first signature not admitted: cells={asg} sides={bits}"
        return (if ok then 0 else 1)
      else if cmd == "tree" then
        match rest with
        | [n] =>
          match n.toNat? with
          | none =>
            IO.println "sqclasstree: tree number expected"
            return 2
          | some n =>
            if h : n < d.trees.size then
              let t := d.trees[n]
              let t0 ← IO.monoMsNow
              let bytes ← IO.FS.readBinFile t.path
              match TParse.parseTCert bytes with
              | .error (step, msg) =>
                IO.println s!"REJECT {n} {t.path} step {step}: {msg} (parse)"
                return 1
              | .ok tc =>
                let total := tc.steps.length
                let (cuts, pairs, splits, leaves, hleaves) := countTSteps tc.steps
                let t1 ← IO.monoMsNow
                IO.println s!"PARSED {n} {treeLabel t} steps={total} cuts={cuts} pair={pairs} splits={splits} leaves={leaves} hleaves={hleaves} rhalf={tc.rhalf.length} rbins={tc.rbins.length} parse_ms={t1 - t0}"
                (← IO.getStdout).flush
                match t.pat with
                | none =>
                  let ok ← IO.lazyPure fun _ => exclCheckFast tc
                  let t2 ← IO.monoMsNow
                  IO.println s!"{if ok then "ACCEPT" else "REJECT"} {n} exclCheckFast={ok} class {a} {b} {c} {e} {t.path} steps={total} check_ms={t2 - t1}"
                  (← IO.getStdout).flush
                  return (if ok then 0 else 1)
                | some j =>
                  let dp := d.pats.getD j ⟨false, false, false, []⟩
                  let p : PatTrees := ClassDesc.mkPat dp j #[]
                  let east := t.k % 2 == 1
                  let north := t.k ≥ 2
                  let sel := p.sel tc.cert east north t.g t.mu
                  IO.println s!"SEL {n} h={dp.sw},{dp.fx},{dp.fy} k={t.k} g={t.g} tiles B={sel.tB} T={sel.tT} Z={sel.tZ} A={sel.tA} C={sel.tC} mu={sel.mu} headerOK={headerOK masterBoard d.q tc.cert} roleOK={roleOK dp.marks tc}"
                  (← IO.getStdout).flush
                  let ok ← IO.lazyPure fun _ => treeCheckFast tc sel
                  let t2 ← IO.monoMsNow
                  IO.println s!"{if ok then "ACCEPT" else "REJECT"} {n} treeCheckFast={ok} class {a} {b} {c} {e} {t.path} k={t.k} g={t.g} steps={total} hleaves={hleaves} check_ms={t2 - t1}"
                  (← IO.getStdout).flush
                  return (if ok then 0 else 1)
            else
              IO.println s!"sqclasstree: the description has {d.trees.size} trees (numbers from 0)"
              return 2
        | _ =>
          IO.println "usage: sqclasstree desc.txt tree N"
          return 2
      else
        IO.println "usage: sqclasstree desc.txt (list | shape | tree N)"
        return 2
  | _ =>
    IO.println "usage: sqclasstree desc.txt (list | shape | tree N)"
    return 2
