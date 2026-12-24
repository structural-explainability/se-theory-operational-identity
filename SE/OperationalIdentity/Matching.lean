/-
Copyright (c) 2026 Denise M. Case. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Denise M. Case
-/
module

public import SE.OperationalIdentity.Localization
public import SE.Persistence.Commitment.Closure

set_option autoImplicit false

/-!
# When Can Matching Records Establish Sameness?

SE.OperationalIdentity.Matching

Records carry values, and some of the values are observed. This module asks what
the observed values establish about which records are the same individual.

Here the identity relation is what is unknown. `SE.OperationalIdentity.Localization`
fixes the declared identity and asks whether it survives the observations; this
module fixes the observations and asks which identities they allow.

An identity relation `E` is compatible with the evidence (`CompatibleIdentity`)
when it is admissible for the commitments `(P, D)` and some completion of the
observed values gives identical records equal values.

Assumptions:

1. **Identity implies matching.** Identical records have equal values. This is
   the only link assumed between identity and values.
2. **Unrestricted completions.** An unobserved value may be any value, and at
   least one value exists (`Nonempty V`).
3. **No further constraint.** Matching is not assumed to imply identity, and the
   number of individuals is not limited.

`V` may be a tuple, so one value can stand for every field of a record.

Four judgments are kept apart, and exactly one applies
(`sameness_distinctness_open_or_inconsistent`):

- `SamenessSettled`: compatible identities exist, and all identify the pair;
- `DistinctnessSettled`: compatible identities exist, and all separate it;
- `IdentityOpen`: some compatible identity does each;
- `EvidenceInconsistent`: no identity is compatible with the evidence.

Results:

- observed differences act as distinct-commitments, and observed matches act as
  nothing (`compatibleIdentity_iff_admissible`);
- a mismatch can settle distinctness, while sameness is settled only when the
  commitments already required it (`samenessSettled_iff`);
- whichever records are observed, including all of them, the outcome may leave
  an undetermined claim open (`exists_observation_identityOpen`). Observing every
  record is not the same as having sufficient evidence.

Sameness can be established by adding an assumption: that matching implies
identity (`same_of_match_of_matching_implies_identity`), or a limit on the number of individuals,
where it is observed differences that force sameness
(`exists_mismatches_force_same`). Each assumption needs its own justification;
the observations do not supply it.
-/

namespace SE.OperationalIdentity

open SE.Persistence

@[expose] public section

variable {R V : Type}

/-! ## 1. Identities compatible with the evidence -/

-- RR.DEFINES: OI.DEF.WITH_CONFLICTS
/-- The distinct-commitments `D` together with the pairs observed with different values. -/
def WithConflicts (D : R → R → Prop) (obs : R → Option V) : R → R → Prop :=
  fun x y => D x y ∨ ObservedConflict obs x y

-- RR.DEFINES: OI.DEF.COMPATIBLE_IDENTITY
/--
`E` is compatible with the evidence: it is admissible for `(P, D)`, and some
completion of the observed values gives equal values to records `E` identifies.
-/
def CompatibleIdentity (P D : R → R → Prop) (obs : R → Option V) (E : R → R → Prop) : Prop :=
  Admissible P D E ∧ ∃ c, Completes obs c ∧ ∀ x y, E x y → c x = c y

-- RR.DEFINES: OI.DEF.EVIDENCE_INCONSISTENT
/-- No identity relation is compatible with the evidence. -/
def EvidenceInconsistent (P D : R → R → Prop) (obs : R → Option V) : Prop :=
  ¬ ∃ E, CompatibleIdentity P D obs E

-- RR.DEFINES: OI.DEF.SAMENESS_SETTLED
/-- Some identity is compatible with the evidence, and every such identity identifies `x` and `y`. -/
def SamenessSettled (P D : R → R → Prop) (obs : R → Option V) (x y : R) : Prop :=
  (∃ E, CompatibleIdentity P D obs E) ∧ ∀ E, CompatibleIdentity P D obs E → E x y

-- RR.DEFINES: OI.DEF.DISTINCTNESS_SETTLED
/-- Some identity is compatible with the evidence, and every such identity separates `x` and `y`. -/
def DistinctnessSettled (P D : R → R → Prop) (obs : R → Option V) (x y : R) : Prop :=
  (∃ E, CompatibleIdentity P D obs E) ∧ ∀ E, CompatibleIdentity P D obs E → ¬ E x y

-- RR.DEFINES: OI.DEF.IDENTITY_OPEN
/-- Some identity compatible with the evidence identifies `x` and `y`, and some separates them. -/
def IdentityOpen (P D : R → R → Prop) (obs : R → Option V) (x y : R) : Prop :=
  (∃ E, CompatibleIdentity P D obs E ∧ E x y) ∧ (∃ E, CompatibleIdentity P D obs E ∧ ¬ E x y)

variable {P D : R → R → Prop} {obs : R → Option V} {x y : R}

/-- A generated relation of an equivalence relation is the relation itself. -/
theorem generated_iff_of_equivalence {E : R → R → Prop} (hE : Equivalence E) :
    Generated E x y ↔ E x y :=
  ⟨fun h => Generated.le_of_equivalence hE (fun _ _ h => h) h, Generated.rel⟩

-- RR.DEFINES: OI.THM.COMPATIBLE_IDENTITY_IFF_ADMISSIBLE
/--
R4.6a: the identities compatible with the evidence are exactly those admissible
once the observed differences are added as distinct-commitments. Observed matches
add nothing.

The completion for a given identity comes from the characterization of
established audit failure (`failureEstablished_completes_iff`), applied to that
identity.
-/
theorem compatibleIdentity_iff_admissible [Nonempty V] {E : R → R → Prop} :
    CompatibleIdentity P D obs E ↔ Admissible P (WithConflicts D obs) E := by
  constructor
  · rintro ⟨⟨he, hP, hD⟩, c, hc, hm⟩
    refine ⟨he, hP, ?_⟩
    rintro u v (h | ⟨a, b, ha, hb, hab⟩) huv
    · exact hD u v h huv
    · exact hab (by rw [← hc u a ha, ← hc v b hb]; exact hm u v huv)
  · rintro ⟨he, hP, hD⟩
    refine ⟨⟨he, hP, fun u v h => hD u v (Or.inl h)⟩, ?_⟩
    have hn : ¬ FailureEstablished E (Completes obs) := by
      rw [failureEstablished_completes_iff]
      rintro ⟨u, v, hg, hoc⟩
      exact hD u v (Or.inr hoc) ((generated_iff_of_equivalence he).1 hg)
    refine Classical.byContradiction fun hno => hn fun c hc => ?_
    rw [auditFailsIn_iff]
    refine Classical.byContradiction fun hno' => hno ⟨c, hc, fun u v huv => ?_⟩
    exact Classical.byContradiction fun hne => hno' ⟨u, v, Generated.rel huv, hne⟩

/-! ## 2. The four judgments -/

-- RR.DEFINES: OI.THM.EVIDENCE_INCONSISTENT_IFF
/-- The evidence is inconsistent exactly when the commitments and observed differences are. -/
theorem evidenceInconsistent_iff [Nonempty V] :
    EvidenceInconsistent P D obs ↔ ¬ Consistent P (WithConflicts D obs) := by
  unfold EvidenceInconsistent
  simp only [compatibleIdentity_iff_admissible, consistent_iff_exists_admissible]

-- RR.DEFINES: OI.THM.SAMENESS_SETTLED_IFF
/--
R4.6c: sameness is settled exactly when the evidence is consistent and the
same-commitments already require it. The observations appear only through
consistency.
-/
theorem samenessSettled_iff [Nonempty V] :
    SamenessSettled P D obs x y ↔ Consistent P (WithConflicts D obs) ∧ Required P x y := by
  unfold SamenessSettled
  simp only [compatibleIdentity_iff_admissible, ← consistent_iff_exists_admissible]
  exact ⟨fun ⟨hc, h⟩ => ⟨hc, (required_iff_forall_admissible hc).2 h⟩,
    fun ⟨hc, h⟩ => ⟨hc, (required_iff_forall_admissible hc).1 h⟩⟩

-- RR.DEFINES: OI.THM.DISTINCTNESS_SETTLED_IFF
/--
Distinctness is settled exactly when the evidence is consistent and the pair is
forbidden by the commitments together with the observed differences.
-/
theorem distinctnessSettled_iff [Nonempty V] :
    DistinctnessSettled P D obs x y ↔
      Consistent P (WithConflicts D obs) ∧ Forbidden P (WithConflicts D obs) x y := by
  unfold DistinctnessSettled
  simp only [compatibleIdentity_iff_admissible, ← consistent_iff_exists_admissible,
    ← forbidden_iff_forall_admissible]

-- RR.DEFINES: OI.THM.IDENTITY_OPEN_IFF
/--
The claim is open exactly when the pair is undetermined by the commitments
together with the observed differences. An undetermined pair already implies
consistency, so no further hypothesis is needed.
-/
theorem identityOpen_iff [Nonempty V] :
    IdentityOpen P D obs x y ↔ Undetermined P (WithConflicts D obs) x y := by
  unfold IdentityOpen
  simp only [compatibleIdentity_iff_admissible]
  constructor
  · intro h
    have hc : Consistent P (WithConflicts D obs) :=
      let ⟨⟨_, hE, _⟩, _⟩ := h
      consistent_of_admissible hE
    exact (undetermined_iff hc).2 h
  · intro h
    have hc : Consistent P (WithConflicts D obs) :=
      Classical.byContradiction fun hn => h.2 (forbidden_of_not_consistent hn x y)
    exact (undetermined_iff hc).1 h

-- RR.DEFINES: OI.THM.SAMENESS_DISTINCTNESS_OPEN_OR_INCONSISTENT
/-- R4.6b: at least one of the four judgments applies to every claim and every body of evidence. -/
theorem sameness_distinctness_open_or_inconsistent :
    SamenessSettled P D obs x y ∨ DistinctnessSettled P D obs x y ∨
      IdentityOpen P D obs x y ∨ EvidenceInconsistent P D obs := by
  by_cases he : ∃ E, CompatibleIdentity P D obs E
  · by_cases h1 : ∃ E, CompatibleIdentity P D obs E ∧ E x y
    · by_cases h2 : ∃ E, CompatibleIdentity P D obs E ∧ ¬ E x y
      · exact Or.inr (Or.inr (Or.inl ⟨h1, h2⟩))
      · exact Or.inl ⟨he, fun E hE => Classical.byContradiction fun hn => h2 ⟨E, hE, hn⟩⟩
    · exact Or.inr (Or.inl ⟨he, fun E hE hxy => h1 ⟨E, hE, hxy⟩⟩)
  · exact Or.inr (Or.inr (Or.inr he))

-- RR.DEFINES: OI.THM.EVIDENCE_JUDGMENTS_EXCLUSIVE
/-- R4.6b: at most one of the four judgments applies. -/
theorem evidence_judgments_exclusive :
    ¬ (SamenessSettled P D obs x y ∧ DistinctnessSettled P D obs x y) ∧
    ¬ (SamenessSettled P D obs x y ∧ IdentityOpen P D obs x y) ∧
    ¬ (DistinctnessSettled P D obs x y ∧ IdentityOpen P D obs x y) ∧
    (EvidenceInconsistent P D obs → ¬ SamenessSettled P D obs x y ∧
      ¬ DistinctnessSettled P D obs x y ∧ ¬ IdentityOpen P D obs x y) :=
  ⟨fun ⟨⟨⟨E, hE⟩, h1⟩, ⟨_, h2⟩⟩ => h2 E hE (h1 E hE),
    fun ⟨⟨_, h1⟩, ⟨_, E, hE, hn⟩⟩ => hn (h1 E hE),
    fun ⟨⟨_, h1⟩, ⟨⟨E, hE, h⟩, _⟩⟩ => h1 E hE h,
    fun hi => ⟨fun h => hi h.1, fun h => hi h.1, fun ⟨⟨E, hE, _⟩, _⟩ => hi ⟨E, hE⟩⟩⟩

/-! ## 3. What matching does and does not establish -/

-- RR.DEFINES: OI.THM.NOT_SAMENESS_SETTLED_OF_NOT_REQUIRED
/--
If the commitments do not require two records to be the same, no observation of
values settles that they are, however many records are observed and however well
they match.
-/
theorem not_samenessSettled_of_not_required [Nonempty V] (h : ¬ Required P x y)
    (obs : R → Option V) : ¬ SamenessSettled P D obs x y :=
  fun hs => h (samenessSettled_iff.1 hs).2

-- RR.DEFINES: OI.THM.DISTINCTNESS_SETTLED_OF_OBSERVED_CONFLICT
/-- An observed difference settles distinctness when the evidence is consistent. -/
theorem distinctnessSettled_of_observedConflict [Nonempty V]
    (hc : Consistent P (WithConflicts D obs)) (h : ObservedConflict obs x y) :
    DistinctnessSettled P D obs x y :=
  distinctnessSettled_iff.2 ⟨hc, forbidden_of_distinct (Or.inr h)⟩

-- RR.DEFINES: OI.THM.IDENTITY_OPEN_IFF_OF_NO_CONFLICT
/--
When every pair of observed values matches, the claim is open exactly when it was
undetermined before anything was observed.
-/
theorem identityOpen_iff_of_no_conflict [Nonempty V]
    (h : ∀ r s, ¬ ObservedConflict obs r s) :
    IdentityOpen P D obs x y ↔ Undetermined P D x y := by
  have hD : WithConflicts D obs = D := by
    funext r s
    exact propext ⟨fun hd => hd.resolve_right (h r s), Or.inl⟩
  rw [identityOpen_iff, hD]

-- RR.DEFINES: OI.THM.EXISTS_OBSERVATION_IDENTITY_OPEN
/--
R4.6d: for an undetermined claim, every choice `A` of records to observe has a
possible outcome that leaves the claim open: all of them match. With `A` the set
of all records, observing every record does not guarantee an answer.
-/
theorem exists_observation_identityOpen [Nonempty V] (hu : Undetermined P D x y)
    (A : R → Prop) :
    ∃ obs : R → Option V, (∀ r, A r ↔ ∃ v, obs r = some v) ∧ IdentityOpen P D obs x y := by
  classical
  let v₀ : V := Classical.choice inferInstance
  refine ⟨fun r => if A r then some v₀ else none, fun r => ?_, ?_⟩
  · by_cases hr : A r <;> simp [hr]
  · refine (identityOpen_iff_of_no_conflict ?_).2 hu
    rintro r s ⟨a, b, ha, hb, hab⟩
    by_cases hr : A r <;> by_cases hs : A s <;> simp [hr, hs] at ha hb
    exact hab (ha.symm.trans hb)

/-! ## 4. Assumptions under which sameness is established -/

-- RR.DEFINES: OI.THM.SAME_OF_MATCH_OF_MATCHING_IMPLIES_IDENTITY
/--
R4.6e: if matching is assumed to imply identity, two records observed with the
same value are identical in every compatible identity whose completion satisfies
that assumption. The assumption, not the match alone, carries the conclusion.
-/
theorem same_of_match_of_matching_implies_identity {E : R → R → Prop} {c : R → V} {v : V}
    (hc : Completes obs c) (hcomplete : ∀ r s, c r = c s → E r s)
    (hx : obs x = some v) (hy : obs y = some v) : E x y :=
  hcomplete x y ((hc x v hx).trans (hc y v hy).symm)

-- RR.DEFINES: OI.DEF.ALTERNATING_OBS
/-- Three records observed with values `false`, `true`, `false`. -/
def alternatingObs (r : Fin 3) : Option Bool :=
  if r = 1 then some true else some false

-- RR.DEFINES: OI.THM.EXISTS_MISMATCHES_FORCE_SAME
/--
R4.6e: with at most two individuals, observed differences force sameness. Record
1 differs from records 0 and 2, so 0 and 2 are the same individual. Without the
limit, the same evidence leaves the claim open although 0 and 2 match.
-/
theorem exists_mismatches_force_same :
    (∃ E, AdmissibleUnder (AtMostClasses 2) noSame (WithConflicts noSame alternatingObs) E) ∧
    ForcedSame (AtMostClasses 2) noSame (WithConflicts noSame alternatingObs) 0 2 ∧
    IdentityOpen noSame noSame alternatingObs 0 2 := by
  -- The observed values themselves, as the completion.
  let c : Fin 3 → Bool := fun r => if r = 1 then true else false
  have hc : Completes alternatingObs c := by
    intro r v
    revert r v
    decide
  have eqv : ∀ {β : Type} (f : Fin 3 → β), Equivalence (fun a b => f a = f b) :=
    fun _ => ⟨fun _ => rfl, fun h => h.symm, fun h1 h2 => h1.trans h2⟩
  have conf : ∀ {a b : Fin 3}, ObservedConflict alternatingObs a b → c a ≠ c b := by
    rintro a b ⟨u, v, hu, hv, huv⟩
    rw [hc a u hu, hc b v hv]
    exact huv
  refine ⟨?_, ?_, ?_, ?_⟩
  · let g : Fin 3 → Fin 2 := fun r => if r = 1 then 1 else 0
    have hg : ∀ a b, g a = g b → c a = c b := by decide
    refine ⟨fun a b => g a = g b, ⟨eqv g, fun _ _ h => h.elim, ?_⟩, g, fun _ _ => Iff.rfl⟩
    rintro a b (h | h) hab
    · exact h
    · exact conf h (hg a b hab)
  · rintro E ⟨⟨_, _, hD⟩, f, hf⟩
    have h01 : f 0 ≠ f 1 := fun h =>
      hD 0 1 (Or.inr ⟨false, true, by decide, by decide, by decide⟩) ((hf 0 1).2 h)
    have h12 : f 1 ≠ f 2 := fun h =>
      hD 1 2 (Or.inr ⟨true, false, by decide, by decide, by decide⟩) ((hf 1 2).2 h)
    have key : ∀ u v w : Fin 2, u ≠ v → v ≠ w → u = w := by decide
    exact (hf 0 2).2 (key _ _ _ h01 h12)
  · exact ⟨fun a b => c a = c b,
      ⟨⟨eqv c, fun _ _ h => h.elim, fun _ _ h => h.elim⟩, c, hc, fun _ _ h => h⟩, by decide⟩
  · exact ⟨fun a b => a = b,
      ⟨⟨eqv fun a => a, fun _ _ h => h.elim, fun _ _ h => h.elim⟩, c, hc,
        fun _ _ h => congrArg c h⟩, by decide⟩

/-! ## 5. Relation to established audit failure -/

-- RR.DEFINES: OI.THM.FAILURE_ESTABLISHED_IFF_EVIDENCE_INCONSISTENT
/--
R4.6f: the audit of the identity generated by `P` fails in every completion
exactly when no identity containing `P` is compatible with the observed values.
-/
theorem failureEstablished_iff_evidenceInconsistent [Nonempty V] :
    FailureEstablished P (Completes obs) ↔
      EvidenceInconsistent P (fun _ _ => False) obs := by
  rw [failureEstablished_completes_iff, evidenceInconsistent_iff, not_consistent_iff_contradiction]
  constructor
  · rintro ⟨u, v, hg, h⟩
    exact ⟨u, v, Or.inr h, hg⟩
  · rintro ⟨u, v, h, hg⟩
    exact ⟨u, v, hg, h.resolve_left id⟩

end

end SE.OperationalIdentity
