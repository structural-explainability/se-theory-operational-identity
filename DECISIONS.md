<!-- markdownlint-disable MD024 -->

# Research Decisions

This document records durable decisions for this theory:
design rationale, methodological choices, proof boundaries,
and standing rules for describing results.

Unresolved scientific questions and potential weaknesses
are recorded in [DOUBTS.md](./DOUBTS.md).

---

## Standing Rules

Standing rules are continuing safeguards against misinterpretation
or overclaiming.
They are addressed by documentation practice rather than by additional proofs.

### SR-001. Relative Judgments

#### Research criterion

Scientific Adequacy

#### Context

A reader might read a faithfulness verdict as absolute.

#### Basis

Judgments are relative to the supplied declaration, the examined domain, and the identified implementation behavior.

#### Rules

1. State the declaration, domain, and implementation surface with every verdict.

### SR-002. Equal Behavior Is Not Referent Identity

#### Research criterion

Scientific Adequacy

#### Context

A reader might infer referent identity from equal implementation behavior.

#### Basis

Inference of referent identity from equal implementation behavior is outside the theory's scope.

#### Rules

1. Do not present equal treatment as establishing referent identity.

### SR-003. Indeterminate Verdicts

#### Research criterion

Scientific Adequacy

#### Context

A reader might fold an indeterminate result into pass or fail.

#### Basis

`audit_eq_indeterminate_iff` characterizes the indeterminate outcome, which records insufficient evidence to decide.

#### Rules

1. Do not report an indeterminate verdict as pass or fail.

<!-- markdownlint-enable MD024 -->
