#!/usr/bin/env python3
"""Reference-candidate evidence from public datasets.

For each candidate reference R (DNA sites, nuclear volume, ring stoichiometry,
tissue boundary) this script reads an already-downloaded public dataset and
reports the dimensionless statistic that discriminates the candidate:
log-log scaling slopes and return-map slopes.  All numbers are EXECUTED
(recomputed here) and written to reference_candidates.json.

Run:  CellSize/tools/.venv/bin/python CellSize/experiments/reference_candidates.py
"""
import glob
import json
import os
import re

import numpy as np
import pandas as pd

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DATA = os.path.join(ROOT, "data")
OUT = {}

try:
    from scipy import stats
except Exception:  # pragma: no cover
    stats = None


def loglog(x, y):
    x = np.asarray(x, float)
    y = np.asarray(y, float)
    m = np.isfinite(x) & np.isfinite(y) & (x > 0) & (y > 0)
    if m.sum() < 3:
        return None
    lx, ly = np.log10(x[m]), np.log10(y[m])
    slope, intercept = np.polyfit(lx, ly, 1)
    r = float(np.corrcoef(lx, ly)[0, 1])
    return {"n": int(m.sum()), "slope": float(slope), "r_loglog": r}


def pearson(x, y):
    x = np.asarray(x, float)
    y = np.asarray(y, float)
    m = np.isfinite(x) & np.isfinite(y)
    if m.sum() < 3:
        return None
    return {"n": int(m.sum()), "r": float(np.corrcoef(x[m], y[m])[0, 1])}


# ---------------------------------------------------------------- E. coli
def ecoli_return_map():
    base = os.path.join(DATA, "junlab_ecoli")
    files = glob.glob(os.path.join(base, "*", "*.txt"))
    res = {}
    for f in sorted(files):
        cond = os.path.splitext(os.path.basename(f))[0]
        raw = open(f, "r", errors="replace").read().replace("\r", "\n")
        rows = [ln for ln in raw.split("\n") if ln.strip()]
        if not rows:
            continue
        hdr = rows[0].split("\t")
        data = [r.split("\t") for r in rows[1:] if len(r.split("\t")) == len(hdr)]
        df = pd.DataFrame(data, columns=hdr).apply(pd.to_numeric, errors="coerce")
        sb, sd = df["s_b_um_ss"], df["s_d_um_ss"]
        m = sb.notna() & sd.notna()
        if m.sum() < 10:
            continue
        p = np.polyfit(sb[m], sd[m], 1)
        res[cond] = {
            "n_cycles": int(m.sum()),
            "slope_division_vs_birth": float(p[0]),
            "intercept_um": float(p[1]),
            "mean_birth_um": float(sb[m].mean()),
            "mean_division_um": float(sd[m].mean()),
            "mean_added_um": float((sd[m] - sb[m]).mean()),
            "cv_added": float((sd[m] - sb[m]).std() / (sd[m] - sb[m]).mean()),
            "r_birth_division": float(np.corrcoef(sb[m], sd[m])[0, 1]),
        }
    # interpretation: slope ~ 0 sizer, ~0.5 adder, ~1 timer
    OUT["ecoli_mother_machine_return_map"] = res


# ---------------------------------------------------------------- Si2019
def si2019_initiation():
    f = os.path.join(DATA, "refsearch", "Si2019.xlsx")
    if not os.path.exists(f):
        return
    x = pd.ExcelFile(f)
    rows = []
    per = {}
    for s in x.sheet_names:
        if s == "Contents":
            continue
        df = pd.read_excel(x, sheet_name=s)
        cols = {c: c for c in df.columns}
        def col(key):
            for c in df.columns:
                if str(c).startswith(key):
                    return c
            return None
        ci, cb, cd, ca = col("initiation size per ori"), col("newborn size"), col("division size"), col("added size")
        if not (ci and cb):
            continue
        d = pd.DataFrame({
            "init": pd.to_numeric(df[ci], errors="coerce"),
            "birth": pd.to_numeric(df[cb], errors="coerce"),
            "div": pd.to_numeric(df[cd], errors="coerce") if cd else np.nan,
            "added": pd.to_numeric(df[ca], errors="coerce") if ca else np.nan,
        })
        per[s] = {
            "n": int(d["init"].notna().sum()),
            "mean_init": float(d["init"].mean()),
            "cv_init": float(d["init"].std() / d["init"].mean()),
            "mean_birth": float(d["birth"].mean()),
        }
        rows.append(d.assign(cond=s))
    if not rows:
        return
    allx = pd.concat(rows, ignore_index=True)
    p = allx.dropna(subset=["init", "birth"])
    p = p[p["birth"] > 0]
    slope = np.polyfit(p["birth"], p["init"], 1)[0] if len(p) > 10 else None
    OUT["si2019_initiation"] = {
        "conditions": per,
        "pooled": {
            "n": int(len(p)),
            "mean_init": float(p["init"].mean()),
            "cv_init": float(p["init"].std() / p["init"].mean()),
            "slope_init_vs_birth": float(slope) if slope is not None else None,
            "r_init_birth": float(np.corrcoef(p["birth"], p["init"])[0, 1]),
        },
    }


# ---------------------------------------------------------------- Whi5
def whi5_yeast():
    import h5py

    files = {
        "glucose_lowglucose_glucose_myo1_whi5": "Fig4_glucose_lowglucose_glucose_myo1_whi5.h5",
        "palatinose_glucose_palatinose_myo1_whi5": "FigS16_palatinose_glucose_palatinose_myo1_whi5.h5",
        "etoh_switch_myo1_whi5": "Fig6_live_etoh_at_triggered_switch.h5",
        "gal_switch_myo1_whi5": "FigS18_live_gal_at_triggered_switch.h5",
    }
    res = {}
    base = os.path.join(DATA, "edinburgh_swain_yeast")
    for label, fn in files.items():
        path = os.path.join(base, fn)
        if not os.path.exists(path):
            continue
        with h5py.File(path, "r") as h:
            vol = h["M/vol"][...].ravel()
            whi5 = h["M/mCherry_nucEstConv"][...].ravel()  # Whi5-mCherry
            myo1 = h["M/GFP_nucEstConv"][...].ravel()      # Myo1-GFP (ring)
        res[label] = {
            "whi5_nuc_vs_volume": loglog(vol, whi5),
            "myo1_ring_vs_volume": loglog(vol, myo1),
            "whi5_vs_myo1_pearson": pearson(whi5, myo1),
            "n_timepoints": int(np.isfinite(vol).sum()),
        }
    OUT["whi5_myo1_budding_yeast"] = res


# ---------------------------------------------------------------- KRP4
def krp4_arabidopsis():
    files = glob.glob(os.path.join(DATA, "krp4_arabidopsis", "KRP4-GFP_images", "**", "*_cell_data.csv"), recursive=True)
    frames = []
    for f in files:
        try:
            df = pd.read_csv(f, encoding="utf-8-sig")
            df["source"] = os.path.basename(os.path.dirname(f))
            frames.append(df)
        except Exception:
            continue
    if not frames:
        return
    df = pd.concat(frames, ignore_index=True)
    cellv = df["Volume (micrometers)"]
    nucv = df["Nuclear volume (cubic micrometers)G"]
    krp4 = df["Nuclear signal G"]
    krp4i = df["Nuclear signal intensity G"]
    OUT["krp4_arabidopsis"] = {
        "n_cells": int(len(df)),
        "n_images": len(frames),
        "krp4_amount_vs_cell_volume": loglog(cellv, krp4),
        "krp4_amount_vs_nuclear_volume": loglog(nucv, krp4),
        "krp4_intensity_vs_nuclear_volume": loglog(nucv, krp4i),
        "nuclear_vs_cell_volume": loglog(cellv, nucv),
    }


# ---------------------------------------------------------------- Xenopus
def xenopus():
    f = os.path.join(DATA, "nuclear_volume", "elife84360", "Figure 1-Source Data", "Figure 1-Source Data 1.csv")
    if not os.path.exists(f):
        return
    df = pd.read_csv(f)
    out = {
        "n_rows": int(len(df)),
        "nuclear_vs_cell_diameter": loglog(df["Cell_diameter_um"], df["Nuclear_volume_um3"]),
        "spindle_vs_cell_diameter": loglog(df["Cell_diameter_um"], df["Spindle_volume_um3"]),
        "chromosome_vs_cell_diameter": loglog(df["Cell_diameter_um"], df["Chromosome_volume_um3"]),
        "nuclear_vs_chromosome": loglog(df["Chromosome_volume_um3"], df["Nuclear_volume_um3"]),
    }
    OUT["xenopus_embryo_nuclear_volume"] = out


# ---------------------------------------------------------------- frog RBC
def frog_erythrocytes():
    f = os.path.join(DATA, "nuclear_volume", "frog_erythrocytes_Table2.xlsx")
    if not os.path.exists(f):
        return
    df = pd.read_excel(f, sheet_name="all")
    df = df.rename(columns=lambda c: str(c).strip())
    ca = pd.to_numeric(df["cell area (μm2)"], errors="coerce")
    na = pd.to_numeric(df["nuclear area (μm2)"], errors="coerce")
    gs = pd.to_numeric(df["Genome size (Gb)"], errors="coerce")
    out = {
        "n_rows": int(len(df)),
        "n_with_all": int((ca.notna() & na.notna() & gs.notna()).sum()),
        "nuclear_area_vs_cell_area": loglog(ca, na),
        "nuclear_area_vs_genome_size": loglog(gs, na),
        "cell_area_vs_genome_size": loglog(gs, ca),
    }
    m = ca.notna() & na.notna() & gs.notna() & (ca > 0) & (na > 0) & (gs > 0)
    if m.sum() > 10:
        lna, lca, lgs = np.log10(na[m]), np.log10(ca[m]), np.log10(gs[m])
        # partial correlation of nuclear area with cell area controlling genome size
        def resid(a, b):
            return a - np.polyval(np.polyfit(b, a, 1), b)
        out["partial_nuclear_cell_given_genome"] = float(np.corrcoef(resid(lna, lgs), resid(lca, lgs))[0, 1])
        out["partial_nuclear_genome_given_cell"] = float(np.corrcoef(resid(lna, lca), resid(lgs, lca))[0, 1])
    OUT["frog_erythrocytes"] = out


# ---------------------------------------------------------------- Allen
def allen():
    f = os.path.join(DATA, "aics_cfe_cell-features_v1.8.csv")
    if not os.path.exists(f):
        return
    df = pd.read_csv(f)
    nv = df["Nuclear Volume [fL]"]
    cv = df["Cellular Volume [fL]"]
    ns = df["Nuclear Surface Area [um^2]"]
    OUT["allen_institute_hips"] = {
        "n_cells": int(len(df)),
        "nuclear_vs_cell_volume": loglog(cv, nv),
        "nuclear_surface_vs_nuclear_volume": loglog(nv, ns),
        "cv_cell_volume": float(cv.std() / cv.mean()),
        "cv_nuclear_volume": float(nv.std() / nv.mean()),
    }


def main():
    for fn in (ecoli_return_map, si2019_initiation, whi5_yeast, krp4_arabidopsis, xenopus, frog_erythrocytes, allen):
        try:
            fn()
        except Exception as e:
            OUT.setdefault("errors", {})[fn.__name__] = repr(e)
    path = os.path.join(ROOT, "experiments", "reference_candidates.json")
    with open(path, "w") as f:
        json.dump(OUT, f, indent=1)
    print(json.dumps(OUT, indent=1))


if __name__ == "__main__":
    main()
