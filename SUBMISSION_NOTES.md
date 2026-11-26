# Submission notes for the square-packing tracker (jlevy/squares)

These notes record what the public tracker at https://github.com/jlevy/squares asks of a submitted result, what it currently holds for n = 26, and what this repository still lacks before a filing. They were compiled on 2026-11-26 from read-only page views. Everything below is a summary in my own words unless it is in quotation marks.

## 1. Pages read

The following pages were read.

- README: https://raw.githubusercontent.com/jlevy/squares/main/README.md
- Result import process: https://raw.githubusercontent.com/jlevy/squares/main/packing/campaign/result-import.md
- Issue template folder: https://github.com/jlevy/squares/tree/main/.github/ISSUE_TEMPLATE
- Issue template: https://raw.githubusercontent.com/jlevy/squares/main/.github/ISSUE_TEMPLATE/result-registration.md
- Guides folder: https://github.com/jlevy/squares/tree/main/docs/project/guides
- Verification tooling guide: https://raw.githubusercontent.com/jlevy/squares/main/docs/project/guides/verification-tooling.md
- Assurance ladders: https://raw.githubusercontent.com/jlevy/squares/main/epistemics.md
- Attribution policy: https://raw.githubusercontent.com/jlevy/squares/main/attribution.md
- Witness/v2 schema: https://raw.githubusercontent.com/jlevy/squares/main/packing/witnesses/witness.schema.yaml
- Case page for n = 26: https://raw.githubusercontent.com/jlevy/squares/main/packing/frontier/n-026.md
- Issue #446 (seven fine-net lower bounds, including n = 26): https://github.com/jlevy/squares/issues/446
- Issue #1055 (raised lower bound for n = 20): https://github.com/jlevy/squares/issues/1055
- Issue search for fine-net lower bounds: https://github.com/jlevy/squares/issues?q=is%3Aissue+fine-net+lower+bound

There is no CONTRIBUTING.md (the raw URL returns 404). The guides folder holds five files (an n = 17 optimality explainer, a regularization process, site deployment, a three-lane research method, and verification tooling); only the verification tooling guide bears on submission. The issue template folder holds a single template, result-registration.md.

## 2. What a lower-bound claim must contain

A submission starts as an issue opened from the result-registration template; the tracker's agents then import, replay, review and tabulate it. The import process asks that the source be the author's own publication pinned to a full commit ID, or to a DOI with file checksums. Each bound must be stated in checkable form, here `s(26) >= v`, with v a fraction or terminating decimal. The claim needs a scope (which n it covers), a certificate, and a priced validation: which checkers a complete replay needs, what it costs, and whether anything can be decided without the source's code. Every claim the release makes is imported, including ones the issue does not mention, and each becomes its own entry.

The verification tooling guide adds four preconditions before an imported lower bound is promoted. The first is identity: pinned source, immutable certificate bytes, explicit n and side, the measure or certificate format, and the exact checker revision. The second is premises: nonnegative mass or charge, correct budget, a valid cover of the angle range, containment conventions, and any rescaling argument. The third is complete scope: every required angle, row or root decided, with no missing, duplicated, capped or failed branch. The fourth is accurate labelling that keeps a source replay, a premise audit, a complete first-party run and a second complete method apart. Partial sweeps, samples and passing CI never establish the theorem.

The maintainers also require negative controls. Two mutated certificates must be refused by every checker that accepted the original, and a test must hold them. Each deciding program is labelled `same-implementation`, `shared-components` (with the shared parts named) or `independent-implementation`, and an independent implementation carries a record of what its authors read, whether it was clean-room, and who wrote it. Every proof also receives a mathematical review by a separate agent.

## 3. What an exact-value (optimality) claim must contain

An exact value `s(n) = v` needs a verified lower bound and a matching verified upper bound. The README states that a feasible witness proves only an upper bound. The assurance ladder gives the equality the weaker rung of its two halves on both the verification (V) and confirmation (C) axes; when the upper half is an exactly replayed packing, the equality takes the confirmation level of its lower half. A conditional proof takes the weakest support along every chain of premises, and a hand proof of a premise is read by reviewers, not run, so it discharges nothing mechanically. The irrational value is written as a closed form using `sqrt`, for example `s(26) = (7 + 3 sqrt(2))/2`.

For n = 26 the upper half is already held: the tracker verifies Friedman's packing exactly over Q(sqrt 2). An optimality filing would therefore need a lower-bound certificate that reaches exactly (7 + 3 sqrt 2)/2, which means its checker must handle the boundary case (the certified bound must equal, not exceed, an irrational side) with exact arithmetic in Q(sqrt 2) or a rigorous argument for the limit. The import process notes that a confirmed result at significance S5, or at S4 when the proof cannot be followed from its source alone, warrants a paper explaining the proof and its review. Settling a central open case would plausibly be scored S5.

The ladder levels matter for how the result will be displayed. V3 means a machine certificate that replays; V4 adds two adversarial AI reviews by distinct reviewers and a human oversight record; V5 needs a proof-assistant check and an expert formalization review. C3 needs one complete confirming replay of every load-bearing part; a sample sets no rung.

## 4. Formats, paths and replay steps

Packings are exchanged in the Witness/v2 format, a JSON Schema document stored under `packing/witnesses/`. Required fields are `id` (pattern `W-...`), `n`, `side`, `square_size` (always "1"), `representation` (`corners`, `center-angle` or `center-basis`), `scalar` (kind `decimal`, `rational`, `algebraic-number-field` or `interval-enclosure`), `coordinates` (origin `lower-left` or `container-center`, axes `x-right-y-up`, angle unit), `squares`, and `claim` (coordinate provenance, method such as `exact-algebraic`, and limitations). An algebraic-field witness must give the minimal polynomial and an isolating interval. A free-form `certificate` field is allowed. The README lists the commands `packing-witness inspect`, `check` and `verify`, run from `packing/` under `uv`.

Lower-bound certificates have no single mandated format. The tooling guide names native readers for weighted point and threshold certificates, parent-core (angle-net) certificates, rectangle-density certificates (the standard Tokoharu format uses 201 directions) and mixed covers, with commands such as `devtools.decide_certificate`, `devtools.verify_rectangle_density` and source-specific audit tools. A new certificate type, such as ours, will be replayed with the submitter's own checker, which the maintainers read before running, register in `packing/frontier/verifiers.yaml` with its digest, and retain.

On the tracker side, an imported source becomes a packet under `packing/resources/web/<author>-<subject>-<date>/` with a README recording the pin, licence, attribution and AI-assistance statements, and a digest manifest. Files above a few megabytes stay out of Git and go to a hosted data release with a manifest in `packing/hosted/`. Per-case claims live in `packing/frontier/n-NNN.md`, results in the register (`packing/frontier/RESULTS.md` and `frontier/results.yaml`). Structured values must live in YAML or frontmatter rather than prose. These tracker files are written by the maintainers, not by the submitter.

The issue template asks for eight sections: the credit name (with optional affiliation or link); the claim and what the record currently holds; the certificate, where it lives, and the revision to pin; each checker that accepted it, its arithmetic, the counts it reports, the command to rerun it and its cost; what the checkers share (author, point test, symmetry reduction, code); what has not been checked or formalized; lineage and credit; and AI assistance in the submitter's own words. The attribution policy credits people by name, never AI agents, and records declared AI assistance in the source's own terms.

## 5. What n-026.md currently states

The case page marks s(26) as open. The best known upper bound is (7 + 3 sqrt 2)/2, about 5.62132, from Friedman (1997), verified exactly over Q(sqrt 2) in `cases/gobel_offcentre`. The best known lower bound is 1111/200 = 5.555, from Hosono's fine-net certificate, registered as T-233 on 4 November 2026; the tracker's replay decided all 2,073 directions of the declared net but shares components with Hosono's checker, so it is not an independent method. Earlier verified bounds were 1109/200, 2213/400, 553/100 and 1377/250. The stated gap is about 0.0663.

The page adds several relevant notes. The retained witness is not rigid (five squares can move). Nagamochi's general closed form now has an incomplete published proof, and Green's historical bound has no recovered proof. A method-distinct coverage implementation for rectangle-density certificates is listed as something that would add confidence. Hosono's materials state that parts of the work used AI assistance under human direction.

Measured against this page, our claims 1113/200 = 5.565, 279/50 = 5.58 and 28/5 = 5.6 would each raise the recorded lower bound, and the exact claim would close the case.

## 6. How the example filings were structured and verified

Issue #446 filed seven fine-net lower bounds (n = 19, 20, 26, 27, 28, 29, 31) from a pinned commit of the submitter's public repository. Each case was a bundle with `candidate.json` (a nonnegative rectangle measure with total mass below n and a declared direction net), a checker receipt, a negative control, the verifier source, and an `ASSET.json` giving the archive name, its SHA-256 and the unpack and check commands; bulk data sat in a tagged release. The maintainers ran a complete census of all directions with a re-implementation that shares the checker crate, matched node counts and certified bounds against the submitter's logs, ran their own mutated-certificate controls (masses scaled by 99/100 at every direction, plus a near-threshold mutant), and commissioned separate AI reviews. The n = 26 bound was adopted at V3/C3 as T-233 and the case page updated; reaching V4/C4 still needs a second distinct review and a human oversight record.

Issue #1055 claimed s(20) > 99/20 from a pinned folder of the submitter's repository. It gave the replay commands (a full run and a replay-only mode on a certificate JSON), the cost (about two minutes on two cores), a replay log with a verdict hash and case counts, an account of which components were independent of a third-party exclusion code, an explicit list of what was not done, and a statement of which AI systems helped under the author's direction. The maintainers checked the pinned source against its manifest, then ran independent rechecks of the retained packet, including rejection of two corrupted inputs, and listed what still needed review. The issue remains open with the case page unchanged while geometric coverage and general-path exclusions are reviewed. This shows that a complete replay alone does not move the case page; the coverage argument itself is reviewed.

## 7. Checklist of what this repository still lacks

Judged against the planned layout, the following items are missing or need attention before a filing.

- A Witness/v2 file for the best known packing. `search/` holds coordinates, but the tracker expects a Witness/v2 JSON with exact Q(sqrt 2) coordinates (minimal polynomial and isolating interval). Since the upper bound is already verified there, this is needed only if we cite our own packing.
- A pinned, public release. The tracker pins a full commit ID or a DOI with file checksums; the repository needs a public host, a tagged release, and ideally a DOI.
- Retrievable certificates. The import process requires immutable certificate bytes, and #446 shipped archives with SHA-256 in an asset manifest. Our records hold only hashes and regeneration scripts; we should either publish the certificates as a hosted data release with a manifest, or state clearly that the certificate is regenerated deterministically and give the cost, so maintainers can price the replay.
- A single replay command per claim, with its cost. `scripts/reproduce_board.sh` and `.ps1` work per board; the template asks for one command, its arithmetic, the counts it reports, and the run time and hardware. A top-level driver that replays one full claim and prints a verdict and the counts would match this.
- Negative controls. The tracker requires two mutated certificates refused by every accepting checker, held in a test. Controls exist (`exclusion/xcheck.py` with 60 corrupted certificates; `independent_check/controls_neg.py` with 225 mutants, both reported in the RESULTS files), but no test in this repository yet holds two mutated certificates and runs both checkers on them in one command.
- An independence record. For `independent_check/`, we need a statement of what its authors read, whether it was clean-room, what it shares with `exclusion/` (exact arithmetic library, geometry predicates, leaf specification, case enumeration), and which AI family wrote each checker, since authoring diversity is reported.
- A premise checklist in the tracker's terms. `docs/SPEC.md` and `docs/LEAF_SPEC.md` should state explicitly the side and n, containment conventions, the angle or pose cover and why it is complete, symmetry reductions, and any rescaling or monotonicity step, matching the four preconditions of the tooling guide.
- Machine-readable claim metadata. The tracker keeps structured values in YAML or frontmatter; a small `claims.yaml` with each bound in the form `s(26) >= v`, scope, status, checker revisions and record digests would make import straightforward.
- A clear separation of strict and non-strict statements. Our claims are strict (`>`), the tracker records `>=`; the README should say which is proved.
- The exact-value claim. For s(26) = (7 + 3 sqrt 2)/2 the lower half must reach the irrational side exactly. The README should state how the endgame handles the boundary (exact Q(sqrt 2) arithmetic or a limit argument), and `lemma/` and `endgame/` must be complete before this is filed; the hand proof in `docs/LEMMA.md` will be reviewed, not run, so it caps the assurance level unless mechanized.
- A licence. The tracker's packet README records the licence, and our "Before publishing" section still has a placeholder. A LICENSE file is needed.
- Credit and AI-assistance text for the template. The credit name, affiliation, lineage (prior bounds and methods we build on, including the fine-net and rectangle-density work), and an AI-assistance statement in our own words should be drafted to paste into the eight template sections.
- A list of what is not done. The template has a "Not done" section; `STATUS.md` should give a plain list (independent recheck of 28/5 running, optimality in progress, no formalization).
- A paper or explanatory note for the exact value. If the optimality claim is confirmed it will likely be scored S5, which the import process says warrants a paper explaining the proof and its review.

No frontier file update is needed from our side: `packing/frontier/n-026.md` and the result register are edited by the tracker's maintainers after import.
