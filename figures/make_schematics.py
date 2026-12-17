#!/usr/bin/env python3
"""Schematic figures for the CellSize pre-draft, in the style of the Draft.md nested-CA figure."""
import os
import re
import textwrap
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
from matplotlib.patches import FancyBboxPatch, FancyArrowPatch, Rectangle

here = os.path.dirname(os.path.abspath(__file__))

C = {
    "blue":   ("#2f6fb3", "#e8f1fb", "#1f4e79"),
    "green":  ("#2e8b57", "#e8f6ee", "#1d5c3a"),
    "orange": ("#d9772f", "#fff1e6", "#8a4515"),
    "purple": ("#7b4fa8", "#f3ecfb", "#4e2d70"),
    "red":    ("#c0392b", "#fdeaea", "#7c2018"),
    "teal":   ("#008b8b", "#e6f6f6", "#005b5b"),
    "pink":   ("#c2185b", "#fce8f0", "#7d0e39"),
    "gray":   ("#666666", "#f4f4f4", "#333333"),
}


def canvas(w=10.0, h=6.2):
    fig, ax = plt.subplots(figsize=(w, h))
    ax.set_xlim(0, w)
    ax.set_ylim(0, h)
    ax.set_aspect("equal")
    ax.axis("off")
    fig.patch.set_facecolor("#fdfdfd")
    return fig, ax


def box(ax, x, y, w, h, title=None, body=(), color="blue", fs=8.2, tfs=9.6, lw=1.5):
    edge, face, tcol = C[color]
    ax.add_patch(FancyBboxPatch((x, y), w, h,
                                boxstyle="round,pad=0.012,rounding_size=0.035",
                                linewidth=lw, edgecolor=edge, facecolor=face, zorder=2))
    ty = y + h - 0.10
    if title:
        ax.text(x + 0.10, ty, title, fontsize=tfs, fontweight="bold",
                color=tcol, va="top", ha="left", zorder=3)
        ty -= 0.20
    width = max(12, int(w * (14.0 if fs <= 8.2 else 13.0)))
    for para in body:
        para = para.replace("`", "")
        masked = re.sub(r"\$[^$]*\$", lambda m: m.group(0).replace(" ", "\x00"), para)  # never wrap inside math
        wrapped = textwrap.fill(masked, width=width, break_on_hyphens=False).replace("\x00", " ")
        ax.text(x + 0.10, ty, wrapped, fontsize=fs, color="#222222",
                va="top", ha="left", linespacing=1.28, zorder=3)
        ty -= 0.165 * (wrapped.count("\n") + 1) + 0.04


def arrow(ax, x1, y1, x2, y2, color="#444444", style="-|>", lw=1.3, ms=11, ls="-"):
    ax.add_patch(FancyArrowPatch((x1, y1), (x2, y2), arrowstyle=style,
                                mutation_scale=ms, linewidth=lw,
                                color=color, linestyle=ls, zorder=1,
                                shrinkA=2, shrinkB=2))


def panel_title(ax, x, y, text):
    ax.text(x, y, text, fontsize=12.5, fontweight="bold", color="#111111",
            va="top", ha="left")


def save(fig, name):
    fig.canvas.draw()
    r = fig.canvas.get_renderer()
    ax = fig.axes[0]
    xlim, ylim = ax.get_xlim(), ax.get_ylim()
    bad = []
    for t in ax.texts:
        bb = t.get_window_extent(renderer=r).transformed(ax.transData.inverted())
        if (bb.x0 < xlim[0] - 0.02 or bb.x1 > xlim[1] + 0.02 or
                bb.y0 < ylim[0] - 0.02 or bb.y1 > ylim[1] + 0.02):
            bad.append((t.get_text()[:50], round(bb.x0, 2), round(bb.x1, 2),
                        round(bb.y0, 2), round(bb.y1, 2)))
    if bad:
        print("OVERFLOW", name, bad)
    out = os.path.join(here, name + ".pdf")
    fig.savefig(out, bbox_inches="tight", facecolor=fig.get_facecolor())
    fig.savefig(out.replace(".pdf", ".png"), dpi=170, bbox_inches="tight",
                facecolor=fig.get_facecolor())
    plt.close(fig)
    print("wrote", out)


# ---------------------------------------------------------------- Figure 2
def fig_nested_reference():
    fig, ax = canvas(10.0, 6.0)
    panel_title(ax, 0.15, 5.85, "A. Nested biological CA: where the size reference can come from")

    box(ax, 0.20, 4.15, 5.35, 1.35, r"Level $L=2$: tissue / organ patch  $\mathcal{A}^{(2)}$",
        ["Boundary conditions: mechanics, morphogens, gap junctions.",
         r"Reference can be imposed from above: $R_2$ (effective $c_{\mathrm{eff}}$)."], "purple")
    box(ax, 0.20, 2.35, 5.35, 1.35, r"Level $L=1$: single cell  $\mathcal{A}^{(1)}$",
        [r"Volume $V$ is the extensive variable; the local rule reads $\Pi(s)$.",
         r"Set point: $V^*=R/(c^*-k)$."], "green")
    box(ax, 0.20, 0.55, 5.35, 1.35, r"Level $L=0$: molecule / complex  $\mathcal{A}^{(0)}$",
        ["Fixed counts: DNA sites, ring subunits, organelle contacts.",
         r"Reference can be projected from below: $R_0$."], "orange")

    for y1, y2, lab in ((4.15, 3.70, r"$\Pi^{(1\to2)}$"), (2.35, 1.90, r"$\Pi^{(0\to1)}$")):
        arrow(ax, 2.10, y1, 2.10, y2, color="#7b4fa8")
        arrow(ax, 2.55, y2, 2.55, y1, color="#7b4fa8")
        ax.text(2.33, (y1 + y2) / 2 - 0.02, lab, fontsize=8.5, ha="center", va="center",
                color="#4e2d70", bbox=dict(boxstyle="round,pad=0.12", fc="white", ec="none"))

    box(ax, 5.85, 4.15, 3.95, 1.35, "Reference sources",
        [r"$R_0$: template count (DNA, ring, organelle)",
         r"$R_1$: birth state $\beta V_b$ (history)",
         r"$R_2$: boundary $c_{\mathrm{eff}}$ (tissue)"], "blue")
    box(ax, 5.85, 2.35, 3.95, 1.35, "Why a reference is forced",
        [r"A concentration rule is scale invariant:",
         r"$N\geq cV \Leftrightarrow \lambda N\geq c\lambda V$.",
         r"A fixed count: $N^*\geq\lambda V \Leftrightarrow N^*/\lambda\geq V$."], "red")
    box(ax, 5.85, 0.55, 3.95, 1.35, "Two limits, kept separate",
        [r"Static: $V^*=R/(c^*-k)$.",
         r"Return map: $b'=\left(1-\beta/k\right)b/2+N^*/(2k)$.",
         "They assign different multipliers to the same $\\beta$."], "teal")
    save(fig, "fig1_nested_reference")


# ---------------------------------------------------------------- Figure 3
def fig_one_automaton():
    fig, ax = canvas(10.0, 6.0)
    panel_title(ax, 0.15, 5.85, "A. One counting automaton, three classical regimes")

    box(ax, 0.25, 4.30, 3.05, 1.20, "Sizer", [r"$b'=S/2$", r"multiplier $0$"], "blue")
    box(ax, 3.47, 4.30, 3.05, 1.20, "Adder", [r"$b'=(b+\Delta)/2$", r"multiplier $1/2$"], "green")
    box(ax, 6.69, 4.30, 3.05, 1.20, "Timer", [r"$b'=g\,b/2$", r"multiplier $g/2$"], "orange")

    box(ax, 0.25, 2.75, 9.49, 1.10, "The shared automaton",
        [r"$dV/dt=\mu V$,   $dN/dt=\pi V^{\alpha}-\delta N$;   divide at $N\geq N^*$ or $\max(0,N-S)\geq cV$."],
        "gray", fs=8.8, tfs=10.5)

    box(ax, 0.25, 0.90, 4.60, 1.55, r"Accumulation limit ($\delta\to0$)",
        [r"$C=\alpha\mu N^*/(2\pi)$",
         r"$V^*=\left(C/(2^{\alpha}-1)\right)^{1/\alpha}$", r"multiplier $2^{-\alpha}$",
         r"$\alpha=1$: adder; $\alpha=2$: sizer-like."], "teal")
    box(ax, 5.14, 0.90, 4.60, 1.55, r"Titration limit ($\delta\gg\mu$)",
        [r"$V^*=S/(a-c)$,  $a=\pi/\delta$",
         "multiplier $0$ (`sizer_contraction`)",
         r"Set point fixed by the template $S$."], "pink")

    for x in (1.77, 5.00, 8.22):
        arrow(ax, x, 3.85, x, 4.30, color="#555555")
    arrow(ax, 2.55, 2.75, 2.55, 2.45, color="#008b8b")
    arrow(ax, 7.44, 2.75, 7.44, 2.45, color="#c2185b")
    save(fig, "fig3_one_automaton")


# ---------------------------------------------------------------- Figure 4
def fig_division():
    fig, ax = canvas(10.0, 5.8)
    panel_title(ax, 0.15, 5.65, "A. Division bookkeeping: the factor that fixes the adder increment")

    box(ax, 0.25, 3.85, 2.30, 1.25, "Birth", [r"$V_b$", r"$N_b=\beta V_b$"], "green")
    box(ax, 3.05, 3.85, 3.50, 1.25, "Growth and accumulation",
        [r"$dN/dt=\pi V$  ($\alpha=1$)", r"$\Delta N=(\pi/\mu)(V_d-V_b)$"], "blue")
    box(ax, 7.05, 3.85, 2.70, 1.25, "Division", [r"$V_d$,  $N_d=N^*$"],
        "red")
    arrow(ax, 2.55, 4.47, 3.05, 4.47, color="#444444")
    arrow(ax, 6.55, 4.47, 7.05, 4.47, color="#444444")

    box(ax, 0.25, 1.95, 4.40, 1.40, "Symmetric partition ($p=1/2$)",
        [r"$N_b=N_d/2=N^*/2$",
         r"$\Rightarrow\ \Delta V=\mu N^*/(2\pi)$",
         r"$\Rightarrow\ V^*$ (birth) $=\mu N^*/(2\pi)$"], "teal")
    box(ax, 4.85, 1.95, 4.90, 1.40, "Convention warning",
        [r"If $N^*$ is the *increment* above the inherited count, the $2$ is absorbed:",
         r"$\Delta V=\mu N^*/\pi$.",
         "Both conventions are self-consistent; mixing them is the error."], "orange")

    box(ax, 0.25, 0.35, 4.40, 1.15, "Asymmetric partition $p$",
        [r"fixed point $p\Delta/(1-p)$",
         r"at $p=1/2$ this is $\Delta$, not $\Delta/2$."], "purple")
    box(ax, 4.85, 0.35, 4.90, 1.15, "Lean checks",
        ["`adder_increment_half_threshold`, `asymAdder_half_eq_adder`,",
         "`adder_fixed_point_is_Delta`  (`checks/Corrections.lean`)."], "green")
    save(fig, "fig2_division_bookkeeping")


# ---------------------------------------------------------------- Figure 5
def fig_origin_calibration():
    fig, ax = canvas(10.0, 6.0)
    panel_title(ax, 0.15, 5.85, "A. Per-origin calibration: the count that is divided by the number of origins")

    # cell cartoon
    ax.add_patch(FancyBboxPatch((0.35, 3.55), 3.60, 1.05,
                                boxstyle="round,pad=0.02,rounding_size=0.30",
                                linewidth=2.0, edgecolor="#666666", facecolor="#f4f4f4"))
    for i, x in enumerate((0.95, 1.55, 2.15, 2.75)):
        ax.plot([x], [4.07], marker="o", ms=8, color="#c0392b", zorder=5)
    ax.text(2.15, 3.72, "one cell, $n=4$ origins", fontsize=8.5, ha="center", color="#333333")
    ax.text(0.35, 3.30, r"$V^*$ is measured per origin;  $S_{\mathrm{cell}}$ is counted per cell.",
            fontsize=8.5, color="#333333")

    box(ax, 4.45, 3.55, 5.30, 1.05, "Conversion",
        [r"$S_{\mathrm{ori}}=S_{\mathrm{cell}}/n$,   $c=a-(S_{\mathrm{ori}}/V^*)\times1.661$ nM.",
         r"Origins per cell (Olivi 2025): $n=1.78$ slow, $3.75$ intermediate, $4.82$ fast."],
        "blue", fs=8.0)

    # table
    x0, y0, cw, rh = 0.50, 0.35, 1.55, 0.46
    rows = [("$S$ (cell)", "$n=1.78$", "$n=3.75$", "$n=4.82$"),
            ("5 (oriC)", "+24.5", "+24.5", "+24.5"),
            ("12 (10 kb)", "-1.5", "-1.5", "-1.5"),
            ("90 (ChIP)", "-145", "-46", "-26"),
            ("775 (genome)", "-1580", "-724", "-555")]
    colors = [["#f0f0f0"] * 4,
              ["#d9f0e0"] * 4,
              ["#fff0c8"] * 4,
              ["#fadbd8"] * 4,
              ["#fadbd8"] * 4]
    for r, row in enumerate(rows):
        for j, txt in enumerate(row):
            x = x0 + j * cw
            y = y0 + (len(rows) - 1 - r) * rh
            ax.add_patch(Rectangle((x, y), cw, rh, facecolor=colors[r][j],
                                   edgecolor="#bbbbbb", lw=0.8))
            ax.text(x + cw / 2, y + rh / 2, txt, ha="center", va="center",
                    fontsize=8.4, fontweight="bold" if r == 0 else "normal")

    box(ax, 7.20, 0.35, 2.55, 2.30, "Readings",
        [r"$a=43$ nM, $V^*=0.447$ fL.",
         "Red: $c<0$; amber: marginal; green: $c>0$.",
         r"With $1000$–$2500$ DnaA copies, $S=775$ can become positive at intermediate/fast growth.",
         r"Only the oriC R-box cluster is robustly positive at proteomic abundance."],
        "teal", fs=7.9)
    save(fig, "fig6_origin_calibration")


# ---------------------------------------------------------------- Figure 6
def fig_lean_surface():
    fig, ax = canvas(10.0, 6.0)
    panel_title(ax, 0.15, 5.85, "A. Lean 4 verification surface (138 audited theorems)")

    mods = [("SizeControl", "32", "blue"), ("ScaleInvariance", "14", "green"),
            ("Locality", "4", "orange"), ("SizeDeterminants", "37", "purple")]
    for i, (name, n, col) in enumerate(mods):
        box(ax, 0.25 + i * 2.45, 4.25, 2.25, 1.10, name, [f"{n} public theorems"], col, fs=8.4)

    box(ax, 0.25, 2.85, 9.50, 1.05, "Comparator surface (Challenge.lean / Solution.lean)",
        ["138 statements: 121 discharged by direct citation, 17 re-proved over independent definitions.",
         "comparator.json permits exactly {propext, Quot.sound, Classical.choice}; verdict \"Your solution is okay!\"."],
        "gray", fs=8.2)

    # bottom pass bar, in the style of the Draft figure's partition bar
    labels = [("lean\n(leanchecker-paranoid)", 2.0, "#7fb3d5"),
              ("nanoda", 1.6, "#82c8a0"),
              ("lean4lean", 1.6, "#f5b27a"),
              ("con-leche", 1.6, "#b8a0d8"),
              ("con-ron", 1.6, "#e88aa5")]
    x = 0.25
    for lab, w, col in labels:
        ax.add_patch(Rectangle((x, 1.25), w, 0.65, facecolor=col, edgecolor="white", lw=2))
        ax.text(x + w / 2, 1.575, "PASS", ha="center", va="center", fontsize=9, fontweight="bold")
        ax.text(x + w / 2, 1.05, lab, ha="center", va="top", fontsize=6.6, color="#333333")
        x += w

    box(ax, 0.25, 0.20, 6.15, 0.65, None,
        ["Strict hygiene: 0 comments, 0 `sorry` in proofs, 0 custom axioms, axiom closure {propext, Quot.sound, Classical.choice}."],
        "green", fs=7.6)
    box(ax, 6.65, 0.20, 3.10, 0.65, None,
        ["checks/Corrections.lean: 11; checks/OpenItems.lean: 40 (in the suite)."],
        "teal", fs=7.6)
    save(fig, "fig5_lean_surface")


if __name__ == "__main__":
    fig_nested_reference()
    fig_one_automaton()
    fig_division()
    fig_origin_calibration()
    fig_lean_surface()
