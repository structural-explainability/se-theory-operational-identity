/-
Copyright (c) 2026 Denise M. Case. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Denise M. Case
-/
module -- shake: keep-all

import SE.OperationalIdentity

/-!
# Example: Two Component Records

SETest.OperationalIdentity.Matching

Two records, each with a name and a version, both fully observed. The four
judgments arise from the same setting:

- every field matches and nothing is asserted: the claim stays open;
- the versions differ: distinctness is settled;
- the records are asserted to be the same and every field matches: sameness is
  settled, by the assertion;
- the records are asserted to be the same and the versions differ: the evidence
  is inconsistent.
-/

namespace SETest.OperationalIdentity.Matching

open SE.Persistence SE.OperationalIdentity

/-- A name and a version. -/
abbrev Fields := Nat × Nat

/-- No commitments. -/
def nothing (_ _ : Fin 2) : Prop := False

/-- Records 0 and 1 are asserted to be the same. -/
def asserted (x y : Fin 2) : Prop := x = 0 ∧ y = 1

/-- Every field of both records is observed, and all of them match. -/
def allMatch (_ : Fin 2) : Option Fields := some (7, 1)

/-- Every field of both records is observed, and the versions differ. -/
def versionsDiffer (r : Fin 2) : Option Fields := some (7, r.val)

theorem noConflict : ∀ r s, ¬ ObservedConflict allMatch r s := by
  rintro r s ⟨a, b, ha, hb, hab⟩
  exact hab ((Option.some.inj ha).symm.trans (Option.some.inj hb))

theorem conflict : ObservedConflict versionsDiffer 0 1 :=
  ⟨(7, 0), (7, 1), rfl, rfl, by decide⟩

theorem generated_nothing {x y : Fin 2} (h : Generated nothing x y) : x = y :=
  Generated.le_of_equivalence (s := fun a b : Fin 2 => a = b)
    ⟨fun _ => rfl, fun h => h.symm, fun h1 h2 => h1.trans h2⟩ (fun _ _ h => h.elim) h

theorem undetermined_nothing : Undetermined nothing nothing 0 1 :=
  ⟨fun h => absurd (generated_nothing h) (by decide), fun ⟨_, _, h, _⟩ => h⟩

-- Complete observation, every field matching: still open.
example : IdentityOpen nothing nothing allMatch 0 1 :=
  (identityOpen_iff_of_no_conflict noConflict).2 undetermined_nothing

-- A difference in one field settles distinctness.
example : DistinctnessSettled nothing nothing versionsDiffer 0 1 := by
  refine distinctnessSettled_of_observedConflict ?_ conflict
  rintro x y (h | ⟨a, b, ha, hb, hab⟩) hg
  · exact h
  · have := generated_nothing hg
    subst this
    exact hab (Option.some.inj (ha.symm.trans hb))

-- Asserted the same, every field matching: settled, because it was asserted.
example : SamenessSettled asserted nothing allMatch 0 1 :=
  samenessSettled_iff.2 ⟨fun x y h _ => h.elim id (noConflict x y), Generated.rel ⟨rfl, rfl⟩⟩

-- Asserted the same with differing versions: no identity is compatible.
example : EvidenceInconsistent asserted nothing versionsDiffer :=
  evidenceInconsistent_iff.2 fun hc => hc 0 1 (Or.inr conflict) (Generated.rel ⟨rfl, rfl⟩)

end SETest.OperationalIdentity.Matching
