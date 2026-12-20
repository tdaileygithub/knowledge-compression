---
title: "1975 INFORMS John von Neumann Theory Prize: George B. Dantzig — Linear Programming & the Simplex Method"
linkTitle: "(1975) Dantzig — Linear Programming & Simplex"
weight: 1975
date: 2026-12-20
description: "How George B. Dantzig formulated linear programming, invented the simplex method, and created Dantzig–Wolfe decomposition to optimize large-scale resource allocation."
domains: ["Computer Science"]
tags: ["von-neumann-prize", "linear-programming", "simplex-method", "optimization", "operations-research"]
timeline:
  id: "von-neumann-1975"
  timelines: ["von-neumann"]
  date: "1975"
  display_date: "1975"
  era: "Foundations of Mathematical Programming & Game Theory (1975–1984)"
  milestone: "George B. Dantzig: Linear Programming & the Simplex Method"
  builds_on: []
---

## Executive Summary

Before 1947, large-scale economic, logistical, and industrial planning relied on ad hoc rules of thumb, hand-crafted schedules, and heuristic approximations. While economists and mathematicians had studied linear systems of inequalities, there was neither a unified mathematical formulation for optimizing an explicit objective over constrained resources nor a practical computational algorithm to solve it.

**George B. Dantzig**, working on Project SCOOP (Scientific Computation of Optimal Programs) for the U.S. Air Force, unified resource-allocation planning into the general **linear programming (LP)** model and invented the **simplex method** in 1947. By recognizing that the optimum of a linear objective over a convex polytope is always attained at an extreme point (vertex), Dantzig transformed an infinite-dimensional search over a continuous feasible region into a finite sequence of algebraic pivots along the edges of the polytope.

As the inaugural recipient of the **INFORMS John von Neumann Theory Prize** in 1975, Dantzig was honored for founding modern mathematical programming. Beyond the simplex algorithm, his development of **Dantzig–Wolfe decomposition** (with Philip Wolfe), **stochastic programming**, and the **column-generation** paradigm enabled optimization over problems with millions of variables and constraints across aviation, energy, manufacturing, finance, and computer science.

## Conceptual Architecture

```mermaid
flowchart TD
    P["Real-World Planning (Logistics, Diet, Production)"] --> LP["Standard-Form Linear Program (min c^T x, Ax = b, x >= 0)"]
    LP --> G["Polytope Geometry (Convex Feasible Region & Vertices)"]
    G --> S["Simplex Method (Edge-to-Edge Algebraic Pivoting)"]
    S --> D["Duality & Sensitivity Analysis (Shadow Prices)"]
    S --> DW["Dantzig-Wolfe Decomposition (Master + Subproblems)"]
    DW --> CG["Column Generation & Large-Scale Solvers"]
    LP --> SP["Stochastic & Integer Programming Extensions"]
```

## Core Technical & Mathematical Contributions

### 1. Standard-Form Linear Programming

Dantzig showed that a vast class of resource-allocation, blending, scheduling, and network-flow problems can be expressed in **standard form**:

$$
\min_{x \in \mathbb{R}^n} \; c^\top x \quad \text{subject to} \quad A x = b, \quad x \ge 0
$$

where \(A \in \mathbb{R}^{m \times n}\) has full row rank \(m \le n\), \(b \in \mathbb{R}^m\) represents resource availabilities or demand balances, and \(c \in \mathbb{R}^n\) specifies linear costs. Any inequality constraint can be converted to an equality by introducing nonnegative slack or surplus variables, and unrestricted variables can be split into nonnegative differences.

The Fundamental Theorem of Linear Programming establishes that if the feasible polytope \(P = \{x \in \mathbb{R}^n : Ax = b, \, x \ge 0\}\) is nonempty and the objective is bounded below on \(P\), then an optimal solution is attained at a **basic feasible solution (BFS)** corresponding to a vertex of \(P\).

### 2. The Simplex Method and Reduced Costs

Partitioning the columns of \(A\) into an invertible \(m \times m\) basis matrix \(B\) and nonbasic columns \(N\) (with corresponding variable partition \(x = (x_B, x_N)\) and cost partition \(c = (c_B, c_N)\)) expresses the basic variables and objective value in terms of the nonbasic variables:

$$
x_B = B^{-1} b - B^{-1} N x_N, \qquad c^\top x = c_B^\top B^{-1} b + \bar{c}_N^\top x_N
$$

where the **reduced cost** vector for nonbasic variables is:

$$
\bar{c}_N^\top = c_N^\top - c_B^\top B^{-1} N
$$

At each iteration, the simplex algorithm inspects \(\bar{c}_N\):

1. **Optimality Test:** If \(\bar{c}_N \ge 0\), no feasible increase in any nonbasic variable can decrease the objective, so the current basic feasible solution \((x_B, x_N) = (B^{-1} b, 0)\) is globally optimal.
2. **Entering Variable:** Otherwise, select a nonbasic index \(j\) with \(\bar{c}_j < 0\) to increase from zero, moving along an improving edge of the polytope.
3. **Minimum Ratio Test (Leaving Variable):** Compute the maximum step length \(\theta^* = \min_{i : u_i > 0} (x_B)_i / u_i\), where \(u = B^{-1} A_j\). If \(u \le 0\), the problem is unbounded; otherwise, the variable achieving \(\theta^*\) leaves the basis, and a rank-one basis update (pivot) moves to an adjacent vertex.

Although worst-case pathological polytopes (such as the Klee–Minty cube) can force exponential iterations under naive pivot rules, in practice the simplex method typically converges in \(O(m)\) to \(O(3m)\) pivots and remains a cornerstone of commercial LP and mixed-integer solvers.

### 3. Dantzig–Wolfe Decomposition and Column Generation

For massive block-angular systems—such as multi-commodity network flows or multi-division corporate planning—linking constraints couple otherwise independent subproblems:

$$
\min \sum_{k=1}^K c_k^\top x_k \quad \text{s.t.} \quad \sum_{k=1}^K A_k x_k = b_0, \quad x_k \in P_k \;\; (k = 1, \dots, K)
$$

Using the Minkowski–Weyl theorem, Dantzig and Philip Wolfe (1960) represented each bounded subproblem polytope \(P_k\) as convex combinations of its extreme points \(v_{k,r}\), reformulating the problem into a **restricted master problem** coupled with independent **pricing subproblems**. At each iteration, dual prices \(\pi\) from the master problem are sent to the subproblems to generate only those columns (extreme points) with negative reduced cost—launching the modern **column-generation** and **branch-and-price** frameworks.

### 4. Linear Programming Under Uncertainty

In 1955, Dantzig also introduced **two-stage stochastic linear programming with recourse**, modeling sequential decision-making where first-stage decisions \(x\) must be chosen before random parameters \(\xi\) are realized, followed by second-stage corrective actions \(y(\xi)\) minimizing expected total cost.

## Lasting Impact

- **Foundation of Operations Research & Optimization:** Linear programming became the unifying computational language of logistics, airline crew scheduling, refinery blending, telecommunications routing, and supply-chain management.
- **Catalyst for Computer Science & Complexity Theory:** The simplex method motivated decades of algorithmic research—including Bland's anti-cycling rule, ellipsoid and interior-point methods, smoothed analysis (Spielman–Teng), and LP-based approximation algorithms for NP-hard problems.
- **Duality and Game Theory Bridge:** Dantzig's 1947 meeting with John von Neumann immediately connected linear programming duality to von Neumann's minimax theorem for two-person zero-sum games.

## Primary References

- George B. Dantzig, *Maximization of a Linear Function of Variables Subject to Linear Inequalities*, in T. C. Koopmans (ed.), *Activity Analysis of Production and Allocation*, Cowles Commission Monograph No. 13, Wiley, pp. 339–347, 1951.
- George B. Dantzig and Philip Wolfe, [*Decomposition Principle for Linear Programs*](https://doi.org/10.1287/opre.8.1.101), *Operations Research*, Vol. 8, No. 1, pp. 101–111, 1960.
- George B. Dantzig, *Linear Programming and Extensions*, Princeton University Press, 1963.
- INFORMS John von Neumann Theory Prize Citation: [George B. Dantzig (1975)](https://www.informs.org/Recognizing-Excellence/INFORMS-Prizes/John-von-Neumann-Theory-Prize).
