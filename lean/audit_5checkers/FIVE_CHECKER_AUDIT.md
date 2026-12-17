# Five-Checker Paranoid Formal Verification Audit - CellSize Lean Suite

**Toolchain:** `leanprover/lean4:v4.35.0-rc3` (`leanexport` NDJSON format `3.1.0`) + pinned Mathlib cache (`/home/enrique/.cache/lean/mathlib4`)
**Theorem Scope:** `138` public machine-checked theorems (`32` in `CellSize/SizeControl.lean`, `14` in `CellSize/ScaleInvariance.lean`, `4` in `CellSize/Locality.lean`, `37` in `CellSize/SubQ/SizeDeterminants.lean`, `11` in `checks/Corrections.lean`, `40` in `checks/OpenItems.lean`)
**Sandbox Note:** The container cannot create unprivileged user namespaces (`bwrap`), so Comparator and Export checks were invoked with `--inadvisably-no-sandbox`, exactly as in the FiberFold audit. Every log below is reproduced from this directory.

---

## 1. Strict Source Hygiene & Axiom Audit

- **Zero Comments, Zero Forbidden Tokens (`audit_5checkers/strict_word_audit.json`):** across all `10` Lean files (`CellSize.lean`, `Verify.lean`, `Challenge.lean`, `Solution.lean`, the `4` core modules, and `checks/Corrections.lean` + `checks/OpenItems.lean`): `0` line comments, `0` block comments, `0` `admit`, `0` `axiom`, `0` `trust_me`, `0` `native_decide`, `0` `bv_decide`, `0` `unsafe`, `0` `partial`, `0` `implemented_by`, `0` `@[extern]`, `0` `local`, `0` `macro_rules`, `0` `macro`, `0` `elab`, `0` `syntax`, `0` `declare_syntax_cat`, `0` `scoped`, `0` `set_option`, `0` `rsset`, and `0` attributes. The only `sorry` occurrences are the `138` intentional statement placeholders in `Challenge.lean`.
- **Exhaustive Axiom Inventory (`audit_5checkers/verify_all_axioms.log`, `138 / 138` theorems):**
  - `4` theorems: `0` axioms (`CellSize.Ball.mono`, `CellSize.Ball.self`, `CellSize.local_rule_blind_to_outside`, `CellSize.local_rule_congruence`)
  - `10` theorems: `{propext, Quot.sound}` (the integer `adderStep` development and the integer CA checks)
  - `124` theorems: `{propext, Classical.choice, Quot.sound}`
  - `0` custom axioms, `0` `sorryAx`, `0` `Lean.ofReduceBool` / `._native` axioms.

## 2. Five-Kernel Paranoid Verification Results

| Checker / Kernel | Implementation | Comparator (`138` Thms) | Full `138`-Theorem Export |
| :--- | :--- | :---: | :---: |
| **`lean`** (`leanchecker-paranoid`) | Official Lean `v4.35.0-rc3` C++ kernel (paranoid + default replay) | **PASS** | **PASS** |
| **`nanoda`** (`nanoda_bin`) | Independent external Rust type checker | **PASS** | **PASS** |
| **`lean4lean`** | Independent Lean 4 kernel implemented in Lean 4 | **PASS** (`41,534` decls) | **PASS** (`41,395` decls) |
| **`con-leche`** (`--verified`) | Lean FRO verified kernel carrying `ConLeche.no_proof_of_False` | **PASS** (`41,533` decls) | **PASS** (`41,394` decls) |
| **`con-ron`** (`--verified`) | Independent Rust port of `con-leche` | **PASS** (`41,533` decls) | **PASS** (`41,394` decls) |

- **Comparator verdict (`audit_5checkers/lake_comparator_paranoid.log`):** `COMP_EXIT=0`, `"Your solution is okay!"`. All `138` Challenge statements are judged equivalent to the `138` Solution theorems, accepted by all five kernels plus the Lean default kernel, with only `{propext, Quot.sound, Classical.choice}` permitted.
- **Full `138`-theorem export verdict (`audit_5checkers/lake_check_paranoid.log`, `audit_5checkers/cellsize_all138.sha256`):** export `256,125,210` bytes, SHA-256 `c9d11e6ba29c2cf0b9aafdd98cb0e48e9d0e5acf5ca16997c33188b47cdbff01`; `CHECK_EXIT=0`, `Uses axioms: propext, Quot.sound, Classical.choice`, accepted by all five kernels plus the Lean default kernel. The earlier `87`-theorem export record is retained in `cellsize_all87.sha256` as history.

## 3. Comparator Surface

`Challenge.lean` imports only Mathlib and restates the `138` public theorem statements over its own copies of every definition, with `138` `sorry` placeholders. `Solution.lean` imports `CellSize` and proves every statement: `121 / 138` are discharged by direct citation of the corresponding library theorem (`exact @CellSize.*`), and the `17` whose types mention the challenge's own `AffineMap`, locality structures or `CAState` are re-proved from those definitions. `comparator.json` lists all `138` theorem names and permits exactly `propext`, `Quot.sound`, `Classical.choice`.

## 4. Reproduction Commands

```bash
cd /home/enrique/sketchbook/renderer/FiberFold/CellSize/lean

# 1. Build and exhaustive 138-theorem axiom audit
lake build
lake env lean Verify.lean > audit_5checkers/verify_all_axioms.log

# 2. Five-checker Comparator paranoid run (138 theorems)
lake comparator --paranoid --inadvisably-no-sandbox --config comparator.json

# 3. Full 138-theorem transitive closure export and five-checker paranoid replay
NAMES=$(awk '/^#print axioms /{print $3}' Verify.lean)
lake env leanexport CellSize -- $NAMES > /tmp/cellsize_all138.ndjson
lake check --from-export=/tmp/cellsize_all138.ndjson --paranoid --inadvisably-no-sandbox
```
