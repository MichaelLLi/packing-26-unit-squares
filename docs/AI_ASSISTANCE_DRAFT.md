# Draft of the AI-assistance statement (for the owner to edit)

Drafted by the coordinating agent on 26 November 2026. The tracker asks for this statement in the submitter's own words, so every sentence is the owner's to change. Square brackets mark what must be confirmed at the time of filing.

## Statement

This work was carried out by AI agents under my direction. I chose the problem, set the goals and the priorities, supplied the computing resources, and made the decisions on scope and release.

The agents were Claude models from Anthropic, running in Claude Code: Claude Fable 5.2 as coordinator and for most tasks, and Claude Opus 5.5 for some production tasks. They devised the proof strategy, wrote the search engine, the checkers, the specifications, the proofs and the Lean formalisation, ran the computations, and reviewed one another's work. The second checker was written by a separate agent from the written specification alone, without reading the first checker's source.

[A model of another family, GPT Astra 6.2 from OpenAI, reviewed the work on 26 November 2026 at my request, before this filing. With programs of its own it confirmed the upper bound, the mark property, the count and cover of the cases, the verdicts of the test certificates, and the lemma's inequalities on all recorded leaves; it re-derived the lemma and found no mathematical error. It did not replay the production certificates or build Lean, and it found defects in the release, which were then corrected. Its report is `REVIEW_ASTRA.md`, and the response to each finding is `docs/REVIEW_ASTRA_RESPONSE.md`.]

I have not checked the proofs by hand, and no human expert has reviewed them. [The Lean formalisation covers every mathematical step; at the time of filing, N of 13,704 exclusion facts and M of 51 tree facts were compiled, and the rest were in production.]

## Notes for the owner

- The first paragraph describes your role as I observed it in this project: the choice of n = 26, the instruction to attack the lower and the upper side, the decisions on the cluster and on review and release. Change it if it understates or overstates what you did.
- The model names are the ones this session reports. Confirm them before filing.
- The bracketed review sentence should stay out unless the review has taken place, and should then say what the reviewer examined and what it found, including anything it did not confirm.
