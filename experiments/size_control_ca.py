#!/usr/bin/env python3
"""
Integer-state grow-and-divide cellular automaton for cell-size control.

The cell is a 1D lattice of `V` nodes (volume).  Each tick:
  * growth:     new nodes are appended at the membrane (local),
  * production: nodes update an integer initiator counter by a local rule,
  * decision:   a threshold is read from the conserved total counter.
On division the lattice is cut and the counters are partitioned with it
(well-mixed, i.e. proportionally to the daughter volumes, with optional noise).

The state is integer-valued (fixed point, scale 1000). Partition fractions and
the LCG noise use floating point; randomness is a small deterministic LCG, so
results are reproducible bit for bit.

Modes
-----
count (accumulator):  divide when total initiator I >= Nstar.
                      production exponent alpha = 0, 1, 2:
                        alpha = 0 -> timer, alpha = 1 -> adder, alpha > 1 -> sizer-like.
titration:            free initiator = max(0, I - S), I turned over at rate delta;
                      divide when free >= c * V.  Large delta -> sizer.
timer:                divide after a fixed number of ticks.

Outputs results.json + summary.txt next to this script.
"""

import json
import os
import math

SCALE = 1000


class LCG:
    def __init__(self, seed=123456789):
        self.s = seed

    def next(self, m):
        self.s = (1103515245 * self.s + 12345) % (1 << 31)
        return self.s % m if m > 0 else 0

    def uniform(self):
        return self.next(1 << 20) / float(1 << 20)


class Cell:
    __slots__ = ("nodes", "sites")

    def __init__(self, volume, sites=0):
        self.nodes = [0] * max(1, volume)
        self.sites = sites

    @property
    def volume(self):
        return len(self.nodes)

    @property
    def initiator(self):
        return sum(self.nodes)

    def grow(self, mu):
        """Append nodes at the membrane: dV = mu * V (fixed point mu/1000)."""
        add = max(1, (self.volume * mu) // SCALE)
        self.nodes.extend([0] * add)

    def produce(self, alpha, k):
        n = len(self.nodes)
        if alpha == 0:
            # a fixed total production, carried uniformly (the timer's stable factor)
            q, r = divmod(k, n)
            for i in range(n):
                self.nodes[i] += q + (1 if i < r else 0)
        elif alpha == 1:
            for i in range(n):
                self.nodes[i] += k
        elif alpha == 2:
            # cooperative production: each node produces in proportion to the
            # global density (mean-field readout of the L=0 sub-automaton)
            inc = (k * n) // SCALE
            for i in range(n):
                self.nodes[i] += inc
        else:
            raise ValueError(alpha)

    def turnover(self, delta):
        for i in range(len(self.nodes)):
            self.nodes[i] = max(0, self.nodes[i] - (self.nodes[i] * delta) // SCALE)

    @staticmethod
    def _fill(nodes, amount):
        m = len(nodes)
        if m == 0:
            return
        q, r = divmod(amount, m)
        for i in range(m):
            nodes[i] = q + (1 if i < r else 0)

    def divide(self, frac, rng, noise=0.0):
        """Cut the lattice at fraction `frac` and partition counters
        proportionally (well-mixed), with optional symmetric noise."""
        n = len(self.nodes)
        h = max(1, min(n - 1, int(round(n * frac)))) if n > 1 else 1
        left, right = self.nodes[:h], self.nodes[h:]
        total = sum(left) + sum(right)
        f = frac
        if noise:
            f += (rng.uniform() - 0.5) * noise
            f = min(0.95, max(0.05, f))
        i1 = int(total * f)
        self._fill(left, i1)
        self._fill(right, total - i1)
        c1 = Cell(0); c1.nodes = left
        c2 = Cell(0); c2.nodes = right
        return c1, c2


def run_lineage(mode, params, generations=400, burn=100, seed=7, asym=None):
    rng = LCG(seed)
    if mode == "count":
        cell = Cell(params.get("v0", 20))
    elif mode == "titration":
        cell = Cell(params.get("v0", 20), sites=params["S"])
    else:
        cell = Cell(params.get("v0", 200))
    rec = []
    for gen in range(generations):
        vb = cell.volume
        ib = cell.initiator
        age = 0
        noise = params.get("noise", 0)
        while True:
            age += 1
            cell.grow(params["mu"])
            if mode == "count":
                cell.produce(params["alpha"], params["k"])
                thr = params["Nstar"]
                if noise:
                    thr += rng.next(2 * noise + 1) - noise
                if cell.initiator >= thr:
                    break
            elif mode == "titration":
                cell.produce(1, params["k"])
                cell.turnover(params["delta"])
                free = max(0, cell.initiator - cell.sites)
                if free * SCALE >= params["c"] * cell.volume:
                    break
            elif mode == "timer":
                tau = params["tau"]
                if noise:
                    tau += rng.next(2 * noise + 1) - noise
                if age >= tau:
                    break
            else:
                raise ValueError(mode)
            if age > 200000:
                raise RuntimeError("no division (unbounded)")
        vd = cell.volume
        if gen >= burn:
            rec.append({"vb": vb, "vd": vd, "added": vd - vb, "tau": age,
                        "ib": ib})
        frac = 0.5 if asym is None else asym / SCALE
        cell, _ = cell.divide(frac, rng, noise=params.get("pnoise", 0.0))
        if mode == "titration":
            cell.sites = params["S"]
    return rec


def slope(xs, ys):
    n = len(xs)
    if n < 2:
        return float("nan")
    mx = sum(xs) / n
    my = sum(ys) / n
    sxx = sum((x - mx) ** 2 for x in xs)
    if sxx == 0:
        return float("nan")
    return sum((x - mx) * (y - my) for x, y in zip(xs, ys)) / sxx


def summarize(rec):
    vd = [r["vd"] for r in rec]
    vb = [r["vb"] for r in rec]
    ad = [r["added"] for r in rec]
    mean = sum(vd) / len(vd)
    sd = math.sqrt(sum((x - mean) ** 2 for x in vd) / len(vd))
    return {
        "n": len(rec),
        "mean_vd": mean,
        "cv_vd": sd / mean if mean else float("nan"),
        "mean_vb": sum(vb) / len(vb),
        "mean_added": sum(ad) / len(ad),
        "slope_added_vs_vb": slope(vb, ad),
        "slope_vd_vs_vb": slope(vb, vd),
        "mean_tau": sum(r["tau"] for r in rec) / len(rec),
    }


def main():
    out = {}
    cases = {
        "accum_alpha0_timer": ("count", {"mu": 20, "alpha": 0, "k": 43, "Nstar": 3000, "noise": 150, "v0": 100, "pnoise": 0.0}, None),
        "accum_alpha1_adder": ("count", {"mu": 20, "alpha": 1, "k": 3, "Nstar": 30000, "noise": 1500, "pnoise": 0.2}, None),
        "accum_alpha2_sizer": ("count", {"mu": 20, "alpha": 2, "k": 1000, "Nstar": 30000, "noise": 1500, "pnoise": 0.2}, None),
        "titration_fast_sizer": ("titration", {"mu": 20, "k": 1, "delta": 900, "S": 500, "c": 10, "pnoise": 0.2}, None),
        "timer_fixed": ("timer", {"mu": 20, "tau": 37, "noise": 5, "v0": 200}, None),
        "adder_asym_p40": ("count", {"mu": 20, "alpha": 1, "k": 3, "Nstar": 30000, "noise": 1500, "pnoise": 0.2}, 400),
    }
    for name, (mode, params, asym) in cases.items():
        rec = run_lineage(mode, params, generations=500, burn=100, asym=asym)
        out[name] = {"mode": mode, "params": params, "asym": asym,
                     "summary": summarize(rec)}
    # ploidy sweep in the titration (sizer) regime
    ploidy = {}
    for S in (250, 500, 1000, 2000):
        rec = run_lineage("titration", {"mu": 20, "k": 1, "delta": 900,
                                       "S": S, "c": 10, "pnoise": 0.2},
                          generations=300, burn=100)
        ploidy[S] = summarize(rec)["mean_vd"]
    out["ploidy_sweep"] = ploidy
    # turnover sweep in the titration regime: the same free-concentration rule
    # interpolates between an integrating (adder-like) and a sizer regime
    turnover = {}
    for delta in (5, 50, 200, 900):
        rec = run_lineage("titration", {"mu": 20, "k": 1, "delta": delta,
                                       "S": 5000, "c": 10, "pnoise": 0.2},
                          generations=300, burn=100)
        turnover[delta] = summarize(rec)
    out["turnover_sweep"] = turnover
    # growth-rate sweep in the adder regime
    growth = {}
    for mu in (10, 20, 30, 40):
        rec = run_lineage("count", {"mu": mu, "alpha": 1, "k": 3,
                                    "Nstar": 300000, "noise": 15000,
                                    "pnoise": 0.2, "v0": 200},
                          generations=200, burn=50)
        growth[mu] = summarize(rec)["mean_vd"]
    out["growth_sweep"] = growth
    here = os.path.dirname(os.path.abspath(__file__))
    with open(os.path.join(here, "results.json"), "w") as f:
        json.dump(out, f, indent=2)
    with open(os.path.join(here, "summary.txt"), "w") as f:
        for k, v in out.items():
            f.write(f"{k}: {json.dumps(v)}\n")
    for k, v in out.items():
        print(k, v if k in ("ploidy_sweep", "growth_sweep", "turnover_sweep") else v["summary"])


if __name__ == "__main__":
    main()
