---
title: "1990 INFORMS John von Neumann Theory Prize: Richard M. Karp — NP-Completeness, Network Flows & Probabilistic Algorithms"
linkTitle: "(1990) Richard M. Karp — NP-Completeness & Combinatorial Algorithms"
weight: 1990
date: 2026-12-20
description: "How Richard M. Karp established the universality of NP-completeness across 21 canonical combinatorial problems, co-invented the Edmonds–Karp max-flow algorithm, and pioneered probabilistic algorithm analysis."
domains: ["Computer Science"]
tags: ["von-neumann-prize", "np-completeness", "combinatorial-optimization", "network-flows", "probabilistic-algorithms"]
timeline:
  id: "von-neumann-1990"
  timelines: ["von-neumann"]
  date: "1990"
  display_date: "1990"
  era: "Combinatorial Optimization, Complexity & Queues (1985–1994)"
  milestone: "Richard M. Karp: 21 NP-Complete Problems & Probabilistic Analysis"
  builds_on: ["von-neumann-1985"]
---

## Executive Summary

By the early 1970s, operations researchers had discovered efficient polynomial-time algorithms for shortest paths, minimum spanning trees, maximum flows, and graph matching, yet dozens of equally natural problems—the Traveling Salesman Problem (TSP), 0–1 integer programming, graph coloring, set covering, and job scheduling—remained stubbornly resistant to every algorithmic attack.

Building on Stephen Cook's 1971 theorem for Boolean satisfiability (`SAT`), **Richard M. Karp** published his 1972 landmark paper *Reducibility Among Combinatorial Problems*, proving via a web of polynomial-time many-one reductions that **21 fundamental combinatorial and operations-research problems** are all computationally equivalent and **\(\mathsf{NP}\)-complete**. Awarded the [1985 ACM A.M. Turing Award](/computer-science/turing/1985-richard-karp/) and the 1990 INFORMS John von Neumann Theory Prize, Karp bridged theoretical computer science and operations research by explaining *why* discrete optimization splits sharply between tractable problems in \(\mathsf{P}\) and intractable \(\mathsf{NP}\)-hard problems.

Equally influential were Karp's positive algorithmic breakthroughs: the **Edmonds–Karp** strongly polynomial maximum-flow algorithm (with Jack Edmonds), the **Hopcroft–Karp** \(O(|E|\sqrt{|V|})\) bipartite matching algorithm, the **Held–Karp** dynamic programming and Lagrangean 1-tree lower bound for the TSP, and the **probabilistic analysis of combinatorial algorithms** (showing, for example, that partitioning heuristics solve Euclidean TSP to near-optimality with high probability).

## Conceptual Architecture

```mermaid
flowchart TD
    SAT["Cook's Theorem (SAT is NP-Complete)"] --> K21["Karp's 21 NP-Complete Problems (Polynomial-Time Reductions)"]
    K21 --> ORH["Intractability Classification in Operations Research"]
    ORH --> PA["Probabilistic Analysis of Algorithms (Euclidean TSP, Random Graphs)"]
    ORH --> APX["Approximation, Branch-and-Bound & Held–Karp 1-Tree Bounds"]
    NF["Network Flows & Matching"] --> EK["Edmonds–Karp Max-Flow O(VE^2)"]
    NF --> HK["Hopcroft–Karp Bipartite Matching O(E sqrt(V))"]
    K21 --> CS["Modern Computational Complexity & Algorithm Design"]
    PA --> CS
```

## Original Paper (PDF)

Use the arrows, click the left/right edges of a page, or focus the viewer and press `←` / `→` to browse the original paper ([local PDF](/pdfs/von_neumann_1990_richard_karp.pdf), [canonical PDF](https://web.stanford.edu/class/cs97si/02-karp.pdf)):

{{< pdf-slides src="/pdfs/von_neumann_1990_richard_karp.pdf" title="Reducibility Among Combinatorial Problems (Karp, 1972)" aspect="17/22" >}}

## Lecture Slides (PDF)

Use the arrows, click the left/right edges of a slide, or focus the viewer and press `←` / `→` to browse the NP-completeness lecture slides ([local slides PDF](/pdfs/von_neumann_1990_richard_karp_slides.pdf), [canonical slides PDF](https://www.cs.princeton.edu/courses/archive/spring20/cos226/lectures/84Intractability2.pdf)):

{{< pdf-slides src="/pdfs/von_neumann_1990_richard_karp_slides.pdf" title="Intractability & NP-Completeness Lecture Slides (Princeton COS 226)" aspect="4/3" >}}

## Core Technical & Mathematical Contributions

### 1. Karp's 21 NP-Complete Problems and Polynomial-Time Reducibility

Karp formalized **polynomial-time many-one reducibility** (now called **Karp reduction**): a decision problem \(A\) reduces to \(B\), written \(A \le_p B\), if there exists a polynomial-time computable function \(f\) such that for every input instance \(x\):

$$
x \in A \iff f(x) \in B
$$

Starting from `SAT`, Karp constructed a tree of explicit polynomial-time reductions establishing the \(\mathsf{NP}\)-completeness of 21 canonical problems across logic, graph theory, integer programming, and scheduling—including `3-SAT`, `0-1 Integer Programming`, `Clique`, `Set Packing`, `Vertex Cover`, `Set Cover`, `Feedback Vertex Set`, `Directed/Undirected Hamiltonian Cycle`, `Graph Coloring`, `Exact Cover`, `Hitting Set`, `Steiner Tree`, `3-Dimensional Matching`, `Knapsack`, `Job Sequencing`, `Partition`, and `Max-Cut`.

If *any* single one of these 21 problems admits a polynomial-time algorithm, then \(\mathsf{P} = \mathsf{NP}\) and *every* problem in \(\mathsf{NP}\) becomes polynomially solvable. Further complexity-theoretic context is covered in our [1985 Turing Award article](/computer-science/turing/1985-richard-karp/).

### 2. Strongly Polynomial Network Flows and Fast Bipartite Matching

In *Theoretical Improvements in Algorithmic Efficiency for Network Flow Problems* (1972), Jack Edmonds and Richard Karp resolved the exponential-time pathology of Ford–Fulkerson by proving two foundational augmenting-path rules:

- **Shortest Augmenting Path (BFS):** Augmenting along a residual path with the fewest edges guarantees that the shortest-path distance \(d_f(s, v)\) from source \(s\) to every vertex \(v\) is monotonically non-decreasing, bounding total augmentations by \(O(|V|\cdot|E|)\) and total runtime by \(O(|V|\cdot|E|^2)\) independent of capacities.
- **Fattest Augmenting Path (Capacity Scaling):** Augmenting along maximum-capacity paths yields \(O(|E|\log U)\) augmentations for integer capacities bounded by \(U\).

A year later, John Hopcroft and Richard Karp (1973) applied shortest-augmenting-path layering to bipartite matching, finding a maximal set of vertex-disjoint shortest augmenting paths in each phase to achieve \(O(|E|\sqrt{|V|})\) worst-case time.

### 3. Held–Karp Dynamic Programming and the 1-Tree TSP Lower Bound

With Michael Held (1962, 1970–1971), Karp introduced two pillars of Traveling Salesman Problem optimization:

**Exact Dynamic Programming:** Held and Karp solved an \(n\)-city TSP in \(O(n^2 2^n)\) time via subset states \(C(S, j)\) representing the shortest path starting at city \(1\), visiting subset \(S \subseteq \{2, \dots, n\}\), and ending at \(j \in S\):

$$
C(S, j) = \min_{i \in S \setminus \{j\}} \left\{ C(S \setminus \{j\}, i) + d_{ij} \right\}
$$

**The Held–Karp 1-Tree Lagrangean Relaxation:** Relaxing the degree-2 constraints on vertices via multipliers \(\pi \in \mathbb{R}^n\) reduces the TSP to computing minimum spanning **1-trees** with modified edge costs \(c_{ij}(\pi) = c_{ij} + \pi_i + \pi_j\). Maximizing the resulting concave dual function via subgradient ascent yields the **Held–Karp lower bound**, which coincides with the subtour-elimination LP relaxation and remains the gold standard for branch-and-bound TSP solvers.

### 4. Probabilistic Analysis of Combinatorial Algorithms

Recognizing that worst-case \(\mathsf{NP}\)-hardness does not preclude fast near-optimal solutions on realistic inputs, Karp pioneered the **probabilistic analysis of algorithms** (1976–1977). For \(n\) points drawn uniformly at random in the unit square \([0, 1]^2\), Beardwood–Halton–Hammersley showed that the optimal TSP tour length satisfies \(L^*(n) \sim \beta \sqrt{n}\) almost surely. Karp's recursive planar-partitioning algorithm divides \([0, 1]^2\) into subrectangles containing at most \(t(n)\) points, solves each subproblem exactly, and patches the subtours together—achieving a \((1 + \varepsilon)\)-approximation in polynomial time with probability tending to \(1\) as \(n \to \infty\).

## Lasting Impact

- **Operations Research Methodology:** Karp's 1972 paper permanently changed how OR practitioners approach new optimization problems—first testing for polynomial-time structure or \(\mathsf{NP}\)-hardness before committing to exact integer programming, Lagrangean relaxation, or approximation schemes.
- **Exact & Heuristic TSP Solvers:** The Held–Karp 1-tree bound and subgradient optimization directly power modern branch-and-cut solvers such as Concorde.
- **Randomized & Parallel Algorithms:** Beyond OR, Karp's Rabin–Karp string matching, randomized rounding, and parallel complexity results became staples of computer science.

## Primary References

- Richard M. Karp, [*Reducibility Among Combinatorial Problems*](https://people.eecs.berkeley.edu/~luca/cs172/karp.pdf), in *Complexity of Computer Computations*, Plenum Press, pp. 85–103, 1972.
- Jack Edmonds and Richard M. Karp, [*Theoretical Improvements in Algorithmic Efficiency for Network Flow Problems*](https://doi.org/10.1145/321694.321699), *Journal of the ACM*, Vol. 19, No. 2, pp. 248–264, 1972.
- Michael Held and Richard M. Karp, [*The Traveling-Salesman Problem and Minimum Spanning Trees*](https://doi.org/10.1287/opre.18.6.1138), *Operations Research*, Vol. 18, No. 6, pp. 1138–1162, 1970.
- Richard M. Karp, [*Probabilistic Analysis of Partitioning Algorithms for the Traveling-Salesman Problem in the Plane*](https://doi.org/10.1287/moor.2.3.209), *Mathematics of Operations Research*, Vol. 2, No. 3, pp. 209–224, 1977.
- INFORMS John von Neumann Theory Prize Citation: [Richard M. Karp (1990)](https://www.informs.org/Recognizing-Excellence/Award-Recipients/Richard-M.-Karp).
