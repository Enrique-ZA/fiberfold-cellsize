#!/usr/bin/env python3
"""Figure 1 of the CellSize pre-draft: return-map regimes and the reference set point."""
import os
import matplotlib
matplotlib.use("Agg")

# House style: match the typeset manuscript (Liberation Sans = Helvetica metrics for headings, STIX math), no DejaVu.
matplotlib.rcParams.update({
    "font.family": "sans-serif",
    "font.sans-serif": ["Liberation Sans", "Arimo", "DejaVu Sans"],
    "mathtext.fontset": "custom",
    "mathtext.rm": "Liberation Sans",
    "mathtext.cal": "STIXGeneral:italic",
    "mathtext.sf": "Liberation Sans",
    "mathtext.tt": "Liberation Sans",
    "mathtext.it": "Liberation Sans:italic",
    "mathtext.bf": "Liberation Sans:bold",
    "mathtext.fallback": "stix",
    "pdf.fonttype": 42,
    "axes.unicode_minus": True,
})
import matplotlib.pyplot as plt
import numpy as np

here = os.path.dirname(os.path.abspath(__file__))

fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(9.2, 3.6))

# Panel A: birth-size return maps.
b = np.linspace(0.0, 4.0, 400)
S, Delta, g = 2.0, 1.0, 2.2
ax1.plot(b, b, color="0.6", lw=1, ls="--", label=r"$b'=b$")
ax1.plot(b, np.full_like(b, S / 2), label=r"sizer: $S/2$")
ax1.plot(b, (b + Delta) / 2, label=r"adder: $(b+\Delta)/2$")
ax1.plot(b, g * b / 2, label=r"timer: $g\,b/2$")
ax1.set_xlim(0, 4)
ax1.set_ylim(0, 4)
ax1.set_xlabel(r"birth size $b_n$")
ax1.set_ylabel(r"next birth size $b_{n+1}$")
ax1.set_title("A. Return maps")
ax1.legend(fontsize=7, frameon=False)
ax1.spines[["top", "right"]].set_visible(False)

# Panel B: set point V* = 1.661 S/(a - c) with a = 43 nM.
c = np.linspace(0.0, 41.5, 500)
a = 43.0
for S in (5, 12):
    ax2.plot(c, 1.661 * S / (a - c), label=fr"$S={S}$")
ax2.axhspan(0.40, 0.66, color="0.85", zorder=0, label="measured $V^*$ (oriC)")
ax2.axvline(a, color="0.5", lw=1, ls=":")
ax2.text(a - 1.2, 2.8, r"$c\to a$", ha="right", fontsize=7, color="0.4")
ax2.set_xlim(0, 42)
ax2.set_ylim(0, 3.0)
ax2.set_xlabel(r"critical concentration $c$ (nM)")
ax2.set_ylabel(r"$V^*$ (fL)")
ax2.set_title(r"B. $V^* = 1.661\,S/(a-c)$, $a=43$ nM")
ax2.legend(fontsize=7, frameon=False)
ax2.spines[["top", "right"]].set_visible(False)

fig.tight_layout()
out = os.path.join(here, "fig4_return_maps_and_setpoint.pdf")
fig.savefig(out, bbox_inches="tight")
fig.savefig(out.replace(".pdf", ".png"), dpi=160, bbox_inches="tight")
print("wrote", out)
