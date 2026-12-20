---
title: "Richard M. Karp (1985): Combinatorial Optimization and the 21 NP-Complete Problems"
linkTitle: "(1985) Richard Karp — 21 NP-Complete Problems"
weight: 1985
date: 2026-12-20
description: "How Richard M. Karp proved 21 classic combinatorial problems are NP-complete, developed foundational network-flow and string-matching algorithms, and pioneered probabilistic algorithm analysis."
domains:
  - "Computer Science"
tags:
  - "turing-award"
  - "complexity-theory"
  - "np-completeness"
  - "combinatorial-optimization"
  - "algorithms"
timeline:
  id: "turing-1985"
  timelines:
    - "turing"
  date: "1985"
  display_date: "1985"
  era: "Systems, Databases, Algorithms & Complexity (1976–1985)"
  milestone: "Richard M. Karp: 21 NP-Complete Problems & Combinatorial Optimization"
  builds_on:
    - "turing-1974"
    - "turing-1976"
    - "turing-1982"
---

## Executive Summary

**Richard M. Karp** received the 1985 ACM A.M. Turing Award for his continuing contributions to the theory of algorithms, including the development of efficient algorithms for **network flow** and other **combinatorial optimization** problems, the identification of **polynomial-time computability** with the intuitive notion of algorithmic efficiency, and—most famously—his contributions to the theory of **NP-completeness**.

One year after Stephen Cook proved that Boolean Satisfiability (`SAT`) is NP-complete, Karp published his electrifying 1972 paper *"Reducibility Among Combinatorial Problems"*. Whereas `SAT` might have seemed like an isolated curiosity of mathematical logic, Karp demonstrated a crisp tree of **polynomial-time many-one reductions** proving that **21 classic problems** across graph theory, operations research, scheduling, set theory, and integer programming—including **Clique**, **Vertex Cover**, **Hamiltonian Cycle**, **Graph Coloring**, **Knapsack**, and **Max-Cut**—are *all* NP-complete. Overnight, NP-completeness became a unifying lens for all of computer science and discrete mathematics.

```mermaid
flowchart TD
    SAT["SAT (Cook 1971)"] --> IP["0-1 Integer Programming"]
    SAT --> CLIQ["Clique"]
    SAT --> THREE["3-SAT"]
    CLIQ --> SP["Set Packing"]
    CLIQ --> VC["Vertex Cover"]
    VC --> SC["Set Covering"]
    VC --> FNS["Feedback Node Set"]
    VC --> FES["Feedback Edge Set"]
    VC --> DHC["Directed Hamiltonian Cycle"]
    DHC --> UHC["Undirected Hamiltonian Cycle"]
    THREE --> CN["Chromatic Number (k-Coloring)"]
    THREE --> EC["Exact Cover"]
    CN --> CC["Clique Cover"]
    EC --> HS["Hitting Set"]
    EC --> ST["Steiner Tree"]
    EC --> KP["Knapsack"]
    KP --> PART["Partition"]
    KP --> JS["Job Sequencing"]
    PART --> MC["Max-Cut"]
```

## Core Technical & Mathematical Contributions

### 1. Karp Reductions and the 21 NP-Complete Problems (1972)

Karp refined Cook's polynomial-time Turing reducibility into the cleaner **polynomial-time many-one reduction** (now universally called a **Karp reduction**), denoted \(A \le_m^P B\): there exists a deterministic polynomial-time computable function \(f : \Sigma^* \to \Sigma^*\) such that for every input \(x\):

$$x \in A \iff f(x) \in B$$

By transitivity of \(\le_m^P\), once `SAT` is known to be NP-complete, proving any new problem \(B \in \mathbf{NP}\) is NP-complete requires only constructing a single polynomial-time gadget reduction from *any* previously established NP-complete problem \(A\) to \(B\).

Karp's 1972 paper established a famous reduction tree spanning 21 canonical problems—demonstrating that seemingly unrelated challenges in **graph theory** (`Clique`, `Vertex Cover`, `Hamiltonian Cycle`, `Chromatic Number`, `Max-Cut`), **set systems** (`Set Cover`, `Set Packing`, `Exact Cover`, `Hitting Set`), **network design** (`Steiner Tree`, `Feedback Vertex/Edge Set`), and **numerical optimization** (`0-1 Integer Programming`, `Knapsack`, `Partition`, `Job Sequencing`) are all computationally equivalent up to polynomial factors.

### 2. Efficient Combinatorial Optimization Algorithms

Karp did not only map intractability—he also designed landmark polynomial-time algorithms on the tractable side of the \(\mathbf{P}\) vs. \(\mathbf{NP}\) boundary:

- **Edmonds–Karp Maximum Flow Algorithm (1972):** With Jack Edmonds, Karp showed that choosing the *shortest* augmenting path (via breadth-first search) in Ford–Fulkerson guarantees termination in at most \(O(|V|\,|E|)\) augmentations, yielding a strongly polynomial runtime of:

  $$T(V, E) = O\left(|V|\, |E|^2\right)$$

  independent of edge capacities.

- **Hopcroft–Karp Bipartite Matching Algorithm (1973):** With John Hopcroft, Karp found maximum-cardinality matchings in bipartite graphs by augmenting along maximal sets of vertex-disjoint shortest augmenting paths in \(O(|E|\sqrt{|V|})\) time.

- **Karp's Minimum Mean-Weight Cycle Algorithm (1978):** Computes the minimum average weight of a directed cycle in \(O(|V|\,|E|)\) time via dynamic programming.

### 3. Randomness and Probabilistic Analysis

In his 1985 Turing Award lecture (*"Combinatorics, Complexity, and Randomness"*), Karp synthesized a third pillar alongside combinatorics and complexity: **randomness**. His contributions include:

- **Rabin–Karp String Matching (1987):** Uses randomized rolling polynomial hashes to match patterns of length \(m\) in text of length \(n\) in \(O(n + m)\) expected time.
- **Probabilistic Analysis of NP-Hard Problems:** Showed that even worst-case NP-hard problems (such as Euclidean TSP and Hamiltonian paths in random graphs) frequently admit fast algorithms that succeed with high probability on realistic input distributions.
- **Randomized Parallel Algorithms:** With Avi Wigderson and others, helped define the parallel complexity class \(\mathbf{RNC}\) and fast randomized parallel algorithms for matching and maximal independent sets.

## Lasting Impact

- **The Universal Methodology of Complexity:** Karp's 1972 paper turned Cook's theorem into an everyday engineering and mathematical instrument; thousands of problems across scheduling, routing, VLSI layout, bioinformatics, and machine learning have since been proven NP-complete using Karp reductions.
- **Operations Research & Network Optimization:** Edmonds–Karp and Hopcroft–Karp remain standard textbook algorithms powering logistics, network routing, and resource allocation.
- **Computational Biology:** Later in his career, Karp became a founding leader of algorithmic computational biology, applying combinatorial optimization and probabilistic modeling to genome assembly and biological networks.

## Primary References

- R. M. Karp, ["Combinatorics, Complexity, and Randomness" (1985 Turing Award Lecture),](https://dl.acm.org/doi/10.1145/5657.5658) *Communications of the ACM*, vol. 29, no. 2, pp. 97–109, February 1986.
- R. M. Karp, ["Reducibility Among Combinatorial Problems,"](https://doi.org/10.1007/978-1-4684-2001-2_9) in *Complexity of Computer Computations*, R. E. Miller and J. W. Thatcher, Eds., Plenum Press, pp. 85–103, 1972.
- J. Edmonds and R. M. Karp, ["Theoretical Improvements in Algorithmic Efficiency for Network Flow Problems,"](https://doi.org/10.1145/321694.321699) *Journal of the ACM*, vol. 19, no. 2, pp. 248–264, April 1972.
- J. E. Hopcroft and R. M. Karp, ["An \(n^{5/2}\) Algorithm for Maximum Matchings in Bipartite Graphs,"](https://doi.org/10.1137/0202019) *SIAM Journal on Computing*, vol. 2, no. 4, pp. 225–231, December 1973.
