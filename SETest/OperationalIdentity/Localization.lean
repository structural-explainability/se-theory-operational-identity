/-
Copyright (c) 2026 Denise M. Case. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Denise M. Case
-/
module -- shake: keep-all

import SE.OperationalIdentity

/-!
# Example: Locating a Failure on the Three-Record Path

SETest.OperationalIdentity.Localization

The carrier of Refinery Experiment 04 (`partial_surface`): licensed steps
0 → 1 → 2, record 0 observed `false`, record 2 observed `true`, record 1
unobserved. Values are `Bool`, so the two completions are the two values of
record 1.

- In both completions the audit fails (`exists_failureEstablished_not_located`).
- The diverging step depends on the completion: each step diverges in one
  completion and not in the other.
- Observing record 1 locates the failure, whichever value it has.
-/

namespace SETest.OperationalIdentity.Localization

open SE.OperationalIdentity

/-- The completion valuing the middle record like record 0. -/
def middleFalse (r : Fin 3) : Bool := if r = 2 then true else false

/-- The completion valuing the middle record like record 2. -/
def middleTrue (r : Fin 3) : Bool := if r = 0 then false else true

theorem middleFalse_completes : Completes threePathObs middleFalse := by
  intro r v hv
  revert hv
  revert r
  revert v
  decide

theorem middleTrue_completes : Completes threePathObs middleTrue := by
  intro r v hv
  revert hv
  revert r
  revert v
  decide

/-- In the completion with the middle valued `false`, only step 1 → 2 diverges. -/
example : StepDivergesIn threePath middleFalse 1 2 ∧ ¬ StepDivergesIn threePath middleFalse 0 1 :=
  ⟨⟨Or.inr ⟨rfl, rfl⟩, by decide⟩, fun h => h.2 (by decide)⟩

/-- In the completion with the middle valued `true`, only step 0 → 1 diverges. -/
example : StepDivergesIn threePath middleTrue 0 1 ∧ ¬ StepDivergesIn threePath middleTrue 1 2 :=
  ⟨⟨Or.inl ⟨rfl, rfl⟩, by decide⟩, fun h => h.2 (by decide)⟩

/-- A witness exists in every completion, though no single step is uniform. -/
example : WitnessPerCompletion threePath (Completes threePathObs) ∧
    ¬ FailureLocated threePath (Completes threePathObs) :=
  ⟨failureEstablished_iff_witnessPerCompletion.1 exists_failureEstablished_not_located.1,
    exists_failureEstablished_not_located.2⟩

/-- Every record observed, the middle with value `m`. -/
def observedPath (m : Bool) (r : Fin 3) : Option Bool :=
  if r = 0 then some false else if r = 2 then some true else some m

/-- Observing the middle record locates the failure, whichever value it has (R2.5). -/
example (m : Bool) : FailureLocated threePath (Completes (observedPath m)) := by
  refine failureLocated_of_observed_path (x := 0) (l := [1, 2])
    (a := false) (b := true) ⟨Or.inl ⟨rfl, rfl⟩, Or.inr ⟨rfl, rfl⟩, trivial⟩ ?_ rfl rfl
    (by decide)
  intro r _
  cases m <;> revert r <;> decide

end SETest.OperationalIdentity.Localization
