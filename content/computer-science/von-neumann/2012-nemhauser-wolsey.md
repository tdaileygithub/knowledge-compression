---
title: "2012 INFORMS John von Neumann Theory Prize: George L. Nemhauser & Laurence A. Wolsey — Integer Programming & Submodular Maximization"
linkTitle: "(2012) Nemhauser & Wolsey — Integer Programming & Submodularity"
weight: 2012
date: 2026-12-20
description: "How George L. Nemhauser and Laurence A. Wolsey unified integer and combinatorial optimization, proved the iconic (1 - 1/e) greedy approximation bound for submodular maximization, and created modern mixed-integer rounding."
domains: ["Computer Science"]
tags: ["von-neumann-prize", "integer-programming", "submodular-optimization", "combinatorial-optimization", "mixed-integer-rounding"]
timeline:
  id: "von-neumann-2012"
  timelines: ["von-neumann"]
  date: "2012"
  display_date: "2012"
  era: "Integer Programming, Polyhedra & Polynomial Optimization (2005–2015)"
  milestone: "Nemhauser & Wolsey: Integer Optimization & Submodular Maximization (1 - 1/e)"
  builds_on: ["von-neumann-1984", "von-neumann-1985", "von-neumann-2000"]
---

## Executive Summary

Integer programming sits at the intersection of discrete mathematics, linear optimization, and industrial decision-making—governing everything from airline crew scheduling and energy dispatch to supply-chain network design and machine-learning feature selection. Yet by the late 1970s, the field was fragmented across dozens of ad hoc heuristics, specialized graph algorithms, and disconnected polyhedral results.

**George L. Nemhauser** and **Laurence A. Wolsey** unified the discipline intellectually and algorithmically. Through their monumental 1988 treatise *Integer and Combinatorial Optimization*, they synthesized polyhedral combinatorics, cutting planes, branch-and-bound, Lagrangian duality, and complexity theory into a coherent science. Equally transformative were their original theoretical breakthroughs: proving the iconic **\(1 - 1/e\) approximation guarantee** for greedy maximization of monotone submodular functions (with Marshall Fisher), establishing **mixed-integer rounding (MIR)** and **flow-cover inequalities** that power every commercial MIP solver, and pioneering **branch-and-price** and **lot-sizing polyhedra**.

## Conceptual Architecture

```mermaid
flowchart TD
    ICO["Integer & Combinatorial Optimization (Nemhauser & Wolsey)"] --> SUB["Submodular Function Maximization (1 - 1/e Greedy Bound)"]
    ICO --> MIR["Mixed-Integer Rounding (MIR) & Strong Valid Inequalities"]
    ICO --> LOT["Production Planning & Lot-Sizing Polyhedra (Wolsey)"]
    ICO --> BP["Branch-and-Price & Column Generation (Nemhauser)"]
    SUB --> ML["Machine Learning, Influence Maximization & Sensor Placement"]
    MIR --> SOLV["General-Purpose MIP Solvers (Cuts & Presolve)"]
    BP --> AIR["Airline Scheduling, Routing & Sports Timetabling"]
```

## Core Technical & Mathematical Contributions

### 1. Submodular Function Maximization and the \(1 - 1/e\) Greedy Theorem

A set function \(f : 2^V \to \mathbb{R}\) is **submodular** if it exhibits diminishing marginal returns: for all \(A \subseteq B \subseteq V\) and \(e \in V \setminus B\),

$$
f(A \cup \{e\}) - f(A) \ge f(B \cup \{e\}) - f(B)
$$

and is **monotone** if \(f(A) \le f(B)\) whenever \(A \subseteq B\), with \(f(\emptyset) = 0\). Maximizing a monotone submodular function subject to a cardinality constraint \(|S| \le k\) is NP-hard (generalizing Maximum Coverage and Uncapacitated Facility Location).

In their landmark 1978 papers (*Nemhauser, Wolsey, and Fisher*, and *Nemhauser and Wolsey*), they proved that the simple **greedy algorithm**—which iteratively adds \(e_i = \arg\max_{e \in V} \big( f(S_{i-1} \cup \{e\}) - f(S_{i-1}) \big)\) for \(i = 1, \dots, k\)—achieves:

$$
f(S_k) \ge \left( 1 - \left(1 - \frac{1}{k}\right)^k \right) f(S^*) \ge \left(1 - \frac{1}{e}\right) f(S^*) \approx 0.632 \, f(S^*)
$$

Even more remarkably, Nemhauser and Wolsey (1978) proved a matching **information-theoretic lower bound**: no algorithm making a polynomial number of value-oracle queries to \(f\) can guarantee an approximation ratio strictly better than \(1 - 1/e\) (later matched by Feige's NP-hardness threshold). With Fisher, they also proved a \(1/2\) guarantee for greedy maximization over a **matroid** constraint and \(1/(p+1)\) over the intersection of \(p\) matroids.

### 2. Mixed-Integer Rounding (MIR) Inequalities

In *A Recursive Procedure to Generate All Cuts for 0–1 Mixed Integer Programs* (1990), Nemhauser and Wolsey introduced **Mixed-Integer Rounding (MIR)**, a remarkably simple algebraic principle that generalizes Gomory mixed-integer cuts and generates strong valid inequalities for arbitrary MILPs.

For the basic two-variable mixed-integer set \(X = \{(x, y) \in \mathbb{Z} \times \mathbb{R}_+ : x - y \le b\}\) with fractional part \(f = b - \lfloor b \rfloor \in (0, 1)\), the **basic MIR inequality** is:

$$
x - \frac{1}{1 - f} y \le \lfloor b \rfloor
$$

By aggregating constraints with nonnegative multipliers, complementing bounded variables, and applying the MIR step (implemented in modern solvers as **c-MIR**), one obtains facet-defining inequalities for knapsack, flow-cover, and general mixed-integer polyhedra—and Nemhauser and Wolsey proved that recursive MIR generation yields the complete integer hull of any rational MILP.

### 3. Extended Formulations, Lot-Sizing Polyhedra, and Flow Covers

Laurence Wolsey and collaborators (notably Yves Pochet, Tony Van Roy, and Imre Bárány) completely characterized the convex hulls of fundamental **production-planning and lot-sizing** problems, deriving compact **extended formulations** (such as the shortest-path and facility-location reformulations of single-item lot sizing) whose LP relaxations are integral. Together with Padberg and Van Roy, Wolsey also introduced **flow-cover inequalities** for fixed-charge network-flow problems—now one of the most effective cut families in commercial MIP engines.

### 4. Branch-and-Price, Column Generation, and Combinatorial Applications

George Nemhauser pioneered **branch-and-price** (combining Dantzig–Wolfe decomposition, column generation, and specialized branching rules) alongside **strong valid inequalities for stable sets** (notably the Nemhauser–Trotter theorem on half-integrality and persistence of the vertex-cover LP relaxation). His work bridged deep polyhedral theory with massive real-world combinatorial optimization problems in airline fleet assignment and crew scheduling, logistics, and sports league scheduling.

## Lasting Impact

- **Submodular Optimization Boom in AI & Data Science:** The Nemhauser–Wolsey–Fisher \(1 - 1/e\) theorem became one of the most cited results in computer science, driving viral-marketing influence maximization, sensor placement, document summarization, active learning, and core-set data selection.
- **Core Machinery of Modern MIP Solvers:** MIR cuts, flow-cover inequalities, and branch-and-price decomposition are standard pillars of CPLEX, Gurobi, Xpress, and SCIP.
- **Canonical Reference:** *Integer and Combinatorial Optimization* (1988) and Wolsey's *Integer Programming* (1998, 2nd ed. 2020) educated multiple generations of optimization researchers and practitioners.

## Primary References

- George L. Nemhauser, Laurence A. Wolsey, and Marshall L. Fisher, [*An Analysis of Approximations for Maximizing Submodular Set Functions—I*](https://doi.org/10.1007/BF01588971), *Mathematical Programming*, Vol. 14, pp. 265–294, 1978.
- George L. Nemhauser and Laurence A. Wolsey, [*Best Algorithms for Approximating the Maximum of a Submodular Set Function*](https://doi.org/10.1287/moor.3.3.177), *Mathematics of Operations Research*, Vol. 3, No. 3, pp. 177–188, 1978.
- George L. Nemhauser and Laurence A. Wolsey, *Integer and Combinatorial Optimization*, John Wiley & Sons, 1988.
- George L. Nemhauser and Laurence A. Wolsey, [*A Recursive Procedure to Generate All Cuts for 0–1 Mixed Integer Programs*](https://doi.org/10.1007/BF01585752), *Mathematical Programming*, Vol. 46, pp. 379–390, 1990.
- INFORMS John von Neumann Theory Prize Citation: [George L. Nemhauser and Laurence A. Wolsey (2012)](https://www.informs.org/Recognizing-Excellence/Award-Recipients/George-L.-Nemhauser).
