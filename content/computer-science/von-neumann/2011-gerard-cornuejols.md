---
title: "2011 INFORMS John von Neumann Theory Prize: Gérard Cornuéjols — Valid Inequalities for MILPs, Ideal Matrices & Perfect Graphs"
linkTitle: "(2011) Cornuéjols — MILP Cuts, Ideal Matrices & Perfect Graphs"
weight: 2011
date: 2026-12-20
description: "How Gérard Cornuéjols revived Gomory mixed-integer cuts, developed lift-and-project and multi-row intersection cuts, and advanced ideal matrices and the Strong Perfect Graph Theorem."
domains: ["Computer Science"]
tags: ["von-neumann-prize", "integer-programming", "cutting-planes", "perfect-graphs", "combinatorial-optimization"]
timeline:
  id: "von-neumann-2011"
  timelines: ["von-neumann"]
  date: "2011"
  display_date: "2011"
  era: "Integer Programming, Polyhedra & Polynomial Optimization (2005–2015)"
  milestone: "Gérard Cornuéjols: MILP Cutting Planes, Ideal Matrices & Perfect Graphs"
  builds_on: ["von-neumann-1984", "von-neumann-1995", "von-neumann-2000"]
---

## Executive Summary

For nearly three decades after Ralph Gomory invented cutting-plane algorithms in 1958–1960, general-purpose **Gomory mixed-integer (GMI) cuts** were widely dismissed by practitioners as numerically unstable and computationally ineffective inside branch-and-bound solvers. Integer programming practice drifted toward problem-specific polyhedral cuts, leaving general mixed-integer linear programs (MILPs) slow to solve.

**Gérard Cornuéjols** overturned that orthodoxy and reshaped both the theory and practice of integer programming. Working with Egon Balas, Sebastián Ceria, and collaborators in the 1990s, he proved that generating **rounds of GMI cuts** and **lift-and-project (disjunctive) cuts** inside branch-and-cut dramatically accelerates general MILP solvers—sparking the modern MIP performance revolution. On the theoretical front, Cornuéjols unified **cut-generating functions and multi-row intersection cuts**, pioneered the structural theory of **ideal and balanced 0–1 matrices**, and made decisive contributions to the recognition of **perfect graphs** and the proof of the **Strong Perfect Graph Theorem**.

## Conceptual Architecture

```mermaid
flowchart TD
    MILP["Mixed-Integer Linear Programming (MILP)"] --> GMI["Revival of Gomory Mixed-Integer (GMI) Cuts in Rounds"]
    MILP --> LPJ["Lift-and-Project & Split Cuts (Balas-Ceria-Cornuéjols)"]
    MILP --> MR["Multi-Row Intersection Cuts & Lattice-Free Convex Sets"]
    COMB["Combinatorial Polyhedra (0-1 Matrices)"] --> ID["Ideal & Balanced Matrices (Set Covering / Packing)"]
    COMB --> PG["Perfect Graphs & Decomposition (Berge Recognition)"]
    GMI --> SOLV["Modern Branch-and-Cut MIP Solvers (CPLEX, Gurobi, SCIP)"]
    LPJ --> SOLV
```

## Lecture Slides (PDF)

Use the arrows, click the left/right edges of a slide, or focus the viewer and press `←` / `→` to browse Gérard Cornuéjols's Carnegie Mellon University lecture slides on multi-row cutting planes ([local slides PDF](/pdfs/von_neumann_2011_gerard_cornuejols_slides.pdf), [canonical slides PDF](https://www.andrew.cmu.edu/user/gc0v/LecCIRCP.pdf)):

{{< pdf-slides src="/pdfs/von_neumann_2011_gerard_cornuejols_slides.pdf" title="Multi-Row Cutting Planes for Mixed Integer Linear Programs (Gérard Cornuéjols, CMU Slides)" aspect="4/3" >}}

## Core Technical & Mathematical Contributions

### 1. Revival of Gomory Mixed-Integer (GMI) Cuts and Split Cuts

Consider a single row of an optimal LP simplex tableau for a mixed-integer linear program:

$$
x_i + \sum_{j \in N_I} \bar{a}_{ij} x_j + \sum_{j \in N_C} \bar{a}_{ij} x_j = \bar{b}_i
$$

where \(x_i\) and \(x_j\) (\(j \in N_I\)) are restricted to \(\mathbb{Z}_+\), \(x_j\) (\(j \in N_C\)) are continuous nonnegative variables, and \(f_0 = \bar{b}_i - \lfloor \bar{b}_i \rfloor \in (0, 1)\) is the fractional part of the basic variable. Writing \(f_j = \bar{a}_{ij} - \lfloor \bar{a}_{ij} \rfloor\), the **Gomory Mixed-Integer (GMI) cut** is:

$$
\sum_{\substack{j \in N_I \\ f_j \le f_0}} \frac{f_j}{f_0} x_j + \sum_{\substack{j \in N_I \\ f_j > f_0}} \frac{1 - f_j}{1 - f_0} x_j + \sum_{\substack{j \in N_C \\ \bar{a}_{ij} > 0}} \frac{\bar{a}_{ij}}{f_0} x_j - \sum_{\substack{j \in N_C \\ \bar{a}_{ij} < 0}} \frac{\bar{a}_{ij}}{1 - f_0} x_j \ge 1
$$

Balas, Ceria, Cornuéjols, and Natraj (1996) overturned decades of skepticism by demonstrating that adding GMI cuts **in rounds** from the current simplex tableau—combined with **lift-and-project** disjunctive cuts (Balas, Ceria, and Cornuéjols, 1993) derived from split disjunctions \(\pi^\top x \le \pi_0 \;\lor\; \pi^\top x \ge \pi_0 + 1\)—closes a massive fraction of the integrality gap and accelerates branch-and-bound by orders of magnitude.

### 2. Multi-Row Intersection Cuts and Lattice-Free Convex Sets

Standard GMI and split cuts exploit only a single row of the simplex tableau at a time (geometrically corresponding to a 1-dimensional split set \(\{x : 0 < \pi^\top x - \pi_0 < 1\}\)). Building on Balas's intersection cuts and Gomory–Johnson corner polyhedra, Andersen, Louveaux, Weismantel, and Cornuéjols (with Basu, Conforti, and Zambelli) developed the geometric theory of **multi-row cutting planes** for the continuous group relaxation:

$$
x = f + \sum_{j=1}^k r^j s_j, \qquad x \in \mathbb{Z}^q, \quad s \in \mathbb{R}_+^k
$$

Every minimal valid inequality \(\sum_{j=1}^k \psi(r^j) s_j \ge 1\) corresponds to a **maximal lattice-free convex set** \(B \subseteq \mathbb{R}^q\) (a convex set whose interior contains no integer points of \(\mathbb{Z}^q\)) containing \(f\) in its interior, via the gauge function \(\psi_B(r) = \inf\{\lambda > 0 : f + r/\lambda \in B\}\). In two dimensions (\(q = 2\)), maximal lattice-free convex sets are completely classified as **splits**, **triangles**, and **quadrilaterals**, unifying disjunctive programming with geometry of numbers.

### 3. Ideal, Balanced, and Perfect 0–1 Matrices

In his monograph *Combinatorial Optimization: Packing and Covering* (2001), Cornuéjols systematized when LP relaxations of 0–1 packing and covering problems have integral extreme points:

- A 0–1 matrix \(A\) is **ideal** if the set-covering polyhedron \(\{x \ge 0 : A x \ge \mathbf{1}\}\) has only integral extreme points.
- \(A\) is **perfect** if the set-packing polytope \(\{x \ge 0 : A x \le \mathbf{1}\}\) is integral.
- \(A\) is **balanced** if it contains no odd-order square submatrix with exactly two 1s per row and column (Conforti, Cornuéjols, and Rao proved a polynomial-time decomposition and recognition algorithm for balanced matrices).

### 4. Perfect Graphs and the Strong Perfect Graph Theorem

Cornuéjols made landmark contributions to Claude Berge's 1961 **Strong Perfect Graph Conjecture** (that a graph is perfect if and only if neither it nor its complement contains an induced odd cycle of length \(\ge 5\), i.e., it is a **Berge graph**). Together with Michele Conforti, Kristina Vušković, and Gérard's students (notably Maria Chudnovsky, Neil Robertson, Paul Seymour, and Robin Thomas's final proof in 2002, alongside Chudnovsky, Cornuéjols, Liu, Seymour, and Vušković's **first polynomial-time recognition algorithm for Berge/perfect graphs** in 2005), Cornuéjols helped resolve one of the deepest open problems in graph theory and combinatorial optimization.

## Lasting Impact

- **Modern Commercial & Open-Source MIP Solvers:** Rounds of GMI cuts, mixed-integer rounding (MIR), and lift-and-project cuts became mandatory default components in CPLEX, Gurobi, Xpress, HiGHS, and SCIP, driving a multi-order-of-magnitude speedup in MILP solving since the late 1990s.
- **Integer Programming Theory:** Conforti, Cornuéjols, and Zambelli's *Integer Programming* (2014) became the modern standard graduate textbook on polyhedral theory and cutting planes.
- **Structural Graph Theory:** Decomposition theorems for balanced matrices, even-hole-free graphs, and Berge graphs reshaped modern structural graph theory.

## Primary References

- Egon Balas, Sebastián Ceria, and Gérard Cornuéjols, [*A Lift-and-Project Cutting Plane Algorithm for Mixed 0–1 Programs*](https://doi.org/10.1007/BF01581273), *Mathematical Programming*, Vol. 58, pp. 295–324, 1993.
- Egon Balas, Sebastián Ceria, Gérard Cornuéjols, and N. Natraj, [*Gomory Cuts Revisited*](https://doi.org/10.1016/0167-6377(96)00007-7), *Operations Research Letters*, Vol. 19, No. 1, pp. 1–9, 1996.
- Maria Chudnovsky, Gérard Cornuéjols, Xinming Liu, Paul Seymour, and Kristina Vušković, [*Recognizing Berge Graphs*](https://doi.org/10.1007/s00493-005-0012-8), *Combinatorica*, Vol. 25, pp. 143–186, 2005.
- Michele Conforti, Gérard Cornuéjols, and Giacomo Zambelli, *Integer Programming*, Springer, 2014.
- INFORMS John von Neumann Theory Prize Citation: [Gérard Cornuéjols (2011)](https://www.informs.org/Recognizing-Excellence/Award-Recipients/G%C3%A9rard-Cornu%C3%A9jols).
