---
title: "1987 INFORMS John von Neumann Theory Prize: Samuel Karlin — Infinite Games, Total Positivity & Stochastic Processes"
linkTitle: "(1987) Samuel Karlin — Games, Total Positivity & Stochastics"
weight: 1987
date: 2026-12-20
description: "How Samuel Karlin unified infinite game theory, total positivity, stochastic processes, and inventory theory into a rigorous analytical foundation for operations research."
domains: ["Computer Science"]
tags: ["von-neumann-prize", "game-theory", "total-positivity", "stochastic-processes", "inventory-theory"]
timeline:
  id: "von-neumann-1987"
  timelines: ["von-neumann"]
  date: "1987"
  display_date: "1987"
  era: "Combinatorial Optimization, Complexity & Queues (1985–1994)"
  milestone: "Samuel Karlin: Infinite Games, Total Positivity & Stochastic Processes"
  builds_on: ["von-neumann-1978", "von-neumann-1986"]
---

## Executive Summary

**Samuel Karlin** was one of the most versatile applied mathematicians of the twentieth century, making deep, unifying contributions across **game theory**, **mathematical programming**, **stochastic processes**, **inventory theory**, **total positivity**, and later **mathematical biology and genomics**. He received the 1987 INFORMS John von Neumann Theory Prize for his fundamental research in game theory, decision theory, inventory control, and stochastic modeling.

Karlin's two-volume treatise *Mathematical Methods and Theory in Games, Programming, and Economics* (1959) systematized the geometry of zero-sum infinite games—including **games of timing** (duels) and **butterfly/convex games**—and unified linear programming, game theory, and equilibrium analysis through convex separation and fixed-point methods.

Equally influential was his development of **total positivity** (*Total Positivity*, 1968) and **birth-and-death spectral theory** (with James McGregor). By proving that totally positive kernels satisfy the **variation-diminishing property**, Karlin established clean structural theorems for monotone optimal policies in sequential decision-making, reliability theory, and multi-period inventory models (*Studies in the Mathematical Theory of Inventory and Production*, with Kenneth Arrow and Herbert Scarf, 1958).

## Conceptual Architecture

```mermaid
flowchart TD
    TP["Total Positivity & Variation-Diminishing Kernels"] --> SD["Monotone Optimal Policies (Decision & Inventory Theory)"]
    TP --> REL["Reliability Theory & Order Statistics"]
    GT["Infinite Zero-Sum Games & Games of Timing"] --> MP["Convexity, Duality & Mathematical Programming"]
    SP["Birth-and-Death Processes (Karlin–McGregor Spectral Rep.)"] --> QT["Queueing, Branching & Diffusion Limits"]
    SP --> BIO["Mathematical Population Genetics & Sequence Alignment"]
    SD --> OR["Stochastic Operations Research"]
    MP --> OR
    QT --> OR
```

## Core Technical & Mathematical Contributions

### 1. Infinite Zero-Sum Games and Games of Timing

Moving beyond finite matrix games, Karlin analyzed zero-sum games over continuous strategy spaces \([0, 1] \times [0, 1]\) with payoff kernel \(K(x, y)\). A signature class is **games of timing** (such as noisy and silent duels), where players choose action times \(x, y \in [0, 1]\) and the kernel has a discontinuity along the diagonal \(x = y\):

$$
K(x, y) = \begin{cases}
L(x, y) & \text{if } x < y, \\
\Phi(x) & \text{if } x = y, \\
M(x, y) & \text{if } x > y.
\end{cases}
$$

Karlin proved existence and uniqueness of equilibrium mixed-strategy distributions \(F^*(x), G^*(y)\) satisfying the integral saddle-point inequalities:

$$
\int_0^1 K(x, y)\,dG^*(y) \le v \le \int_0^1 K(x, y)\,dF^*(x) \qquad \forall x, y \in [0, 1]
$$

and showed how differential-equation methods characterize the exact support and density of optimal timing strategies.

### 2. Total Positivity and the Variation-Diminishing Property

A real kernel \(K(x, y)\) on \(X \times Y \subseteq \mathbb{R}^2\) is **totally positive of order \(r\)** (\(\text{TP}_r\)) if for every \(1 \le m \le r\) and every pair of strictly increasing sequences \(x_1 < \dots < x_m\) and \(y_1 < \dots < y_m\), the determinant is non-negative:

$$
\det \left[ K(x_i, y_j) \right]_{i, j = 1}^{m} \ge 0
$$

If this holds for all \(m \ge 1\), \(K\) is **totally positive** (\(\text{TP}_\infty\)), encompassing exponential families, Pólya frequency functions, and transition kernels of one-dimensional diffusions. Karlin's **Variation-Diminishing Theorem** proves that the integral transform

$$
g(x) = \int_Y K(x, y)\,f(y)\,d\mu(y)
$$

never increases the number of sign changes: \(S^-(g) \le S^-(f)\). In statistical decision theory and stochastic control, this property guarantees **monotone likelihood ratios**, **single-crossing conditions**, and the optimality of simple threshold policies without brute-force enumeration.

### 3. Karlin–McGregor Spectral Representation of Birth-and-Death Processes

With James McGregor (1957), Karlin solved the Kolmogorov forward and backward equations for continuous-time birth-and-death Markov chains with birth rates \(\lambda_n > 0\) and death rates \(\mu_n > 0\) by associating the generator with a system of **orthogonal polynomials** \(\{Q_n(x)\}_{n \ge 0}\) and a unique spectral measure \(\psi\) on \([0, \infty)\):

$$
P_{ij}(t) = \pi_j \int_0^{\infty} e^{-xt}\,Q_i(x)\,Q_j(x)\,d\psi(x)
$$

where \(\pi_j = \frac{\lambda_0 \cdots \lambda_{j-1}}{\mu_1 \cdots \mu_j}\) are the potential coefficients. This spectral representation yielded exact recurrence criteria, ergodicity conditions, first-passage time distributions, and total positivity of transition matrices for \(M/M/s\) queues and branching processes. Furthermore, the **Karlin–McGregor coincidence theorem** expressed the probability that \(n\) independent birth-and-death particles never collide over \([0, t]\) as the determinant \(\det[P_{i_a, j_b}(t)]_{a, b = 1}^n\), anticipating the Lindström–Gessel–Viennot lemma.

### 4. Dynamic Inventory and Production Theory

In *Studies in the Mathematical Theory of Inventory and Production* (1958, with Arrow and Scarf), Karlin analyzed multi-stage stochastic inventory systems with non-stationary demand, capacity constraints, delivery lags, and convex ordering/holding costs. Using total positivity and convexity arguments, he established structural properties of optimal base-stock and \((s, S)\) policies and derived steady-state inventory distributions via renewal and integral equations.

## Lasting Impact

- **Stochastic Processes Education & Research:** Karlin and Howard Taylor's *A First Course in Stochastic Processes* and *A Second Course in Stochastic Processes* trained generations of operations researchers, probabilists, and quantitative analysts.
- **Reliability & Combinatorics:** Total positivity became a central analytical tool in Barlow and Proschan's reliability theory, spline approximation, and non-intersecting lattice path combinatorics.
- **Computational Biology & BLAST:** Later in his career, Karlin (with Stephen Altschul, 1990) applied extreme-value theory for random walks to derive the **Karlin–Altschul statistics** underlying the **BLAST** sequence-alignment algorithm—one of the most heavily used statistical tools in modern bioinformatics.

## Primary References

- Samuel Karlin, *Mathematical Methods and Theory in Games, Programming, and Economics* (2 vols.), Addison-Wesley, 1959.
- Kenneth J. Arrow, Samuel Karlin, and Herbert Scarf, *Studies in the Mathematical Theory of Inventory and Production*, Stanford University Press, 1958.
- Samuel Karlin and James L. McGregor, [*The Differential Equations of Birth-and-Death Processes, and the Stieltjes Moment Problem*](https://doi.org/10.1090/S0002-9947-1957-0091566-1), *Transactions of the American Mathematical Society*, Vol. 85, No. 2, pp. 489–546, 1957.
- Samuel Karlin, *Total Positivity*, Vol. I, Stanford University Press, 1968.
- INFORMS John von Neumann Theory Prize Citation: [Samuel Karlin (1987)](https://www.informs.org/Recognizing-Excellence/Award-Recipients/Samuel-Karlin).
