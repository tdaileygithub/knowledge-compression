---
title: "2013 INFORMS John von Neumann Theory Prize: Michel Balinski — Polytope Connectivity, Fair Apportionment & Majority Judgment"
linkTitle: "(2013) Balinski — Polytopes, Apportionment & Majority Judgment"
weight: 2013
date: 2026-12-20
description: "How Michel Balinski proved Balinski's polytope connectivity theorem, established the axiomatic theory of fair political apportionment, and co-invented Majority Judgment voting."
domains: ["Computer Science"]
tags: ["von-neumann-prize", "polytopes", "social-choice", "apportionment", "majority-judgment"]
timeline:
  id: "von-neumann-2013"
  timelines: ["von-neumann"]
  date: "2013"
  display_date: "2013"
  era: "Integer Programming, Polyhedra & Polynomial Optimization (2005–2015)"
  milestone: "Michel Balinski: Polytope Connectivity, Fair Apportionment & Majority Judgment"
  builds_on: ["von-neumann-1986", "von-neumann-1992", "von-neumann-1996"]
---

## Executive Summary

Few mathematicians have bridged pure convex geometry and democratic institutional design as seamlessly as **Michel Balinski**. Across a career spanning Princeton, CUNY, Yale, Stony Brook, and École Polytechnique, Balinski made foundational contributions to **polyhedral combinatorics**, **mathematical programming**, **bimatrix games**, **fair representation**, and **voting theory**.

In 1961, he proved **Balinski's Theorem**—a cornerstone of convex polytope theory showing that the vertex-edge graph of every \(d\)-dimensional convex polytope is \(d\)-vertex-connected—alongside classic algorithms for transportation, assignment, and integer programming. Turning his axiomatic lens to public institutions, Balinski and H. Peyton Young resolved two centuries of constitutional debate over **proportional legislative apportionment** (*Fair Representation*, 1982), proving the impossibility of simultaneously satisfying quota and population monotonicity. Later, with Rida Laraki, he transcended Arrow's and Condorcet's voting paradoxes by inventing **Majority Judgment**, an evaluative voting and ranking theory built on common-language grades and order-statistic medians.

## Conceptual Architecture

```mermaid
flowchart TD
    POLY["Convex Polytopes & Linear Programming"] --> BT["Balinski's Theorem (d-Connectivity of d-Polytopes)"]
    POLY --> TRANS["Transportation, Matching & Dual Simplex Algorithms"]
    SC["Axiomatic Social Choice & Fair Division"] --> APP["Fair Representation (Balinski-Young Impossibility & Divisor Methods)"]
    SC --> MJ["Majority Judgment (Balinski & Laraki: Common-Language Grading)"]
    APP --> BI["Biproportional Apportionment (Matrix Rounding & Network Flows)"]
    MJ --> MED["Highest Median Grade & Tie-Breaking Gauge"]
```

## Original Paper (PDF)

Use the arrows, click the left/right edges of a page, or focus the viewer and press `←` / `→` to browse the original paper ([local PDF](/pdfs/von_neumann_2013_michel_balinski.pdf), [canonical PDF](https://www.pnas.org/doi/pdf/10.1073/pnas.0702634104)):

{{< pdf-slides src="/pdfs/von_neumann_2013_michel_balinski.pdf" title="A Theory of Measuring, Electing, and Ranking (Balinski & Laraki, PNAS 2007)" aspect="17/22" >}}

## Core Technical & Mathematical Contributions

### 1. Balinski's Theorem on Polytope Connectivity (1961)

Let \(P \subseteq \mathbb{R}^d\) be any \(d\)-dimensional convex polytope, and let \(G(P) = (V(P), E(P))\) be its 1-skeleton (the graph of vertices and 1-dimensional edges). **Balinski's Theorem** states that \(G(P)\) is **\(d\)-vertex-connected**: removing any set \(S \subset V(P)\) of at most \(d - 1\) vertices leaves the remaining graph \(G(P) \setminus S\) connected.

The proof is a celebrated gem of linear-programming duality: given any \(d - 1\) deleted vertices \(v_1, \dots, v_{d-1}\) and an arbitrary remaining vertex \(u\), pick a nonzero linear functional \(c^\top x\) defining a hyperplane \(H = \{x : c^\top x = c_0\}\) passing through \(v_1, \dots, v_{d-1}\) (and \(u\) if needed). By the simplex method, every vertex in the open half-space \(c^\top x > c_0\) has an edge-increasing path to a maximizer of \(c^\top x\) on \(P\), and every vertex in \(c^\top x < c_0\) has an edge-decreasing path to a minimizer, connecting all remaining vertices without touching \(S\).

### 2. Fair Representation and the Balinski–Young Impossibility Theorem

In legislative apportionment, a total of \(h\) seats must be allocated integrally as \(a = (a_1, \dots, a_s) \in \mathbb{Z}_+^s\) with \(\sum_{i=1}^s a_i = h\) among states with populations \(p = (p_1, \dots, p_s)\). Each state's exact quota is \(q_i = h \, p_i / \sum_j p_j\). Two natural axioms are:

- **Staying within quota:** \(\lfloor q_i \rfloor \le a_i \le \lceil q_i \rceil\) for every state \(i\).
- **Population monotonicity:** If state \(i\)'s population grows faster than state \(j\)'s (\(p_i'/p_j' > p_i/p_j\)), then state \(i\) cannot lose a seat while state \(j\) gains one.

Balinski and Young proved that for \(s \ge 4\) states and \(h \ge 7\) seats, **no apportionment method can satisfy both staying within quota and population monotonicity** (nor avoid the Alabama, population, and new-states paradoxes simultaneously with quota). They proved that the unique class of population-monotone methods is the family of **divisor methods** (including Jefferson/d'Hondt, Webster/Sainte-Laguë, and Huntington–Hill), and Balinski later extended this via network-flow rounding to **biproportional apportionment** (adopted in Swiss cantonal elections).

### 3. Majority Judgment (Balinski & Laraki, 2007)

Classical social choice theory (Condorcet, Arrow, Gibbard–Satterthwaite) models voters as submitting ordinal rankings of candidates, inevitably triggering Condorcet cycles and Arrow's impossibility theorem. Balinski and Laraki proposed replacing rankings with **evaluations on a common ordered scale of grades** \(\Lambda = \{\text{Excellent} > \text{Very Good} > \text{Good} > \text{Acceptable} > \text{Poor} > \text{Reject}\}\).

Given \(n\) judges' grades \((g_1, \dots, g_n)\) for candidate \(c\), let \(g_{(1)} \ge g_{(2)} \ge \dots \ge g_{(n)}\) be the sorted grades. The **majority-grade** of candidate \(c\) is the lower median:

$$
\alpha(c) = g_{(\lceil (n+1)/2 \rceil)}
$$

If two candidates share the same majority-grade, **Majority Judgment** breaks ties by repeatedly removing one copy of the majority-grade from each candidate's list and comparing the new medians (equivalently summarized by the **majority-gauge** \((p_c, \alpha(c), q_c)\), where \(p_c\) is the fraction of grades strictly above \(\alpha(c)\) and \(q_c\) is the fraction strictly below). Balinski and Laraki proved that Majority Judgment is the **unique** aggregation method satisfying monotonicity, neutrality, unanimity, independence of irrelevant alternatives in grades, and **strategy-resistance in grading** (a voter whose true grade is above the median cannot raise the median by exaggerating upward, nor lower it by exaggerating downward).

### 4. Signature Methods, Matching, and Integer Programming

Balinski also created **dual signature algorithms** for the assignment and transportation problems, proved the **Balinski–Gomory** primal labeling algorithm for assignment, authored the classic 1965 survey *Integer Programming: Methods, Uses, Computation*, and (with Gale and Shapley's school) studied **stable matching** and **school choice** mechanisms using polyhedral and lattice-theoretic methods.

## Lasting Impact

- **Convex Geometry & Optimization:** Balinski's Theorem is a foundational result taught in every graduate course on polytopes and linear programming.
- **Electoral & Institutional Design:** Balinski–Young's apportionment theory directly informed constitutional debates and legislative districting, biproportional apportionment is used in European elections, and Majority Judgment has been deployed in national political primaries, wine/arts competitions, and participatory budgeting.
- **Founding Editor of *Mathematical Programming*:** Balinski served as the founding Editor-in-Chief of *Mathematical Programming* (1971), shaping the publishing standards of the entire optimization community.

## Primary References

- Michel L. Balinski, [*On the Graph Structure of Convex Polyhedra in \(n\)-Space*](https://doi.org/10.2140/pjm.1961.11.431), *Pacific Journal of Mathematics*, Vol. 11, No. 2, pp. 431–434, 1961.
- Michel L. Balinski and H. Peyton Young, *Fair Representation: Meeting the Ideal of One Man, One Vote*, Yale University Press, 1982 (2nd ed., Brookings Institution Press, 2001).
- Michel Balinski and Rida Laraki, [*A Theory of Measuring, Electing, and Ranking*](https://www.pnas.org/doi/pdf/10.1073/pnas.0702634104), *Proceedings of the National Academy of Sciences (PNAS)*, Vol. 104, No. 21, pp. 8720–8725, 2007.
- Michel Balinski and Rida Laraki, *Majority Judgment: Measuring, Ranking, and Electing*, MIT Press, 2011.
- INFORMS John von Neumann Theory Prize Citation: [Michel Balinski (2013)](https://www.informs.org/Recognizing-Excellence/Award-Recipients/Michel-Balinski).
