---
title: "2006 INFORMS John von Neumann Theory Prize: Martin Grötschel, László Lovász & Alexander Schrijver — The Ellipsoid Method & Combinatorial Optimization"
linkTitle: "(2006) Grötschel, Lovász & Schrijver — Ellipsoid & Polyhedra"
weight: 2006
date: 2026-12-20
description: "How Martin Grötschel, László Lovász, and Alexander Schrijver proved the polynomial equivalence of separation and optimization via the ellipsoid method and solved combinatorial optimization problems through semidefinite relaxations."
domains: ["Computer Science"]
tags: ["von-neumann-prize", "combinatorial-optimization", "ellipsoid-method", "polyhedral-combinatorics", "semidefinite-programming"]
timeline:
  id: "von-neumann-2006"
  timelines: ["von-neumann"]
  date: "2006"
  display_date: "2006"
  era: "Integer Programming, Polyhedra & Polynomial Optimization (2005–2015)"
  milestone: "Grötschel, Lovász & Schrijver: Equivalence of Separation & Optimization"
  builds_on: ["von-neumann-1975", "von-neumann-1985", "von-neumann-1990"]
---

## Executive Summary

When Leonid Khachiyan proved in 1979 that linear programming is solvable in polynomial time via the ellipsoid method, many researchers viewed the result primarily as a complexity-theoretic breakthrough for explicit systems of linear inequalities. In combinatorial optimization, however, the polyhedra of interest—such as matching polytopes, matroid intersection polytopes, and stable-set polytopes—typically have **exponentially many facets**, making explicit listing of constraints impossible.

**Martin Grötschel**, **László Lovász**, and **Alexander Schrijver** (collectively known as **GLS**) realized that the ellipsoid method requires only a **separation oracle** rather than an explicit constraint matrix. In their landmark 1981 paper and 1988 monograph *Geometric Algorithms and Combinatorial Optimization*, they established the **polynomial-time equivalence of optimization and separation** for well-described convex bodies. Combining the ellipsoid method with the **LLL basis reduction algorithm** and the **Lovász \(\vartheta\) function**, they delivered the first polynomial-time algorithms for submodular function minimization and for maximum-weight stable sets and minimum coloring in **perfect graphs**.

## Conceptual Architecture

```mermaid
flowchart TD
    K["Khachiyan's Ellipsoid Method (1979)"] --> GLS["GLS Equivalence Theorem (Optimization ⇔ Separation)"]
    GLS --> EXP["Exponentially Many Facets (No Explicit LP Matrix Needed)"]
    GLS --> SFM["Submodular Function Minimization (First Poly-Time Algorithm)"]
    GLS --> THETA["Lovász Theta Function & Semidefinite Relaxation"]
    THETA --> PG["Perfect Graphs (Poly-Time Stable Set & Coloring)"]
    LLL["LLL Lattice Basis Reduction"] --> SDP["Diophantine Approximation & Simultaneous Rounding"]
    SDP --> GLS
```

## Original Paper (PDF)

Use the arrows, click the left/right edges of a page, or focus the viewer and press `←` / `→` to browse the reference monograph ([local PDF](/pdfs/von_neumann_2006_grotschel_lovasz_schrijver.pdf), [canonical PDF](https://homepages.cwi.nl/~lex/files/dict.pdf)):

{{< pdf-slides src="/pdfs/von_neumann_2006_grotschel_lovasz_schrijver.pdf" title="A Course in Combinatorial Optimization (Schrijver, CWI)" aspect="17/22" >}}

## Core Technical & Mathematical Contributions

### 1. The Ellipsoid Method and the Equivalence of Separation and Optimization

Given a convex body \(K \subseteq \mathbb{R}^n\) and an objective vector \(c \in \mathbb{R}^n\), the **weak optimization problem** asks to find \(x^* \in K\) maximizing \(c^\top x\) (up to tolerance \(\varepsilon > 0\)). The **weak separation problem** asks, given a query point \(y \in \mathbb{R}^n\), either to certify \(y \in K\) or to return a separating hyperplane \(a \in \mathbb{R}^n \setminus \{0\}\) such that:

$$
a^\top x \le a^\top y \quad \forall x \in K
$$

Starting from an enclosing ellipsoid \(E_0 = E(A_0, x_0) = \{x : (x - x_0)^\top A_0^{-1} (x - x_0) \le 1\} \supseteq K\), the ellipsoid method queries the separation oracle at the center \(x_k\). Whenever \(x_k \notin K\) (or an objective cut \(c^\top x \ge c^\top x_k\) is applied), it replaces \(E_k\) with the **minimum-volume Löwner–John ellipsoid** \(E_{k+1}\) containing the half-ellipsoid \(E_k \cap \{x : a^\top x \le a^\top x_k\}\), shrinking volume geometrically at every step:

$$
\frac{\operatorname{vol}(E_{k+1})}{\operatorname{vol}(E_k)} \le e^{-\frac{1}{2(n+1)}}
$$

GLS proved that for well-described polyhedra (whose facet complexity is polynomially bounded in \(n\)), **optimization is solvable in oracle-polynomial time if and only if separation is solvable in oracle-polynomial time**—even when \(K\) has exponentially many facets. Using polarity and the LLL lattice basis reduction algorithm to round approximate solutions to exact rational vertices, they extended this equivalence to membership, violation, and validity oracles.

### 2. The Lovász \(\vartheta\) Function and the Sandwich Theorem

For a graph \(G = (V, E)\), let \(\alpha(G)\) denote the stability (independence) number, \(\omega(G)\) the clique number, and \(\chi(G)\) the chromatic number. Computing \(\alpha(G)\) or \(\chi(G)\) is NP-hard in general. Lovász introduced the **\(\vartheta\) function** \(\vartheta(G)\), defined via orthonormal representations or equivalently as a semidefinite program (SDP):

$$
\vartheta(G) = \max \left\{ \operatorname{tr}(J X) : X \succeq 0,\; \operatorname{tr}(X) = 1,\; X_{ij} = 0 \;\forall \{i,j\} \in E \right\}
$$

where \(J\) is the all-ones matrix and \(X \succeq 0\) denotes positive semidefiniteness. The celebrated **Lovász Sandwich Theorem** places \(\vartheta(\bar{G})\) cleanly between two NP-hard invariants:

$$
\omega(G) \le \vartheta(\bar{G}) \le \chi(G)
$$

GLS showed that \(\vartheta(G)\) can be approximated to arbitrary precision \(\varepsilon > 0\) in polynomial time via the ellipsoid method (by using eigenvector computation as a separation oracle for the positive semidefinite cone).

### 3. Polynomial-Time Algorithms for Perfect Graphs

A graph \(G\) is **perfect** if \(\omega(H) = \chi(H)\) for every induced subgraph \(H\) of \(G\). For any perfect graph, the Lovász sandwich collapses to exact equality:

$$
\omega(G) = \vartheta(\bar{G}) = \chi(G)
$$

By computing \(\vartheta\) (and its vertex-weighted generalization) via the ellipsoid method, Grötschel, Lovász, and Schrijver obtained the **first—and still the only known—polynomial-time algorithms** for computing the maximum-weight stable set, maximum-weight clique, minimum coloring, and minimum clique cover in arbitrary perfect graphs.

### 4. Submodular Function Minimization and Polyhedral Combinatorics

Given a submodular function \(f : 2^V \to \mathbb{R}\) satisfying \(f(A) + f(B) \ge f(A \cup B) + f(A \cap B)\), its **polymatroid** (or base polyhedron) admits a greedy optimization algorithm due to Edmonds. Applying the GLS equivalence theorem in reverse—from optimization to separation—yielded the **first polynomial-time algorithm for unconstrained submodular function minimization**. Across their broader work, GLS also unified polyhedral combinatorics, cutting-plane theory (including branch-and-cut for the Traveling Salesman Problem), and semidefinite optimization.

## Lasting Impact

- **Blueprint for Convex & Combinatorial Optimization:** The separation-optimization equivalence became one of the most widely invoked meta-theorems in theoretical computer science and operations research.
- **Birth of Practical Semidefinite Programming:** Computing \(\vartheta(G)\) demonstrated the algorithmic power of optimization over the positive semidefinite cone, foreshadowing interior-point SDP solvers and the Goemans–Williamson approximation algorithm.
- **Cutting-Plane & Branch-and-Cut Revolution:** Separating violated facet-defining inequalities on the fly became the architectural backbone of modern mixed-integer linear programming solvers.

## Primary References

- Martin Grötschel, László Lovász, and Alexander Schrijver, [*The Ellipsoid Method and Its Consequences in Combinatorial Optimization*](https://doi.org/10.1007/BF02579273), *Combinatorica*, Vol. 1, pp. 169–197, 1981.
- Martin Grötschel, László Lovász, and Alexander Schrijver, *Geometric Algorithms and Combinatorial Optimization*, Springer-Verlag, 1988 (2nd ed., 1993).
- Alexander Schrijver, *Combinatorial Optimization: Polyhedra and Efficiency* (3 vols.), Springer, 2003.
- INFORMS John von Neumann Theory Prize Citation: [Martin Grötschel, László Lovász, and Alexander Schrijver (2006)](https://www.informs.org/Recognizing-Excellence/Award-Recipients/Martin-Gr%C3%B6tschel).
