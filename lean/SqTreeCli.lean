/-
sqtree -- command line front end of the checker for statement trees (agent L5).

Reads a certificate in c1's format with f1's three additions (LEAF_SPEC.md Section 5: header
lines `RHALF i A B C` and `RBINS i lo hi`, proof line `H`), parses it into `Sq26.Tree.TCert` and
calls `Sq26.Tree.treeRun`, which performs the computation of `Sq26.Tree.treeCheck`.  All decisions
are made in `SqCheck/*.lean`; this file contains the only IO.  The parser follows `SqCli.lean` of
helper L3b.

Usage: sqtree file.cert sw fx fy k g tB tT tZ tA tC [muNum muDen | --progress N]
  sw fx fy   the pattern symmetry (0 or 1 each)
  k          the corner: 0 SW, 1 SE, 2 NW, 3 NE
  g          the group: 1 or 2
  tB .. tC   the tile numbers (positions in the TILES list) of the roles B_k, T_k, Z, A_k, C_k
  mu         the margin of the parameter rule of group 2 (default 1/10000)
  --progress N   use the IO walk `runTIO` (same step functions) and print the time every N steps
Exit code 0 only if the certificate is accepted.
-/
import SqCheck.TreeCheck

open SqCheck Sq26.Tree

namespace TParse

def isWs (c : UInt8) : Bool := c == 32 || c == 9 || c == 13 || c == 11 || c == 12

/-- Tokens of the line starting at `pos`, the position after its newline, and whether the line
contains a byte other than CR. -/
def lineTokens (b : ByteArray) (pos : Nat) : Array (Nat × Nat) × Nat × Bool := Id.run do
  let n := b.size
  let mut i := pos
  let mut toks : Array (Nat × Nat) := #[]
  let mut start := pos
  let mut inTok := false
  let mut nonEmpty := false
  while i < n do
    let c := b[i]!
    if c == 10 then break
    if c != 13 then nonEmpty := true
    if isWs c then
      if inTok then
        toks := toks.push (start, i)
        inTok := false
    else
      if !inTok then
        start := i
        inTok := true
    i := i + 1
  if inTok then toks := toks.push (start, i)
  return (toks, i + 1, nonEmpty)

def parseNat? (b : ByteArray) (s e : Nat) : Option Nat := Id.run do
  if s >= e then return none
  let mut v : Nat := 0
  let mut i := s
  while i < e do
    let c := b[i]!
    if c < 48 || c > 57 then return none
    v := v * 10 + (c - 48).toNat
    i := i + 1
  return some v

/-- Optional sign followed by decimal digits. -/
def parseInt? (b : ByteArray) (t : Nat × Nat) : Option Int :=
  let (s, e) := t
  if s < e && b[s]! == 45 then (parseNat? b (s + 1) e).map fun v => -(Int.ofNat v)
  else if s < e && b[s]! == 43 then (parseNat? b (s + 1) e).map Int.ofNat
  else (parseNat? b s e).map Int.ofNat

/-- `p` or `p/q` with unsigned `q > 0`. -/
def parseFrac? (b : ByteArray) (t : Nat × Nat) : Option Frac := Id.run do
  let (s, e) := t
  let mut k := s
  while k < e && b[k]! != 47 do
    k := k + 1
  if k == e then
    return (parseInt? b t).map fun n => ⟨n, 1⟩
  match parseInt? b (s, k), parseNat? b (k + 1) e with
  | some n, some d => if d == 0 then return none else return some ⟨n, Int.ofNat d⟩
  | _, _ => return none

def tokIs (b : ByteArray) (t : Nat × Nat) (s : String) : Bool :=
  let u := s.toUTF8
  t.2 - t.1 == u.size && (List.range u.size).all fun k => b[t.1 + k]! == u[k]!

def ints? (b : ByteArray) (toks : Array (Nat × Nat)) (first count : Nat) : Option (Array Int) := Id.run do
  let mut out : Array Int := #[]
  for k in [first:first + count] do
    if h : k < toks.size then
      match parseInt? b toks[k] with
      | some v => out := out.push v
      | none => return none
    else return none
  return some out

def parseStep (b : ByteArray) (toks : Array (Nat × Nat)) : Except String TStep := do
  let op := toks[0]!
  if tokIs b op "C" then
    match ints? b toks 1 8 with
    | none => throw "C line"
    | some w =>
      let r := w[5]!
      let x := w[6]!
      let y := w[7]!
      let reason ←
        if r == 0 then pure (Reason.core (x % 4).toNat)
        else if r == 1 then pure (Reason.near x (y % 4).toNat)
        else if r == 2 then pure (Reason.avoid x)
        else if r == 4 then pure (Reason.pair x)
        else if r == 3 then throw "reason 3 is not a production step type"
        else throw "unknown reason"
      return TStep.cut w[0]! w[1]! w[2]! w[3]! w[4]! reason
  else if tokIs b op "E" then
    match ints? b toks 1 1 with
    | none => throw "E line"
    | some w => return TStep.leaf w[0]!
  else if tokIs b op "S" then
    match ints? b toks 1 3 with
    | none => throw "S line"
    | some w => return TStep.split w[0]! w[1]! w[2]!
  else if tokIs b op "H" then
    if toks.size == 1 then return TStep.hleaf else throw "H line"
  else if tokIs b op "G" || tokIs b op "M" then
    throw "G and M lines are not production step types"
  else throw "unknown line"

/-- Parse a whole certificate.  An error carries the 1-based proof step number (0 for the
header). -/
def parseTCert (b : ByteArray) : Except (Nat × String) TCert := do
  let n := b.size
  let mut pos := 0
  let mut L : Option Frac := none
  let mut rho : Option Frac := none
  let mut marks : Array (Frac × Frac) := #[]
  let mut grid : Array (Int × Int) := #[]
  let mut tiles : Option (Array Int) := none
  let mut assigned : Option (Array Int) := none
  let mut rhalf : Array (Int × Int × Int × Int) := #[]
  let mut rbins : Array (Int × Int × Int) := #[]
  let mut inProof := false
  -- header
  while pos < n && !inProof do
    let (toks, next, _) := lineTokens b pos
    pos := next
    if toks.size == 0 then continue
    let key := toks[0]!
    if tokIs b key "L" || tokIs b key "RHO" then
      if h : 1 < toks.size then
        match parseFrac? b toks[1] with
        | some f => if tokIs b key "L" then L := some f else rho := some f
        | none => throw (0, "header fraction")
      else throw (0, "header fraction")
    else if tokIs b key "MARKS" || tokIs b key "GRID" then
      let isMarks := tokIs b key "MARKS"
      let cnt ← (if h : 1 < toks.size then
          match parseInt? b toks[1] with
          | some c => pure c.toNat
          | none => throw (0, "header count")
        else throw (0, "header count") : Except (Nat × String) Nat)
      for _ in [0:cnt] do
        if pos >= n then throw (0, "header ends inside a list")
        let (lt, next, _) := lineTokens b pos
        pos := next
        if lt.size != 2 then throw (0, "list line must have two entries")
        if isMarks then
          match parseFrac? b lt[0]!, parseFrac? b lt[1]! with
          | some x, some y => marks := marks.push (x, y)
          | _, _ => throw (0, "mark line")
        else
          match parseInt? b lt[0]!, parseInt? b lt[1]! with
          | some p, some q => grid := grid.push (p, q)
          | _, _ => throw (0, "grid line")
    else if tokIs b key "TILES" || tokIs b key "ASSIGNED" then
      let cnt ← (if h : 1 < toks.size then
          match parseInt? b toks[1] with
          | some c => if c < 0 then throw (0, "header count") else pure c.toNat
          | none => throw (0, "header count")
        else throw (0, "header count") : Except (Nat × String) Nat)
      let take := min cnt (toks.size - 2)
      match ints? b toks 2 take with
      | some w => if tokIs b key "TILES" then tiles := some w else assigned := some w
      | none => throw (0, "index list")
    else if tokIs b key "RHALF" then
      if toks.size != 5 then throw (0, "RHALF line")
      match ints? b toks 1 4 with
      | some w => rhalf := rhalf.push (w[0]!, w[1]!, w[2]!, w[3]!)
      | none => throw (0, "RHALF line")
    else if tokIs b key "RBINS" then
      if toks.size != 4 then throw (0, "RBINS line")
      match ints? b toks 1 3 with
      | some w => rbins := rbins.push (w[0]!, w[1]!, w[2]!)
      | none => throw (0, "RBINS line")
    else if tokIs b key "PROOF" then
      inProof := true
    else throw (0, "unknown header key")
  if !inProof then throw (0, "no PROOF line")
  -- proof
  let mut steps : Array TStep := #[]
  while pos < n do
    let (toks, next, nonEmpty) := lineTokens b pos
    pos := next
    if toks.size == 0 then
      if nonEmpty then throw (steps.size + 1, "blank proof line")
      continue
    match parseStep b toks with
    | .ok s => steps := steps.push s
    | .error e => throw (steps.size + 1, e)
  match L, rho, tiles, assigned with
  | some vL, some vRho, some vTiles, some vAssigned =>
    return { cert := { L := vL, rho := vRho, marks := marks.toList, grid := grid.toList,
                       tiles := vTiles.toList, assigned := vAssigned.toList, steps := [] },
             rhalf := rhalf.toList, rbins := rbins.toList, steps := steps.toList }
  | _, _, _, _ => throw (0, "missing header key")

end TParse

def countTSteps (steps : List TStep) : Nat × Nat × Nat × Nat × Nat :=
  steps.foldl (fun (c, p, s, e, h) st =>
    match st with
    | .cut _ _ _ _ _ (.pair _) => (c + 1, p + 1, s, e, h)
    | .cut .. => (c + 1, p, s, e, h)
    | .split .. => (c, p, s + 1, e, h)
    | .leaf .. => (c, p, s, e + 1, h)
    | .hleaf => (c, p, s, e, h + 1)) (0, 0, 0, 0, 0)

/-- The tree walk of `Sq26.Tree.runT` as an IO loop that prints the elapsed time every `every`
steps.  It applies the same step functions (`SqCheck.stepCut`, the leaf test, `splitRow`) in the
same order; it exists for timing and is not the function of the soundness theorem. -/
partial def runTIO (env : Env) (leafOk : State → Bool) (every t0 : Nat) :
    Nat → State → List TStep → List Nat → IO (Except (Nat × String) (List TStep × List Nat))
  | done, st, steps, used => do
    if done % every == 0 && done > 0 then
      let t ← IO.monoMsNow
      IO.println s!"PROGRESS steps={done} ms={t - t0}"
      (← IO.getStdout).flush
    match steps with
    | [] => return .error (0, "unexpected end of proof")
    | .cut i a A B C r :: rest =>
      match stepCut env st used i a A B C r with
      | .error e => return .error (rest.length, e)
      | .ok su => runTIO env leafOk every t0 (done + 1) su.1 rest su.2
    | .leaf i :: rest =>
      match idx? i env.ctx.tiles.size with
      | none => return .error (rest.length, "E index")
      | some i =>
        if (st.getD i #[]).all (·.isEmpty) then return .ok (rest, used)
        else return .error (rest.length, "tile not empty at E")
    | .hleaf :: rest =>
      let t ← IO.monoMsNow
      if leafOk st then
        let u ← IO.monoMsNow
        IO.println s!"HLEAF accepted at step {done + 1} ms={u - t0} leaf_ms={u - t}"
        (← IO.getStdout).flush
        return .ok (rest, used)
      else return .error (rest.length, "containment leaf not verified")
    | .split i kind v :: rest =>
      match idx? i env.ctx.tiles.size with
      | none => return .error (rest.length, "split")
      | some i =>
        if !(kind == 0 || kind == 1 || kind == 2) then return .error (rest.length, "split")
        else
          match ← runTIO env leafOk every t0 (done + 1) (st.modify i (splitRow kind v 0)) rest used with
          | .error e => return .error e
          | .ok ru =>
            runTIO env leafOk every t0 (done + 1 + (rest.length - ru.1.length))
              (st.modify i (splitRow kind v 1)) ru.1 ru.2

/-- `treeRun` with the IO walk `runTIO`. -/
def treeRunIO (tc : TCert) (s : Sel) (every : Nat) : IO (Except (Nat × String) Unit) := do
  match mkCtx tc.cert with
  | .error e => return .error (tc.steps.length + 1, e)
  | .ok ctx =>
    match initState tc ctx with
    | none => return .error (tc.steps.length + 1, "RHALF line")
    | some st0 =>
      let t0 ← IO.monoMsNow
      let env : Env := ⟨ctx, mkPairTab ctx.geo.inner⟩
      -- force the pair table before the walk so that the first progress line shows its cost
      let n := (env.pairTab.getD 0 #[]).size
      let t1 ← IO.monoMsNow
      IO.println s!"SETUP bins={n} ms={t1 - t0}"
      (← IO.getStdout).flush
      match ← runTIO env (leafOk ctx.geo ctx.tiles.size s) every t0 0 st0 tc.steps
          (ctx.tiles.toList.foldl addUsed []) with
      | .error e => return .error e
      | .ok res =>
        if res.1.isEmpty then return .ok () else return .error (res.1.length - 1, "trailing lines")

def natArg (s : String) : Option Nat := s.toNat?

def treeMain (args : List String) : IO UInt32 := do
  match args with
  | path :: sw :: fx :: fy :: k :: g :: tB :: tT :: tZ :: tA :: tC :: rest =>
    match natArg sw, natArg fx, natArg fy, natArg k, natArg g, natArg tB, natArg tT, natArg tZ,
        natArg tA, natArg tC with
    | some sw, some fx, some fy, some k, some g, some tB, some tT, some tZ, some tA, some tC =>
      let mu : Rat :=
        match rest with
        | [a, b] => (match a.toInt?, b.toNat? with
            | some x, some y => (x : Rat) / (y : Rat)
            | _, _ => (1 : Rat) / 10000)
        | _ => (1 : Rat) / 10000
      let sel : Sel := { sw := sw == 1, fx := fx == 1, fy := fy == 1,
                         east := k == 1 || k == 3, north := k == 2 || k == 3, group := g,
                         tB := tB, tT := tT, tZ := tZ, tA := tA, tC := tC, mu := mu }
      let t0 ← IO.monoMsNow
      let bytes ← IO.FS.readBinFile path
      match TParse.parseTCert bytes with
      | .error (step, msg) =>
        IO.println s!"REJECT {path} step {step}: {msg} (parse)"
        return 1
      | .ok tc =>
        let total := tc.steps.length
        let (cuts, pairs, splits, leaves, hleaves) := countTSteps tc.steps
        let t1 ← IO.monoMsNow
        IO.println s!"PARSED {path} steps={total} cuts={cuts} pair={pairs} splits={splits} leaves={leaves} hleaves={hleaves} rhalf={tc.rhalf.length} rbins={tc.rbins.length} parse_ms={t1 - t0}"
        (← IO.getStdout).flush
        let every : Nat :=
          match rest with
          | ["--progress", n] => n.toNat?.getD 0
          | _ => 0
        let r ← (if every > 0 then treeRunIO tc sel every else pure (treeRun tc sel))
        let verdict :=
          match r with
          | .ok _ => "ACCEPT"
          | .error (rem, msg) =>
            if rem > total then "REJECT header: " ++ msg
            else "REJECT step " ++ toString (total - rem) ++ ": " ++ msg
        let t2 ← IO.monoMsNow
        IO.println s!"{verdict} {path} sel k={k} g={g} h={sw},{fx},{fy} tiles B={tB} T={tT} Z={tZ} A={tA} C={tC} steps={total} hleaves={hleaves} check_ms={t2 - t1}"
        (← IO.getStdout).flush
        return (match r with | .ok _ => 0 | .error _ => 1)
    | _, _, _, _, _, _, _, _, _, _ =>
      IO.println "sqtree: numeric arguments expected"
      return 2
  | _ =>
    IO.println "usage: sqtree file.cert sw fx fy k g tB tT tZ tA tC [muNum muDen]"
    return 2
