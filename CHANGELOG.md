# Changelog

<!-- markdownlint-disable MD024 -->

All notable changes to this project will be documented in this file.

The format is based on **[Keep a Changelog](https://keepachangelog.com/en/1.1.0/)**
and this project adheres to **[Semantic Versioning](https://semver.org/spec/v2.0.0.html)**.

---

## [Unreleased]

---

## [0.4.0] - 2026-12-29

### Changed

- Updated Persistence to v0.11.0.
- Updated Lean to v4.37.1 in the library and `lint/`, with Batteries v4.37.0
  in `lint/`. Batteries has no v4.37.1 tag.
- The lint driver imports `Batteries.Linter` in place of the deprecated
  `Batteries.Tactic.Lint`, and no longer has a `module` header, which hid
  theorem proofs from the linters. The list of linters is unchanged. One of
  them, `unusedHavesSuffices`, finds nothing at present, because Batteries has
  turned its test off.
- Updated the shared project files with `pup-up`.
- Docs deployment uses no caches, so that old files are never published.
- The release procedure no longer waits for the docs deployment before tagging.

---

## [0.3.0] - 2026-12-28

### Added

- Leanguish pages on the documentation site, one for each Lean file,
  updated after every push.
- Introduction and recommended starting points for the Leanguish pages,
  in `reference/leanguish.toml`.

### Changed

- Uses Persistence v0.10.0. The dependency registry lists this version.

---

## [0.2.0] - 2026-12-24

### Added

- **When can matching records establish sameness?** (`SE.OperationalIdentity.Matching`): four judgments on a claim that
  two records are the same individual, `SamenessSettled`, `DistinctnessSettled`, `IdentityOpen`, and
  `EvidenceInconsistent`, exactly one of which applies. Assuming that identity implies matching, that unobserved values
  are unrestricted, and that some value exists, an observed difference can settle distinctness
  (`distinctnessSettled_iff`), while sameness is settled only when the commitments already required it
  (`samenessSettled_iff`). Observing every record does not guarantee an answer (`exists_observation_identityOpen`).
  Further assumptions can license sameness: that matching implies identity
  (`same_of_match_of_matching_implies_identity`), or a limit on the number of individuals
  (`exists_mismatches_force_same`).
- An audit failure is established exactly when no identity is compatible with the observed values
  (`failureEstablished_iff_evidenceInconsistent`). Existing definitions are unchanged.
- Examples in `SETest.OperationalIdentity.Matching`.

### Changed

- Depends on se-theory-persistence `v0.9.0` (was `v0.8.0`).
- Updated the shared Lean workflows, `rel.ps1`, and Markdown lint settings.

---

## [0.1.0] - 2026-12-22

### Highlights

- **Generator-level checking is exact for equivalences.** Checking each
  licensed step suffices to establish faithfulness to the identity those steps
  generate for every declaration exactly when the implementation's treatment
  relation is an equivalence. The existing theorem gave sufficiency; the new
  one gives necessity, so the condition cannot be weakened.
- **Where the step audit stops applying.** A surface's treatment is always an
  equivalence, so the audit always applies to surfaces. A treatment relation
  that does not come from a surface, such as a similarity threshold, can pass
  every step while failing overall, with no single step to blame. The Lean
  example and Alloy experiment 03 make this boundary concrete; neither
  challenges an existing theorem.
- **Knowing that an audit fails versus knowing where.** With some mechanism
  values unobserved, the audit fails in every admissible completion exactly
  when a diverging licensed step exists in each completion, but that step may
  depend on the completion. For unrestricted completions, failure is
  established exactly when some declared pair is observed with differing
  values, and a particular step fails in every completion exactly when both its
  endpoints are observed with differing values. Both characterizations need a
  completion to exist; without one, every such statement holds vacuously.

### Added

- `SE.OperationalIdentity.Localization`: `AuditFailsIn`, `StepDivergesIn`,
  `CompletionRealizable`, `FailureEstablished`, `WitnessPerCompletion`,
  `UniformWitness`, `FailureLocated`, `Completes`, `ObservedConflict`,
  `StepChain`, and `Surface.ofValuation`, with
  `failureEstablished_iff_witnessPerCompletion`,
  `FailureLocated.witnessPerCompletion`, `failure_vacuous_of_not_realizable`,
  the collapse results `failureLocated_of_unique_completion` and
  `failureLocated_of_single_step`, the unrestricted-completion
  characterizations `failureEstablished_completes_iff`,
  `uniformWitness_completes_iff`, `failureLocated_completes_iff`, and
  `failureEstablished_and_not_located_completes_iff`, location by an observed
  path (`failureLocated_of_observed_path`), and witnesses
  `exists_failureEstablished_not_located`,
  `exists_uniformWitness_restricted_without_observed_conflict`,
  `failure_vacuous_without_values`, and
  `witnessPerCompletion_vacuous_not_located`. Existing definitions are unchanged.
- `SETest.OperationalIdentity.Localization`: the Experiment 04 carrier, with the
  diverging step depending on the completion and location after observing the
  middle record.
- `SE.OperationalIdentity.equivalence_of_generators_suffice`
  (`OI.THM.EQUIVALENCE_OF_GENERATORS_SUFFICE`): if checking the generating
  pairs suffices for faithfulness to every generated relation, the treatment
  relation is an equivalence. The converse of
  `faithful_generated_iff_generators`.
- `SE.OperationalIdentity.generators_suffice_iff_equivalence`
  (`OI.THM.GENERATORS_SUFFICE_IFF_EQUIVALENCE`): generator-level checking is
  universally sufficient exactly for equivalences.
- `SETest.OperationalIdentity.Tolerance`: a similarity threshold on three
  records passes every licensed step while the generated relation fails.
- **Alloy experiment 03, downstream applicability**
  (`src/se_theory_operational_identity/models/alloy/`): which assumptions the
  step-level audit needs, for arbitrary and surface treatment relations, with
  the smallest failing carrier bracketed when treatment drops transitivity,
  symmetry, or reflexivity. Checked by `se-formal-model-kit-java`.
- **Refinery experiment 04, audits on partial and proposed surfaces**
  (`src/se_theory_operational_identity/models/refinery/`): with one mechanism
  value unobserved, the audit's failure is decided in every completion and
  some licensed step always diverges, yet no particular step is the certain
  witness. A proposed record between two records treated alike admits exactly
  one faithful value. The same judgments decide both. Expected outcomes were
  written before the first run; all observed as predicted. Needs
  se-formal-model-kit-java 0.2.0 or later and Java 25 or later.
- Traceability exports regenerated with se-theory-reference-kit 0.5.0, which
  now carries the 29 recorded trace entries instead of an empty list.

### Changed

- Depends on se-theory-persistence `v0.8.0` (was `v0.7.0`) and uses its renamed
  `License`, `License.licensedStep`, and `Classification.toLicense`.
- **American spelling in Lean names; citation IDs unchanged.** `Declared.ofLicence` → `Declared.ofLicense`,
  `Declared.ofLicence_rel_eq` → `Declared.ofLicense_rel_eq`,
  `Declared.ofClassification_rel_eq_ofLicence_rel` → `Declared.ofClassification_rel_eq_ofLicense_rel`,
  `faithfulTo_ofLicence_iff_steps` → `faithfulTo_ofLicense_iff_steps`, and
  `faithful_ofLicence_store_iff_steps` → `faithful_ofLicense_store_iff_steps`.
  Citation IDs, `RR.DEFINES` annotations and registry `id`s keep the `LICENCE` / `Licence` spelling.
- Standing rules moved from `DOUBTS.md` (Register 3, entries marked
  STANDING RULES) to a new `DECISIONS.md`, following the SE Research Doubts
  Standard: doubts record open questions, decisions record standing rules.
  Entries are renumbered `SR-001` onward; their text is unchanged, with
  Concern, Current Knowledge, and Standing Rules headed Context, Basis, and
  Rules. `DOUBTS.md` Register 3 now points to `DECISIONS.md`.

---

## Initial work - 2026-10-30 (tag not pushed)

### Updated

- Updated the Lean toolchain (see `lean-toolchain`).
- `rel.ps1`: added `lake clean`, `CITATION.cff` validation, and Markdown lint.
- `ci-lean.yml`: added `CITATION.cff` validation, SE manifest validation,
  Markdown lint, and cancellation of superseded runs on the same branch.
- `leanchecker` and the axiom audit are skipped in this repo because it
  depends on other SE theory packages. A source scan for `axiom`
  declarations and `native_decide` runs instead.

### Earlier Added

- `SE.OperationalIdentity.Declared`: a declared identity relation as a supplied
  equivalence, with constructors from generating pairs, from a Persistence
  license, and from a Persistence classification.
- `SE.OperationalIdentity.Surface`: implementation surfaces (mechanism,
  identified uses, surface control), treatment signatures, the induced
  treatment equivalence, joint surfaces, and the record surface.
- `SE.OperationalIdentity.Faithfulness`: faithfulness as containment of the
  declared relation in the treatment relation, divergence witnesses, and the
  equivalence of faithfulness with the absence of a witness.
- `SE.OperationalIdentity.Licensed`: faithfulness over generated identity
  stated in the Persistence calculus, the identification with Persistence
  presentation soundness, and localization of a divergence to one licensed step.
- `SE.OperationalIdentity.Composition`: store-level faithfulness over a finite
  family of examined surfaces.
- `SE.OperationalIdentity.Position`: local position of a treatment relation
  relative to a supplied alternative, exhaustive and exclusive, and the
  separate condition of substitution.
- `SE.OperationalIdentity.Finite`: decision of faithfulness and witness search
  over an enumerated domain.
- `SE.OperationalIdentity.Verdict`: the three-valued audit verdict relative to
  an explicit warrant input.
- Tests: a finite example with a faithful surface and a divergent surface, the
  loss of a pass when the generating pairs grow, and the position examples.
- Reference registries for types, vocabulary, predicates, theorems,
  dependencies, and traceability, with generated JSON artifacts and catalog.
- Lint package with the Batteries environment linters.
- Direct dependency on se-theory-persistence only.

---

## Notes on versioning and releases

- We use **SemVer**:
  - **MAJOR** - breaking changes
  - **MINOR** - backward-compatible additions
  - **PATCH** - fixes, documentation, tooling
- Versions are driven by git tags.
- Tag `vX.Y.Z` to release.
- During `0.x` development, breaking formal-surface changes
  may occur in a **MINOR** release.

## Release Procedure (Required)

Follow these steps exactly when creating a new release.

### One-Time Zenodo Authorization

1. Sign in to Zenodo.
2. Open your profile menu in the upper-right.
3. Select GitHub.
4. Click Sync now.
5. Find structural-explainability/ this repo.
6. Turn on the repository toggle/slider.
7. Refresh the page and confirm it appears as enabled.
8. Zenodo will ingest future GitHub Releases from this repo.

### Task 1. Update release metadata (manual edits)

1.1. CITATION.cff: update version and date-released
1.2. lakefile.toml: update version
1.3. CHANGELOG.md: add section, move unreleased entries, update links
1.4. pyproject.toml: update version (near top of the file)

### Task 2. Set Up and Validate

Recommended on Windows. Keep tools updated and check Markdown (requires extra tooling).

```shell
git update-git-for-windows
uv self update
uvx pup-clean@latest
uvx pup-clean@latest --delete
npx markdownlint-cli2 --fix
```

Required. Update GitHub Actions and
pin all action references to specific vx.y.z SHAs.
Then audit the resulting GitHub configuration
for security findings.
Informational/ignored and some suppressed are fine.

```shell
uvx gha-tools@latest autoupdate --pin=all -s specific --write .github/workflows
uvx zizmor@latest .github/
```

Always last. Get situated for release.
If Mac/linux, use `bash sit.sh`.

```shell
./rel.ps1
./sit.ps1
uvx cffconvert --validate
uvx --with packaging validate-pyproject pyproject.toml
uvx se-manifest-schema validate-manifest --strict
```

Review all generated and modified files before committing.

### Task 3. Commit and Push

```shell
git add -A
git commit -m "Prep X.Y.Z"
git push -u origin main
```

Verify that all required GitHub Actions complete successfully.

### Task 4. Tag and Push the Release

Verify that every workflow except Docs Deploy succeeds on GitHub.
Do not wait for Docs Deploy. It publishes pages and does not check the theory.
Look at it after tagging, and fix any problem in a later commit.

After the required GitHub Actions succeed:

```shell
git tag vX.Y.Z -m "X.Y.Z"
git push origin vX.Y.Z
```

## Only As Needed (delete a tag)

```shell
git tag -d vX.Y.Z
git push origin :refs/tags/vX.Y.Z
```

## Links

[Unreleased]: https://github.com/structural-explainability/se-theory-operational-identity/compare/v0.4.0...HEAD
[0.4.0]: https://github.com/structural-explainability/se-theory-operational-identity/releases/tag/v0.4.0
[0.3.0]: https://github.com/structural-explainability/se-theory-operational-identity/releases/tag/v0.3.0
[0.2.0]: https://github.com/structural-explainability/se-theory-operational-identity/releases/tag/v0.2.0
[0.1.0]: https://github.com/structural-explainability/se-theory-operational-identity/releases/tag/v0.1.0
