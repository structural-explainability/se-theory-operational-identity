# Refinery Models

Partial models for exploring the formal theory of operational identity
using [Refinery](https://refinery.tools/).

The models are run and checked by
[se-formal-model-kit-java](https://github.com/structural-explainability/se-formal-model-kit-java).
This folder holds only problems, scenarios, and expected outcomes;
it contains no runner or fetch code.

## Purpose

The Lean audit (`OI.DEF.AUDIT`) and the Alloy experiment take the surface's
treatment relation as fully given.
In practice an auditor may not have observed every mechanism value,
and a proposed transformation may add records whose values are not yet assigned.
Refinery states both as partial models: an unknown value is `?val(r, v)`,
and generation searches the completions.

## Getting Started

From the repository root, with Java 25 or later (the Alloy model needs only Java 21):

```shell
curl -fsSL -o se-formal-model-kit-java.jar https://github.com/structural-explainability/se-formal-model-kit-java/releases/latest/download/se-formal-model-kit-java.jar
java -jar se-formal-model-kit-java.jar check
```

`check` runs these scenarios and the Alloy scenarios.
Refinery support requires se-formal-model-kit-java 0.2.0 or later.

## Files

| File | Purpose |
| ---- | ------- |
| [audit.refinery](audit.refinery) | Shared module: licensed steps, the declared (generated) relation, a one-mechanism surface, treatment, and divergence. |
| [partial_surface.problem](partial_surface.problem) | Retrospective: steps r1 -> r2 -> r3; r1 has value A, r3 has value B, r2 unobserved. |
| [planned_record.problem](planned_record.problem) | Prospective: a proposed record n between r1 and r3, both valued A; n's value not yet assigned. |

## Interpretation

| Class or relation | Meaning |
| ----------------- | ------- |
| `Record` | A record in the audited domain. |
| `Value`, `val` | Mechanism values; `val` is a total function, so a surface with one mechanism. |
| `step` | Licensed steps: the generating pairs of the declared relation. |
| `declared` | The declared relation: reflexive, symmetric, transitive closure of `step` (generated identity). |
| `treated` | Same treatment: equal mechanism values (`OI.DEF.SAME_TREATMENT`). |
| `diverges` | A divergence witness (`OI.DEF.DIVERGENCE_WITNESS`). |
| `stepDiverges` | A licensed step whose endpoints are treated differently. |

A task asks for a faithful completion by adding the error predicate
`divergence(r, s) <-> diverges(r, s)`, and for a completion with no divergent step
by adding `stepDivergence(r, s) <-> stepDiverges(r, s)`.

## Experiment 04: Audits on Partial and Proposed Surfaces

Expected outcomes were written into the scenario files before the first run;
every task was observed as predicted.
(Experiment 03 is the Alloy experiment; see `../alloy/README.md`.)

**Retrospective, one value unobserved** (`partial_surface`).

| Question | Result |
| -------- | ------ |
| r1~r3 declared, treated, divergent | `true`, `false`, `true`: decided by propagation |
| Each step divergent | `unknown` after propagation |
| A faithful completion | `unsatisfiable`: the audit fails whatever r2's value |
| A completion with no divergent step | `unsatisfiable`: some licensed step always diverges (`OI.THM.EXISTS_LICENSED_STEP_DIVERGENCE`) |
| r2 valued as r1 | r2 -> r3 diverges, r1 -> r2 does not |
| r2 valued as r3 | r1 -> r2 diverges, r2 -> r3 does not |

The localization theorem holds in every completion, but its witness differs between completions.
So partial evidence can decide that the audit fails, and that in each completion some licensed step diverges,
without deciding which step.
On this carrier exactly one step diverges in each completion; with more values or records,
a completion can have several diverging steps.

These observations are now stated and proved in Lean (`SE.OperationalIdentity.Localization`):
`failureEstablished_iff_witnessPerCompletion` (a witness in each completion),
`exists_failureEstablished_not_located` (this carrier, values `Bool`: established, not located),
and, for unrestricted completions, `failureEstablished_completes_iff` and
`uniformWitness_completes_iff` (located exactly when some step has both endpoints observed
with differing values). The task values above were predicted before the Lean results existed;
they are corroborated by them, not derived from them.

**Prospective, a proposed record** (`planned_record`).
Exactly one faithful realization exists: n takes the value A.
With value B, no realization is faithful.
These are the same judgments (`OI.DEF.FAITHFUL` over generated identity,
checked on generators by `OI.THM.FAITHFUL_GENERATED_IFF_GENERATORS`),
applied to values not yet assigned instead of values not yet observed.
They transfer unchanged.

## Limitations

- Closed carriers of three records and two values; results are the generator's report
  for these carriers, not proofs. Lean remains authoritative.
- One mechanism only. Surfaces with several mechanisms (`OI.DEF.JOINT`) are not modeled.
- Generated identity is written as a closure here and does not import the Persistence models.
  A misreading shared with them would not appear as a disagreement.
- The proposed record is assumed to exist; existence is not left open here
  (see the Persistence Refinery models for an open carrier).

## Open Questions

For review; nothing here changes a Lean definition.

1. **Verdicts on partial evidence.** `OI.TYPE.VERDICT` has `pass`, `fail`, and
   `indeterminate`, where `indeterminate` means the audit's assumptions are not established.
   It has no verdict for "assumptions established, fail decided, failing step undetermined",
   which the retrospective scenario exhibits.
   Whether audits need that distinction (for example to say what further observation
   would locate the failure) is a scientific question the theory does not address.
   The judgments themselves are now distinguished in Lean (`FailureEstablished` versus
   `FailureLocated`); `Verdict` is unchanged, and whether it should carry the distinction
   remains open.
2. **Uniform witnesses: defined and characterized.** `UniformWitness` and
   `FailureLocated` state the `∃ step ∀ completion` form; for unrestricted completions
   `uniformWitness_completes_iff` gives the exact observational condition, and
   `failureLocated_of_observed_path` shows that observing every record of a licensed path
   with differing observed endpoints locates the failure. Which sets of additional
   observations guarantee location, and adaptive strategies, are left to the research plan (R4).
