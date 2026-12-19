/-
Copyright (c) 2026 Denise M. Case. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Denise M. Case
-/
module -- shake: keep-all

import SE.OperationalIdentity

/-!
# Example: A Nontransitive Treatment Passes Every Step and Fails Overall

SETest.OperationalIdentity.Tolerance

Three records, with licensed steps `0 → 1` and `1 → 2`. A similarity threshold
treats records as the same when their indices differ by at most one. Each step
passes its check, yet the generated relation identifies `0` and `2`, which the
threshold separates.

The threshold is reflexive and symmetric but not transitive, so it is not the
treatment relation of any surface. The example marks where
`faithful_generated_iff_generators` stops applying, and shows that
`equivalence_of_generators_suffice` cannot be weakened to drop transitivity.
-/

namespace SETest.OperationalIdentity.Tolerance

open SE.Persistence SE.OperationalIdentity

/-- Licensed steps: `0` continues as `1`, and `1` continues as `2`. -/
def steps (x y : Fin 3) : Prop := (x = 0 ∧ y = 1) ∨ (x = 1 ∧ y = 2)

/-- A similarity threshold: indices differ by at most one. -/
def nearby (x y : Fin 3) : Prop := x.val ≤ y.val + 1 ∧ y.val ≤ x.val + 1

/-- Every licensed step passes its individual check. -/
theorem steps_pass : ∀ x y, steps x y → nearby x y := by
  unfold steps nearby
  decide

/-- The generated relation fails: `0` and `2` are generated-identical but not nearby. -/
theorem not_faithful : ¬ Faithful (Generated steps) nearby := by
  intro h
  have h02 := h 0 2
    (Generated.trans (Generated.rel (Or.inl ⟨rfl, rfl⟩)) (Generated.rel (Or.inr ⟨rfl, rfl⟩)))
  revert h02
  unfold nearby
  decide

/-- So the threshold is not an equivalence. -/
theorem nearby_not_equivalence : ¬ Equivalence nearby := fun hO =>
  not_faithful ((faithful_generated_iff_generators hO).2 steps_pass)

/-- And generator-level checking is not sufficient for it. -/
theorem generators_not_sufficient :
    ¬ ∀ P : Fin 3 → Fin 3 → Prop, (∀ x y, P x y → nearby x y) →
      Faithful (Generated P) nearby := fun h =>
  nearby_not_equivalence (equivalence_of_generators_suffice h)

end SETest.OperationalIdentity.Tolerance
