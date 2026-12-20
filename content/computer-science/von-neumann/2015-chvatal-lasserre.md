---
title: "2015 INFORMS John von Neumann Theory Prize: Vašek Chvátal & Jean Bernard Lasserre — Cutting-Plane & Moment-SOS Hierarchies"
linkTitle: "(2015) Chvátal & Lasserre — CG Cuts & Moment-SOS Hierarchy"
weight: 2015
date: 2026-12-20
description: "How Vašek Chvátal and Jean Bernard Lasserre established the two fundamental lift-and-project hierarchies of discrete and continuous global optimization: the Chvátal–Gomory closure and the Lasserre Moment-SOS semidefinite hierarchy."
domains: ["Computer Science"]
tags: ["von-neumann-prize", "integer-programming", "polynomial-optimization", "semidefinite-programming", "sum-of-squares"]
timeline:
  id: "von-neumann-2015"
  timelines: ["von-neumann"]
  date: "2015"
  display_date: "2015"
  era: "Integer Programming, Polyhedra & Polynomial Optimization (2005–2015)"
  milestone: "Chvátal & Lasserre: Chvátal–Gomory & Moment-SOS Semidefinite Hierarchies"
  builds_on: ["von-neumann-1984", "von-neumann-2003", "von-neumann-2006"]
---

## Executive Summary

How can we systematically tighten tractable convex relaxations so that they converge to the exact global optimum of an NP-hard discrete or nonconvex optimization problem? Two landmark hierarchies—one polyhedral for integer linear programming, the other semidefinite for polynomial optimization—answer this question with extraordinary mathematical generality.

**Vašek Chvátal** formalized the geometric **Chvátal–Gomory (CG) cutting-plane closure** (1973), proving that iteratively taking nonnegative linear combinations of linear inequalities and rounding right-hand sides generates the exact integer hull of any bounded rational polyhedron in finitely many rounds—and defining **Chvátal rank** as a fundamental measure of combinatorial complexity. Alongside his classic textbook *Linear Programming* (1983), Chvátal also proved the **\(H_n \approx \ln n\) greedy approximation bound** for weighted set cover and co-authored the definitive monograph on the Traveling Salesman Problem.

In 2001, **Jean Bernard Lasserre** revolutionized nonconvex **polynomial optimization** by connecting real algebraic geometry (Putinar's Positivstellensatz) with the generalized **problem of moments** and **semidefinite programming**. The resulting **Lasserre Moment–Sum-of-Squares (SOS) hierarchy** constructs an increasing sequence of convex SDP relaxations whose optimal values converge monotonically to the exact global minimum of any polynomial over a compact semialgebraic set—unifying continuous global optimization, combinatorial 0–1 optimization, and quantum information theory.

## Conceptual Architecture

```mermaid
flowchart TD
    NP["Hard Nonconvex & Discrete Optimization"] --> CG["Chvátal-Gomory Hierarchy (Linear & Integer Polyhedra)"]
    NP --> LAS["Lasserre Moment-SOS Hierarchy (Polynomial Optimization)"]
    CG --> CR["Chvátal Rank & Finite Convergence to Integer Hull"]
    CG --> SC["Set Cover H_n Greedy Bound & TSP Polyhedra"]
    LAS --> MOM["Primal: Truncated Moment Matrices (M_d(y) ⪰ 0)"]
    LAS --> SOS["Dual: Putinar Positivstellensatz & Sum-of-Squares (SOS)"]
    MOM --> SDP["Hierarchy of Semidefinite Programs (Global Convergence)"]
    SOS --> SDP
```

## Original Paper (PDF)

Use the arrows, click the left/right edges of a page, or focus the viewer and press `←` / `→` to browse the original paper ([local PDF](/pdfs/von_neumann_2015_chvatal_lasserre.pdf), [canonical PDF](https://www.laas.fr/~lasserre/siamjo.pdf)):

{{< pdf-slides src="/pdfs/von_neumann_2015_chvatal_lasserre.pdf" title="Global Optimization with Polynomials and the Problem of Moments (Lasserre, 2001)" aspect="17/22" >}}

## Core Technical & Mathematical Contributions

### 1. The Chvátal–Gomory Closure and Chvátal Rank (1973)

Given a rational polyhedron \(P = \{x \in \mathbb{R}^n : A x \le b\}\), any nonnegative multiplier vector \(u \ge 0\) such that \(u^\top A \in \mathbb{Z}^n\) produces a valid **Chvátal–Gomory (CG) cut** for the integer points \(P_I = \operatorname{conv}(P \cap \mathbb{Z}^n)\):

$$
(u^\top A) x \le \lfloor u^\top b \rfloor
$$

The **elementary closure** \(P^{(1)}\) is the intersection of \(P\) with all such CG cuts. Iterating \(P^{(k+1)} = (P^{(k)})^{(1)}\) produces the **Chvátal–Gomory hierarchy**:

$$
P = P^{(0)} \supseteq P^{(1)} \supseteq P^{(2)} \supseteq \dots \supseteq P_I
$$

Chvátal (1973) proved for bounded polytopes (and Schrijver later extended to all rational polyhedra) that there always exists a finite integer \(t\)—the **Chvátal rank** of \(P\)—such that \(P^{(t)} = P_I\). For example, Edmonds's matching polytope has Chvátal rank \(1\) (every odd-set inequality is a single CG cut with multipliers \(1/2\)), whereas Chvátal proved that stable-set polytopes can have arbitrarily large Chvátal rank, launching the field of **proof complexity** for cutting-plane proof systems.

### 2. Weighted Set Cover and Combinatorial Optimization (Chvátal)

In 1979, Chvátal analyzed the greedy algorithm for **weighted set cover**, where each set \(S_j\) has cost \(c_j > 0\) and one iteratively chooses the set minimizing cost per newly covered element. Using a clean dual-fitting argument, he proved the tight approximation ratio:

$$
\text{ALG} \le H_k \cdot \text{OPT}, \qquad H_k = \sum_{i=1}^{k} \frac{1}{i} \le \ln k + 1
$$

where \(k = \max_j |S_j|\) is the maximum set size. Chvátal also made foundational contributions to **local-cut and comb inequalities** for the Traveling Salesman Problem (culminating in *The Traveling Salesman Problem: A Computational Study* with Applegate, Bixby, and Cook), **toughness and Hamiltonian cycles**, and **perfect graphs**.

### 3. The Lasserre Moment–SOS Hierarchy for Polynomial Optimization (2001)

Consider the general nonconvex polynomial optimization problem over a compact basic semialgebraic set \(K = \{x \in \mathbb{R}^n : g_j(x) \ge 0,\; j = 1, \dots, m\}\):

$$
f^* = \min_{x \in K} f(x)
$$

Lasserre's key insight was to lift this nonconvex problem into an infinite-dimensional **linear program over Borel probability measures** \(\mu\) supported on \(K\):

$$
f^* = \inf_{\mu \in \mathcal{M}_+(K)} \int_K f(x) \, d\mu(x) \quad \text{subject to} \quad \int_K d\mu(x) = 1
$$

Representing \(\mu\) by its moment sequence \(y_\alpha = \int x^\alpha \, d\mu(x)\), Lasserre truncated the problem at degree \(2d\) into a finite-dimensional **semidefinite program** requiring the **moment matrix** \(M_d(y)\) and **localizing matrices** \(M_{d - v_j}(g_j y)\) to be positive semidefinite:

$$
\rho_d = \min_{y} \sum_\alpha f_\alpha y_\alpha \quad \text{subject to} \quad y_0 = 1, \quad M_d(y) \succeq 0, \quad M_{d - v_j}(g_j y) \succeq 0 \;\; (j = 1, \dots, m)
$$

By conic duality, the dual SDP maximizes a scalar \(\gamma\) such that \(f(x) - \gamma\) admits a **Putinar Sum-of-Squares (SOS)** certificate:

$$
f(x) - \gamma = \sigma_0(x) + \sum_{j=1}^{m} \sigma_j(x) g_j(x), \qquad \sigma_0, \sigma_1, \dots, \sigma_m \in \Sigma[x]
$$

where each \(\sigma_j\) is a sum of squares of polynomials. Under the Archimedean condition (automatically satisfied when \(K\) is bounded by a ball constraint \(R^2 - \|x\|_2^2 \ge 0\)), **Putinar's Positivstellensatz** guarantees monotone global convergence \(\rho_d \uparrow f^*\) as \(d \to \infty\), with **exact finite convergence** generically (and in at most \(n\) steps for 0–1 combinatorial problems via \(x_i^2 - x_i = 0\)).

### 4. Flat Extension and Global Optimality Extraction

Together with Curto and Fialkow's flat-extension theorem (and Henrion–Lasserre's GloptiPoly software), Lasserre proved a checkable algebraic **rank condition** (\(\operatorname{rank} M_d(y^*) = \operatorname{rank} M_{d - v}(y^*)\)) that both certifies exact global optimality at finite relaxation order \(d\) and extracts all global minimizers \(x^* \in K\) directly via linear algebra.

## Lasting Impact

- **Theoretical Computer Science & Proof Complexity:** The Lasserre/SOS hierarchy is now widely viewed as the strongest known polynomial-time meta-algorithm for constraint satisfaction and approximation problems (closely linked to the Unique Games Conjecture), while Chvátal–Gomory proof systems anchor cutting-plane proof complexity.
- **Control, Robotics & Power Systems:** Lasserre's Moment–SOS relaxations are used to compute Lyapunov functions, verify neural-network robustness, solve AC Optimal Power Flow (AC-OPF), and certify global optimality in robotics and quantum entanglement (NPA hierarchy).
- **Integer Programming Practice:** Chvátal–Gomory cuts and the Applegate–Bixby–Chvátal–Cook Concorde TSP solver remain benchmarks of polyhedral optimization.

## Primary References

- Vašek Chvátal, [*Edmonds Polytopes and a Hierarchy of Combinatorial Problems*](https://doi.org/10.1016/0012-365X(73)90167-2), *Discrete Mathematics*, Vol. 4, No. 4, pp. 305–337, 1973.
- Vašek Chvátal, [*A Greedy Heuristic for the Set-Covering Problem*](https://doi.org/10.1287/moor.4.3.233), *Mathematics of Operations Research*, Vol. 4, No. 3, pp. 233–235, 1979.
- Vašek Chvátal, *Linear Programming*, W. H. Freeman, 1983.
- Jean Bernard Lasserre, [*Global Optimization with Polynomials and the Problem of Moments*](https://www.laas.fr/~lasserre/siamjo.pdf), *SIAM Journal on Optimization*, Vol. 11, No. 3, pp. 796–817, 2001.
- Jean Bernard Lasserre, *Moments, Positive Polynomials and Their Applications*, Imperial College Press, 2009.
- INFORMS John von Neumann Theory Prize Citation: [Vašek Chvátal and Jean Bernard Lasserre (2015)](https://www.informs.org/Recognizing-Excellence/Award-Recipients/Vasek-Chvatal).
