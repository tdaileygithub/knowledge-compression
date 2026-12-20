---
title: "1982 INFORMS John von Neumann Theory Prize: Abraham Charnes, William W. Cooper & Richard J. Duffin — Goal Programming, DEA & Geometric Programming"
linkTitle: "(1982) Charnes, Cooper & Duffin — DEA & Geometric Programming"
weight: 1982
date: 2026-12-20
description: "How Abraham Charnes, William W. Cooper, and Richard J. Duffin pioneered goal programming, Data Envelopment Analysis (DEA), semi-infinite programming, and geometric programming."
domains: ["Computer Science"]
tags: ["von-neumann-prize", "geometric-programming", "data-envelopment-analysis", "goal-programming", "convex-optimization"]
timeline:
  id: "von-neumann-1982"
  timelines: ["von-neumann"]
  date: "1982"
  display_date: "1982"
  era: "Foundations of Mathematical Programming & Game Theory (1975–1984)"
  milestone: "Charnes, Cooper & Duffin: Goal Programming, DEA & Geometric Programming"
  builds_on: ["von-neumann-1975", "von-neumann-1980"]
---

## Executive Summary

Early linear programming assumed a single well-defined scalar objective, crisp deterministic constraints, and linear engineering relationships. Real-world organizational decisions and physical design problems rarely fit that mold: managers juggle conflicting targets, public-sector agencies produce multiple non-priced outputs, and engineering designs involve nonlinear power-law trade-offs across area, power, and delay.

**Abraham Charnes**, **William W. Cooper**, and **Richard J. Duffin** dramatically expanded the reach and mathematical machinery of optimization. Charnes and Cooper invented **goal programming** (for multi-objective optimization), **chance-constrained programming** (for probabilistic reliability constraints), **linear-fractional programming**, and—with Edwardo Rhodes—**Data Envelopment Analysis (DEA)**, a nonparametric LP-based method for measuring the relative efficiency of organizations. Independently and in collaboration with Clarence Zener and Elmor Peterson, Duffin created **geometric programming (GP)**—exposing a hidden convex duality for posynomial engineering optimization via the arithmetic–geometric mean inequality—and co-founded **semi-infinite programming** with Charnes and Cooper.

Jointly awarded the 1982 **INFORMS John von Neumann Theory Prize**, Charnes, Cooper, and Duffin bridged deep convex duality with industrial management, public-sector analytics, and modern electronic circuit design.

## Conceptual Architecture

```mermaid
flowchart TD
    OPT["Extensions Beyond Standard Linear Programming"] --> CC["Charnes & Cooper (Management Science & Multi-Criteria)"]
    OPT --> D["Richard J. Duffin (Engineering & Convex Duality)"]
    CC --> GP1["Goal Programming (Minimizing Target Deviations)"]
    CC --> CCP["Chance-Constrained Programming (Probabilistic Constraints)"]
    CC --> DEA["Data Envelopment Analysis (CCR Efficiency Frontier)"]
    D --> GEOM["Geometric Programming (Posynomials -> Log-Sum-Exp Convexity)"]
    CC --> SIP["Semi-Infinite Programming (Infinitely Many Constraints)"]
    D --> SIP
    GEOM --> EDA["VLSI Circuit Sizing, Wireless Power Control & Robust Design"]
```

## Core Technical & Mathematical Contributions

### 1. Goal Programming and Chance-Constrained Programming

Real organizations rarely optimize a single metric; instead, they seek to satisfy multiple, often conflicting targets \(g_i\) (such as cost, quality, and delivery time). Charnes and Cooper (1955, 1961) formulated **goal programming** by introducing nonnegative under-achievement (\(d_i^-\)) and over-achievement (\(d_i^+\)) deviation variables for each target constraint \(a_i^\top x + d_i^- - d_i^+ = g_i\), minimizing a weighted or preemptive lexicographic sum of deviations:

$$
\min_{x, \, d^-, \, d^+ \ge 0} \sum_{i=1}^k \left( w_i^- d_i^- + w_i^+ d_i^+ \right) \quad \text{s.t.} \quad A x + d^- - d^+ = g
$$

To handle random technological coefficients or demands, Charnes and Cooper (1959) also introduced **chance-constrained programming**, replacing hard inequalities with reliability requirements:

$$
\mathbb{P}\left( a_i^\top x \ge b_i \right) \ge 1 - \alpha_i
$$

which reduce to tractable deterministic second-order cone or linear constraints under Gaussian and other parametric distributions.

### 2. Data Envelopment Analysis (DEA) and the Charnes–Cooper Transformation

With Edwardo Rhodes (1978), Charnes and Cooper introduced **Data Envelopment Analysis (DEA)** (the CCR model) to benchmark the relative efficiency of \(n\) Decision Making Units (DMUs)—such as hospitals, schools, or bank branches—that convert \(m\) inputs \(x_{ij}\) into \(s\) outputs \(y_{rj}\) without requiring market prices. For a target unit \(o\), DEA maximizes its ratio of weighted outputs to weighted inputs:

$$
\max_{u \ge 0, \, v \ge 0} \; \frac{\sum_{r=1}^s u_r y_{ro}}{\sum_{i=1}^m v_i x_{io}} \quad \text{subject to} \quad \frac{\sum_{r=1}^s u_r y_{rj}}{\sum_{i=1}^m v_i x_{ij}} \le 1 \quad (j = 1, \dots, n)
$$

Applying the **Charnes–Cooper linear-fractional transformation** (1962)—normalizing the denominator \(\sum_{i=1}^m v_i x_{io} = 1\)—converts this nonlinear ratio program into an exact linear program, tracing out the empirical piecewise-linear **production efficiency frontier** and identifying slack improvements for inefficient units.

### 3. Geometric Programming (GP)

In 1961–1967, Richard J. Duffin (with Clarence Zener and Elmor L. Peterson) developed **geometric programming** to solve nonlinear engineering design problems involving **posynomials**—positive linear combinations of power-law monomials \(f(x) = \sum_{k=1}^K c_k \prod_{i=1}^n x_i^{a_{ik}}\) with \(c_k > 0\) and \(x_i > 0\):

$$
\min_{x > 0} \; f_0(x) \quad \text{subject to} \quad f_j(x) \le 1 \;\; (j = 1, \dots, m)
$$

Duffin observed that the **weighted arithmetic–geometric mean (AM–GM) inequality** immediately yields a concave dual problem with *linear* constraints and an exponential-entropy objective—making the dual drastically easier to solve than the primal. Furthermore, the logarithmic change of variables \(y_i = \ln x_i\) transforms every posynomial into a **log-sum-exp** function:

$$
\ln f(e^y) = \ln \left( \sum_{k=1}^K \exp\left( a_k^\top y + \ln c_k \right) \right)
$$

which is strictly convex, proving that geometric programs are **convex optimization problems in disguise** solvable globally in polynomial time via interior-point methods.

### 4. Semi-Infinite Programming

Together, Charnes, Cooper, and Kortanek (1962–1963) and Duffin developed **semi-infinite programming (SIP)**—optimizing over finitely many decision variables \(x \in \mathbb{R}^n\) subject to *infinitely many* constraints \(a(t)^\top x \le b(t)\) indexed by a continuous parameter \(t \in T\)—laying the foundation for Chebyshev approximation, filter design, and modern robust optimization.

## Lasting Impact

- **Electronic Design Automation & Wireless Communications:** Geometric programming is a workhorse of digital VLSI gate sizing, analog circuit optimization, and wireless SINR power control.
- **Analytics & Public-Sector Benchmarking:** DEA has generated tens of thousands of studies across healthcare, banking, transportation, energy, and university benchmarking, while goal programming remains the standard framework for multi-criteria decision analysis.
- **Convex & Robust Optimization:** Duffin's duality theory and Charnes–Cooper–Duffin's semi-infinite programming directly shaped modern convex optimization software (such as CVX) and distributionally robust optimization.

## Primary References

- Abraham Charnes and William W. Cooper, *Management Models and Industrial Applications of Linear Programming*, Vols. I & II, John Wiley & Sons, 1961.
- Abraham Charnes, William W. Cooper, and Edwardo Rhodes, [*Measuring the Efficiency of Decision Making Units*](https://doi.org/10.1016/0377-2217(78)90138-8), *European Journal of Operational Research*, Vol. 2, No. 6, pp. 429–444, 1978.
- Richard J. Duffin, Elmor L. Peterson, and Clarence Zener, *Geometric Programming: Theory and Application*, John Wiley & Sons, 1967.
- Abraham Charnes and William W. Cooper, [*Programming with Linear Fractional Functionals*](https://doi.org/10.1002/nav.3800090303), *Naval Research Logistics Quarterly*, Vol. 9, No. 3–4, pp. 181–186, 1962.
- INFORMS John von Neumann Theory Prize Citation: [Abraham Charnes, William W. Cooper, and Richard J. Duffin (1982)](https://www.informs.org/Recognizing-Excellence/INFORMS-Prizes/John-von-Neumann-Theory-Prize).
