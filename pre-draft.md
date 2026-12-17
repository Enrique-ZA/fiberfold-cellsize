---
title: "A Non-Scaling Reference Sets Cell Size: Sizer, Adder and Timer as Regimes of One Automaton"
author: "Enrique Nelson"
email: "enriquenelson@proton.me"
date: "December 2026"
lang: en
documentclass: article
fontsize: 11pt
geometry: margin=1in
---

## Abstract

Cell size is one of the oldest open problems in quantitative biology: **how does a cell determine what size to grow to before dividing?** The Nested CA Hypothesis proposes that a biological cell is a cellular automaton (CA) whose state alphabet is carried by molecular, organellar and membrane configurations and whose rule table is carried by DNA and chromatin. A consequence of that architecture is developed here into a quantitative theory of size determination. Every local rule reads a projected state and can compare only intensive ratios; absolute size therefore requires at least one reference whose count does not scale with volume. A regulator with count $N(V) = R + kV$ read against a concentration threshold $c^{\ast}$ gives the master set point $V^{\ast} = R/(c^{\ast}-k)$; the accumulation limit with symmetric partitioning gives $\Delta V = \mu N^{\ast}/(2k)$, hence $V^{\ast} \propto \mu$, the growth law. Sizer, adder and timer are not three mechanisms but three regimes of one automaton, classified by the production exponent $\alpha$ with daughter-size contraction $2^{-\alpha}$ ($\alpha = 1$: adder, $1/2$; $\alpha = 2$: sizer-like, $1/4$; the $\alpha \to 0$ limit: timer, $1$; the cases $\alpha=1,2$ are machine-checked), or by the turnover ratio $\delta/\mu$ in the titration limit. DNA enters twice: as the rule table $\theta_{\mathrm{DNA}}$ and as the most general inherited non-scaling count $S$; ring stoichiometry and organelle templates supply further non-scaling references. The invariant, the integer-$\alpha$ classification, the scale-invariance theorem and the locality theorem are machine-checked in Lean 4: **138 public theorems** across six modules (`SizeControl.lean`, `ScaleInvariance.lean`, `Locality.lean`, `SizeDeterminants.lean`, `checks/Corrections.lean`, `checks/OpenItems.lean`), 0 `sorry` in proofs, 0 custom axioms, strict axiom closure $\{\texttt{propext}, \texttt{Quot.sound}, \texttt{Classical.choice}\}$, accepted by all five checkers/kernels (`lean`/`leanchecker-paranoid`, `nanoda`, `lean4lean`, `con-leche --verified`, `con-ron --verified`) over a $256{,}125{,}210$-byte full export. Public data anchor the direction of the theory: in $39{,}200$ human hiPSC measurements nuclear volume tracks cell volume with log–log slope $0.731$ (sublinear, not clamped); *E. coli* mother-machine lineages ($7$ media, $7{,}443$–$16{,}842$ cycles) show return-map slopes $0.77$–$1.06$ (adder-dominated); initiation mass per origin is nearly invariant within a condition (per-condition CV $0.084$–$0.123$; across-condition means $1.12$–$2.00$); KRP4 tracks nuclear/chromatin volume (slope $1.11$) rather than cell volume (slope $0.21$); and an integer-state grow-and-divide CA reproduces the template-scaling and growth-law sweeps. Quantitative calibration of $S$, $a$ and $c$ is carried out for *E. coli* DnaA at oriC and *S. cerevisiae* Whi5 at Start. Five flagship predictions, each with an explicit falsification criterion, are collected in §7, and §8 records the status of the remaining open problems.

---

## 1. Introduction: the Open Problem of Cell Size

Cells of the same type in the same medium keep a characteristic size across generations, even though growth is exponential and division is a discrete cut. The classical vocabulary for this homeostasis is three labels: a **sizer** divides at a critical size, a **timer** grows for a fixed time, and an **adder** adds a constant volume per generation. Decades of mother-machine and single-cell imaging established that the adder is the dominant phenotype in bacteria and in many mammalian cell types, with sizer-like and timer-like behaviour appearing in specific cell-cycle stages, mutants or geometries (Taheri-Araghi et al. 2015; Cadart et al. 2018; reviews: Marshall et al. 2012; Amodeo \& Skotheim 2016). The labels describe phenotypes; they do not by themselves say what molecule is counted, what structure provides the scale, or why the same cell can be adder-like over a whole cycle and sizer-like in G1.

The question addressed here is the open problem in its raw form:

> **Determinants of cell size.** How do cells determine what size to grow to before dividing?

The answer developed in this paper starts from the Nested CA Hypothesis: a living cell is, functionally and structurally, a cellular automaton, with intracellular organelles, macromolecular machines, cytoskeletal filaments, membrane compartments and dissolved solutes forming the physical substrate of the state alphabet, and with DNA plus chromatin forming the inherited rule table. Under that hypothesis the size question becomes a question about what a local automaton rule can and cannot read.

The central result is that a cell need not measure size as a primitive: it counts a molecular quantity at a structure and fires a bistable switch when the count crosses a threshold. The threshold is set by **non-scaling template counts** (DNA binding sites, ring stoichiometry, organelle contact sites) and by **critical concentrations** (binding affinities, switch thresholds). Growth supplies the extensive amplifier; the template supplies the absolute ruler. In the titration limit this gives

$$V^{\ast} = \frac{S}{a-c},$$

with $S$ template sites, $a$ initiator supply per unit volume and $c$ critical free concentration. In the accumulation limit it gives

$$\Delta V = \frac{\mu N^{\ast}}{2k}, \qquad V^{\ast} \propto \mu,$$

which is the growth law (Schaechter et al. 1958). The same one-parameter family produces the sizer, adder and timer phenotypes, with the daughter-size contraction at the fixed point equal to $2^{-\alpha}$ for production exponent $\alpha$ (the integer cases are machine-checked in the audited suite; the real-$\alpha$ fixed point and contraction are checked separately in §4.6).

The paper is organized as follows. §2 states the Nested CA Hypothesis precisely and shows why a non-scaling reference is forced. §3 develops the return-map, reference and titration formalism. §4 presents the Lean 4 formalization, including every machine-checked statement. §5 anchors the theory in public datasets. §6 calibrates the master formula in two organisms and tabulates the known initiator identities. §7 states five flagship falsifiable predictions. §8 records the status of the open problems, §9 records the use of generative AI, and the references close the document.

---

## 2. The Nested-CA Hypothesis and the Necessity of a Non-Scaling Reference

### 2.1 The scale-$L$ automaton

A scale-$L$ biological cellular automaton ($L = 0$: macromolecule/complex, $L = 1$: single biological cell, $L = 2$: tissue/organ patch) is the recursively nested tuple (adapted from Nelson 2026, §3.1)

> **Definition (Nested Biological Cellular Automaton, $\mathcal{A}^{(L)}$):**
> $$\mathcal{A}^{(L)} = \bigl(G^{(L)},\, \Sigma^{(L)},\, \mathcal{N}^{(L)},\, \Phi^{(L)}_{\theta_{\mathrm{DNA}}},\, \Pi^{(L-1 \to L)}\bigr)$$
> where:
> 1. **Dynamic interaction topology:** $G^{(L)} = (V^{(L)}, E^{(L)})$ is a time-varying neighbourhood graph (bonded/non-bonded residues at $L=0$; cytoskeletal and organelle contact wiring at $L=1$; gap-junction and paracrine cell adjacency at $L=2$), with neighbourhood $\mathcal{N}^{(L)}(v) = \{u : (u,v) \in E^{(L)}\}$.
> 2. **Hierarchical state alphabet:** each node $v \in V^{(L)}$ carries a coarse-grained macro-state $s_v^{(L)}(t) \in \Sigma^{(L)}$ projected from an embedded lower-level sub-automaton $\mathcal{A}_v^{(L-1)}(t)$:
>    $$s_v^{(L)}(t) = \Pi^{(L-1 \to L)}\!\bigl(\mathcal{A}_v^{(L-1)}(t)\bigr).$$
> 3. **Genome-parameterized local update rule:** node states update locally in parallel using species- and tissue-specific parameters $\theta_{\mathrm{DNA}}$ (DNA plus epigenetic marks) and local thermal/stochastic fluctuations $\xi_v^{(L)}(t)$:
>    $$s_v^{(L)}(t + \Delta t_L) = \Phi^{(L)}_{\theta_{\mathrm{DNA}}}\!\Bigl(s_v^{(L)}(t),\, \bigl\{s_u^{(L)}(t)\bigr\}_{u \in \mathcal{N}^{(L)}(v)},\, \xi_v^{(L)}(t)\Bigr).$$
> 4. **Downward boundary conditioning:** macro-level neighbour configurations set the boundary conditions of embedded sub-automata:
>    $$\partial \mathcal{A}_v^{(L-1)}(t) = \mathcal{B}^{(L \to L-1)}\!\bigl(\{s_u^{(L)}(t)\}_{u \in \mathcal{N}^{(L)}(v)}\bigr).$$

For size control, the relevant levels are $L=0$ (molecular counts, DNA sites, ring subunits), $L=1$ (the cell, where volume is the extensive variable) and $L=2$ (tissue, where confinement and mechanics impose boundary conditions).

### 2.2 Scale covariance of the projection

The projection $\Pi$ is scale covariant: multiplying every molecular count by $\lambda > 0$ leaves every concentration unchanged. Formally, for $\lambda > 0$,

$$N \ge c\,V \;\Longleftrightarrow\; \lambda N \ge c\,(\lambda V).$$

This is `concentration_scale_invariant` in `SizeDeterminants.lean`. The consequence is immediate and is the formal core of the whole paper: a rule of the form $\Phi(s) = \varphi(N/V)$ cannot distinguish a cell of volume $V$ from a cell of volume $\lambda V$ carrying $\lambda$ times the molecules. Absolute size is not a function of the local state alone.

A fixed-count template is not blind in this way. If $N^{\ast}$ is a count independent of volume, then

$$N^{\ast} \ge \lambda V \;\Longleftrightarrow\; \frac{N^{\ast}}{\lambda} \ge V,$$

which is `fixed_count_scales`. A fixed count converts a molecular number into an absolute volume. This dichotomy—concentration comparators are scale invariant, fixed-count comparators are not—is the precise sense in which a nested CA needs a non-scaling component to control size.

### 2.3 Locality: size is not a local observable

The neighbourhood structure is explicit in the tuple: a node $v$ updates from $\mathcal{N}^{(L)}(v)$ only. For a graph $E$ on a vertex set $V$, define the $r$-ball and the local-rule predicate by

$$\mathrm{Ball}_E(v,r) := \{u : \exists n \le r,\ \mathrm{Path}_E(n, v, u)\},$$

$$\mathrm{LocalAt}_E(r,v,F) := \forall s\,s',\ \bigl(\forall u \in \mathrm{Ball}_E(v,r),\ s(u) = s'(u)\bigr) \Rightarrow F(s) = F(s').$$

Then a local rule cannot see outside the ball, and two states that agree on the ball are decided identically (`local_rule_blind_to_outside`, `local_rule_congruence` in `Locality.lean`). The biological reading is that size cannot be read as a local observable. Size must enter the local rule as a conserved extensive variable, as a template count, or as a boundary condition imposed from level $L=2$.

### 2.4 DNA as rule table and ruler

These three facts force at least one non-scaling reference. DNA supplies the most general such reference, and it has a double role:

1. **Program ($\theta_{\mathrm{DNA}}$):** genes set rates, thresholds, degradation tags and the stage order of the regulators (FtsZ, DnaA, Whi5, Cln3, Cdr2, Cdc25, Cdc13, KRP4, Rb, p53/p38).
2. **Ruler ($R$ or $S$):** DNA is the most general inherited non-scaling count: its copy number is quantized, not proportional to growth, and duplicated once per cycle. Ring stoichiometry and organelle templates are further non-scaling references, but DNA is the one inherited as a template.

The genome is therefore a state-indexed lookup table: $\text{rule} = \mathrm{DNA}[\text{local state}]$. The same table is present in every cell; different cell types are different states reading different entries, not different tables. The organism is the run, not the stored output. A purely DNA-encoded reaction–diffusion system (Turing, 1952) has a fixed chemical wavelength $\sqrt{D/\kappa}$ and therefore cannot scale with cell size without a boundary or gradient mechanism (Ishihara \& Kaneko 2005). The cell solves Turing's scaling problem by using the DNA count itself as an internal reference.

### 2.5 Sizer, adder and timer as regimes of one automaton

The classical three labels are not three mechanisms. They are three regimes of the same counting automaton, distinguished by how the counted quantity scales with volume and by how fast the counted quantity turns over. The next section makes this precise with return maps, and the formal statements are collected in §4.

### 2.6 Empirical content of the hypothesis

The Nested CA Hypothesis is architectural, so its testable content lies in what it forbids rather than in what it permits. Four alternatives are worth separating:

1. **Dedicated size sensor.** A molecule or structure reads absolute volume directly. The nested-CA account forbids this at $L=1$: a local rule can read only the projected state, so absolute size must enter through a non-scaling count, a conserved extensive variable, or a boundary condition (`local_rule_blind_to_outside`).
2. **Well-mixed concentration comparator.** The division rule depends only on concentrations. Such a rule is scale invariant (`concentration_scale_invariant`), so ploidy, extra template sites and cell volume would be interchangeable; the template-titration prediction (§7.1) would fail.
3. **DNA-only blueprint.** DNA supplies the whole program, with no reference projected from lower levels and no boundary condition from level $2$. The tissue prediction (§7.6, R7) and the history-dependent reference would fail.
4. **Fixed-template titration.** The reference is a fixed count $S$; the set point is $V^{\ast}=S/(a-c)$ and shifts linearly with $S$ and divergently as $c \to a$.

Predictions 1 and 2 test alternative 4 against alternatives 1–2; they do not by themselves distinguish the nested architecture from a non-nested template model. The discriminants for nesting are Prediction 5 (graph-coupled readout; a disconnected graph must abolish multi-hop size sensing) and the level-$2$ prediction (tissue boundary conditions must shift $c_{\mathrm{eff}}$). This is stated explicitly because a hypothesis that cannot name its alternatives is not testable.

![](figures/fig1_nested_reference.pdf)
*Figure 1: Nested levels $L=0,1,2$ and the three sources of a non-scaling reference ($R_0$ template, $R_1$ birth state, $R_2$ boundary). The right column separates the static set point from the birth-referenced return map.*

---

## 3. Formal Framework: Return Maps, Reference Law and Master Set Point

### 3.0 Notation

| Symbol (paper / Lean) | Meaning | Where |
| :--- | :--- | :--- |
| $V$ | volume | throughout |
| $V_b$, $V_d$, $b_n$ | birth size, division size, $n$-th generation birth size | §3.1–§3.2 |
| $N$ | counted initiator molecules | §3.2, §4.5 |
| $N^{\ast}$ | count threshold at division | §3.2 |
| $S$ | template count (sites) | §2, §6 |
| $R$, $A$ | template count in the reference law (§3.3) and in `ScaleInvariance.lean`; the same object as $S$ | §3.3, §4.3 |
| $\pi$ | initiator production rate per unit volume in $dN/dt=\pi V^{\alpha}-\delta N$ | §3.2 |
| $\delta$ | initiator turnover rate | §3.2 |
| $\mu$ | specific growth rate | §3.2 |
| $a$ | initiator supply concentration: $\pi/\delta$ in §3.2; measured DnaA/Whi5 concentration in §6 | §3.2, §6 |
| $c$, $c^{\ast}$ | threshold concentration: $c$ in §3.2/§6 and in `SizeDeterminants`; $c^{\ast}$ in §3.3 and `ScaleInvariance` | §3.2–§3.3 |
| $k$ | intensive surplus in $N=R+kV$ (§3.3, abstract); the Lean statements of §4.3–§4.5 also use `k` for the production rate $\pi$ | §3.3, §4 |
| $\alpha$ | production exponent | §3.2 |
| $\nu$ | Amir interpolation exponent (§3.1), distinct from $\alpha$ | §3.1 |
| $\gamma$ | geometry exponent ($1$ volume, $2/3$ area, $1/3$ length) | §3.4 |
| $\beta$ | fraction of the birth count that scales with birth size | §3.3 |
| $p$ | daughter partition fraction | §3.2 |
| $g$ | volume growth factor over a fixed production time | §3.1, §3.2 |

*Table 1: Notation used in the paper and in the Lean statements.*
Lean declaration names are quoted verbatim. Where a Lean variable name differs from the prose symbol, this table is the dictionary; the mathematical statement is unchanged.

### 3.1 Return maps and the multiplier classification

Let $b_n$ be the birth size of generation $n$ and $b_{n+1} = f(b_n)$ the daughter-size return map. The long-run size is the fixed point $b^{\ast} = f(b^{\ast})$; the local stability is the multiplier $f'(b^{\ast})$. For symmetric division the three classical strategies are three affine maps.

| Strategy | Return map $b_{n+1} = f(b_n)$ | Fixed point | Multiplier $f'$ |
| :--- | :--- | :--- | :--- |
| Sizer | $S/2$ (constant) | $S/2$ | $0$ |
| Adder | $(b+\Delta)/2$ | $\Delta$ | $1/2$ |
| Timer | $g\,b/2$ | $0$ unless $g=2$ | $g/2$ |

*Table 2: Sizer, adder and timer as affine birth-size return maps.*
The sizer is at the fixed point after one step; the adder error halves each generation, $b_n - \Delta = (b_0-\Delta)/2^n$; the timer is neutral only at $g=2$, collapses for $g<2$ and diverges for $g>2$. These are exactly the statements proved in `SizeControl.lean` (§4.2).

A second interpolation, due to Amir (2014), writes the division map as

$$f(v_b) = 2\,v_b^{1-\nu} v_0^{\nu}, \qquad f'(v) = 2(1-\nu)\left(\frac{v}{v_0}\right)^{-\nu}.$$

The point $v_0$ is a fixed point of the birth-size return map $b \mapsto f(b)/2$ (the fixed point for $\nu>0$), because $f(v_0) = 2v_0$ for every $\nu$. Evaluating the derivative there,

$$f'(v_0) = 2(1-\nu), \qquad \text{birth-size multiplier} = \frac{f'(v_0)}{2} = 1-\nu,$$

so $\nu = 0$ gives birth multiplier $1$ (timer), $\nu = 1/2$ gives $1/2$ (adder) and $\nu = 1$ gives $0$ (sizer). The division-size slope $f'(v_0)=2(1-\nu)$ is twice the birth-size multiplier; the two are different coordinates of the same map. The exponent $\nu$ is not the production exponent $\alpha$ used below, and the two parameterizations are kept distinct.

### 3.2 Master set point: titration and accumulation limits

Let $V(t)$ be volume and $N(t)$ the count of an initiator (a division protein at a ring, an initiator at origins, an inhibitor at a promoter). The minimal automaton is

$$\frac{dV}{dt} = \mu V, \qquad \frac{dN}{dt} = \pi\,V^{\alpha} - \delta N,$$

with division when

$$N \ge N^{\ast} \quad\text{(count threshold)}$$

or

$$\max(0,\,N-S) \ge c\,V \quad\text{(free-concentration threshold against } S \text{ sites)}.$$

At division $V \to pV$ and $(1-p)V$, and $N$ partitions proportionally ($p = 1/2$ symmetric, $p \approx 0.4$ for budding-yeast daughters).

**Quasi-static titration** ($\delta \gg \mu$, fast sensor): $N_{ss} = \pi V/\delta$, and the free-concentration threshold $\pi V/\delta - S = cV$ gives

$$V^{\ast} = \frac{S}{\pi/\delta - c}, \qquad \text{valid when } \frac{\pi}{\delta} > c.$$

Writing $a := \pi/\delta$ gives the form $V^{\ast} = S/(a-c)$ used in §2.

**Accumulation limit** ($\delta \to 0$, production proportional to $V$): the increment over one cycle is $\Delta N = (\pi/\mu)(V_d - V_b)$. With a division threshold $N_d = N^{\ast}$ and symmetric proportional partitioning $N_b = N_d/2$, the usable increment is $\Delta N = N^{\ast}/2$, so

$$V_d^{\alpha} = V_b^{\alpha} + C, \qquad C = \frac{\alpha\,\mu\,N^{\ast}}{2\pi}.$$

For $\alpha = 1$ this is $V_d = V_b + \mu N^{\ast}/(2\pi)$: the adder increment is $\Delta V = \mu N^{\ast}/(2\pi)$, linear in the growth rate, which is the growth law. If $N^{\ast}$ is defined instead as the increment above the inherited count, the factor $2$ is absorbed into $N^{\ast}$; the paper uses the threshold convention throughout. For general $\alpha$ the daughter map $V \mapsto \bigl((V^{\alpha}+C)^{1/\alpha}\bigr)/2$ has fixed point

$$V^{\ast} = \left(\frac{C}{2^{\alpha}-1}\right)^{1/\alpha}$$

and derivative $2^{-\alpha}$ there (here $V^{\ast}$ is the birth size; the division size is $2V^{\ast}$).

![](figures/fig2_division_bookkeeping.pdf)
*Figure 2: Division bookkeeping. Symmetric partitioning gives $\Delta V=\mu N^{\ast}/(2\pi)$; if $N^{\ast}$ is defined as the increment, the factor $2$ is absorbed. At $p=1/2$ the asymmetric fixed point is $\Delta$, not $\Delta/2$.*

| Regime | Production exponent $\alpha$ | Turnover $\delta/\mu$ | Daughter-map contraction | Phenotype |
| :--- | :---: | :---: | :---: | :--- |
| Timer | $0$ | $0$ | $g/2$ (neutral iff $g=2$) | no homeostasis |
| Adder | $1$ | $0$ | $1/2$ | robust homeostasis |
| Sizer-like accumulation | $>1$ | $0$ | $2^{-\alpha} < 1/2$ | strong homeostasis |
| Titration sizer | any | $\gg 1$ | $\to 0$ | strong homeostasis, $V^{\ast} = S/(a-c)$ |

*Table 3: Regimes of the master automaton in the titration and accumulation limits.*
For the timer row, $g$ is the volume growth factor over the fixed production time, $g = e^{\mu N^{\ast}/\pi}$; the daughter multiplier is $g/2$, which equals $1$ only at the critical balance $g=2$. The titration row is the sizer map: its multiplier is exactly $0$ (`sizer_contraction`) and its fixed point is `titration_setpoint`.

![](figures/fig3_one_automaton.pdf)
*Figure 3: One counting automaton and its three classical regimes, together with the accumulation and titration limits.*

### 3.3 The reference principle: static set point versus birth-referenced return map

Two limits must be kept separate.

**Static titration set point (fast turnover, $\delta \gg \mu$).** For a regulator with total count $N(V) = R + kV$ and concentration threshold $c^{\ast}$,

$$\frac{R}{V} + k = c^{\ast} \;\Longleftrightarrow\; V^{\ast} = \frac{R}{c^{\ast}-k} \qquad (c^{\ast} > k).$$

If $R$ is fixed by a template (DNA/chromatin sites, ring stoichiometry, organelle templates), division occurs at the fixed volume $V^{\ast}$; the birth-size map $b \mapsto V^{\ast}/2$ is constant and its multiplier is $0$, the sizer. If instead $R = \beta V_b$, then $V_d = \beta V_b/(c^{\ast}-k)$ and

$$b_{n+1} = \frac{V_d}{2} = \frac{\beta}{2(c^{\ast}-k)}\,b_n,$$

so the static multiplier is $\beta/(2(c^{\ast}-k))$, not $(1-\beta/k)/2$. For $R = 0$ the readout $k = c^{\ast}$ is size-independent, at best a timer; a concentration threshold is re-attained immediately after division because both $N$ and $V$ halve, so a multistage progression is needed for stable control.

**Birth-referenced return map (slow turnover, $\delta \ll \mu$).** If the inherited count is $N_b = \beta V_b$ and the cell accumulates to the threshold $N^{\ast}$, the added size is $(N^{\ast}-N_b)/k$ and

$$b_{n+1} = \frac{b_n + \text{added}}{2} = \frac{1-\beta/k}{2}\,b_n + \frac{N^{\ast}}{2k}.$$

This is `reference_return_map`; its multiplier is $(1-\beta/k)/2$, with $\beta = 0$ the adder ($1/2$) and $\beta = k$ the sizer ($0$). The static and dynamic formulas differ because one is a fixed division volume and the other is a birth-referenced accumulator; the two must not be identified.

The reference can be projected from level $0$ (fixed molecular counts, DNA), imposed by level $2$ (boundary, confinement, morphogen source), or generated by history (an integral of growth). That tripartition is the nested content of the answer (Figure 1).

![](figures/fig4_return_maps_and_setpoint.pdf)
*Figure 4: (A) Birth-size return maps for sizer, adder and timer. (B) The reference set point $V^{\ast}=1.661\,S/(a-c)$ at $a=43$ nM for $S=5$ and $S=12$, with the measured oriC initiation-volume band ($0.40$–$0.66$ fL); the set point diverges as $c\to a$.*

### 3.4 Geometry: surface, volume and length sensors

If the threshold is read by a membrane-bound sensor, the relevant extensive variable is area $A \propto V^{2/3}$ rather than $V$. Replacing $V$ by $V^{\gamma}$ in the master formula gives

$$V^{\ast} = \left(\frac{S}{a-c}\right)^{1/\gamma}, \qquad \gamma = 1 \text{ volume},\quad \tfrac23 \text{ area},\quad \tfrac13 \text{ length}.$$

This single exponent explains why different organisms report different "sizes" (length in classical *E. coli* work, area in fission yeast, volume in mammalian cells) without changing the mechanism. A membrane-bound sensor is an area sensor because the number of sensor molecules available scales with membrane area, not with cytoplasmic volume.

The exponent is measured, not only postulated. In fission yeast, cells divide at constant surface area below a size threshold and at constant volume above it; mutants that divide larger (*cdr2*Δ, *wee1-2x*) shift to volume-based division, diploids keep surface-area division despite their larger size (ploidy sets the switch), and the nuclear concentration of Cdc25 scales with volume (below $100\ \text{nM}$ in small cells to over $500\ \text{nM}$ at mitotic entry) while Cdc13 behaves as a time-dependent timer ($1$–$3\ \mu\text{M}$) (Miller et al. 2023). The geometric factor is therefore an effective exponent of the sensor mixture (for geometric sensors, between the length value $1/3$ and the volume value $1$), not a universal constant. The relation between $\gamma$ and the measured exponent is exact: for a set point $V^{\ast} = T^{1/\gamma}$ with $T = S/(a-c)$, the log–log elasticity is $\mathrm{d}\log V^{\ast}/\mathrm{d}\log T = 1/\gamma$ (`geometric_elasticity`) and $V^{\ast}$ is strictly increasing in $T$ for $\gamma>0$ (`geometric_strictMono`); both are checked in `checks/OpenItems.lean` (§4.7).

### 3.5 Tissue level ($L=2$)

At $L = 2$, $s_v^{(2)}$ are cell states and $\Phi^{(2)}$ includes mechanical and bioelectric coupling. The same set-point formula applies with $c$ replaced by an effective $c_{\mathrm{eff}}$ (mechanics, morphogens, gap junctions):

$$V^{\ast} = \frac{S}{a - c_{\mathrm{eff}}}.$$

Contact inhibition, mechanical tension, Hippo/YAP signalling and morphogen fields change $c_{\mathrm{eff}}$ (and $S$ through endoreduplication), shifting the same fixed point. Organ size is the $L=2$ instance of the same formula. The nesting is exact in the threshold algebra: with $c_{\mathrm{eff}} = c + m$, where $m$ collects mechanical, morphogenic and junctional contributions, the set point is $V^{\ast} = S/(a-(c+m))$ (`tissue_setpoint`), strictly increasing in $m$ with derivative $S/(a-c-m)^2$ (`tissue_threshold_strictMono`, `tissue_deriv`; §4.7). A boundary condition that raises the effective threshold therefore increases division size at fixed $S$ and $a$; a morphogen that lowers it decreases division size. The identity of the level-2 transducer is established (YAP/TAZ–TEAD downstream of NF2/LATS1/2), and $c_{\mathrm{eff}}$ is the measurable that the nested simulation must report.

The boundary shift is also numerical. In the workspace volume table, MDCK cells in 2D culture average $2550\ \text{fL}$ ($2600\ \text{fL}$, Cadart et al. 2018; $2500\ \text{fL}$, Devany et al. 2023), while MDCK cells in a 3D spheroid average $1024\ \text{fL}$ (Engelberg et al. 2011), a ratio $0.402$. At fixed $S$ and $a$ the set point gives
$$c_{\mathrm{eff}} - c_{\mathrm{ref}} = (a - c_{\mathrm{ref}})\left(\frac{V_{\mathrm{ref}}}{V} - 1\right),$$
so the 3D boundary raises the effective threshold by $1.49\,(a-c)$; with the oriC value $a-c = 18.6\ \text{nM}$ used only as the conversion unit, this is $\Delta c_{\mathrm{eff}} \approx 27.7\ \text{nM}$. Tissue-embedded cells in the accompanying histology table have a median volume of $598\ \text{fL}$ across $15$ organs (IQR $488$–$786$), giving $3.26\,(a-c) \approx 60.6\ \text{nM}$. These are order-of-magnitude boundary shifts across different geometries and cell types, not a controlled experiment, but they turn $c_{\mathrm{eff}}$ into a number with a stated uncertainty direction; the values are recorded in `experiments/tissue_ceff.json`.

### 3.6 The same invariant in physics, chemistry and computer science

The classification does not depend on biology. The identical structure appears in:

- **AIMD congestion control (Chiu \& Jain 1989).** Additive increase / multiplicative decrease, $W \leftarrow W/2 + 1$, has fixed point $2$ and contraction $1/2$: the same affine algebra as the bacterial adder with symmetric partition.
- **Titration chemistry.** A fixed number of weak-acid groups fixes pH at a given base concentration; the equivalence point is a ratio, not a magnitude. $V = S/(a-c)$ is the mass-balance equation of a titration.
- **Critical-droplet nucleation.** The critical radius $r^{\ast} = 2\sigma/\Delta\mu$ is a threshold on a ratio (surface to bulk); below it the droplet dissolves, above it grows.
- **Percolation.** Connectivity is governed by a dimensionless fraction $p$ with threshold $p_c$. A division rule "fire when the intracellular graph percolates" is a threshold on a dimensionless fraction, not on a length.
- **Renewal and fragmentation equations (Fan \& Lei 2025).** Sizer, timer and adder are different boundary conditions of one transport equation; stability is governed by the eigenvalue of the renewal operator, i.e. by the mean log contraction.
- **Control theory.** A threshold on an integrator is a bang-bang controller with a set point; dilution is the negative feedback gain. The exponent classification is the closed-loop gain classification.
- **Protocells (Zhu \& Szostak 2009).** When membrane-area growth and internal-volume growth are decoupled, the area/volume imbalance produces filaments and shear-driven division with no evolved machinery; the trigger is again a geometric ratio.

## 4. Machine-Verified Formal Proofs in Lean 4

### 4.1 Architecture, audit and axiom closure

The Lean suite in `CellSize/lean/` (Lean `v4.35.0-rc3`; modules `SizeControl.lean`, `ScaleInvariance.lean`, `Locality.lean`, `SizeDeterminants.lean`, `checks/Corrections.lean`, `checks/OpenItems.lean`; Comparator surface `Challenge.lean`/`Solution.lean`) formalizes the core algebraic, order-theoretic and locality statements used below; the biological interpretation of the geometric exponent and of the Amir interpolation are analytic and are marked as such in the text (the exponent relation, the real-$\alpha$ fixed point and contraction, and the Amir fixed point and derivative are checked separately in §4.6–§4.7). Every formal result is cited below by its exact declaration name beside the statement it supports, in the same way the companion Nested CA manuscript (Nelson 2026) cites its declarations.

**Notation used in the statements.** $f^{\circ n}$ is the $n$-fold iterate of $f$ ($f^{\circ 0} = \mathrm{id}$, $f^{\circ(n+1)} = f \circ f^{\circ n}$). For a sequence $x_n$ in $\mathbb{R}$, $\lim_n x_n = x$ abbreviates Lean's `Tendsto x atTop (nhds x)`, and $\lim_n x_n = +\infty$ abbreviates `Tendsto x atTop atTop`. The expression `nhds` is the neighbourhood filter. Variables are real unless explicitly typed $\mathbb{N}$ or ranging over an arbitrary type (as in `Locality.lean`).

**Suite size and source hygiene.** The six modules prove **138 public theorems** (`32` in `SizeControl.lean`, `14` in `ScaleInvariance.lean`, `4` in `Locality.lean`, `37` in `SizeDeterminants.lean`, `11` in `checks/Corrections.lean`, `40` in `checks/OpenItems.lean`), and the Lake project builds cleanly (`lake build`, `8983` jobs). The count includes elementary identities needed for a complete surface; the substantive content is in the contraction, reference, scale-invariance and locality lemmas. Automated lexical auditing across all `10` Lean files (`CellSize.lean`, `Verify.lean`, `Challenge.lean`, `Solution.lean`, the four core modules and the two check modules) records `0` line comments, `0` block comments, `0` `admit`, `0` `axiom`, `0` `trust_me`, `0` `native_decide`, `0` `bv_decide`, `0` `unsafe`, `0` `partial`, `0` `implemented_by`, `0` `@[extern]`, `0` `local`, `0` `macro_rules`, `0` `macro`, `0` `elab`, `0` `syntax`, `0` `declare_syntax_cat`, `0` `scoped`, `0` `set_option` and `0` attributes. The only `sorry` occurrences are the `138` intentional statement placeholders in `Challenge.lean`; the six modules and `Solution.lean` contain no `sorry` in proofs.

**Axiom inventory.** Exhaustive `#print axioms` checking over all `138/138` public theorems (`Verify.lean`) gives:

| Axiom set | Number of theorems |
| :--- | ---: |
| none | $4$ (`Ball.mono`, `Ball.self`, `local_rule_blind_to_outside`, `local_rule_congruence`) |
| $\{\texttt{propext}, \texttt{Quot.sound}\}$ | $10$ (the integer `adderStep` development and the integer CA checks) |
| $\{\texttt{propext}, \texttt{Classical.choice}, \texttt{Quot.sound}\}$ | $124$ |

*Table 4: Axiom inventory over the 138 public theorems.*
No custom axiom, no `sorryAx`, and no `Lean.ofReduceBool`/`._native` axiom appears. The permitted closure is exactly $\{\texttt{propext}, \texttt{Quot.sound}, \texttt{Classical.choice}\}$.

**Comparator surface.** `Challenge.lean` imports only Mathlib and restates all `138` theorem statements over its own copies of every definition, carrying `138` `sorry` placeholders. `Solution.lean` imports `CellSize` and proves all `138`: `121` by direct citation of the matching library theorem and `17` re-proved because their types mention the challenge's own `AffineMap`, locality structures or `CAState`. `comparator.json` lists all `138` names and permits exactly the three axioms above. The Comparator verdict is `"Your solution is okay!"`.

**Module-to-anchor map.**

| Lean 4 module | Thms | Key verified declarations | Status |
| :--- | :---: | :--- | :---: |
| `SizeControl.lean` | `32` | `sizer_iterate_eq`, `adder_iterate_error`, `multistage_sizer_theorem` | `PASS` |
| `ScaleInvariance.lean` | `14` | `template_surplus_law`, `reference_return_map` | `PASS` |
| `Locality.lean` | `4` | `local_rule_blind_to_outside` | `PASS` |
| `SizeDeterminants.lean` | `37` | `concentration_scale_invariant`, `titration_setpoint`, `growth_law` | `PASS` |
| `checks/Corrections.lean` | `11` | `powAdder_fixed_real`, `adder_increment_half_threshold`, `amir_deriv_at_v0` | `PASS` |
| `checks/OpenItems.lean` | `40` | `tissue_setpoint`, `lineageCDF_hasDerivAt`, `titration_reaches` | `PASS` |
| `Solution.lean` / `Challenge.lean` | `138` | Comparator equivalence of every public theorem | `PASS` (5 kernels) |
| **Total** | **`138`** | **`0` comments, `0` `sorry` in proofs, `0` custom axioms** | **`PASS` (`5/5`)** |

*Table 5: Module and theorem verification matrix (138 public theorems; axiom closure $\{\texttt{propext}, \texttt{Quot.sound}, \texttt{Classical.choice}\}$). The Comparator row restates the same 138 statements over independent definitions, so the suite total counts 138 distinct theorems, not 138+138.*

**Five-kernel audit.**

| Checker / Kernel | Implementation | Comparator (`138` thms) | Full `138`-theorem export |
| :--- | :--- | :---: | :---: |
| **`lean`** (`leanchecker-paranoid`) | official Lean C++ kernel | **PASS** | **PASS** |
| **`nanoda`** (`nanoda_bin`) | independent Rust checker | **PASS** | **PASS** |
| **`lean4lean`** | independent Lean 4 kernel | **PASS** (`41,534` decls) | **PASS** (`41,395` decls) |
| **`con-leche`** (`--verified`) | Lean FRO verified kernel | **PASS** (`41,533` decls) | **PASS** (`41,394` decls) |
| **`con-ron`** (`--verified`) | Rust port of `con-leche` | **PASS** (`41,533` decls) | **PASS** (`41,394` decls) |

*Table 6: Five-kernel formal verification audit. The full export is $256{,}125{,}210$ bytes with SHA-256 `c9d11e6ba29c2cf0b9aafdd98cb0e48e9d0e5acf5ca16997c33188b47cdbff01`; the replay reports `Uses axioms: propext, Quot.sound, Classical.choice`. Because unprivileged `bwrap` user namespaces are unavailable in the container, runs use Lake's documented `--inadvisably-no-sandbox` flag with clean-source lexical auditing archived alongside the logs. Toolchain `leanprover/lean4:v4.35.0-rc3` with a pinned local Mathlib cache.*

The external checkers are `nanoda` (Bailey 2026), `lean4lean` (Carneiro 2024), and the Lean FRO `con-leche`/`con-ron` kernels (Lean FRO 2026); the official kernel belongs to Lean itself (de Moura \& Ullrich 2021).

![](figures/fig5_lean_surface.pdf)
*Figure 5: Verification surface. The audited suite is 138 public theorems across six modules, mirrored by the Comparator; no Lean source file in the directory is outside the count.*

### 4.2 Return maps and affine multipliers (`SizeControl.lean`, 32 statements)

Definitions:

$$\mathrm{sizerMap}_S(b) := \frac{S}{2}, \qquad \mathrm{adderMap}_\Delta(b) := \frac{b+\Delta}{2}, \qquad \mathrm{timerMap}_g(b) := \frac{g\,b}{2}.$$

The affine structure is the record $\mathrm{AffineMap} := \{(\mathrm{slope} : \mathbb{R},\ \mathrm{intercept} : \mathbb{R})\}$, with

$$\mathrm{toFun}(f)(x) = f.\mathrm{slope}\cdot x + f.\mathrm{intercept},$$

$$(g \circ f).\mathrm{slope} = g.\mathrm{slope}\cdot f.\mathrm{slope}, \qquad (g\circ f).\mathrm{intercept} = g.\mathrm{slope}\cdot f.\mathrm{intercept} + g.\mathrm{intercept},$$

$$\mathrm{sizerAffine}(S) = (0,\, S/2), \qquad \mathrm{adderAffine}(\Delta) = (1/2,\, \Delta/2), \qquad \mathrm{timerAffine}(g) = (g/2,\, 0).$$

The 32 public theorems:

1. `sizerMap_apply`: $\mathrm{sizerMap}_S(b) = \dfrac{S}{2}$.
2. `adderMap_apply`: $\mathrm{adderMap}_\Delta(b) = \dfrac{b+\Delta}{2}$.
3. `timerMap_apply`: $\mathrm{timerMap}_g(b) = \dfrac{g\,b}{2}$.
4. `sizer_fixed`: $\mathrm{sizerMap}_S\!\left(\dfrac{S}{2}\right) = \dfrac{S}{2}$.
5. `sizer_one_step`: $\mathrm{sizerMap}_S(b) = \dfrac{S}{2}$.
6. `sizer_iterate_eq`: $n>0 \;\Rightarrow\; \mathrm{sizerMap}_S^{\circ n}(b) = \dfrac{S}{2}$.
7. `adder_fixed`: $\mathrm{adderMap}_\Delta(\Delta) = \Delta$.
8. `adder_error`: $\mathrm{adderMap}_\Delta(b) - \Delta = \dfrac{b-\Delta}{2}$.
9. `adder_iterate_error`: $\mathrm{adderMap}_\Delta^{\circ n}(b) - \Delta = \dfrac{b-\Delta}{2^n}$.
10. `adder_iterate_error'`: $\mathrm{adderMap}_\Delta^{\circ n}(b) - \Delta = (b-\Delta)\left(\dfrac{1}{2}\right)^{n}$.
11. `adder_tendsto`: $\displaystyle\lim_{n\to\infty} \mathrm{adderMap}_\Delta^{\circ n}(b) = \Delta$.
12. `timer_fixed_iff`: $\mathrm{timerMap}_g(b) = b \;\Longleftrightarrow\; (g-2)\,b = 0$.
13. `timer_no_homeostasis`: $g \neq 2 \;\Rightarrow\; b \neq 0 \;\Rightarrow\; \mathrm{timerMap}_g(b) \neq b$.
14. `timer_critical`: $\mathrm{timerMap}_2(b) = b$.
15. `timer_iterate_eq`: $\mathrm{timerMap}_g^{\circ n}(b) = \left(\dfrac{g}{2}\right)^{n} b$.
16. `timer_collapse`: $0 \le g \;\Rightarrow\; g < 2 \;\Rightarrow\; \displaystyle\lim_{n\to\infty} \mathrm{timerMap}_g^{\circ n}(b) = 0$.
17. `timer_diverges`: $2 < g \;\Rightarrow\; 0 < b \;\Rightarrow\; \displaystyle\lim_{n\to\infty} \mathrm{timerMap}_g^{\circ n}(b) = +\infty$.
18. `contraction_iterate_error`: for $f : \mathbb{R} \to \mathbb{R}$ and $q \ge 0$,
    $$\bigl(\forall x\,y,\ |f(x)-f(y)| \le q\,|x-y|\bigr) \;\Rightarrow\; \forall n\,x\,y,\ \bigl|f^{\circ n}(x)-f^{\circ n}(y)\bigr| \le q^{n}\,|x-y|.$$
19. `contraction_at_fixedPoint`: under the same hypotheses, if $f(x) = x$ then
    $$\forall n\,y,\ \bigl|f^{\circ n}(y)-x\bigr| \le q^{n}\,|y-x|.$$
20. `contraction_fixed_unique`: for $0 \le q$, $q<1$ and a $q$-Lipschitz $f$,
    $$f(x) = x \;\Rightarrow\; f(y) = y \;\Rightarrow\; x = y.$$
21. `adder_contraction`: $\bigl|\mathrm{adderMap}_\Delta(x) - \mathrm{adderMap}_\Delta(y)\bigr| \le \dfrac{1}{2}\,|x-y|$.
22. `sizer_contraction`: $\bigl|\mathrm{sizerMap}_S(x) - \mathrm{sizerMap}_S(y)\bigr| \le 0\cdot|x-y|$.
23. `AffineMap.slope_comp`: $(g\circ f).\mathrm{slope} = g.\mathrm{slope}\cdot f.\mathrm{slope}$.
24. `AffineMap.toFun_comp`: $(g\circ f).\mathrm{toFun}(x) = g.\mathrm{toFun}\bigl(f.\mathrm{toFun}(x)\bigr)$.
25. `sizer_theorem`: $f.\mathrm{slope} = 0 \;\vee\; g.\mathrm{slope} = 0 \;\Rightarrow\; (g\circ f).\mathrm{slope} = 0$.
26. `multistage_sizer_theorem`: $h_1.\mathrm{slope} = 0 \vee h_2.\mathrm{slope} = 0 \vee h_3.\mathrm{slope} = 0 \;\Rightarrow\; \bigl((h_3\circ h_2)\circ h_1\bigr).\mathrm{slope} = 0$.
27. `sizerAffine_slope`: $\mathrm{sizerAffine}(S).\mathrm{slope} = 0$.
28. `adderAffine_slope`: $\mathrm{adderAffine}(\Delta).\mathrm{slope} = \dfrac{1}{2}$.
29. `timerAffine_slope`: $\mathrm{timerAffine}(g).\mathrm{slope} = \dfrac{g}{2}$.
30. `sizerAffine_toFun`: $\mathrm{sizerAffine}(S).\mathrm{toFun} = \mathrm{sizerMap}_S$.
31. `adderAffine_toFun`: $\mathrm{adderAffine}(\Delta).\mathrm{toFun} = \mathrm{adderMap}_\Delta$.
32. `timerAffine_toFun`: $\mathrm{timerAffine}(g).\mathrm{toFun} = \mathrm{timerMap}_g$.

### 4.3 Readout classification and the reference law (`ScaleInvariance.lean`, 14 statements)

1. `pure_size_readout_sizer`: for $F : \mathbb{R} \to \mathbb{R}$ injective, $F(s^{\ast}) = c^{\ast}$ and $\forall b,\ F\bigl(s(b,T(b))\bigr) = c^{\ast}$,
    $$\forall b,\quad s\bigl(b,T(b)\bigr) = s^{\ast}.$$
2. `size_independent_readout_timer`: if $\forall b,\ g(T(b)) = c^{\ast}$ and
    $$\bigl(\forall t_1\,t_2,\ g(t_1) = c^{\ast} \Rightarrow g(t_2) = c^{\ast} \Rightarrow t_1 = t_2\bigr),$$
    then $\forall b\,b',\ T(b) = T(b')$.
3. `homogeneous_growth_return_map`: if $\forall b\,t,\ s(b,t) = b\,s(1,t)$, then
    $$\frac{s(b,\tau)}{2} = \left(\frac{s(1,\tau)}{2}\right) b.$$
4. `template_surplus_law`: for $k < c^{\ast}$ and $V \neq 0$,
    $$\frac{A}{V} + k = c^{\ast} \;\Longleftrightarrow\; V = \frac{A}{c^{\ast}-k}.$$
5. `template_surplus_strictMono`: for $k < c^{\ast}$ and $A_1 < A_2$,
    $$\frac{A_1}{c^{\ast}-k} < \frac{A_2}{c^{\ast}-k}.$$
6. `template_doubling`: $\dfrac{2A}{c^{\ast}-k} = 2\left(\dfrac{A}{c^{\ast}-k}\right)$.
7. `no_template_readout_constant`: $\forall V,\ V \neq 0 \Rightarrow \dfrac{0}{V} + k = k$.
8. `dna_yardstick`: $\dfrac{\kappa S}{c^{\ast}} = \left(\dfrac{\kappa}{c^{\ast}}\right) S$.
9. `dna_doubling_doubles_target`: $\dfrac{\kappa\,(2S)}{c^{\ast}} = 2\left(\dfrac{\kappa S}{c^{\ast}}\right)$.
10. `adder_added_size`: if $k \neq 0$ and $N_0 + k\,(V-V_0) = N^{\ast}$, then
    $$V - V_0 = \frac{N^{\ast}-N_0}{k}.$$
11. `adder_return_map`: $\dfrac{V_0+\Delta}{2} = \dfrac{V_0+\Delta}{2}$.
12. `reference_return_map`: for $k \neq 0$,
    $$\frac{V + \dfrac{N^{\ast} - \beta V}{k}}{2} = \left(\frac{1-\beta/k}{2}\right)V + \frac{N^{\ast}}{2k}.$$
13. `reference_slope_adder`: for $k \neq 0$, $\dfrac{1-0/k}{2} = \dfrac{1}{2}$.
14. `reference_slope_sizer`: for $k \neq 0$, $\dfrac{1-k/k}{2} = 0$.

### 4.4 Locality (`Locality.lean`, 4 statements)

For a relation $E : V \to V \to \mathrm{Prop}$, the path relation is defined inductively by

$$\mathrm{Path}_E(0,a,a), \qquad \mathrm{Path}_E(n,a,b) \Rightarrow E(b,c) \Rightarrow \mathrm{Path}_E(n+1,a,c),$$

and

$$\mathrm{Ball}_E(v,r) := \{u : \exists n,\ n \le r \wedge \mathrm{Path}_E(n,v,u)\},$$

$$\mathrm{LocalAt}_E(r,v,F) := \forall s\,s',\ \bigl(\forall u,\ u \in \mathrm{Ball}_E(v,r) \Rightarrow s(u) = s'(u)\bigr) \Rightarrow F(s) = F(s').$$

1. `Ball.mono`: $r \le r' \;\Rightarrow\; u \in \mathrm{Ball}_E(v,r) \;\Rightarrow\; u \in \mathrm{Ball}_E(v,r')$.
2. `Ball.self`: $v \in \mathrm{Ball}_E(v,r)$.
3. `local_rule_blind_to_outside`: if $w \notin \mathrm{Ball}_E(v,r)$, $\mathrm{LocalAt}_E(r,v,F)$ and $\forall u,\ u \neq w \Rightarrow s(u) = s'(u)$, then
    $$F(s) = F(s').$$
4. `local_rule_congruence`: if $\mathrm{LocalAt}_E(r,v,F)$ and $\forall u,\ u \in \mathrm{Ball}_E(v,r) \Rightarrow s(u) = s'(u)$, then
    $$F(s) = F(s').$$

### 4.5 Scale invariance, titration and discrete integer dynamics (`SizeDeterminants.lean`, 37 statements)

Definitions used below:

$$\mathrm{adderMap}_\Delta(V) := \frac{V+\Delta}{2}, \qquad \mathrm{sizerMap}_{V_s}(V) := \frac{V_s}{2}, \qquad \mathrm{timerMap}_g(V) := \frac{g\,V}{2},$$

$$\mathrm{asymAdderMap}_{p,\Delta}(V) := p\,(V+\Delta), \qquad \mathrm{quadMap}_C(W) := \frac{W+C}{4},$$

$$\mathrm{adderStep}_\Delta(V) := \left\lfloor\frac{V+\Delta}{2}\right\rfloor \in \mathbb{N}\ \text{(Nat division)}, \qquad \mathrm{powAdderMap}_{n,C}(W) := \frac{W+C}{2^n}.$$

The 37 public theorems:

1. `concentration_scale_invariant`: for $\lambda>0$, $\bigl(N \ge c\,V \;\Longleftrightarrow\; \lambda N \ge c\,(\lambda V)\bigr)$.
2. `fixed_count_scales`: for $\lambda>0$, $\bigl(N^{\ast} \ge \lambda V \;\Longleftrightarrow\; N^{\ast}/\lambda \ge V\bigr)$.
3. `titration_setpoint`: for $c<a$, $\bigl(aV - S = cV \;\Longleftrightarrow\; V = S/(a-c)\bigr)$.
4. `titration_zero_c`: for $a \neq 0$, $S/(a-0) = S/a$.
5. `titration_strictMono_sites`: for $c<a$ and $S_1<S_2$, $\dfrac{S_1}{a-c} < \dfrac{S_2}{a-c}$.
6. `titration_ploidy`: $\dfrac{2S}{a-c} = 2\left(\dfrac{S}{a-c}\right)$.
7. `titration_strictMono_critical`: for $S>0$, $c_2<a$ and $c_1<c_2$, $\dfrac{S}{a-c_1} < \dfrac{S}{a-c_2}$.
8. `titration_strictAnti_production`: for $c<a_2$, $a_2<a_1$ and $S>0$, $\dfrac{S}{a_1-c} < \dfrac{S}{a_2-c}$.
9. `adder_fixed`: $\mathrm{adderMap}_\Delta(\Delta) = \Delta$.
10. `adder_error_halves`: $\mathrm{adderMap}_\Delta(V) - \Delta = \dfrac{V-\Delta}{2}$.
11. `adder_error_iterate`: $\mathrm{adderMap}_\Delta^{\circ n}(V) - \Delta = \dfrac{V-\Delta}{2^n}$.
12. `adder_orbit`: $\mathrm{adderMap}_\Delta^{\circ n}(V) = \Delta + \dfrac{V-\Delta}{2^n}$.
13. `adder_tendsto`: $\displaystyle\lim_{n\to\infty} \mathrm{adderMap}_\Delta^{\circ n}(V) = \Delta$.
14. `sizer_one_step`: $\mathrm{sizerMap}_{V_s}(V) = \dfrac{V_s}{2}$.
15. `sizer_iterate_succ`: $\mathrm{sizerMap}_{V_s}^{\circ(n+1)}(V) = \dfrac{V_s}{2}$.
16. `timerMap_eq`: $\mathrm{timerMap}_g(V) = \dfrac{g}{2}\,V$.
17. `timer_neutral`: $\mathrm{timerMap}_2(V) = V$.
18. `timer_expands`: $2<g \;\Rightarrow\; 0<V \;\Rightarrow\; V < \mathrm{timerMap}_g(V)$.
19. `timer_iterate`: $\mathrm{timerMap}_g^{\circ n}(V) = \left(\dfrac{g}{2}\right)^{n} V$.
20. `asymAdder_fixed`: for $p \neq 1$, $\mathrm{asymAdderMap}_{p,\Delta}\!\left(\dfrac{p\Delta}{1-p}\right) = \dfrac{p\Delta}{1-p}$.
21. `asymAdder_error`: for $p \neq 1$, $\mathrm{asymAdderMap}_{p,\Delta}(V) - \dfrac{p\Delta}{1-p} = p\left(V - \dfrac{p\Delta}{1-p}\right)$.
22. `asymAdder_error_iterate`: for $p \neq 1$,
    $$\mathrm{asymAdderMap}_{p,\Delta}^{\circ n}(V) - \frac{p\Delta}{1-p} = p^{n}\left(V - \frac{p\Delta}{1-p}\right).$$
23. `quad_fixed`: $\mathrm{quadMap}_C(C/3) = C/3$.
24. `quad_error`: $\mathrm{quadMap}_C(W) - C/3 = \dfrac{W-C/3}{4}$.
25. `quad_error_iterate`: $\mathrm{quadMap}_C^{\circ n}(W) - C/3 = \dfrac{W-C/3}{4^n}$.
26. `growth_law`: for $N>0$ and $\pi>0$, $\mu \mapsto \dfrac{\mu N}{\pi}$ is strictly monotone (the Lean statement names the production rate `k`).
27. `titration_growth_law`: for $\pi>0$, $\mu_1>0$, $\mu_2>0$, $\mu_1<\mu_2$, $c < \dfrac{\pi\ln 2}{\mu_2}$ and $S>0$,
    $$\frac{S}{\dfrac{\pi\ln 2}{\mu_1} - c} < \frac{S}{\dfrac{\pi\ln 2}{\mu_2} - c}.$$
28. `adder_stationary_variance`: $w = \dfrac{w}{4} + \dfrac{s}{4} \;\Rightarrow\; w = \dfrac{s}{3}$.
29. `geometric_sensor`: for $\gamma \neq 0$ and $T \ge 0$, $\bigl(T^{1/\gamma}\bigr)^{\gamma} = T$ (the substitution identity, not the geometric classification).
30. `adderStep_ge`: for $\Delta \le V$, $\Delta \le \mathrm{adderStep}_\Delta(V)$.
31. `adderStep_le`: for $\Delta \le V$, $\mathrm{adderStep}_\Delta(V) \le V$.
32. `adderStep_sub`: for $\Delta \le V$, $\mathrm{adderStep}_\Delta(V) - \Delta = \dfrac{V-\Delta}{2}$.
33. `adderStep_error`: for $\Delta \le V$,
    $$\Delta \le \mathrm{adderStep}_\Delta^{\circ n}(V) \;\wedge\; \mathrm{adderStep}_\Delta^{\circ n}(V) - \Delta = \frac{V-\Delta}{2^n}.$$
34. `adderStep_stabilizes`: for $\Delta \le V$, $\exists n,\ \mathrm{adderStep}_\Delta^{\circ n}(V) = \Delta$.
35. `powAdder_fixed`: for $1 \le n$, $\mathrm{powAdderMap}_{n,C}\!\left(\dfrac{C}{2^n-1}\right) = \dfrac{C}{2^n-1}$.
36. `powAdder_error`: for $1 \le n$, $\mathrm{powAdderMap}_{n,C}(W) - \dfrac{C}{2^n-1} = \dfrac{W - \dfrac{C}{2^n-1}}{2^n}$.
37. `powAdder_error_iterate`: for $1 \le n$,
    $$\mathrm{powAdderMap}_{n,C}^{\circ k}(W) - \frac{C}{2^n-1} = \frac{W - \dfrac{C}{2^n-1}}{(2^n)^k}.$$

### 4.6 Correction checks (`checks/Corrections.lean`, 11 statements)

The revision identities that are not already public theorems are checked as Lean declarations in `checks/Corrections.lean`. The file is part of the `CellSize` library, is imported by `CellSize.lean`, and contributes eleven statements to the 138-theorem count. All eleven declarations depend only on `{propext, Classical.choice, Quot.sound}`.

1. `adder_increment_half_threshold`: for $k \neq 0$, $\mu \neq 0$,
    $$\frac{k}{\mu}(V_d-V_b)=\frac{N^{\ast}}{2} \;\Rightarrow\; V_d-V_b=\frac{\mu N^{\ast}}{2k}.$$
2. `static_reference_multiplier`: $\dfrac{\beta V/(c^{\ast}-k)}{2}=\dfrac{\beta}{2(c^{\ast}-k)}\,V$.
3. `static_and_return_multipliers_not_identical`: $\dfrac{1}{2(5-2)} \neq \dfrac{1-1/2}{2}$.
4. `asymAdder_half_eq_adder`: $\mathrm{asymAdderMap}_{1/2,\Delta}(V)=\mathrm{adderMap}_\Delta(V)$.
5. `adder_fixed_point_is_Delta`: $\mathrm{adderMap}_\Delta(\Delta)=\Delta$.
6. `template_linear_reference`: for $V \neq 0$ and $a-c-\sigma \neq 0$,
    $$\frac{S_0+\sigma V}{V}=a-c \;\Rightarrow\; V=\frac{S_0}{a-c-\sigma}.$$
7. `template_linear_marginal`: for $V \neq 0$, $\dfrac{\sigma V}{V}=a-c \;\Rightarrow\; \sigma=a-c$.
8. `powAdder_fixed_real`: for $\alpha>0$ and $C>0$, with $V=\left(\dfrac{C}{2^{\alpha}-1}\right)^{1/\alpha}$,
    $$\frac{\bigl(V^{\alpha}+C\bigr)^{1/\alpha}}{2}=V.$$
9. `amir_value_at_v0`: for $v_0>0$, $2\,v_0^{1-\nu}v_0^{\nu}=2v_0$.
10. `amir_deriv_at_v0`: for $v_0>0$,
    $$\left.\frac{d}{dv}\Bigl(2\,v^{1-\nu}v_0^{\nu}\Bigr)\right|_{v=v_0}=2(1-\nu),$$
    hence the birth-size multiplier is $1-\nu$.
11. `powAdder_deriv_real`: for $\alpha>0$ and $C>0$, with $V=\left(\dfrac{C}{2^{\alpha}-1}\right)^{1/\alpha}$,
    $$\left.\frac{d}{dV}\left(\frac{(V^{\alpha}+C)^{1/\alpha}}{2}\right)\right|_{V}=2^{-\alpha}.$$

### 4.7 Closure derivations (`checks/OpenItems.lean`, 40 statements)

The mathematical content of the eight open items of §8 is derived as Lean declarations in `checks/OpenItems.lean`. The file is part of the `CellSize` library, is imported by `CellSize.lean`, and contributes forty statements to the 138-theorem count. Every declaration depends only on subsets of `{propext, Classical.choice, Quot.sound}`; five integer-lattice lemmas use only `{propext, Quot.sound}`. The grouping follows the open item.

**Quantitative calibration (G11).**

1. `inferred_c_eq`: for $V\neq0$, $$aV-S=cV \;\Rightarrow\; c=a-\frac{S}{V}.$$
2. `c_sensitivity`: for $V_1,V_2\neq0$, $$\left(a-\frac{S}{V_1}\right)-\left(a-\frac{S}{V_2}\right)=\frac{S\,(V_1-V_2)}{V_1V_2}.$$

**Geometric exponent (G12).**

3. `geometric_deriv`: for $T>0$ and $\gamma\neq0$, $$\frac{d}{dT}\,T^{1/\gamma}=\frac1\gamma\,T^{1/\gamma-1}.$$
4. `geometric_elasticity`: for $T>0$, $$T\cdot\frac1\gamma\,T^{1/\gamma-1}=\frac1\gamma\,T^{1/\gamma}.$$
5. `geometric_strictMono`: for $0<\gamma$ and $0<T_1<T_2$, $$T_1^{1/\gamma}<T_2^{1/\gamma}.$$

**Tissue threshold and level-2/level-1 coupling (G13).**

6. `tissue_setpoint`: for $c+m<a$, $$\bigl(aV-S=(c+m)V \;\leftrightarrow\; V=S/(a-(c+m))\bigr).$$
7. `tissue_threshold_strictMono`: for $c+m_2<a$, $m_1<m_2$ and $S>0$, $$\frac{S}{a-(c+m_1)}<\frac{S}{a-(c+m_2)}.$$
8. `tissue_deriv`: for $c+m<a$, $$\frac{d}{dm}\,\frac{S}{a-c-m}=\frac{S}{(a-c-m)^2}.$$

**Stochastic version.** Stationary second moments of the affine return map under multiplicative noise, the renewal-equation moment identity, and the lineage distribution for symmetric deterministic partitioning:

9. `stationary_variance`: for $q\neq1$ and $w=qw+s$, $$w=\frac{s}{1-q}.$$
10. `quadratic_noise_variance`: for $q\neq1$ and $w=qw+qm^2$, $$w=\frac{qm^2}{1-q}$$ (the quadratic variance–mean relation).
11. `multiplicative_noise_contraction`: for $|\eta|\le1$, $$\left|\frac{\eta(x+\Delta)}{2}-\frac{\eta(y+\Delta)}{2}\right|\le\frac12\,|x-y|.$$
12. `uniform_sq_integral`: $$\int_0^1\theta^2\,d\theta=\frac13.$$
13. `uniform_variance`: $$\frac13-\left(\frac12\right)^2=\frac1{12}.$$
14. `uniform_mean_integral`: $$\int_0^1\theta\,d\theta=\frac12.$$
15. `lineage_moment_identity`: for $\alpha\neq0$, $\log h\neq0$, $b_\alpha=h_\alpha d_\alpha$ and $l_\alpha=-(d_\alpha-b_\alpha)/(\alpha\log h)$, $$l_\alpha=\frac{h_\alpha-1}{\alpha\log h}\,d_\alpha.$$
16. `lineage_mean_symmetric`: for $b=d/2$ and $l=-(d-b)/\log(1/2)$, $$l=\frac{b}{\log 2}.$$
17. `lineage_log_variance_symmetric`: $$\mathrm{Var}(\log V_t)=\mathrm{Var}(\log V_b)+\frac{(\log 2)^2}{12}.$$

For symmetric deterministic partitioning, $V_t=V_d\,2^{-\theta}$ with $\theta$ uniform on $[0,1]$, so the lineage distribution has the cumulative function
$$\mathrm{lineageCDF}(V_d,v):=1-\frac{\log(V_d/v)}{\log 2}.$$
The function is the CDF on its support $[V_d/2,V_d]$; outside that interval it is the same analytic expression, not clamped.

18. `lineageCDF_at_half`: for $V_d>0$, $$\mathrm{lineageCDF}(V_d,V_d/2)=0.$$
19. `lineageCDF_at_self`: for $V_d>0$, $$\mathrm{lineageCDF}(V_d,V_d)=1.$$
20. `lineageCDF_hasDerivAt`: for $V_d>0$ and $v>0$, $$\frac{\partial}{\partial v}\,\mathrm{lineageCDF}(V_d,v)=\frac{1}{v\log 2}.$$
21. `lineageCDF_strictMono`: for $V_d>0$, $\mathrm{lineageCDF}(V_d,\cdot)$ is strictly monotone on $v>0$.

**Asymmetric division.** Both daughter fixed points, the mean bound and the population composition:

22. `asymAdder_complement_fixed`: for $p\neq0$, $$\frac{(1-p)\Delta}{p}\ \text{is fixed by}\ V\mapsto(1-p)(V+\Delta).$$
23. `asymAdder_mean_ge`: for $0<p<1$ and $\Delta\ge0$, $$\Delta\le\frac12\left(\frac{p\Delta}{1-p}+\frac{(1-p)\Delta}{p}\right).$$
24. `asym_second_moment_multiplier_lower`: $$\frac14\le\frac{p^2+(1-p)^2}{2}.$$
25. `asym_stationary_second_moment`: for $q\neq1$ and $S_2=q(S_2+3\Delta^2)$, $$S_2=\frac{3q\Delta^2}{1-q}.$$
26. `asym_population_composition`: for $r>0$ and $\Lambda_D r^2=\Lambda_M$, $$\frac{\Lambda_D r+\Lambda_M}{1+r}=\Lambda_D r.$$
27. `asym_population_geometric_mean`: for $\Lambda_D>0$, $$\Lambda_D\sqrt{\frac{\Lambda_M}{\Lambda_D}}=\sqrt{\Lambda_D\Lambda_M}.$$

**CA implementation.** The integer lattice automaton is the structure
$$\mathrm{CAState}:=\bigl(\mathrm{template}:\mathbb{N},\ \mathrm{accumulator}:\mathbb{N},\ \mathrm{volume}:\mathbb{N}\bigr),$$
$$\mathrm{CAStep}_k(s):=\bigl(s.\mathrm{template},\ s.\mathrm{accumulator}+k,\ s.\mathrm{volume}+1\bigr),$$
with the one-unit integer threshold $\mathrm{thresholdSignal}(S,k,c,V):=S+kV-cV$.

28. `CAStep_template`: $$\bigl(\mathrm{CAStep}_k^{\circ n}(s)\bigr).\mathrm{template}=s.\mathrm{template}.$$
29. `CAStep_accumulator`: $$\bigl(\mathrm{CAStep}_k^{\circ n}(s)\bigr).\mathrm{accumulator}=s.\mathrm{accumulator}+kn.$$
30. `CAStep_volume`: $$\bigl(\mathrm{CAStep}_k^{\circ n}(s)\bigr).\mathrm{volume}=s.\mathrm{volume}+n.$$
31. `thresholdSignal_nonneg_iff`: $$0\le S+kV-cV \;\leftrightarrow\; cV\le S+kV.$$
32. `titration_threshold_iff`: for $k<c$, $$cV\le S+kV \;\leftrightarrow\; (c-k)V\le S.$$
33. `titration_threshold_exact`: for $k<c$ and $(c-k)V=S$, $$S+kV=cV.$$
34. `titration_reaches`: for $k<c$, $$\exists V\ge V_0,\quad S+kV\le cV.$$

The template slice is the fixed count $S$ and the accumulator slice is the volume-proportional count $kV$; the threshold unit has integer weights $(1,k,-c)$, the smallest integer network that reads the titration threshold.

**General lineage kernel (stochastic partition $h$).** For a partition density $p_h$ with $L=\int_0^1 p_h(z)\log z\,dz=\mathbb{E}[\log h]$, the lineage kernel density is $p_h(z)\log z/L$.

35. `kernel_density_normalized`: for $L\neq0$ and $\int_0^1 p_h(z)\log z\,dz=L$, $$\int_0^1 \frac{p_h(z)\log z}{L}\,dz=1.$$
36. `kernel_density_nonneg`: for $p_h(z)\ge0$, $L<0$ and $0<z\le1$, $$\frac{p_h(z)\log z}{L}\ge0.$$
37. `kernel_inner_moment`: for $z>0$, $z\neq1$ and $\alpha\neq0$, $$\int_0^1 z^{\alpha\theta}\,d\theta=\frac{z^{\alpha}-1}{\alpha\log z}.$$

**Pushforward against the division-size distribution.** For a two-point division distribution with weights $w_1+w_2=1$:

38. `lineageCDF_mixture_strictMono`: for $w_1,w_2>0$ and $V_{d,1},V_{d,2}>0$, $$v\mapsto w_1\,\mathrm{lineageCDF}(V_{d,1},v)+w_2\,\mathrm{lineageCDF}(V_{d,2},v)$$ is strictly monotone on $v>0$.
39. `mixture_variance`: for $w_1+w_2=1$, $$w_1(s_1+m_1^2)+w_2(s_2+m_2^2)-(w_1m_1+w_2m_2)^2=w_1s_1+w_2s_2+w_1w_2(m_1-m_2)^2$$ (law of total variance).
40. `lineage_log_variance_mixture`: for $w_1+w_2=1$ and $d_1,d_2>0$, with component log-means $\log d_i-\tfrac12\log 2$ and kernel variance $(\log 2)^2/12$, $$\mathrm{Var}_l=\frac{(\log 2)^2}{12}+w_1w_2\bigl(\log d_1-\log d_2\bigr)^2.$$

## 5. Empirical Anchors from Public Data

None of the datasets below measures $R$, $k$ or $c^{\ast}$ directly. They constrain the direction and the candidate ranking, and they are reported here with the same discipline as the formal statements: each number is a measured or recomputed quantity, and each reading is marked as a constraint rather than a proof.

### 5.1 Human hiPSC: the nucleus tracks cell size sublinearly

The Allen Institute Cell Feature Explorer v1.8 export contains $39{,}200$ human hiPSC measurements of cell and nuclear volume and surface area. The scaling exponents and distribution moments are:

| Quantity (measured) | Value |
| :--- | :--- |
| Cell volume, mean / SD / CV | $2124\ \text{fL}$ / $630\ \text{fL}$ / $0.297$ |
| Nuclear volume, mean / SD / CV | $647\ \text{fL}$ / $226\ \text{fL}$ / $0.349$ |
| Log–log slope, nuclear volume vs cell volume | $0.731$ ($r = 0.52$) |
| Log–log slope, nuclear surface area vs nuclear volume | $0.657 \approx 2/3$ |
| Log–log slope, cell surface area vs cell volume | $0.719$ |
| Mean nuclear/cell volume ratio | $0.31$ |
| Mean surface/volume | $0.50\ \mu\text{m}^{-1}$ |
| Raw cell-volume skew / excess kurtosis | $1.12$ / $2.48$ |
| Log cell-volume skew / excess kurtosis | $0.24$ / $-0.03$ |

*Table 7: Allen hiPSC cell and nuclear size statistics (39,200 cells).*
The sublinear $0.731$ exponent means the nucleocytoplasmic ratio is **not clamped**: the nuclear compartment grows more slowly than the cytoplasmic volume. That is the signature expected when a fixed-count template component is diluted by growth, and the opposite of a pure sizer on a fixed N/C ratio. The nuclear envelope obeys the Euclidean area law ($0.657 \approx 2/3$), while the cell surface deviates from it ($0.719$), indicating that cell shape is not isometric during the cycle. The population is close to log-normal in volume. Caveat: the $39{,}200$ cells mix many cell lines and tagged structures, so the shape moments are weaker evidence than the scaling exponents.

### 5.2 *E. coli*: adder-dominated return maps and within-condition initiation-mass invariance

| Measurement (source) | Dataset | Result | Reading |
| :--- | :--- | :--- | :--- |
| Return map, division vs birth length | Jun-lab mother machine, $7$ media, $n = 7{,}443$–$16{,}842$ cycles | slope $0.77$–$1.06$ | birth-size multiplier $\approx \text{slope}/2 = 0.38$–$0.53$: adder-dominated, weakly sizer-like in glycerol |
| Initiation size per ori | Si et al. 2019, $7$ conditions, $n = 10{,}940$ | per-condition CV $0.084$–$0.123$ (pooled CV $0.192$); across-condition mean $1.12$–$2.00$; slope vs birth size $-0.13$ | initiation mass is nearly invariant *within* a condition: DnaA/oriC behaves like a fixed-count template, not a birth-volume reference |

*Table 8: E. coli return-map slopes and within-condition initiation-size invariance.*
The return-map slope is the empirical multiplier of §3.1. A slope near $1$ means that division size is proportional to birth size (adder-like in the added-size coordinate); a slope near $0$ means a sizer. The observed range brackets the adder, with the sizer tendency appearing in slower media. The within-condition initiation-mass invariance is the strongest single hint that the origin/DnaA system carries a template-like reference. The mother-machine data are from Taheri-Araghi et al. (2015) and the Jun-lab repository (jun.ucsd.edu/mother_machine.php); the initiation measurements are from Si et al. (2019), in the classical initiation-mass tradition of Donachie (1968), Cooper \& Helmstetter (1968) and Sompayrac \& Maaløe (1973).

### 5.3 Chromatin-associated KRP4, Whi5/SBF, *Xenopus*, frog erythrocytes and Allen hiPSC

| Test (dataset) | Dataset | Result | Reading |
| :--- | :--- | :--- | :--- |
| KRP4 nuclear amount vs nuclear volume | D'Ario et al. 2021, *Arabidopsis*, $6{,}261$ cells | slope $1.11$, $r = 0.90$ | KRP4 amount scales with nuclear/chromatin volume |
| KRP4 nuclear amount vs cell volume | same | slope $0.21$, $r = 0.15$ | KRP4 does not track cell volume directly |
| Whi5 nuclear localisation vs volume | Pietsch et al. 2022, $4$ time courses | slope $-0.16$ to $+0.33$, $r \le 0.35$ | proxy readout, no clean dilution law; not decisive |
| Myo1 ring measure vs volume | same | slope $-0.31$ to $+0.38$ | condition-dependent, no single scaling |
| Nuclear volume vs cell diameter | *Xenopus* embryo (eLife 84360), $660$ cells | slope $0.95$, $r = 0.82$ | nuclear volume scales roughly linearly with cell diameter, hence strongly sublinearly with cell volume |
| Nuclear area vs cell area | frog erythrocytes (Niide et al. 2022), $961$ cells | slope $0.91$, $r = 0.94$ | nuclear size closely follows cell size |
| Nuclear area vs genome size | frog erythrocytes, $679$ cells | slope $0.66$, $r = 0.90$ | DNA content also matters |
| Partial correlations, frog RBC | $654$ cells with all three | nuclear–cell given genome $0.69$; nuclear–genome given cell $0.24$ | in terminally differentiated RBCs, cell size dominates over genome content |
| Nuclear volume vs cell volume | Allen hiPSC, $39{,}200$ cells | slope $0.73$, $r = 0.52$ | sublinear coupling of nucleus to cell |

*Table 9: Nuclear, chromatin and cell-size scaling across public datasets.*
A further anchor is the Skotheim-lab population dataset for Xie et al. 2025 (`all_cells.csv`, $12{,}575$ cells; values in the export's units, with DAPI and p107 as intensity proxies): volume mean $42{,}908.8$ (CV $0.435$), area mean $1{,}024.96$ (CV $0.285$), total DAPI mean $170{,}929.5$ (CV $0.393$), with Pearson correlations $r(\text{volume}, \text{DAPI}) = 0.548$, $r(\text{volume}, \text{p107}) = 0.697$ and $r(\text{volume}, \text{area}) = 0.973$. The direction is consistent with size co-varying with DNA-bound and Rb-family counts; being a single 2D imaging dataset with intensity proxies, it anchors direction, not exponents.

Surface-area sizer data from *S. pombe* (`pombesize`; Miller et al. 2023, $1{,}242$ cells across $25$ conditions) and confinement tables from MDCK epithelium (Devany et al. 2023) are located in the workspace; the area/volume switch quoted in §3.4 is from the single-cell analysis of Miller et al. (2023), and the MDCK volume table supplies the level-2 boundary shift of §3.5.

### 5.4 Integer-state grow-and-divide CA experiment

A 1D grow-and-divide CA was implemented with integer node counters, local node updates, and division that cuts the node list and partitions counters proportionally with deterministic pseudo-random noise (fixed-point scale $1000$, LCG randomness). The slope of added size vs birth size is $0$ for a perfect adder, $-1$ for a perfect sizer and $+1$ for a neutral timer ($g=2$).

| Case | CV of division size | slope(added, birth) | slope(division, birth) |
| :--- | ---: | ---: | ---: |
| Timer, fixed time | $0.029$ | $-0.03$ | $0.97$ (neutral) |
| Accumulator $\alpha = 0$ (timer-like) | $0.021$ | $-0.82$ (unstable) | $0.18$ |
| Accumulator $\alpha = 1$ (**adder**) | $0.080$ | $0.04$ | $1.04$ |
| Accumulator $\alpha = 2$ (sizer-like) | $0.041$ | $-0.99$ | $0.01$ |
| Titration, fast turnover | $0.005$ | $-2.67$ | $-1.67$ |
| Asymmetric partition $p = 0.4$ | $0.070$ | $-0.05$ | $0.95$ |

*Table 10: Integer-state CA regimes (400 lineages after burn-in).*
The titration row is strongly corrective (slopes below $-1$) rather than a perfect sizer; the values are reported as recorded in `results.json`. Two sweeps of the same integer CA reproduce the analytic laws:

| Sweep (parameter) | Result |
| :--- | :--- |
| Template count $S = 250, 500, 1000, 2000$ (titration) | mean division size $253, 509, 1020, 2039$: linear in $S$ |
| Growth rate $\mu = 10, 20, 30, 40$ (adder) | mean division size $911, 1920, 2946, 3911$: linear in $\mu$ |

*Table 11: Template-count and growth-rate sweeps of the integer-state CA.*
The absolute CV values are model-dependent (they depend on how noise is injected) and are not claimed as a measurement of molecular-noise optimality. The slopes, the classification and the two linear sweeps are the quantitative content.

---

## 6. Quantitative Calibration of the Master Formula

The master formula is $V^{\ast} = S/(a-c)$ with $S$ template sites, $a$ initiator concentration produced per cycle and $c$ critical free initiator concentration. Throughout, $S$ is expressed in concentration-equivalent units (nM fL): a molecule count is multiplied by $1.661$ when divided by a concentration in nM. $1$ molecule in $1\ \text{fL}$ is $1.661\ \text{nM}$ ($1\ \text{fL} = 1\ \mu\text{m}^3$).

### 6.1 *E. coli*: DnaA at replication initiation

Data: Si et al. 2019 (initiation size per ori, division size, width, growth rate, $7$ media, $10{,}940$ cells); Schmidt et al. 2016 (DnaA/FtsZ/SeqA/DiaA/Hda copies per cell across $22$ conditions, and single-cell volume per medium); Olivi et al. 2025 (DnaA boxes and origins per cell: $1.78$ slow, $3.75$ intermediate, $4.82$ fast growth); Stringer et al. 2024 (DnaA ChIP-seq, $90$ putative bound regions in LB); Boesen et al. 2024 (DnaA-ATP/ADP model and flow cytometry).

| Quantity (measured) | Value |
| :--- | :--- |
| $V^{\ast}$ initiation volume per ori | $0.40$–$0.66\ \text{fL}$, median $0.45$ |
| $a$ DnaA concentration | $26$–$59\ \text{nM}$, median $43$ |
| DnaA molecules per ori at initiation | $8.7$–$19.6$, median $12.7$ |
| Bound DnaA per ori | $5.1$–$13.1$, median $8.7$ ($55$–$75\%$ bound fraction) |
| DnaA boxes per DnaA molecule | $5.8$–$16.8$ (from Schmidt proteomics); $0.3$–$0.8$ (from $1{,}000$–$2{,}500$ copies/cell) |

*Table 12: DnaA quantities for the calibration (growing conditions).*
The ranges and medians are over the $15$ growing conditions; the two stationary-phase conditions in the underlying table are excluded (including them changes $a$ to a $25.9$–$59.0\ \text{nM}$ range with median $42.4$ and raises boxes per DnaA to $31.1$).

**Per-origin bookkeeping.** $V^{\ast}$ is per origin, while the ChIP-bound and genome-wide box counts are per cell. With $n$ origins, a whole-cell count $S_{\mathrm{cell}}$ contributes $S_{\mathrm{cell}}/n$ to each origin and

$$c = a - \frac{S_{\mathrm{cell}}/n}{V^{\ast}}\times 1.661\ \mathrm{nM}.$$

The measured origin counts are $n=1.78$ (slow), $3.75$ (intermediate), $4.82$ (fast) (Olivi et al. 2025). The oriC-local counts ($5$ R boxes, $12$ boxes within $10\ \text{kb}$) are already per origin. Solving for $c$ at the proteomic median $a=43\ \mathrm{nM}$ and $V^{\ast}=0.447\ \mathrm{fL}$:

| $S$ definition | count as measured | per-origin count at $n=1.78/3.75/4.82$ | derived $c$ (nM) at the three $n$ | $c>0$? |
| :--- | ---: | :--- | :--- | :--- |
| oriC R boxes (R1–R5) | $5$ per ori | $5/5/5$ | $24.5/24.5/24.5$ | yes |
| DnaA boxes within $10\ \text{kb}$ | $12$ per ori | $12/12/12$ | $-1.5/-1.5/-1.5$ | marginal |
| ChIP-seq bound regions (LB) | $90$ | $50.7/24.0/18.7$ | $-145/-46/-26$ | no |
| Genome-wide DnaA boxes | $775$ | $436/206/161$ | $-1580/-724/-555$ | no |

*Table 13: Derived free DnaA concentration $c$ per template definition and origin count.*
With the proteomic abundance, only the oriC R-box cluster robustly gives $c>0$; the $10\ \text{kb}$ cluster is marginal; the ChIP-bound and genome-wide inventories require $c<0$. The picture changes with the $10$–$20\times$ higher immunoblot/fluorescence estimates ($1{,}000$–$2{,}500$ molecules per cell, $a=585$–$1{,}462\ \mathrm{nM}$): $S=90$ gives positive $c$ at every measured $n$, and $S=775$ gives $c\approx-1.0\times10^3$ to $-161\ \mathrm{nM}$ at slow growth, $-182$ to $+695\ \mathrm{nM}$ at intermediate growth, and $-13$ to $+864\ \mathrm{nM}$ at fast growth (e.g. $n=4.82$, $a=1{,}462\ \mathrm{nM}$ gives $c\approx+864\ \mathrm{nM}$). The genome-wide inventory is therefore excluded under the proteomic abundance, but not under every published abundance estimate once the measured origin counts are applied.

The box inventory still acts as a buffer rather than an equimolar template: depending on the abundance estimate, the cell has $0.3$–$17$ DnaA boxes per DnaA molecule, consistent with the measured $55$–$75\%$ bound fraction. With the proteomic abundance and $S=5$, $c\approx0.6\,a$: initiation happens when the free DnaA pool is a sizeable fraction of total DnaA, with the ATP/ADP ratio as the remaining control knob.

The critical concentration is not only inferred. DnaA binds individual 21-bp DnaA boxes with dissociation constants of $1$–$50\ \text{nM}$ (Schaper \& Messer 1995); at oriC, R1 is protected at about $1\ \text{nM}$ DnaA while the double-stranded ATP-DnaA boxes require about $400\ \text{nM}$ (Speck \& Messer 2001), with the ATP/ADP state of DnaA as the remaining regulator (Boesen et al. 2024). The inferred oriC value, $c\approx24.5\ \text{nM}$, lies inside the measured specific-box range. The direct measurement is therefore consistent with the titration set point at the origin; it does not rescue the ChIP-bound and genome-wide inventories, for which the inferred $c$ is negative. The identity $c=a-S/V^{\ast}$ is a Lean theorem (`inferred_c_eq`) and its sensitivity $\delta c\approx(S/V^2)\,\delta V$ is `c_sensitivity` (§4.7). For *S. cerevisiae*, the Whi5–SBF dissociation constant is a model parameter rather than a measured $K_d$ (Heldt et al. 2018), so $c$ remains inferred there.

Caveats: $V^{\ast}$ is per ori and uses a rod-geometry volume from width and length; the origin count is from a different strain/condition set, is a cell-cycle average rather than an initiation-time count, and is correlated with growth rate and DnaA abundance; the absolute DnaA abundance is the dominant uncertainty (proteomics $46$–$134$ vs. immunoblot/fluorescence $1{,}000$–$2{,}500$ molecules/cell); and $c$ is derived from the set point, not measured directly. A direct DnaA titration curve at oriC ($K_d$ per box class) is the missing experiment.

![](figures/fig6_origin_calibration.pdf)
*Figure 6: Per-origin calibration. Whole-cell template counts are divided by the measured origin number before $c=a-(S/n)/V^{\ast}\times1.661$ is evaluated; only the oriC R-box cluster is robustly positive at proteomic abundance.*

### 6.2 *S. cerevisiae*: Whi5 at Start

Data: Zheng et al. 2026, single-molecule tracking plus copy-number calibration by nuclear-pore fluorescence in daughter cells.

| Quantity (measured) | Value |
| :--- | :--- |
| $V^{\ast}$ at Start (daughter) | $30 \pm 5\ \text{fL}$ (trend break; CLN1/2 onset at $30$–$35\ \text{fL}$) |
| Whi5 total | $\sim 300$ copies/cell, weakly size-dependent |
| Whi5 bound at Start | $102.1 \pm 32.8$ molecules |
| SBF (Swi4) total | $<50$ copies ($<20\ \text{fL}$) $\to$ $>125$ ($>50\ \text{fL}$) |
| SBF bound | $39.9 \pm 3.9$ ($<30\ \text{fL}$) $\to$ $99.8 \pm 12.4$ ($>45\ \text{fL}$) |
| SBF sites | $\sim 200$ promoters, $200$–$400$ SCB sites |

*Table 14: Whi5/SBF quantities at Start.*
Derived calibration:

| Quantity (measured) | Value |
| :--- | :--- |
| Free Whi5 at Start | $300 - 102 = 198$ molecules |
| $a$ total Whi5 concentration | $16.6\ \text{nM}$ |
| $c$ free Whi5 concentration at Start | $11.0\ \text{nM}$ |
| $a-c$ | $5.65\ \text{nM}$ |
| Implied $S$ at the measured set point | $\sim 100$ Whi5-binding capacity |

*Table 15: Derived Whi5 calibration.*
**The template is not fixed in this system.** SBF total grows from $<50$ copies ($<20\ \text{fL}$) to $>125$ ($>50\ \text{fL}$), and bound SBF from $39.9$ to $99.8$. Write the template in molecules as $S(V)=S_0+\sigma V$, with $\sigma$ measured in nM through the $1.661$ conversion. The threshold condition $1.661\,S(V)/V=a-c$ becomes (the Lean check `template_linear_reference` states the unit-free form)

$$\frac{1.661\,S_0}{V}+\sigma=a-c \;\Longleftrightarrow\; V^{\ast}=\frac{1.661\,S_0}{a-c-\sigma} \qquad (a>c+\sigma).$$

If $S$ is purely proportional ($S_0=0$), the condition reduces to $\sigma=a-c$: a size-independent statement that does not set $V$. At Start the measured values give $\sigma=S/V\times1.661\approx(100/30)\times1.661=5.54\ \text{nM}$ and $a-c=5.65\ \text{nM}$, so the system sits numerically at this marginal case within the order-of-magnitude errors. The residual is $a-c-\sigma\approx0.11\ \text{nM}$: reproducing $V^{\ast}=30\ \text{fL}$ would require $S_0\approx30\times0.11/1.661\approx2$ molecules, while the SCB motif inventory ($200$–$400$) would give $V^{\ast}\approx1.661\times200/0.11$ to $1.661\times400/0.11\approx3.0\times10^3$–$6.0\times10^3\ \text{fL}$. A fixed motif template is therefore inconsistent with the measured Start volume, and a purely proportional template does not determine it; the observed volume must come from the size dependence of SBF (activator titration) or another mechanism.

If the full SCB set is nevertheless treated as a fixed template, the set point with $a-c=5.65\ \text{nM}$ is $V^{\ast}=S/(a-c)=59$–$117\ \text{fL}$, $2$–$4\times$ the measured $30\ \text{fL}$. The two calculations bracket the possibilities: a fixed large template overshoots, while the measured occupied template is marginal. The calibration therefore does not test the fixed-$S$ law in this cell type; it shows that Whi5 titration alone is incomplete, consistent with the combined inhibitor-dilution plus activator-titration model in the literature (Heldt et al. 2018; Zheng et al. 2026). The Whi5–SBF dissociation constant is not a fixed $K_d$ in the literature: the quantitative model uses an effective constant $K_{ws}$ that depends on phosphorylation activity in a sigmoid, so it cannot be compared with $c$ as a binding affinity (Dorsey et al. 2018).

Caveats: the Whi5 copy number is an order-of-magnitude figure; bound numbers are extrapolated from bound fractions times copy number; and $c$ is derived from $V^{\ast}$, not measured as a $K_d$.

### 6.3 Initiator identities across checkpoints

The following table separates two things that the word "initiator" often conflates: **identity** (which molecule; genetic evidence) and **stoichiometry** (how many; quantitative proteomics or single-molecule counts).

| # | Checkpoint (level) | Initiator(s) | Template / fixed count $S$ | Threshold $c$ |
| :---: | :--- | :--- | :--- | :--- |
| 1 | *E. coli* oriC initiation (L1) | ATP-DnaA at oriC; DiaA, IHF, HU; DARS1/2 recycling; SeqA, Hda, ADP-DnaA antagonists; datA sink | oriC R1–R5 + $\tau$: $5$ boxes $<250\ \text{bp}$, $6$ $<1\ \text{kb}$; genome-wide $775$ | DnaA-ATP at oriC for open complex; ATP/ADP ratio |
| 2 | *E. coli* Z-ring division (L1) | FtsZ-GTP polymer; FtsA, ZipA, ZapA/B/C/D; FtsEX, FtsQ/L/B, FtsW, FtsI, FtsN; MinCDE, SlmA/Ter | Z-ring stoichiometry / septal sites; FtsZ $1{,}453$–$7{,}898$ copies/cell | Divisome maturation (FtsN arrival) |
| 3 | *B. subtilis* initiation and division (L1) | DnaA (DnaD/DnaB, Soj/Spo0J, SirA); FtsZ, MinJ/DivIVA, Noc, EzrA | oriC boxes; Z-ring sites | DnaA-ATP; MinJ/DivIVA geometry |
| 4 | *C. crescentus* G1/S and division (L1) | CtrA$\sim$P, DnaA, GcrA; DivK$\sim$P, CckA/ChpT; FtsZ | CtrA sites at oriC (a few dozen); oriC boxes | CtrA$\sim$P level; DivK phosphorylation |
| 5 | *S. cerevisiae* Start (L1) | Whi5 at SBF/MBF; Cln3–Cdk1; Bck2; Cln1/2–Cdk1 | $\sim 200$ G1/S promoters, $200$–$400$ SCB sites; SBF $50$–$125$ copies; Whi5 $\sim 300$ | Whi5 phosphorylation, release/export; free Whi5 threshold; SBF bound $40 \to 100$ |
| 6 | *S. cerevisiae* mitotic exit (L1) | MEN (Cdc14), Clb2–Cdk1, Ace2; Whi5 partitioning | Daughter-specific partitioning ratio | Cdc14 release; bud-neck position |
| 7 | *S. pombe* G2/M, NETO (L1) | Cdr2–Cdr1–Wee1 cortical nodes; Pom1 inhibitor; Cdc25; Plo1; Cdc13–Cdc2 | Cortical node number (scales with surface area) | Cdr2 nodal density; Pom1 at medial nodes |
| 8 | *S. pombe* G1/S (L1) | Whi5 repressing MBF (with Yox1/Yhp1); Rum1; Ste9 | MBF sites | Whi5 concentration / CDK activity |
| 9 | Mammalian restriction point (L1) | Rb–E2F; cyclin D–CDK4/6; p21/p27, p53 | E2F sites on promoters | Rb phosphorylation; size-dependent Rb dilution |
| 10 | Mammalian G2/M (L1) | CDK1–cyclin B; Wee1/Myt1; Cdc25A/B/C; Plk1 | Duplicated centrosomes / nuclear count | CDK1 activity threshold |
| 11 | *Xenopus* mid-blastula transition (L1$\to$L2) | Histone H3/H4 titration; replication factors Cut5, RecQ4, Drf1, Treslin; Chk1 | DNA content vs maternal histone/replication-factor pool | N/C ratio threshold |
| 12 | *Chlamydomonas* multiple fission (L1) | CDKG1–RBC (G1 commitment sizer); DP1–E2F; mitotic sizer | Genome/DNA copies; size window | Minimum size for commitment; daughter-size window |
| 13 | *Arabidopsis* shoot meristem (L1) | KRP4, SMR, RBR–E2F | Chromatin-bound KRP4 proportional to DNA content | Free KRP4 concentration |
| 14 | Diatom size ratchet (L1) | SST programme: Myb3R5/Myb2R2-dominated sexual-fate GRN (Bilcke et al. 2026), $21$ small-cell-upregulated genes (Belišová et al. 2025); upstream size sensor **blocked**: no published identity | Theca (inherited valve); cumulative division history | Critical minimal size for sexualization; pheromone |
| 15 | Tissue boundary / organ size (L2) | Hippo: NF2, LATS1/2, YAP/TAZ–TEAD; mechanical tension; contact inhibition | Cell–cell junction area / adhesion sites | Tension threshold; morphogen level ($c_{\mathrm{eff}}=c+m$) |

*Table 16: Initiator identities across checkpoints.*
Row sources: 1 Christensen et al. (1999), Olivi et al. (2025), Stringer et al. (2024), Boesen et al. (2024), Si et al. (2019); 2 Si et al. (2019), Schmidt et al. (2016); 3 Willis \& Huang (2017); 4 GEO GSE3171; 5 Schmoller et al. (2015), Heldt et al. (2018), Zheng et al. (2026); 6 Stegmeier \& Amon (2004); 7 Martin et al. (2009), Moseley et al. (2009), Pan et al. (2014), Miller et al. (2023); 8 GEO GSE285081/GSE285763; 9 Zatulovskiy et al. (2020); 10 Nurse (1990); 11 Amodeo et al. (2015), Collart et al. (2013); 12 Li et al. (2016), Liu et al. (2023); 13 D'Ario et al. (2021); 14 Lewis (1984), Belišová et al. (2025), Bilcke et al. (2026); 15 Dupont et al. (2011).

Rows 1, 2, 5, 7, 11 and 13 have both an exact molecular identity and a measured absolute count; rows 3, 4, 6, 8, 9, 10, 12 and 15 have exact genetic identities but only relative counts; row 14 has a named SST transcriptional programme and the theca template but no established upstream size sensor. No row is without an identity: the table closes G10 at the level of named transducers and templates, with the diatom sensor recorded as the one molecular absence.

---

## 7. Flagship Falsifiable Predictions

Each prediction below is backed by an explicit Lean declaration (§4) and by quantitative data where such data exist. Each is stated in the form that makes it killable: what the Nested CA account predicts, what the competing account predicts, and what observation would falsify the CA account.

### 7.1 Prediction 1: template titration and the divergence of the size set point

> **Prediction 1 — Template Titration (`template_surplus_law`, `titration_setpoint`, `titration_strictMono_sites`):**
> Adding decoy or high-affinity template sites (DnaA boxes, SBF sites, KRP4-bound chromatin, Z-ring docking sites) shifts the division set point by
> $$\Delta V^{\ast} \approx \frac{\Delta S \cdot 1.661\ \mathrm{nM\,fL}}{a-c},$$
> and the shift **diverges** as the critical concentration $c$ approaches the supply $a$. Removing titration sites shifts the set point down by the same law. Ploidy acts as a template multiplier: doubling $S$ doubles $V^{\ast}$ at fixed $a$ and $c$.

#### Experimental Contrast and Falsification Criterion (Prediction 1)

- **Buffer-only alternative (extra sites sequester initiator without acting as a template):** the set point is insensitive to site count because free initiator is buffered.
- **Nested CA prediction:** the fixed-count template is the absolute ruler (`fixed_count_scales`), so site count enters linearly in the numerator and the sensitivity is the factor $1/(a-c)$ (`template_surplus_law`). Existing support: extra DnaA boxes increase initiation mass (Christensen et al. 1999); `datA` deletion increases origin number and decreases size (Kitagawa et al. 1998; Olivi et al. 2025); ploidy scales yeast size (Schmoller et al. 2015).
- **Protocol:** in *E. coli*, integrate an inducible array of DnaA-box decoys (e.g. 20–40 R1 boxes at a neutral locus) and measure initiation volume per ori by single-cell microscopy or flow cytometry; in *S. cerevisiae*, use an integrated SCB-site array. Readout: $V^{\ast}$ and division size. Expected effect: $\Delta V^{\ast} \approx 1.661\,\Delta S/(a-c)$; with the oriC calibration ($S=5$, $a-c\approx18.6\ \text{nM}$), 10 extra boxes give $\Delta V^{\ast}\approx0.9\ \text{fL}$. Control: the same array with mutated, non-binding sites. Falsification threshold: no shift, or a shift that does not grow as $c$ is varied toward $a$.
- **Falsification criterion:** if adding or removing template sites produces no shift, or a bounded shift that does not grow as $c \to a$, the template-reference claim is falsified.

### 7.2 Prediction 2: reference scaling moves the return-map multiplier

> **Prediction 2 — Reference Scaling (`reference_return_map`, `reference_slope_adder`, `reference_slope_sizer`):**
> When the inherited count scales with birth size, $N_b = \beta V_b$, the return-map multiplier is
> $$a_{\mathrm{mult}} = \frac{1-\beta/k}{2},$$
> interpolating linearly from $1/2$ (adder, $\beta = 0$) to $0$ (sizer, $\beta = k$). Genetically or pharmacologically shifting how much of the regulator is inherited in proportion to birth size should move the measured multiplier along this line.

#### Experimental Contrast and Falsification Criterion (Prediction 2)

- **Two-parameter phenomenological alternative (sizer plus timer, Fan \& Lei 2025):** the return-map multiplier is a plane in two parameters, not a single line; a perturbation of the inherited reference should not move it along one line.
- **Nested CA prediction:** the three phenotypes are regimes of one reference parameter (`reference_return_map`); the multiplier is a linear function of the inheritance exponent $\beta/k$.
- **Protocol:** change the inherited fraction of a regulator by fusing it to an inducible degron or by altering its partitioning (Whi5 in daughter cells, DnaA at oriC), and measure the birth-size return-map slope for each perturbation at matched mean size. Expected effect: slope $(1-\beta/k)/2$ moves from $1/2$ to $0$. Control: a neutral fluorescent marker subjected to the same perturbation. Falsification threshold: the slope is invariant, or jumps between regimes without traversing the line.
- **Falsification criterion:** if the measured multiplier is invariant under controlled changes in the size-scaling of the inherited reference, or jumps discontinuously between regimes without traversing the interpolating line, the one-parameter reference account is falsified.

### 7.3 Prediction 3: stage dominance

> **Prediction 3 — Stage Dominance (`sizer_theorem`, `multistage_sizer_theorem`, `AffineMap.slope_comp`):**
> In a multistage cycle, a stage with multiplier $0$ (a sizer) makes the composite multiplier exactly $0$, regardless of the other stages. Perturbing a non-sizer stage shifts the mean size but cannot change the composite slope while the sizer stage remains; removing the sizer stage (making its multiplier nonzero) releases the composite multiplier from $0$ and therefore weakens size control.

#### Experimental Contrast and Falsification Criterion (Prediction 3)

- **Independent-stage renewal alternative (Fan \& Lei 2025):** each stage contributes additively to the size variance, so no single stage is structurally privileged and any stage perturbation changes the composite slope in proportion to that stage's multiplier.
- **Nested CA prediction:** multipliers multiply under composition (`AffineMap.slope_comp`) and zero is absorbing (`sizer_theorem`), so the sizer stage is structurally privileged: a zero multiplier cannot be overridden by any other stage.
- **Protocol:** in a multistage cycle (e.g. G1 Whi5–SBF sizer followed by S/G2/M timer), degrade one stage's factor with an inducible degron at two doses and measure the composite slope and mean size. Expected effect: a non-sizer perturbation changes the mean but leaves the slope at $0$ while the sizer is intact; removing the sizer makes the slope nonzero. Control: the same degradation in a strain lacking the sizer module. Falsification threshold: equal slope change for all stages, or a nonzero sizer stage that fails to zero the composite.
- **Falsification criterion:** if perturbing a non-sizer stage changes the composite slope as much as removing the sizer stage, or if a nonzero sizer stage fails to make the composite slope zero, the stage-dominance prediction is falsified.

### 7.4 Prediction 4: geometric sensor exponent

> **Prediction 4 — Geometric Sensor Exponent:**
> A membrane-bound sensor reads area, so the set point obeys
> $$V^{\ast} = \left(\frac{S}{a-c}\right)^{1/\gamma}, \qquad \gamma = \frac{2}{3}\ \text{for a membrane sensor},$$
> whereas a cytoplasmic volume sensor obeys the linear form ($\gamma = 1$). The same cell switching the sensor from cytoplasm to membrane should change the exponent from $1$ to $3/2$ in the size coordinate.

#### Experimental Contrast and Falsification Criterion (Prediction 4)

- **Sensor-agnostic threshold alternative:** the set point is a function of the molecular threshold only; moving the sensor from cytoplasm to membrane changes $a$ but not the geometry exponent $\gamma$.
- **Nested CA prediction:** the readout projects the extensive variable seen by the sensor; geometry fixes $\gamma$ and hence the exponent of the set point. The Lean lemma `geometric_sensor` records only the substitution $(T^{1/\gamma})^\gamma=T$; the classification itself is analytic. Existing support: fission yeast reads area through cortical Cdr2/Pom1 nodes (Pan et al. 2014); bacteria read volume/length.
- **Protocol:** in *S. pombe*, compare a cortical membrane sensor (Cdr2/Pom1) with a cytoplasmic volume sensor over the same cell-size range, and measure the set point as a function of $S$ (or of $a-c$ via growth). Expected effect: exponent $3/2$ for the membrane sensor and $1$ for the volume sensor. Control: a cytoplasmic reporter with the same fluorophore and expression level. Falsification threshold: the same exponent for both.
- **Falsification criterion:** if a verified membrane-bound sensor and a verified volume sensor produce the same set-point exponent, or if the exponent is intermediate and not explained by a mixed localization, the geometric classification is falsified.

### 7.5 Prediction 5: locality and percolation of the reference readout

> **Prediction 5 — Locality and Percolation (`local_rule_blind_to_outside`, `local_rule_congruence`):**
> If the reference readout requires multi-hop intracellular transport, then fragmenting the cytoskeletal/organelle graph below the percolation threshold $p_c$ should abolish size sensing while bulk concentrations of ATP, enzymes, chaperones and transcription factors remain intact. Size control should collapse discontinuously at $p_c$, not degrade smoothly with drug dose.

#### Experimental Contrast and Falsification Criterion (Prediction 5)

- **Well-mixed reaction–diffusion alternative:** because bulk concentrations are preserved and diffusion over micron distances remains fast, size sensing degrades smoothly and monotonically as the cytoskeleton is thinned.
- **Nested CA prediction:** a local rule cannot see outside its causal ball (`local_rule_blind_to_outside`, `local_rule_congruence`); when the graph disconnects, no multi-hop reference signal crosses the cut regardless of node-internal chemistry. This is the cell-size counterpart of the companion manuscript's intracellular percolation prediction.
- **Protocol:** titrate latrunculin A/nocodazole or mitochondrial fission/fusion in single cells; measure the percolation threshold of the cytoskeletal/organelle graph by imaging, and the accuracy of a multi-step stress decision (HSF1, NF-$\kappa$B or osmotic reporters) with bulk ATP and enzyme concentrations clamped. Expected effect: a step change at $p_c$. Control: a single-step readout that needs no multi-hop transport. Falsification threshold: smooth monotone degradation across $p_c$.
- **Falsification criterion:** if size control survives complete graph disconnection (with bulk chemistry intact), or if it degrades smoothly across $p_c$ with no discontinuity, the claim that size sensing is a graph-coupled CA readout is falsified.

### 7.6 Additional predictions

| # | Claim (testable prediction) | Contrast | Status |
| :--- | :--- | :--- | :--- |
| R1 | Adding decoy template sites increases division size by $\Delta V \approx 1.661\,\Delta S/(a-c)$ (nM fL per molecule) | buffer-only model: no change | retrodiction (DnaA boxes, Christensen 1999) |
| R2 | Deleting titration sites decreases size | same | retrodiction (`datA`, Kitagawa 1998; Olivi 2025) |
| R3 | Cell size scales linearly with ploidy at fixed medium | concentration-sensor models need not | retrodiction (budding yeast, Schmoller 2015) |
| R4 | Mean size increases with growth rate in the adder regime ($\Delta V \propto \mu$) | pure timer: no relation | retrodiction (growth law) |
| R5 | Membrane-bound sensors obey $V^{\ast} \propto (S/(a-c))^{3/2}$ (area scaling); volume sensors obey the linear form | mixed sensors give intermediate $\gamma$ | closed: exponent relation Lean-checked (`geometric_deriv`, `geometric_elasticity`); measured in *S. pombe* (area vs volume switch, Miller 2023) |
| R6 | Asymmetric partitioning $p$ shifts birth size to $p\Delta/(1-p)$ | symmetric adder predicts $\Delta$ | closed: both daughter fixed points and the mean bound Lean-checked (`asymAdder_fixed`, `asymAdder_complement_fixed`, `asymAdder_mean_ge`) |
| R7 | Tissue-level mechanical/bioelectric boundary conditions shift $c$ and hence $V^{\ast}$ | DNA-only blueprint predicts invariance | retrodiction (Hippo mechanosignalling) |

*Table 17: Additional claims, contrasts and status.*
R1–R4 and R7 are retrodictions; R5 and R6 are closed derivations, with R5's exponent relation checked in Lean and measured in fission yeast. The numbering R1–R7 is deliberately distinct from the flagship Prediction 1–5. The noise-optimality prediction ("sizer-like control increases size CV at fixed production") is not listed: the current CA varies molecule number across regimes, so it does not test the matched comparison, and the recorded CVs (adder $0.080$, sizer-like $0.041$, titration $0.005$) do not support it. It remains an open theoretical prediction (ElGamel \& Mugler 2024).

---

## 8. Discussion and Status of the Open Problems

The theory has a proved part and an empirical part, and the boundary between them is explicit. What is proved in Lean: the scale invariance of concentration comparators, the scale dependence of fixed-count templates, the master set point and its monotonicity, the integer-$\alpha$ return-map cases ($\alpha=1,2$) with contraction $2^{-\alpha}$, the sizer-stage zero-absorption theorem, the reference return map, the geometric substitution lemma, and the locality obstruction. What is checked outside the audited suite: the real-$\alpha$ fixed point and contraction, and the Amir fixed point and derivative (§4.6), together with the closure derivations of §4.7. What is analytic rather than machine-checked: the biological readings and the identification of the two exponent families. What is empirical: which template each organism actually uses, the numerical values of $S$, $a$ and $c$, and whether the predicted shifts are observed. The public data currently constrain direction and candidate ranking; they do not decide $R$ per organism.

The eight items that the analysis of §2–§7 leaves open are now resolved as far as derivation can resolve them; the residual is a named measurement, not a missing derivation.

1. **Molecular identity (G10).** The checkpoint table (§6.3) has no blank identity row. Rows 1–13 carry named molecular transducers, row 15 carries the Hippo transducer YAP/TAZ–TEAD, and row 14 carries the theca template and the SST programme ($21$ small-cell-upregulated genes, Belišová et al. 2025; Myb3R5/Myb2R2-dominated GRN, Bilcke et al. 2026). The upstream size sensor of the diatom is marked as **blocked on external literature**: the full Bilcke et al. text names only downstream Myb regulators, and Belišová et al. state explicitly that the molecular pathways underlying size-dependent maturation remain unknown. No published identity exists to close it.
2. **Quantitative calibration (G11).** DnaA-box binding is directly measured: $K_d = 1$–$50\ \text{nM}$ for individual boxes (Schaper \& Messer 1995), about $1\ \text{nM}$ at R1 and $400\ \text{nM}$ for the double-stranded ATP-DnaA boxes (Speck \& Messer 2001). The inferred oriC value $24.5\ \text{nM}$ falls inside that range. The identity $c = a - S/V^{\ast}$ is a Lean theorem (`inferred_c_eq`) and its sensitivity is `c_sensitivity` (§4.7). Whi5 remains inferred because the Whi5–SBF constant is a phosphorylation-dependent effective parameter $K_{ws}$ (Dorsey et al. 2018), not a fixed $K_d$.
3. **Geometric exponent (G12).** Fission yeast shifts between surface-area division and volume division at a size threshold, with Cdc25 scaling with volume and Cdc13 behaving as a timer (Miller et al. 2023), so $\gamma$ is measured within one system. The exponent relation $\mathrm{d}\log V^{\ast}/\mathrm{d}\log T = 1/\gamma$ is a theorem (`geometric_deriv`, `geometric_elasticity`, `geometric_strictMono`), not a substitution identity.
4. **Tissue threshold (G13).** The nesting is formalized: $c_{\mathrm{eff}} = c + m$ gives $V^{\ast} = S/(a-c-m)$, monotone in $m$ with derivative $S/(a-c-m)^2$ (`tissue_setpoint`, `tissue_threshold_strictMono`, `tissue_deriv`). It is also numerical: the MDCK 2D-to-3D volume ratio $0.402$ gives $\Delta c_{\mathrm{eff}} \approx 27.7\ \text{nM}$ and the histology median gives $\approx 60.6\ \text{nM}$ at the oriC calibration (`experiments/tissue_ceff.json`). The level-2 transducer is YAP/TAZ–TEAD, and $c_{\mathrm{eff}}$ is the quantity that the nested simulation must report.
5. **Stochastic version.** The audited suite is deterministic, but the stationary moment recurrences under multiplicative noise are derived (`stationary_variance`, `quadratic_noise_variance`, `multiplicative_noise_contraction`, `uniform_sq_integral`, `uniform_variance`), together with the renewal-equation lineage moment identity (`uniform_mean_integral`, `lineage_moment_identity`, `lineage_mean_symmetric`, `lineage_log_variance_symmetric`), the symmetric lineage distribution (`lineageCDF`, `lineageCDF_at_half`, `lineageCDF_at_self`, `lineageCDF_hasDerivAt`, `lineageCDF_strictMono`), and the general kernel for stochastic partition $h$: the density $p_h(z)\log z/\mathbb{E}[\log h]$ is nonnegative and normalized, its moment integral is $\int_0^1 z^{\alpha\theta}d\theta=(z^{\alpha}-1)/(\alpha\log z)$ (`kernel_density_normalized`, `kernel_density_nonneg`, `kernel_inner_moment`), and the mixture moments against a two-point division-size distribution are composed (`lineageCDF_mixture_strictMono`, `mixture_variance`, `lineage_log_variance_mixture`). The quadratic variance–mean relation is the one identified in bacterial data (Genthon \& Thomas 2026), and the general lineage formula is the renewal result of Öcal \& Stumpf (2025). The general lineage formula with stochastic $h$ is reduced to this kernel and its mixture moments.
6. **Asymmetric division.** Both daughter fixed points (`asymAdder_fixed`, `asymAdder_complement_fixed`), the mean bound $\Delta \le (x+y)/2$ with equality only at $p=1/2$ (`asymAdder_mean_ge`), the second-moment multiplier $\ge 1/4$ (`asym_second_moment_multiplier_lower`) and its stationary value (`asym_stationary_second_moment`) are proved. The population composition satisfies $r^2 = \Lambda_M/\Lambda_D$ and the population growth rate is the geometric mean of the two division rates (`asym_population_composition`, `asym_population_geometric_mean`); the Euler–Lotka refinement is analysed by Barber et al. (2021).
7. **CA implementation.** The pure-integer lattice automaton is formalized: a fixed template slice, a volume-proportional accumulator slice, the step invariants (`CAStep_template`, `CAStep_accumulator`, `CAStep_volume`), the integer threshold unit (`thresholdSignal_nonneg_iff`), the exact threshold (`titration_threshold_iff`, `titration_threshold_exact`) and finite reachability (`titration_reaches`). The threshold unit has integer weights $(1,k,-c)$, which is the network that a trained readout would have to represent.
8. **Coupling level 2 to level 1.** The same formalization as item 4: the boundary term enters the threshold additively and the nested set point is monotone in it. A full spatial simulation is an implementation of the nested rule, not a missing derivation.

There is also a scope statement. The data anchors are population or proxy measurements in several cases (the Allen export mixes cell lines; Whi5 localization is a proxy; the *Xenopus* and frog erythrocyte measurements are from embryonic or terminally differentiated cells). The calibration in *E. coli* and budding yeast is semi-quantitative. The formal theorems certify the mathematical structure, not the biological identification of $S$ in every organism. The honest summary is that the invariant and its closure derivations are proved, the template identities are named, and which template dominates in a given organism is the measurement that remains.

---

## 9. Use of Generative AI

Under the author's direction, generative AI assisted with the cell-size CA implementation, Lean 4 proof scripts, dataset organization, and manuscript drafting and polishing. The formal, numerical and data-derived claims rest on artifacts that were checked independently of model output: (i) the Lean `v4.35.0-rc3` suite in `CellSize/lean/` (`lake build` completes successfully in `8983` jobs; `138` public theorems; `0` `sorry` in proofs, `0` custom axioms), axiom-audited declaration by declaration (`Verify.lean`) and accepted with exit code `0` by all five checkers/kernels (`leanchecker-paranoid`, `nanoda`, `lean4lean`, `con-leche --verified`, `con-ron --verified`) across both Comparator (`"Your solution is okay!"`) and full `138`-theorem export replay ($256{,}125{,}210$ bytes, SHA-256 `c9d11e6ba29c2cf0b9aafdd98cb0e48e9d0e5acf5ca16997c33188b47cdbff01`); (ii) the integer-state CA experiment and its recorded sweeps; and (iii) the public datasets and recomputed statistics of Sections 5 and 6. The author conceived the nested-CA framing of size determination, the reference/template principle, and the falsifiable predictions, and directed all implementation and verification rounds.

A kernel check establishes that each Lean proof derives its stated Lean theorem; it does not establish that the theorem states the intended biological or mathematical fact. Prose-to-specification mapping can change meaning, and formal verification of a model is not empirical validation of the hypothesis behind it (Bastounis, Circelli, \& Hansen, 2026). Every effort was made to keep the two aligned: each formal result is cited by its exact declaration name beside the claim it supports (Sections 2–7), `Challenge.lean` reproduces the paper's mathematical statements independently of library proofs, and the manuscript–code audits compared the cited formal statements against the experiment scripts and the text. Errors may remain, introduced by the author or by the AI tools, as in any scientific work. Where prose and a cited Lean statement diverge, the machine-checked Lean statement is what has been formally verified, and the prose will be corrected in subsequent revisions. The author takes full responsibility for the content of this work, including any errors that remain.

---

## References

- Amir, A. (2014). Cell size regulation in bacteria. *Phys. Rev. Lett.* 112:208102. arXiv:1312.6562.
- Taheri-Araghi, S., Bradde, S., Sauls, J. T., Hill, N. S., Levin, P. A., Paulsson, J., Vergassola, M., \& Jun, S. (2015). Cell-size control and homeostasis in bacteria. *Curr. Biol.* 25:385–391.
- Si, F., Le Treut, G., Sauls, J. T., Vadia, S., Levin, P. A., \& Jun, S. (2019). Mechanistic origin of cell-size control and homeostasis in bacteria. *Curr. Biol.* 29:1760–1770.e7. DOI 10.1016/j.cub.2019.04.062.
- Donachie, W. D. (1968). Relationship between cell size and time of initiation of DNA replication. *Nature* 219:1077–1079.
- Cooper, S., \& Helmstetter, C. E. (1968). Chromosome replication and the division cycle of *Escherichia coli* B/r. *J. Mol. Biol.* 31:519–540.
- Sompayrac, L., \& Maaløe, O. (1973). Autorepressor model for control of DNA replication. *Nat. New Biol.* 241:133–135.
- Christensen, B. B., Atlung, T., \& Hansen, F. G. (1999). DnaA boxes are important elements in setting the initiation mass of *Escherichia coli*. *J. Bacteriol.* 181:2683–2688. DOI 10.1128/jb.181.9.2683-2688.1999.
- Kitagawa, R., Ozaki, T., Moriya, S., \& Ogawa, T. (1998). Negative control of replication initiation by a novel chromosomal locus exhibiting exceptional affinity for *Escherichia coli* DnaA protein. *Genes Dev.* 12:3032–3043.
- Olivi, L., Köstlbacher, S., Ludwig, C., et al. (2025). The *Escherichia coli* replication initiator DnaA is titrated on the chromosome. *Nat. Commun.* 16. DOI 10.1038/s41467-025-63147-1.
- Stringer, A. M., Fitzgerald, D. M., \& Wade, J. T. (2024). Mapping the *Escherichia coli* DnaA-binding landscape reveals a preference for binding pairs of closely spaced DNA sites. *Microbiology* 170:001474. DOI 10.1099/mic.0.001474.
- Boesen, T., et al. (2024). Dispensability of extrinsic DnaA regulators in *Escherichia coli* cell-cycle control. *PNAS* 121:e2322772121. DOI 10.1073/pnas.2322772121.
- Schaper, S., \& Messer, W. (1995). Interaction of the initiator protein DnaA of *Escherichia coli* with its DNA target. *J. Biol. Chem.* 270:17622–17626. DOI 10.1074/jbc.270.29.17622.
- Speck, C., \& Messer, W. (2001). Mechanism of origin unwinding: sequential binding of DnaA to double- and single-stranded DNA. *EMBO J.* 20:1469–1476. DOI 10.1093/emboj/20.6.1469.
- Schmoller, K. M., Turner, J. J., Kõivomägi, M., \& Skotheim, J. M. (2015). Dilution of the cell cycle inhibitor Whi5 controls budding-yeast cell size. *Nature* 526:268–272. DOI 10.1038/nature14908.
- Heldt, F. S., Lunstone, R., Tyson, J. J., \& Novák, B. (2018). Dilution and titration of cell-cycle regulators may control cell size in budding yeast. *PLoS Comput. Biol.* 14:e1006548. DOI 10.1371/journal.pcbi.1006548.
- Dorsey, S., Tollis, S., Cheng, J., Black, L., Notley, S., Tyers, M., \& Royer, C. A. (2018). G1/S transcription factor copy number is a growth-dependent determinant of cell cycle commitment in yeast. *Cell Systems* 6:539–554.e11. DOI 10.1016/j.cels.2018.04.012.
- Zheng, H., Gutierrez Alejandre, A. P., Shafieidarabi, M., et al. (2026). Cell size modulates SBF and Whi5 chromatin association to regulate the Start of the budding yeast cell cycle. *PNAS* 123:e2607883123. DOI 10.1073/pnas.2607883123.
- Martin, S. G., \& Berthelot-Grosjean, M. (2009). Polar gradients of the DYRK-family kinase Pom1 couple cell length with the cell cycle. *Nature* 459:852–856.
- Moseley, J. B., Mayeux, A., Paoletti, A., \& Nurse, P. (2009). A spatial gradient of Pom1 coordinates cell size and mitotic entry in fission yeast. *Nature* 459:857–860.
- Pan, K. Z., Saunders, T. E., Flor-Parra, I., Howard, M., \& Chang, F. (2014). Cortical regulation of cell size by a sizer cdr2p. *eLife* 3:e02040. DOI 10.7554/eLife.02040.
- Cadart, C., Monnier, S., Grilli, J., et al. (2018). Size control in mammalian cells involves modulation of both growth rate and cell cycle duration. *Nat. Commun.* 9:3275.
- Zatulovskiy, E., Zhang, S., Berenson, D. F., Topacio, B. R., \& Skotheim, J. M. (2020). Cell growth dilutes the cell cycle inhibitor Rb to trigger cell division. *PNAS* 117:14470–14477.
- Amodeo, A. A., Jukam, D., Straight, A. F., \& Skotheim, J. M. (2015). Histone titration against the genome sets the DNA-to-cytoplasm threshold for the *Xenopus* midblastula transition. *PNAS* 112:E1086–E1095.
- Collart, C., Allen, G. E., Bradshaw, C. R., Smith, J. C., \& Zegerman, P. (2013). Titration of four replication factors is essential for the *Xenopus laevis* midblastula transition. *Science* 341:893–896.
- Li, S., Deng, Z., Fu, J., et al. (2016). A new class of cyclin dependent kinase in *Chlamydomonas* is required for coupling cell size to cell division. *eLife* 5:e13063.
- Liu, D., Vargas-García, C. A., Singh, A., \& Umen, J. (2023). A cell-based model for size control in the multiple fission alga *Chlamydomonas reinhardtii*. *Curr. Biol.* 33:5215–5224.e5. DOI 10.1016/j.cub.2023.10.023.
- Lewis, W. M. (1984). The diatom sex clock and its evolutionary significance. *Am. Nat.* 123:73–80.
- Belišová, et al. (2025). Molecular fingerprints of cell size sensing and mating type differentiation in pennate diatoms. *New Phytol.* 245:1625–1639. DOI 10.1111/nph.20334. PMID 39648404.
- Bilcke, G., Cleyman, A., Rijsdijk, N., et al. (2026). A Myb-dominated gene regulatory network universally controls sexual cell fate transitions in diatoms. bioRxiv 2026.03.25.714157. DOI 10.64898/2026.03.25.714157.
- Chiu, D.-M., \& Jain, R. (1989). Analysis of the increase and decrease algorithms for congestion avoidance in computer networks. *Comput. Networks ISDN Syst.* 17:1–14.
- Zhu, T. F., \& Szostak, J. W. (2009). Coupled growth and division of model protocell membranes. *JACS* 131:5705–5713.
- Turing, A. M. (1952). The chemical basis of morphogenesis. *Phil. Trans. R. Soc. B* 237:37–72.
- Ishihara, S., \& Kaneko, K. (2005). Turing pattern with proportion preservation. arXiv:q-bio/0506036.
- Fan, S., \& Lei, J. (2025). Quantitative analysis of cell size control mechanisms. arXiv:2505.19416.
- Barber, F., Min, J., Murray, A. W., \& Amir, A. (2021). Modeling the impact of single-cell stochasticity and size control on the population growth rate in asymmetrically dividing cells. *PLoS Comput. Biol.* 17:e1009080. DOI 10.1371/journal.pcbi.1009080.
- ElGamel, M., \& Mugler, A. (2024). Effects of molecular noise on cell size control. arXiv:2303.15232.
- ElGamel, M., Ribaudo, L., \& Mugler, A. (2026). General mechanism for concentration-based cell size control. arXiv:2507.16066v2; *Phys. Rev. Research* DOI 10.1103/f7gw-wg5l.
- Genthon, A., \& Thomas, P. (2026). Stochastic maps for mother-machine lineages and population trees. arXiv:2601.05193v1.
- Öcal, K., \& Stumpf, M. P. H. (2025). Mechanism-independent lineage size distribution and moment identities. arXiv:2411.08327v3.
- Genthon, A. (2024). Population growth rate from single-cell fluctuations across timer/sizer/adder. arXiv:2411.08512v1.
- Schaechter, M., Maaløe, O., \& Kjeldgaard, N. O. (1958). Dependency on medium and temperature of cell size and chemical composition during balanced growth of *Salmonella typhimurium*. *J. Gen. Microbiol.* 19:592–606.
- Allen Institute for Cell Science. Cell Feature Explorer feature export, `aics_cfe_cell-features_v1.8.csv`. https://www.allencell.org/data-downloading.html.
- D'Ario, M., et al. (2021). Cell size controlled in plants using DNA content as an internal scale. *Science*. DOI 10.1126/science.abb4348.
- Pietsch, J. M., et al. (2022). Single-cell volume and Whi5-mCherry / Myo1-GFP time courses. Edinburgh DataShare 10283/4386.
- Xie, et al. (2025). Skotheim-lab population imaging of cell size control. [Data repository](https://github.com/skotheimlab/xie_etal_2025_autonomous_cell_size_control).
- Devany, J., et al. (2023). Cell-volume and histology tables for confined MDCK epithelium. Figshare 22231219; RNA-seq GEO GSE227906.
- Engelberg, J. A., Datta, A., Mostov, K. E., \& Hunt, C. A. (2011). MDCK cystogenesis driven by cell stabilization within computational analogues. *PLoS Comput. Biol.* 7:e1002030. DOI 10.1371/journal.pcbi.1002030.
- Niide, et al. (2022). Anura erythrocyte cell area, nuclear area, N/C ratio and genome size. Frontiers Figshare 19784221 / 19784224.
- *Xenopus laevis* embryo nuclear, spindle and chromosome volume source data. eLife 84360.
- Schmidt, A., et al. (2016). The quantitative and condition-dependent *Escherichia coli* proteome. *Nat. Biotechnol.* 34:104–110.
- Miller, K. E., Vargas-Garcia, C., Singh, A., \& Moseley, J. B. (2023). The fission yeast cell size control system integrates pathways measuring cell surface area, volume, and time. *Curr. Biol.* 33:3312–3324.
- pombesize: fission-yeast cell-size dataset. https://github.com/istvankleijn/pombesize.
- GEO GSE285081 / GSE285763: fission-yeast Whi5/MBF expression data.
- Jun lab mother-machine steady-state growth data. https://jun.ucsd.edu/mother_machine.php.
- Dupont, S., Morsut, L., Aragona, M., et al. (2011). Role of YAP/TAZ in mechanotransduction. *Nature* 474:179–183. DOI 10.1038/nature10137.
- Stegmeier, F., \& Amon, A. (2004). Closing mitosis: the functions of the Cdc14 phosphatase and its regulation. *Annu. Rev. Genet.* 38:203–232.
- Nurse, P. (1990). Universal control mechanism regulating onset of M-phase. *Nature* 344:503–508.
- Willis, L., \& Huang, K. C. (2017). Sizing up the bacterial cell cycle. *Nat. Rev. Microbiol.* 15:606–620.
- Nelson, E. (2026). *Nested Cellular Automata in Cellular and Molecular Biology: A Hypothesis, 3D Pure-Integer Simulation, and Formally Verified Proteostasis Analysis*. Preprint, DOI 10.5281/zenodo.25285418.
- de Moura, L., \& Ullrich, S. (2021). The Lean 4 theorem prover and programming language. *Automated Deduction (CADE 28)*, LNCS 12699, pp. 625–635.
- Bailey, C. (2026). `nanoda_lib`: An external type checker for the Lean 4 theorem prover. https://github.com/ammkrn/nanoda_lib.
- Carneiro, M. (2024). Lean4Lean: Towards a verified typechecker for Lean, in Lean. arXiv:2403.14064.
- Lean FRO (2026). `con-leche`, `con-ron`, `lean4export`, and Lake Comparator: verified external kernels and proof-checking tools for Lean 4. https://github.com/leanprover/con-leche.
- Bastounis, A., Circelli, F., \& Hansen, A. C. (2026). Navier-Stokes lost in translation: why Lean verification of AI autoformalisation does not guarantee correct natural language proofs. arXiv:2610.08144.
- Marshall, W. F., et al. (2012). What determines cell size? *BMC Biol.* 10:101. DOI 10.1186/1741-7007-10-101.
- Amodeo, A. A., \& Skotheim, J. M. (2016). Cell-size control. *Cold Spring Harb. Perspect. Biol.* 8(4):a019083.
