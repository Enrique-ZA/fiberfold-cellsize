# CellSize — A Non-Scaling Reference Sets Cell Size

**Author:** Enrique Nelson (`enriquenelson@proton.me`, ORCID: [`0009-0003-2916-2513`](https://orcid.org/0009-0003-2916-2513))  
**Preprint & Archive:** [`pre-draft.pdf`](pre-draft.pdf) | [`pre-draft.md`](pre-draft.md)  
[![Preprint DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.25341234.svg)](https://doi.org/10.5281/zenodo.25341234) [![Software DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.25340895.svg)](https://doi.org/10.5281/zenodo.25340895)

This repository packages the complete, self-contained artifacts for **CellSize**: the preprint manuscript, publication figures, integer-state grow-and-divide cellular-automaton experiments, quantitative DnaA/Whi5 calibration scripts, the curated public datasets behind the empirical anchors, and the five-kernel machine-checked Lean 4 formalization (138 public theorems).

---

## Repository Layout

```text
.
├── pre-draft.md                    # Polished manuscript source (Markdown + LaTeX)
├── pre-draft.pdf                   # Compiled preprint PDF
├── figures/                        # Six publication figures (PDF) + generation scripts
├── experiments/                    # Integer CA, reference-candidate and DnaA/Whi5 calibration
│                                   # scripts with their recorded JSON results
├── data/                           # Curated public inputs (~160 MB) + sources.md
│   └── sources.md                  # Every dataset, accession/URL and re-download path
├── lean/                           # Lean v4.35.0-rc3 formalization (138 public theorems)
│   ├── CellSize/                   # SizeControl, ScaleInvariance, Locality, SubQ/SizeDeterminants
│   ├── checks/                     # Corrections, OpenItems
│   ├── Challenge.lean              # Standalone Comparator problem specification
│   ├── Solution.lean               # Proven Comparator equivalence solution
│   ├── Verify.lean                 # Exhaustive 138-theorem #print axioms check
│   └── audit_5checkers/             # Summary, hashes and logs for lean, nanoda,
│                                   # lean4lean, con-leche, con-ron
├── typeset/                        # pre-draft.md -> MANUSCRIPT -> pre-draft.pdf build
├── tools/                          # Public-data acquisition helpers
├── CITATION.cff                    # Machine-readable citation metadata (GitHub & Zenodo)
└── LICENSE                         # MIT License (code, data & formalization)
```

---

## Quick-Start Reproduction

### 1. Lean 4 Build & Five-Kernel Verification
Requires **Lean `v4.35.0-rc3`** (`elan` reads `lean/lean-toolchain`):

```bash
cd lean
lake update mathlib
lake build
lake env lean Verify.lean

# Comparator challenge against all five independent kernels:
lake comparator --paranoid --config comparator.json

# Full 138-theorem transitive closure export & five-kernel replay:
NAMES=$(awk '/^#print axioms /{print $3}' Verify.lean)
lake env leanexport CellSize -- $NAMES > /tmp/cellsize_all138.ndjson
lake check --from-export=/tmp/cellsize_all138.ndjson --paranoid
```

Archived logs from all five checkers (`lean` / `leanchecker-paranoid`, `nanoda`, `lean4lean`, `con-leche --verified`, and `con-ron --verified`) are stored in [`lean/audit_5checkers/FIVE_CHECKER_AUDIT.md`](lean/audit_5checkers/FIVE_CHECKER_AUDIT.md).

### 2. Experiments
Requires Python 3 with `numpy`, `pandas`, `scipy`, `h5py` and `openpyxl`:

```bash
python3 experiments/size_control_ca.py        # writes results.json + summary.txt
python3 experiments/reference_candidates.py   # writes reference_candidates.json
python3 experiments/g10_g11_calibration.py    # writes g10_g11_calibration.json
```

`reference_candidates.py` skips any dataset that is not present in `data/`; all inputs it reads are included.

### 3. Publication Figures
Regenerate the six figure PDFs in `figures/` (requires Python 3 with `matplotlib` and `numpy`):

```bash
python3 figures/make_fig1.py
python3 figures/make_schematics.py
```

### 4. Manuscript PDF
Requires Python with [`rxiv-maker`](https://github.com/HenriquesLab/rxiv-maker) and a LaTeX installation:

```bash
bash typeset/build.sh
```

`typeset/style/` carries the two rxiv-maker TeX style files used by `typeset/build_rxiv.py`.

---

## Data Availability

`data/` contains the public inputs needed to rerun the included scripts, small provenance tables for numbers quoted in the manuscript, and the derived summary JSON. Multi-gigabyte raw deposits (microscopy stacks, tracking tables, Mendeley/Edinburgh archives) are not redistributed. [`data/sources.md`](data/sources.md) lists every dataset, its public accession or URL, and the local path the scripts expect if you re-download it.

Path note: the manuscript writes `CellSize/lean/` and `CellSize/data/`; in this repository those are `lean/` and `data/` at the root.

---

## License & Citation

- **Software, Scripts, Derived Data, and Lean 4 Proofs:** Released under the [MIT License](LICENSE). Included third-party datasets keep their original licenses (see [`data/sources.md`](data/sources.md)).
- **Preprint Manuscript & Figures (`pre-draft.md`, `pre-draft.pdf`, `figures/`):** Licensed under Creative Commons Attribution 4.0 International (CC BY 4.0).
- **Citation:** Use GitHub's **"Cite this repository"** button, [`CITATION.cff`](CITATION.cff), or the Zenodo DOI minted from the GitHub release.
