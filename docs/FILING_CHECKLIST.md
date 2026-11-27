# Filing checklist for the claim on s(26)

Written by the coordinating agent on 26 November 2026. Steps marked "owner" can only be done by the owner. Nothing in this file has been done unless it says so.

## What was done on 26 November

The owner chose to file before all tree facts were compiled. The repository was pushed to `https://github.com/MichaelLLi/packing-26-unit-squares` at commit `62c2534d67872d16757482f12a92a4a87c42ed75` with the tag `claim-2026-11-26`, and the owner opened the issue [jlevy/squares#1114](https://github.com/jlevy/squares/issues/1114) with the text in `docs/ISSUE_FINAL.md`. At filing, 42 of 51 tree facts and 3,514 of 13,704 exclusion facts were compiled, with none failed; the issue names the nine cases of the side argument whose facts were still compiling. The sections below are the plan as written before the filing; steps 1 to 8 are done, with condition 1 not met at the time, and step 9 is open.

## What establishes precedence at the tracker

The tracker's import runbook (`packing/campaign/result-import.md`, read on 26 November) states that the order of reports is "the time each claim reached this repository: the issue, comment or pull request that made it". Thus the time stamp of the issue fixes the date of the claim. The same runbook treats later evidence about a registered claim as an update of that claim, not as a new claim, so the Lean completion can follow as a comment with a new pinned commit.

## Conditions before filing

1. All 51 tree facts are compiled, and `lean/Final/S26.lean` compiles with no tree case left as a hypothesis and no open case. (At 18:07: 41 of 51.)
2. No Lean fact has failed and no certificate hash has differed. (True at 17:52 for 3,497 exclusion facts and at 18:07 for the tree facts.)
3. The repository is refreshed from the workspace, the Lean copy builds, the tests pass, and the working tree is clean.

If condition 1 is not met by about midnight and nothing has failed, the claim can still be filed with the exact list of tree facts that remain; if a fact has failed, do not file until the failure is understood.

## Steps

1. Coordinator: final refresh, `python scripts/refresh_from_workspace.py D:\square_packing\sq26`; copy `ISSUE_FINAL.md` and this file into `docs/`; fill the Lean counts.
2. Coordinator: checks, each with its output kept: `python tests/private_strings.py` (must be zero in the tree and in the history), `python data/recount.py`, `python tests/negative_control.py`, the comparison of every Lean file with the workspace, and an incremental build of the Lean copy in `D:\square_packing\lean_release_build` with the packages in place (never in a folder without them).
3. Coordinator: commit, then tag the commit, for example `claim-2026-11-26`.
4. Decided by the owner on 26 November: the licence is MIT for everything; the AI-assistance statement is the text in `docs/AI_ASSISTANCE.md`; the outside reviewer's report and programs (`REVIEW_ASTRA.md`, `review_astra/`) are published with the repository; the repository is named `packing-26-unit-squares`.
5. Owner: create an empty public repository on GitHub, with no README, no licence and no .gitignore, so that the first push is the history as it stands.
6. Push. Either the owner runs the two commands below, or tells the coordinator to run them. The second command pushes the tag.

   ```powershell
   git -C D:\square_packing\sq26_repo remote add origin https://github.com/OWNER/packing-26-unit-squares.git
   ```

   ```powershell
   git -C D:\square_packing\sq26_repo push -u origin master --tags
   ```

7. Coordinator or owner: read the full commit id with the command below and put it, with the repository address, into the issue text.

   ```powershell
   git -C D:\square_packing\sq26_repo rev-parse HEAD
   ```

8. Owner: open the issue from `https://github.com/jlevy/squares/issues/new?template=result-registration.md` and paste the title and the body from `docs/ISSUE_FINAL.md`. The time stamp of this issue is the date of the claim.
9. Afterwards, coordinator: when the remaining Lean facts are compiled, refresh, rebuild, commit and tag again; owner: post the new commit id as a comment on the issue.

## What the tracker will do with it

According to the runbook, the maintainers pin the source at the commit, list every claim the release makes, price the validation, retain the source in a packet, register each claim as reported, replay the certificate with the source's own checker after reading it, run their own mathematical review with code of their own, and answer on the issue. They require two mutated certificates refused by every checker that accepted the original, held in a test (`tests/negative_control.py`), and a record of what each checker's author read (`docs/INDEPENDENCE.md`). Bulk data above a few megabytes goes to a hosted data release that they decide on; the repository therefore ships no certificate bytes beyond the test set.

## Not needed for filing

A witness file for the packing: the tracker already verifies Friedman's packing exactly. A paper: the runbook asks for one for a result of this significance, but after registration; a first draft is being written in `D:\square_packing\paper`.
