#!/usr/bin/env python3
"""G10/G11 calibration: S, a, c for two checkpoints from public datasets.

Inputs (all local, downloaded in CellSize/data/):
  refsearch/Si2019.xlsx          initiation size per ori, division size, width,
                                 growth rate (E. coli, 7 conditions)  [Si et al. 2019]
  schmidt2016/MOESM18.xlsx        absolute proteome (DnaA, FtsZ, ... copies/cell),
                                 single-cell volume and growth rate per medium
                                 [Schmidt et al. 2016 Nat Biotechnol]
  kitagawa2025/MOESM6_ESM.xlsx    genome-wide DnaA box inventory (E. coli K-12)
                                 and origins/cell [Kitagawa/Olivi et al. 2025]
  dnaa_chipseq/                  ArrayExpress E-MTAB-12223 (raw) + paper text:
                                 90 DnaA-bound regions in LB [Stringer et al. 2024]

Definitions used (Research.md Section 4):
  titration set point   V* = S/(a - c)
  S = template sites, a = initiator concentration produced (k/delta),
  c = critical free initiator concentration, V* = volume at the checkpoint.
  Concentration conversion: 1 molecule in 1 fL = 1.66e-9 M = 1.66 nM.

Outputs: experiments/g10_g11_calibration.json and a printed table.
"""
import json
import math
from pathlib import Path

import numpy as np
import pandas as pd

ROOT = Path(__file__).resolve().parent.parent
DATA = ROOT / "data"
OUT = Path(__file__).resolve().parent / "g10_g11_calibration.json"

AVOGADRO = 6.02214076e23
FL_PER_L = 1e-15


def nM(copies, volume_fL):
    """Concentration in nM of `copies` molecules in `volume_fL` femtolitres."""
    return copies / (AVOGADRO * volume_fL * FL_PER_L) * 1e9


# ---------------------------------------------------------------- E. coli
# 1. Schmidt proteome: DnaA/FtsZ copies per cell + cell volume per medium.
sch = pd.ExcelFile(DATA / "schmidt2016" / "MOESM18.xlsx")
t6 = pd.read_excel(sch, "Table S6", header=None)
conds = [str(h).strip() for h in t6.iloc[2].tolist()[7:29]]
t23 = pd.read_excel(sch, "Table S23", header=None)
vol = {}
for _, r in t23.iloc[3:29].iterrows():
    cond, strain, mu, _, v = str(r[0]).strip(), str(r[1]).strip(), r[2], r[3], r[4]
    if isinstance(v, (int, float)) and not (isinstance(v, float) and math.isnan(v)):
        vol.setdefault(cond, {})[strain] = (float(v), float(mu) if isinstance(mu, (int, float)) else None)

proteome = {}
for _, r in t6.iterrows():
    g = r[2]
    if isinstance(g, str) and g.strip() in ("dnaA", "ftsZ"):
        vals = [float(v) if isinstance(v, (int, float, np.floating)) and not pd.isna(v) else None
                for v in r[7:29].tolist()]
        proteome[g.strip()] = dict(zip(conds, vals))

# prefer BW25113 volume for each medium (same strain series as the proteome columns)
ecoli_rows = []
for cond in conds:
    vinfo = vol.get(cond, {}).get("BW25113") or (next(iter(vol[cond].values())) if cond in vol else None)
    dn = proteome.get("dnaA", {}).get(cond)
    fz = proteome.get("ftsZ", {}).get(cond)
    if vinfo and dn:
        v, mu = vinfo
        ecoli_rows.append({
            "condition": cond, "volume_fL": v, "mu_per_h": mu,
            "DnaA_copies": dn, "FtsZ_copies": fz,
            "DnaA_nM": nM(dn, v), "FtsZ_uM": nM(fz, v) / 1000.0 if fz else None,
        })

# 2. Si2019: initiation volume per ori, nearest growth rate.
si = pd.ExcelFile(DATA / "refsearch" / "Si2019.xlsx")
si_rows = []
for s in si.sheet_names[1:]:
    df = si.parse(s)
    w = float(df["cell width (micron)"].median())
    l = float(df["initiation size per ori (micron)"].median())
    gt = float(df["generation time (minute)"].median())
    si_rows.append({"condition": s, "mu_per_h": math.log(2) / (gt / 60.0),
                    "width_um": w, "init_len_um": l,
                    "init_vol_per_ori_fL": math.pi / 4 * w * w * l,
                    "div_vol_fL": math.pi / 4 * w * w * float(df["division size (micron)"].median())})

def nearest(rows, mu):
    return min(rows, key=lambda r: abs(r["mu_per_h"] - mu))

for r in ecoli_rows:
    if r.get("mu_per_h") is None:
        continue
    s = nearest(si_rows, r["mu_per_h"])
    r["si_condition"] = s["condition"]
    r["V_star_fL_per_ori"] = s["init_vol_per_ori_fL"]
    r["V_div_fL"] = s["div_vol_fL"]

# 3. S scenarios and derived c = a - S/V* for DNA initiation.
S_scenarios = {
    "oriC_R_boxes": 5,          # R1-R4 + R5, within 250 bp of oriC (Kitagawa source data)
    "oriC_10kb": 12,            # DnaA boxes within 10 kb of oriC
    "ChIP_bound_regions": 90,   # Stringer et al. 2024, LB exponential
    "all_genome_boxes": 775,    # Kitagawa/Olivi 2025 source data, MG1655
}
ecoli_cal = []
for r in ecoli_rows:
    if "V_star_fL_per_ori" not in r:
        continue
    row = dict(r)
    row["c_nM"] = {k: r["DnaA_nM"] - S / (AVOGADRO * r["V_star_fL_per_ori"] * FL_PER_L) * 1e9
                   for k, S in S_scenarios.items()}
    # DnaA molecules per origin share at initiation: c[M] * V[L] * N_A
    row["DnaA_per_ori_share"] = r["DnaA_nM"] * 1e-9 * AVOGADRO * r["V_star_fL_per_ori"] * FL_PER_L
    # bound fraction of DnaA from single-particle tracking (Olivi et al. 2025):
    # 75 +/- 2 % slow, 67 +/- 3 % intermediate, 55 +/- 7 % fast growth
    mu = r.get("mu_per_h") or 0.0
    bf = (0.75, 0.02) if mu < 0.5 else (0.67, 0.03) if mu < 1.0 else (0.55, 0.07)
    row["DnaA_bound_fraction"] = bf[0]
    row["DnaA_bound_fraction_sd"] = bf[1]
    row["DnaA_bound_per_ori"] = bf[0] * row["DnaA_per_ori_share"]
    row["boxes_per_DnaA_cell"] = 775 / r["DnaA_copies"] if r["DnaA_copies"] else None
    ecoli_cal.append(row)

# ---------------------------------------------------------------- S. cerevisiae
# Zheng et al. 2026 (PNAS): copy numbers and chromatin-bound numbers.
yeast_inputs = {
    "V_star_fL": 30.0, "V_star_sd_fL": 5.0,
    "Whi5_copies": 300.0, "Whi5_bound_at_start": 102.1, "Whi5_bound_sd": 32.8,
    "SBF_copies_small_fL": 50.0, "SBF_copies_large_fL": 125.0,
    "SBF_bound_small": 39.9, "SBF_bound_large": 99.8, "SBF_bound_sd": 12.4,
    "SCB_promoters": 200, "SCB_sites_range": [200, 400],
}
yi = yeast_inputs
free = yi["Whi5_copies"] - yi["Whi5_bound_at_start"]
yeast_cal = {
    **yi,
    "Whi5_free_at_start": free,
    "a_nM": nM(yi["Whi5_copies"], yi["V_star_fL"]),
    "c_nM": nM(free, yi["V_star_fL"]),
    "a_minus_c_nM": nM(yi["Whi5_bound_at_start"], yi["V_star_fL"]),
    # V*(S) = S/(a-c); (a-c) is fixed by the measured bound Whi5 and V*
    "V_star_from_sites_fL": {
        str(S): S / (nM(yi["Whi5_bound_at_start"], yi["V_star_fL"]) / 1.66) for S in [100, 200, 400]
    },
    "note": "V* for daughter Start; bound Whi5 at <30 fL from Fig 3C; copy numbers Fig 3B.",
}

result = {
    "conversion": "1 molecule in 1 fL = 1.66 nM",
    "ecoli_dnaa": {
        "proteome_source": "Schmidt et al. 2016, Table S6/S23",
        "initiation_source": "Si et al. 2019, initiation size per ori",
        "S_scenarios": S_scenarios,
        "rows": ecoli_cal,
    },
    "yeast_whi5": yeast_cal,
}

# Sensitivity to the absolute DnaA abundance: proteomics gives 46-134 copies/cell,
# older immunoblot/fluorescence estimates give ~1000-2500 (Katayama 1998; Fujimitsu 2009;
# Regev 2012). Cell volume 2.84 fL (Schmidt glucose). V* 0.55 fL (Si2019 glucose).
lit_copies = [1000, 2500]
cell_vol = 2.84
Vstar = 0.55
lit_sens = {}
for n in lit_copies:
    a = nM(n, cell_vol)
    lit_sens[str(n)] = {"a_nM": a,
                        "c_nM": {k: a - S / (AVOGADRO * Vstar * FL_PER_L) * 1e9 for k, S in S_scenarios.items()},
                        "boxes_per_DnaA": S_scenarios["all_genome_boxes"] / n}
result["ecoli_dnaa"]["literature_abundance_sensitivity"] = {
    "DnaA_copies_per_cell": lit_copies,
    "source": "Katayama et al. 1998 Cell 94:431; Fujimitsu et al. 2009 Genes Dev 23:1221; Regev et al. 2012 PLoS ONE 7:e36441 (about 1000-2500 molecules per cell)",
    "cell_volume_fL": cell_vol, "V_star_fL": Vstar, "values": lit_sens}
OUT.write_text(json.dumps(result, indent=1, default=float))
print(f"wrote {OUT}")

print("\nE. coli DnaA calibration (a = [DnaA], V* = initiation volume per ori)")
print(f"{'medium':14s} {'mu':>4s} {'V* fL':>6s} {'DnaA/cell':>9s} {'a nM':>6s} {'DnaA/ori':>8s} "
      + " ".join(f"c[{k}]" for k in S_scenarios))
for r in ecoli_cal:
    print(f"{r['condition']:14s} {r['mu_per_h']:4.2f} {r['V_star_fL_per_ori']:6.2f} "
          f"{r['DnaA_copies']:9.1f} {r['DnaA_nM']:6.1f} {r["DnaA_per_ori_share"]:8.1f} "
          + " ".join(f"{r['c_nM'][k]:8.1f}" for k in S_scenarios))

print("\nS. cerevisiae Whi5/SBF calibration")
for k, v in yeast_cal.items():
    if isinstance(v, float):
        print(f"  {k:26s} {v:.3g}")
    else:
        print(f"  {k:26s} {v}")
