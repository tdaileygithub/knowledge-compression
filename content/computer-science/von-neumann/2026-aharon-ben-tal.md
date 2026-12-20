---
title: "2026 INFORMS John von Neumann Theory Prize: Aharon Ben-Tal — Robust Convex Optimization & Adjustable Robust Programming"
linkTitle: "(2026) Aharon Ben-Tal — Robust Convex Optimization"
weight: 2026
date: 2026-12-20
description: "How Aharon Ben-Tal co-founded modern Robust Convex Optimization, tractable conic robust counterparts, and Adjustable Robust Linear Programming (Affinely Adjustable Robust Counterparts)."
domains: ["Computer Science"]
tags: ["von-neumann-prize", "robust-optimization", "convex-optimization", "conic-programming", "operations-research"]
timeline:
  id: "von-neumann-2026"
  timelines: ["von-neumann"]
  date: "2026"
  display_date: "2026"
  era: "Stochastic Networks, RL, Robust & Algorithmic Optimization (2016–2026)"
  milestone: "Aharon Ben-Tal: Robust Convex Optimization & Adjustable Robust Programming"
  builds_on: ["von-neumann-2003", "von-neumann-2019", "von-neumann-2021"]
---

## Executive Summary

In classical mathematical programming, problem data \((A, b, c)\) are treated as exact numbers. Yet as **Aharon Ben-Tal** and Arkadi Nemirovski famously demonstrated on the NETLIB benchmark suite of real-world linear programs, perturbing uncertain coefficients by as little as \(0.01\%\) can render the nominal "optimal" solution catastrophically infeasible.

**Aharon Ben-Tal** co-founded modern **Robust Optimization (RO)**—transforming it from an overly conservative worst-case curiosity into a rich, computationally tractable methodology powered by modern conic programming. Together with Nemirovski (and El Ghaoui), Ben-Tal showed that immunizing linear, second-order cone, and semidefinite programs against realistic **ellipsoidal and conic uncertainty sets** yields **explicit, polynomial-time tractable Robust Counterparts**—typically SOCPs or SDPs—that can be solved at industrial scale.

He then broke open dynamic decision-making under uncertainty by introducing **Adjustable Robust Linear Programming** and the **Affinely Adjustable Robust Counterpart (AARC)**, alongside **\(\phi\)-divergence distributionally robust optimization** and **globalized robust optimization**—earning the 2026 INFORMS John von Neumann Theory Prize.

## Conceptual Architecture

```mermaid
flowchart TD
    NOM["Nominal Convex Program (Fragile to 0.01% Data Perturbations)"] --> USET["Structured Uncertainty Set U (Polyhedral, Ellipsoidal & Conic)"]
    USET --> RC["Robust Counterpart (Worst-Case Feasibility Over All ζ ∈ U)"]
    RC --> CONIC["Tractable Conic Reformulation (LP, SOCP & SDP via Conic Duality)"]
    RC --> ADJ["Multi-Stage Adjustable Robust Optimization (Wait-and-See Decisions y(ζ))"]
    ADJ --> AARC["Affinely Adjustable Robust Counterpart (Linear Decision Rules y(ζ) = y_0 + Y ζ)"]
    USET --> PHI["Phi-Divergence Distributionally Robust Optimization (Data-Driven RO)"]
```

## Original Paper (PDF)

Use the arrows, click the left/right edges of a page, or focus the viewer and press `←` / `→` to browse the original paper ([local PDF](/pdfs/von_neumann_2026_aharon_ben_tal.pdf), [canonical PDF](https://www2.isye.gatech.edu/~nemirovs/RobustConvexOptimization.pdf)):

{{< pdf-slides src="/pdfs/von_neumann_2026_aharon_ben_tal.pdf" title="Robust Convex Optimization (Ben-Tal & Nemirovski, 1998)" aspect="17/22" >}}

## Lecture Slides (PDF)

Use the arrows, click the left/right edges of a slide, or focus the viewer and press `←` / `→` to browse Ben-Tal and Nemirovski's lecture slides ([local slides PDF](/pdfs/von_neumann_2026_aharon_ben_tal_slides.pdf), [canonical slides PDF](https://www2.isye.gatech.edu/~nemirovs/Lectures_RO.pdf)):

{{< pdf-slides src="/pdfs/von_neumann_2026_aharon_ben_tal_slides.pdf" title="Selected Topics in Robust Convex Optimization (Ben-Tal & Nemirovski Lecture Slides)" aspect="4/3" >}}

## Core Technical & Mathematical Contributions

### 1. Robust Convex Optimization and Tractable Conic Counterparts (1998–2000)

Consider an uncertain linear constraint \(a^\top x \le b\) where the uncertain vector \(a\) varies over an affine image of a perturbation set \(\mathcal{Z}\): \(a = a^0 + P \zeta\) with \(\zeta \in \mathcal{Z}\). The **Robust Counterpart (RC)** enforces feasibility for *every* realization \(\zeta \in \mathcal{Z}\):

$$
(a^0 + P \zeta)^\top x \le b \quad \forall \zeta \in \mathcal{Z} \iff (a^0)^\top x + \sup_{\zeta \in \mathcal{Z}} (P^\top x)^\top \zeta \le b.
$$

Ben-Tal and Nemirovski (1998, 1999) proved that whenever \(\mathcal{Z}\) is a conic-representable convex set, conic duality converts this semi-infinite constraint into a finite, polynomial-time solvable conic constraint:

- **Ellipsoidal Uncertainty (\(\mathcal{Z} = \{\zeta : \|\zeta\|_2 \le \Omega\}\)):** The robust LP constraint becomes an explicit **Second-Order Cone (SOC)** constraint:

$$
(a^0)^\top x + \Omega \| P^\top x \|_2 \le b.
$$

- **Ball-Box Intersection Uncertainty:** Combining \(\|\zeta\|_\infty \le 1\) and \(\|\zeta\|_2 \le \Omega\) yields a tractable SOCP whose solution automatically satisfies a **chance-constraint guarantee**: if perturbations are independent, bounded, and zero-mean, the probability of constraint violation is at most \(\exp(-\Omega^2 / 2)\).
- **Uncertain SOCPs and SDPs:** Using the S-Lemma and matrix cube theorems, Ben-Tal and Nemirovski established exact or tight approximate SDP counterparts for uncertain quadratic, conic-quadratic, and semidefinite constraints (such as robust truss topology design and robust antenna array design).

### 2. Adjustable Robust Linear Programming and AARC (Ben-Tal, Goryashko, Guslitzer, & Nemirovski, 2004)

In multi-stage operations (such as inventory management or power generation), not all decisions must be made "here-and-now" before uncertainty is revealed; recourse ("wait-and-see") variables \(y(\zeta)\) can adapt to observed perturbations \(\zeta\):

$$
A(\zeta) x + B y(\zeta) \le b(\zeta) \quad \forall \zeta \in \mathcal{Z}.
$$

While solving the exact Adjustable Robust Counterpart (ARC) over arbitrary functions \(y(\cdot)\) is generally NP-hard, Ben-Tal et al. (2004) introduced the **Affinely Adjustable Robust Counterpart (AARC)**, restricting recourse to **affine decision rules**:

$$
y(\zeta) = y_0 + Y \zeta.
$$

Under fixed recourse (when \(B\) is certain), the AARC reduces directly to a tractable LP or SOCP of the same complexity class as the static robust counterpart—while dramatically reducing conservatism and often achieving near-optimal dynamic performance.

### 3. Phi-Divergence Distributionally Robust Optimization & Risk Measures

Ben-Tal also bridged robust optimization with statistical ambiguity and decision theory:

- **\(\phi\)-Divergence DRO (Ben-Tal, den Hertog, De Waegenaere, Melenberg, & Rennen, 2013):** Showed how to construct confidence ambiguity sets of probability distributions via \(\phi\)-divergences (KL divergence, \(\chi^2\)-distance, Burg entropy) around empirical data, proving that the resulting distributionally robust counterparts remain computationally tractable convex programs.
- **Optimized Certainty Equivalent (OCE) (Ben-Tal & Teboulle, 1986, 2007):** Introduced a convex utility-based risk measure family that unifies Conditional Value-at-Risk (\(\mathrm{CVaR}\)) and entropic risk measures, predating and enriching modern coherent risk theory.
- **Globalized Robust Optimization (Ben-Tal, Boyd, & Nemirovski, 2006):** Introduced controlled degradation outside the nominal uncertainty set so solutions remain graceful even under extreme tail shocks.

## Lasting Impact

- **A New Pillar of Mathematical Programming:** Together with Nemirovski and El Ghaoui, Ben-Tal's monograph *Robust Optimization* (2009) established RO alongside linear, integer, and stochastic programming as one of the core branches of operations research.
- **Industrial & Engineering Deployment:** Ellipsoidal counterparts, AARC linear decision rules, and \(\phi\)-divergence DRO are widely deployed in radiation therapy planning (IMRT), supply-chain inventory control, structural engineering, finance, and power-grid unit commitment.
- **Foundation for Modern Robust Machine Learning:** His conic-duality and \(\phi\)-divergence frameworks directly inspired adversarial robustness, distributionally robust empirical risk minimization, and safe control in modern AI.

## Primary References

- Aharon Ben-Tal and Arkadi Nemirovski, [*Robust Convex Optimization*](https://doi.org/10.1287/moor.23.4.769), *Mathematics of Operations Research*, Vol. 23, No. 4, pp. 769–805, 1998.
- Aharon Ben-Tal and Arkadi Nemirovski, [*Robust Solutions of Linear Programming Problems Contaminated with Uncertain Data*](https://doi.org/10.1007/PL00011380), *Mathematical Programming*, Vol. 88, pp. 411–424, 2000.
- Aharon Ben-Tal, Alexander Goryashko, Elana Guslitzer, and Arkadi Nemirovski, [*Adjustable Robust Solutions of Uncertain Linear Programs*](https://doi.org/10.1007/s10107-003-0454-y), *Mathematical Programming*, Vol. 99, pp. 351–376, 2004.
- Aharon Ben-Tal, Laurent El Ghaoui, and Arkadi Nemirovski, *Robust Optimization*, Princeton University Press, 2009.
- Aharon Ben-Tal, Dick den Hertog, Anja De Waegenaere, Bertrand Melenberg, and Gijs Rennen, [*Robust Solutions of Optimization Problems Affected by Uncertain Probabilities*](https://doi.org/10.1287/mnsc.1120.1641), *Management Science*, Vol. 59, No. 2, pp. 341–357, 2013.
- INFORMS John von Neumann Theory Prize Citation: [Aharon Ben-Tal (2026)](https://www.informs.org/Recognizing-Excellence/Award-Recipients/Aharon-Ben-Tal).
