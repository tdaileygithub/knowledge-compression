---
title: "1984 INFORMS John von Neumann Theory Prize: Ralph E. Gomory — Integer Linear Programming, Cutting Planes & Gomory–Hu Trees"
linkTitle: "(1984) Gomory — Integer Programming & Cuts"
weight: 1984
date: 2026-12-20
description: "How Ralph E. Gomory founded integer linear programming with Gomory cutting planes, developed the group-theoretic corner polyhedron, and co-invented Gomory–Hu trees for all-pairs minimum cuts."
domains: ["Computer Science"]
tags: ["von-neumann-prize", "integer-programming", "cutting-planes", "combinatorial-optimization", "graph-algorithms"]
timeline:
  id: "von-neumann-1984"
  timelines: ["von-neumann"]
  date: "1984"
  display_date: "1984"
  era: "Foundations of Mathematical Programming & Game Theory (1975–1984)"
  milestone: "Ralph E. Gomory: Integer Programming, Cutting Planes & Gomory–Hu Trees"
  builds_on: ["von-neumann-1975"]
---

## Executive Summary

Linear programming solved continuous allocation problems with extraordinary efficiency, yet many of the most important real-world optimization problems—scheduling crews, routing vehicles, locating facilities, designing networks, or packing discrete items—require **integer** or **binary** decision variables. Simply rounding a fractional LP optimum can yield infeasible or arbitrarily poor solutions, and for a decade after Dantzig's simplex method, no general finite algorithm existed for integer linear programming (ILP).

In 1958, **Ralph E. Gomory** founded the field of **integer programming** by discovering a systematic, purely algebraic way to derive **cutting planes** directly from the optimal simplex tableau—inequalities satisfied by every integer feasible solution that strictly cut off the current fractional LP optimum. Proving that iteratively adding **Gomory fractional cuts** and re-optimizing with the dual simplex method converges to the exact integer optimum in finitely many steps, Gomory turned discrete optimization into a rigorous polyhedral discipline. He went on to develop **mixed-integer (GMI) cuts**, the **cutting-stock column-generation algorithm** (with Paul Gilmore), **corner polyhedra** (linking integer programming to finite Abelian groups), and **Gomory–Hu trees** (with T. C. Hu) for all-pairs minimum cuts in graphs.

Awarded the 1984 **INFORMS John von Neumann Theory Prize**, Gomory's cutting-plane theory—especially his mixed-integer cuts—remains the single most powerful general-purpose cut generator inside every modern branch-and-cut MIP solver.

## Conceptual Architecture

```mermaid
flowchart TD
    ILP["Integer Linear Program (min c^T x, Ax = b, x >= 0, x integer)"] --> LP["Solve Continuous LP Relaxation (Simplex Tableau)"]
    LP --> FRAC{"Fractional Basic Variable?"}
    FRAC -- No --> OPT["Exact Integer Optimum"]
    FRAC -- Yes --> CUT["Generate Gomory Fractional / GMI Cut"]
    CUT --> DUAL["Re-Optimize via Dual Simplex"]
    DUAL --> LP
    CUT --> POLY["Polyhedral Combinatorics & Corner Polyhedra"]
    POLY --> BC["Modern Branch-and-Cut MIP Solvers (Gurobi, CPLEX, HiGHS)"]
    ILP --> GH["Gomory-Hu Trees (All-Pairs Min-Cut in n-1 Max-Flows)"]
```

## Original Paper (PDF)

Use the arrows, click the left/right edges of a page, or focus the viewer and press `←` / `→` to browse the original paper ([local PDF](/pdfs/von_neumann_1984_ralph_gomory.pdf), [canonical PDF](https://www.ams.org/bull/1958-64-05/S0002-9904-1958-10224-4/S0002-9904-1958-10224-4.pdf)):

{{< pdf-slides src="/pdfs/von_neumann_1984_ralph_gomory.pdf" title="Outline of an Algorithm for Integer Solutions to Linear Programs (Gomory, 1958)" aspect="17/22" >}}

## Core Technical & Mathematical Contributions

### 1. Gomory Fractional Cutting Planes

Consider a pure integer linear program \(\min \{ c^\top x : Ax = b, \; x \in \mathbb{Z}_+^n \}\). Suppose the optimal simplex tableau of the LP relaxation contains a basic variable \(x_i\) with a fractional value \(\bar{b}_i \notin \mathbb{Z}\), expressed in terms of the nonbasic variables \(N\):

$$
x_i + \sum_{j \in N} \bar{a}_{ij} x_j = \bar{b}_i
$$

Writing each coefficient as its integer floor plus nonnegative fractional part—\(\bar{a}_{ij} = \lfloor \bar{a}_{ij} \rfloor + f_{ij}\) and \(\bar{b}_i = \lfloor \bar{b}_i \rfloor + f_0\) with \(f_{ij} \in [0, 1)\) and \(f_0 \in (0, 1)\)—rearranging puts all integer terms on one side:

$$
\sum_{j \in N} f_{ij} x_j - f_0 = \lfloor \bar{b}_i \rfloor - x_i - \sum_{j \in N} \lfloor \bar{a}_{ij} \rfloor x_j \in \mathbb{Z}
$$

Because \(x_j \ge 0\) and \(f_{ij} \ge 0\), the left-hand side is strictly greater than \(-1\); since it must be an integer, it must be nonnegative, yielding the **Gomory fractional cut**:

$$
\sum_{j \in N} f_{ij} x_j \ge f_0
$$

This inequality is valid for *every* integer feasible solution, yet is strictly violated by the current LP optimum (where \(x_N = 0\) gives \(0 < f_0\)). Adding the cut as a new row and re-optimizing with the dual simplex method tightens the LP relaxation toward the integer hull, and with lexicographic pivoting Gomory proved finite termination.

### 2. Gomory Mixed-Integer (GMI) Cuts

In 1960, Gomory extended his derivation to **mixed-integer linear programs (MILPs)** where only a subset of variables must be integral. For a fractional basic integer variable \(x_i\) with nonbasic integer variables \(N_I\) and continuous variables \(N_C\), the **Gomory Mixed-Integer (GMI) cut** is:

$$
\sum_{\substack{j \in N_I \\ f_{ij} \le f_0}} \frac{f_{ij}}{f_0} x_j
+ \sum_{\substack{j \in N_I \\ f_{ij} > f_0}} \frac{1 - f_{ij}}{1 - f_0} x_j
+ \sum_{\substack{j \in N_C \\ \bar{a}_{ij} > 0}} \frac{\bar{a}_{ij}}{f_0} x_j
- \sum_{\substack{j \in N_C \\ \bar{a}_{ij} < 0}} \frac{\bar{a}_{ij}}{1 - f_0} x_j
\ge 1
$$

Even on pure integer programs, the GMI cut strictly dominates the original fractional cut whenever \(f_{ij} > f_0\). After Balas, Ceria, Cornuéjols, and Natraj (1996) showed how to embed GMI cuts cleanly inside branch-and-bound, **GMI cuts became the single most effective general-purpose cutting-plane family in modern MIP solvers**.

### 3. Corner Polyhedra and the Cutting-Stock Problem

To understand the facial structure of integer hulls, Gomory (1969) relaxed nonnegativity on basic variables to define the **corner polyhedron**, revealing that valid integer inequalities correspond to subadditive functions on finite Abelian groups—launching modern **polyhedral combinatorics** and the **Chvátal–Gomory closure**.

With Paul C. Gilmore (1961, 1963), Gomory also solved the industrial **cutting-stock problem** (minimizing trim waste when cutting large paper or steel rolls into customer orders) using **delayed column generation**, where the pricing subproblem is a knapsack problem solved by dynamic programming.

### 4. Gomory–Hu Trees (All-Pairs Minimum Cuts)

In graph theory and network flows, Gomory and T. C. Hu (1961) proved a remarkable structural theorem: in any undirected capacitated graph \(G = (V, E, c)\) with \(n = |V|\) vertices, there are at most \(n - 1\) distinct minimum \(s\)–\(t\) cut values among all \(\binom{n}{2}\) pairs of vertices. They constructed a weighted tree \(T\) on \(V\)—the **Gomory–Hu tree**—using only \(n - 1\) maximum-flow computations (instead of \(\binom{n}{2}\)), such that for *every* pair \((u, v)\), the minimum-weight edge on the unique \(u\)–\(v\) path in \(T\) gives both the exact minimum \(u\)–\(v\) cut value and the corresponding cut partition in \(G\).

## Lasting Impact

- **Modern MIP Solvers:** Branch-and-cut engines (Gurobi, CPLEX, SCIP, HiGHS) combine branch-and-bound with rounds of Gomory mixed-integer cuts to solve industrial problems with millions of integer variables.
- **Combinatorial Optimization & Graph Algorithms:** Chvátal–Gomory rank, polyhedral facet theory, Gilmore–Gomory column generation, and Gomory–Hu cut trees are core pillars of theoretical computer science and operations research.
- **Industrial & Computing Leadership:** Beyond his mathematical breakthroughs, Gomory served as IBM's Director of Research and Senior Vice President for Science and Technology, overseeing seminal advances in RISC processors, relational databases, and scanning tunneling microscopy.

## Primary References

- Ralph E. Gomory, [*Outline of an Algorithm for Integer Solutions to Linear Programs*](https://www.ams.org/bull/1958-64-05/S0002-9904-1958-10224-4/S0002-9904-1958-10224-4.pdf), *Bulletin of the American Mathematical Society*, Vol. 64, No. 5, pp. 275–278, 1958.
- Ralph E. Gomory, *An Algorithm for the Mixed Integer Problem*, RAND Research Memorandum RM-2597, 1960.
- Ralph E. Gomory and T. C. Hu, [*Multi-Terminal Network Flows*](https://doi.org/10.1137/0109047), *Journal of the Society for Industrial and Applied Mathematics*, Vol. 9, No. 4, pp. 551–570, 1961.
- Paul C. Gilmore and Ralph E. Gomory, [*A Linear Programming Approach to the Cutting-Stock Problem*](https://doi.org/10.1287/opre.9.6.849), *Operations Research*, Vol. 9, No. 6, pp. 849–859, 1961.
- INFORMS John von Neumann Theory Prize Citation: [Ralph E. Gomory (1984)](https://www.informs.org/Recognizing-Excellence/INFORMS-Prizes/John-von-Neumann-Theory-Prize).
