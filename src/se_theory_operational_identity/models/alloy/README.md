# Alloy Models

Executable models for exploring where the Operational Identity audit applies,
using the [Alloy Analyzer](https://alloytools.org/).

The models are run and checked by
[se-formal-model-kit-java](https://github.com/structural-explainability/se-formal-model-kit-java).
This folder holds only models, scenarios, and expected outcomes;
it contains no runner or fetch code.
For a general introduction to Alloy,
see the [SE Alloy guide](https://github.com/structural-explainability/.github/blob/main/docs/en/tools/models/alloy.md).

## Getting Started

From the repository root, with Java 21 or later:

```shell
curl -fsSL -o se-formal-model-kit-java.jar https://github.com/structural-explainability/se-formal-model-kit-java/releases/latest/download/se-formal-model-kit-java.jar
java -jar se-formal-model-kit-java.jar check
```

The jar is git-ignored.

## Models

| File | Purpose |
| ---- | ------- |
| [faithfulness_boundary.als](faithfulness_boundary.als) | Experiment 03: which assumptions the step-level audit needs, for arbitrary and surface treatment relations. |

| Scenario | Model | Expected |
| -------- | ----- | -------- |
| [faithfulness_boundary.toml](scenarios/faithfulness_boundary.toml) | `faithfulness_boundary.als` | Generator checks suffice for equivalences and surfaces; each weakened treatment fails on a stated smallest carrier. |

## Experiment 03: Downstream Applicability

The step-level audit (`OI.THM.EXISTS_LICENSED_STEP_DIVERGENCE`)
rests on `OI.THM.FAITHFUL_GENERATED_IFF_GENERATORS`:
when treatment is an equivalence,
checking every licensed step establishes faithfulness
to the generated identity relation.

Two kinds of treatment relation are kept apart.

| Treatment relation | Example | Equivalence? |
| ------------------ | ------- | ------------ |
| Surface-induced | the kernel of a mechanism, such as equality of identifiers | always |
| Arbitrary | a similarity threshold in entity matching | not necessarily |

The experiment investigates applicability boundaries for arbitrary relations.
It does not challenge any Lean theorem.

Results (expected outcomes predicted before the first run; all observed as predicted):

| Treatment | Does passing every step give faithfulness? |
| --------- | ------------------------------------------ |
| Equivalence | yes, no counterexample on up to 5 records |
| Surface-induced | yes, and surface treatment is always an equivalence |
| Without transitivity | fails on 3 records, not fewer |
| Without symmetry | fails on 2 records, not fewer |
| Without reflexivity | fails on 1 record |

Under a similarity threshold, every step can pass while the generated relation fails,
so no single step is to blame and the audit cannot localize the divergence.

### The Converse, Proved in Lean

The experiment motivated a new theorem.
`OI.THM.EQUIVALENCE_OF_GENERATORS_SUFFICE` states that
if checking the generating pairs suffices for faithfulness
to every generated relation,
the treatment relation is an equivalence.
The proof takes the treatment relation itself as the generators:
every pair of it passes, so the relation it generates is contained in it,
which makes it reflexive, symmetric, and transitive.
`OI.THM.GENERATORS_SUFFICE_IFF_EQUIVALENCE` combines both directions:
generator-level checking is universally sufficient exactly for equivalences.

Alloy cannot check the converse itself,
because "for every generating relation" in a hypothesis is higher-order.
The model checks the step used in the proof,
and the weakened variants show constructively why each property is needed.
`SETest/OperationalIdentity/Tolerance.lean` gives the similarity-threshold case in Lean.

## Limitations

- Results hold for the stated carrier sizes; they are bounded evidence, not proof.
  Lean remains authoritative.
- The model writes generated identity directly as the reflexive, symmetric,
  transitive closure; it does not open the Persistence models.
  A misreading of the Lean definitions shared by this model
  and the Persistence models would not appear as a disagreement.
