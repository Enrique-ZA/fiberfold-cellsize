# CellSize Data Sources

This directory is curated, not a dump of every download. It contains (i) the public inputs read by the included experiment scripts, (ii) small tables that underpin a number quoted in the manuscript, and (iii) derived summary JSON. Large raw deposits are linked below and are expected at the same relative paths if re-downloaded.

Unit convention used throughout: **1 molecule in 1 fL = 1.661 nM** (`1 fL = 1 µm³`).

---

## 1. Included

| Local path | Dataset / source | Used by |
| :--- | :--- | :--- |
| `aics_cfe_cell-features_v1.8.csv` | Allen Institute for Cell Science, Cell Feature Explorer v1.8 (39,200 hiPSC cells). <https://www.allencell.org/data-downloading.html> | `experiments/reference_candidates.py` (§5.1) |
| `edinburgh_swain_yeast/Fig4_glucose_lowglucose_glucose_myo1_whi5.h5`, `FigS16_palatinose_glucose_palatinose_myo1_whi5.h5`, `Fig6_live_etoh_at_triggered_switch.h5`, `FigS18_live_gal_at_triggered_switch.h5` | Pietsch et al. 2022, single-cell volumes and Whi5-mCherry / Myo1-GFP time courses. Edinburgh DataShare <https://datashare.ed.ac.uk/handle/10283/4386> | `experiments/reference_candidates.py` (§5.3) |
| `junlab_ecoli/E. coli wt_37C_.../*.txt` | Jun-lab mother-machine steady-state growth data, 7 media. <https://jun.ucsd.edu/mother_machine.php> | `experiments/reference_candidates.py` (§5.2) |
| `krp4_arabidopsis/KRP4-GFP_images/**/*_cell_data.csv` | D'Ario et al. 2021, per-cell KRP4-GFP measurements (6,261 cells). Figshare 14529351 / 14529372 / 14529390 / 14501676 | `experiments/reference_candidates.py` (§5.3) |
| `nuclear_volume/elife84360/Figure 1-Source Data/Figure 1-Source Data 1.csv` | *Xenopus laevis* embryo cell/nuclear/spindle/chromosome volumes. eLife 84360 | `experiments/reference_candidates.py` (§5.3) |
| `nuclear_volume/frog_erythrocytes_Table2.xlsx` | Niide et al. 2022, Anura erythrocyte cell area, nuclear area and genome size. Frontiers Figshare 19784221 / 19784224 | `experiments/reference_candidates.py` (§5.3) |
| `refsearch/Si2019.xlsx` | Si et al. 2019, single-cell initiation size per ori, birth/division size, width, growth rate (*E. coli*, 7 conditions). <https://jun.ucsd.edu/files/repository/Si2019.xlsx> | `experiments/reference_candidates.py`, `experiments/g10_g11_calibration.py` (§5.2, §6.1) |
| `schmidt2016/MOESM18.xlsx` | Schmidt et al. 2016, absolute *E. coli* proteome (DnaA, FtsZ, …) and single-cell volume per medium. *Nat. Biotechnol.* 34:104 | `experiments/g10_g11_calibration.py` (§6.1) |
| `kitagawa2025/MOESM6_ESM.xlsx` | Kitagawa/Olivi et al. 2025, genome-wide DnaA-box inventory and origins per cell. *Nat. Commun.* 16 | `experiments/g10_g11_calibration.py` (§6.1) |
| `tissue_confinement/histology_dataset.xlsx`, `cell_lines_volume_data_v2.xlsx`, `BCA_assay.xlsx` | Devany et al. 2023, MDCK volume / histology tables. Figshare 22231219; RNA-seq GEO GSE227906 | Provenance of `experiments/tissue_ceff.json` (§3.5) |
| `whi5_sbf_pnas2026/supp.txt` | Zheng et al. 2026, PNAS supplement text, *S. cerevisiae* Whi5/SBF copy numbers | Provenance of the yeast inputs in `experiments/g10_g11_calibration.py` (§6.2) |
| `allen_distribution_moments.json`, `allen_features_summary.json`, `allen_scaling_exponents.json` | Derived summaries of the Allen v1.8 export | Manuscript tables (§5.1) |

---

## 2. Not redistributed

These deposits are publicly available but are either too large for this repository or are not read by any included script. Re-download them to the listed path to reproduce the corresponding analysis in full.

| Dataset | Public location | Expected local path |
| :--- | :--- | :--- |
| Whi5/SBF timelapse, FISH and bound-time archives (~2 GB) | Mendeley Data `bky3cs54z7`; code <https://github.com/thereyeslab/Whi5-paper> | `data/whi5_sbf_mendeley/` |
| KRP4 raw image stacks | Figshare 14529351 / 14529372 / 14529390 / 14501676 | `data/krp4_arabidopsis/KRP4-GFP_images/` (TIFFs) |
| MDCK confinement tracking tables (~750 MB) | Figshare 22231219 | `data/tissue_confinement/fig2_wt_mdck_tracking/` |
| Remaining Edinburgh DataShare HDF5/CSV time courses | <https://datashare.ed.ac.uk/handle/10283/4386> | `data/edinburgh_swain_yeast/` |
| Xie et al. 2025 population imaging `all_cells.csv` | <https://github.com/skotheimlab/xie_etal_2025_autonomous_cell_size_control> | `data/nested-size-control/` |
| `pombesize` fission-yeast size dataset | <https://github.com/istvankleijn/pombesize> | `data/fission_yeast/pombesize/` |
| Stringer et al. 2024 DnaA ChIP-seq | ArrayExpress E-MTAB-12223 | `data/dnaa_chipseq/` |
| DnaA regulator study supplements | Boesen et al. 2024, *PNAS* 121:e2322772121 | `data/dnaa_regulators2024/` |
| Si et al. 2017 growth-perturbation matrix | <https://jun.ucsd.edu/files/repository/Si2017.xlsx> | `data/refsearch/Si2017.xlsx` |
| Jun-lab DnaA Dryad deposit | Dryad `10.5061/dryad.vq83bk42p` (API token required) | `data/junlab_dnaa_dryad/` |
| *Drosophila* wing-disc TissueMiner data | Zenodo 22760592 | `data/tissue_boundary_drosophila/` |

The acquisition helpers in `tools/` (`dryad_fetch.py`, `mendeley_fetch.py`, `mendeley_cookies.py`) automate some of these downloads. All third-party material, included or linked, remains under its original license.
