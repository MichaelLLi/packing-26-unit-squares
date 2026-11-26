/-
sqcheck -- command line front end: reads a certificate file, parses it into `SqCheck.Cert`
and calls the pure checkers.  All decisions are made in `SqCheck.Ref` / `SqCheck.Fast`.

Usage: sqcheck [--ref | --fast | --both] [--noseed] file.cert [...]
  --fast  (default) cached checker `SqCheck.checkCertFast`
  --ref   reference checker `SqCheck.checkCert`
  --both  run both and report a disagreement
  --noseed  do not apply the extra header rule `rho + 2^-22 <= 1/2` of checker.py
Exit code 0 only if every file is accepted.
-/
import SqCheck

open SqCheck

namespace Parse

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

def parseStep (b : ByteArray) (toks : Array (Nat × Nat)) : Except String Step := do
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
      return Step.cut w[0]! w[1]! w[2]! w[3]! w[4]! reason
  else if tokIs b op "E" then
    match ints? b toks 1 1 with
    | none => throw "E line"
    | some w => return Step.leaf w[0]!
  else if tokIs b op "S" then
    match ints? b toks 1 3 with
    | none => throw "S line"
    | some w => return Step.split w[0]! w[1]! w[2]!
  else if tokIs b op "G" || tokIs b op "M" then
    throw "G and M lines are not production step types"
  else throw "unknown line"

/-- Parse a whole certificate.  An error carries the 1-based proof step number (0 for the header). -/
def parseCert (b : ByteArray) : Except (Nat × String) Cert := do
  let n := b.size
  let mut pos := 0
  let mut L : Option Frac := none
  let mut rho : Option Frac := none
  let mut marks : Array (Frac × Frac) := #[]
  let mut grid : Array (Int × Int) := #[]
  let mut tiles : Option (Array Int) := none
  let mut assigned : Option (Array Int) := none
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
    else if tokIs b key "PROOF" then
      inProof := true
    else throw (0, "unknown header key")
  if !inProof then throw (0, "no PROOF line")
  -- proof
  let mut steps : Array Step := #[]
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
    return { L := vL, rho := vRho, marks := marks.toList, grid := grid.toList,
             tiles := vTiles.toList, assigned := vAssigned.toList, steps := steps.toList }
  | _, _, _, _ => throw (0, "missing header key")

end Parse

def joinNat (l : List Nat) : String := ",".intercalate (l.map toString)
def joinInt (l : List Int) : String := ",".intercalate (l.map toString)

def countSteps (steps : List Step) : Nat × Nat × Nat × Nat :=
  steps.foldl (fun (c, p, s, e) st =>
    match st with
    | .cut _ _ _ _ _ (.pair _) => (c + 1, p + 1, s, e)
    | .cut .. => (c + 1, p, s, e)
    | .split .. => (c, p, s + 1, e)
    | .leaf .. => (c, p, s, e + 1)) (0, 0, 0, 0)

def verdictString (total : Nat) (r : Except (Nat × String) (List Nat)) : String :=
  match r with
  | .ok used => "ACCEPT used=" ++ joinNat (used.toArray.qsort (· < ·)).toList
  | .error (rem, msg) =>
    if rem > total then "REJECT header: " ++ msg
    else "REJECT step " ++ toString (total - rem) ++ ": " ++ msg

def processFile (mode : String) (seed : Bool) (path : String) : IO Bool := do
  let t0 ← IO.monoMsNow
  let bytes ← IO.FS.readBinFile path
  match Parse.parseCert bytes with
  | .error (step, msg) =>
    IO.println s!"REJECT {path} step {step}: {msg} (parse)"
    return false
  | .ok cert =>
    let total := cert.steps.length
    let (cuts, pairs, splits, leaves) := countSteps cert.steps
    let t1 ← IO.monoMsNow
    if seed && !(seedRuleOk cert.rho) then
      IO.println s!"REJECT {path} header: seed rule rho + 2^-22 <= 1/2 (checker.py compatibility)"
      return false
    let mut out := ""
    let mut ok := false
    let mut tRef := 0
    let mut tFast := 0
    if mode == "ref" || mode == "both" then
      let a ← IO.monoMsNow
      let r := checkCert cert
      let s := verdictString total r
      let z ← IO.monoMsNow
      tRef := z - a
      out := s
      ok := match r with | .ok _ => true | .error _ => false
    if mode == "fast" || mode == "both" then
      let a ← IO.monoMsNow
      let r := checkCertFast cert
      let s := verdictString total r
      let z ← IO.monoMsNow
      tFast := z - a
      if mode == "both" && s != out then
        IO.println s!"DISAGREE {path} ref: {out} | fast: {s}"
        return false
      out := s
      ok := match r with | .ok _ => true | .error _ => false
    let head := if ok then "ACCEPT" else "REJECT"
    let rest := (out.drop 7)
    let times := s!"parse_ms={t1 - t0}" ++ (if mode != "fast" then s!" ref_ms={tRef}" else "")
      ++ (if mode != "ref" then s!" fast_ms={tFast}" else "")
    if ok then
      IO.println s!"{head} {path} steps={total} cuts={cuts} pair={pairs} leaves={leaves} splits={splits} tiles={joinInt cert.tiles} {rest} {times}"
    else
      IO.println s!"{head} {path} {rest} [steps={total}] {times}"
    return ok

def sqMain (args : List String) : IO UInt32 := do
  let mut mode := "fast"
  let mut seed := true
  let mut files : List String := []
  for a in args do
    if a == "--ref" then mode := "ref"
    else if a == "--fast" then mode := "fast"
    else if a == "--both" then mode := "both"
    else if a == "--noseed" then seed := false
    else files := files ++ [a]
  if files.isEmpty then
    IO.println "usage: sqcheck [--ref | --fast | --both] [--noseed] file.cert [...]"
    return 2
  let mut bad := 0
  for f in files do
    let ok ← processFile mode seed f
    if !ok then bad := bad + 1
    (← IO.getStdout).flush
  return (if bad == 0 then 0 else 1)
