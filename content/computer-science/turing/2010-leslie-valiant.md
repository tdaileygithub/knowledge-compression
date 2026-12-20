---
title: "Leslie G. Valiant — PAC Learning, #P-Completeness & BSP (2010 Turing Award)"
linkTitle: "(2010) Leslie G. Valiant — PAC Learning & Complexity"
weight: 2010
date: 2026-12-20
description: "Deep dive into Leslie G. Valiant's 2010 Turing Award contributions to computational learning theory (PAC learning), counting complexity (#P-completeness), and parallel computing (Bulk Synchronous Parallel model)."
domains:
  - "Computer Science"
tags:
  - "turing-award"
  - "machine-learning"
  - "complexity-theory"
  - "parallel-computing"
timeline:
  id: "turing-2010"
  timelines:
    - "turing"
  date: "2010"
  display_date: "2010"
  era: "Distributed Systems, Security, Web & Probabilistic AI (2006–2015)"
  milestone: "Leslie G. Valiant: PAC Learning, #P-Completeness & BSP"
  builds_on:
    - "turing-1982"
    - "turing-1985"
    - "turing-1995"
---

In 2010, **Leslie G. Valiant** received the ACM A.M. Turing Award *"for transformative contributions to the theory of computation, including the theory of probably approximately correct (PAC) learning, the complexity of enumeration and of algebraic computation, and the theory of parallel and distributed computing."* Valiant bridged theoretical computer science with artificial intelligence, statistics, and parallel systems—giving machine learning its first rigorous computational definition of what it means to "learn."

His landmark 1984 paper—[*A Theory of the Learnable*](http://axon.cs.byu.edu/~dan/678/papers/Learning%20Theory/Valiant.pdf) (*Communications of the ACM*, Vol. 27, No. 11)—founded **Computational Learning Theory** by introducing the **Probably Approximately Correct (PAC)** framework.

## Executive Summary

Before 1984, machine learning was largely a collection of heuristics without a unified mathematical theory of *sample efficiency* and *computational tractability*. You can never be 100% certain that a learned hypothesis is 100% exact from a finite, random training sample—there is always a tiny chance of drawing an unrepresentative dataset, and a small region of unseen inputs where the model might err.

Valiant's insight was to formalize realistic learning with two tolerances:

- **Approximately Correct (\( \varepsilon \)):** The learned hypothesis has true generalization error at most \( \varepsilon \) on unseen data drawn from the same distribution.
- **Probably (\( 1 - \delta \)):** With probability at least \( 1 - \delta \) over the random training sample, the algorithm succeeds—and does so in **polynomial time** using a **polynomial number of examples**.

```mermaid
flowchart LR
    DIST["Unknown Distribution D<br/>over Input Space X"]
    ORACLE["Random Examples<br/>(x₁, c(x₁)), ..., (xₘ, c(xₘ))"]
    ALG["Polynomial-Time<br/>Learning Algorithm A"]
    HYP["Output Hypothesis h ∈ H"]
    PAC["PAC Guarantee:<br/>P(err_D(h) ≤ ε) ≥ 1 - δ"]

    DIST --> ORACLE --> ALG --> HYP --> PAC
```

**Why it matters:** PAC learning unified computational complexity with statistical generalization, directly inspiring boosting (AdaBoost), support vector machines, VC-dimension generalization bounds, and modern statistical learning theory—while Valiant's **#P-completeness** and **Bulk Synchronous Parallel (BSP)** model reshaped complexity theory and large-scale distributed computing.

## Core Technical & Mathematical Contributions

### 1. The PAC Learning Model

Let \( \mathcal{X} \) be an instance space (e.g., \( \{0,1\}^n \)) and \( \mathcal{C} \) a concept class of Boolean functions \( c : \mathcal{X} \to \{0,1\} \). Given an unknown target concept \( c \in \mathcal{C} \) and an arbitrary unknown probability distribution \( \mathcal{D} \) over \( \mathcal{X} \), the generalization error of a hypothesis \( h \) is:

$$
\mathrm{err}_{\mathcal{D}}(h) = \Pr_{x \sim \mathcal{D}}\bigl[h(x) \neq c(x)\bigr]
$$

A concept class \( \mathcal{C} \) is **PAC-learnable** if there exists an algorithm \( \mathcal{A} \) and a polynomial \( \mathrm{poly}(\cdot) \) such that for every \( c \in \mathcal{C} \), every distribution \( \mathcal{D} \), and every \( \varepsilon, \delta \in (0, 1) \), when given \( m \ge \mathrm{poly}(1/\varepsilon, 1/\delta, n, \mathrm{size}(c)) \) i.i.d. labeled examples from \( \mathcal{D} \), \( \mathcal{A} \) runs in polynomial time and outputs a hypothesis \( h \) satisfying:

$$
\Pr_{S \sim \mathcal{D}^m}\bigl[\mathrm{err}_{\mathcal{D}}(h) \le \varepsilon\bigr] \ge 1 - \delta
$$

For a finite hypothesis class \( \mathcal{H} \) containing the target concept (realizable case), any algorithm that finds a hypothesis consistent with all \( m \) training examples achieves PAC learning whenever:

$$
m \ge \frac{1}{\varepsilon}\left(\ln |\mathcal{H}| + \ln \frac{1}{\delta}\right)
$$

This bound—later generalized to infinite classes via the **VC dimension** by Blumer, Ehrenfeucht, Haussler, and Warmuth (1989)—quantifies the exact trade-off between model capacity, sample size, and generalization.

### 2. Counting Complexity and #P-Completeness

In 1979 (*The Complexity of Computing the Permanent*), Valiant introduced the complexity class **#P** ("sharp-P"), consisting of functions that *count* the number of accepting paths of a nondeterministic polynomial-time Turing machine. Remarkably, Valiant proved that computing the **permanent** of a \( 0\text{–}1 \) matrix—which counts perfect matchings in a bipartite graph—is **#P-complete**:

$$
\mathrm{perm}(A) = \sum_{\sigma \in S_n} \prod_{i=1}^n A_{i, \sigma(i)}
$$

Even though deciding *whether* a bipartite graph has a perfect matching is in **P** (solvable in polynomial time), *counting* how many perfect matchings exist is as hard as counting solutions to any NP-complete problem. Valiant also defined algebraic complexity classes **VP** and **VNP**, creating the algebraic analogue of the \( \mathbf{P} \) vs. \( \mathbf{NP} \) question.

### 3. Bulk Synchronous Parallel (BSP) Model & Valiant Routing

In 1990 (*A Bridging Model for Parallel Computation*), Valiant introduced the **Bulk Synchronous Parallel (BSP)** model as a von Neumann-style bridging abstraction between parallel hardware and software. A BSP computation proceeds in a sequence of **supersteps**, each consisting of:

1. Local computation across \( p \) processors,
2. Asynchronous point-to-point communication, and
3. A global **barrier synchronization**.

The cost of a superstep is modeled cleanly by four parameters—processors \( p \), maximum local work \( w \), maximum messages sent/received \( h \), communication bandwidth gap \( g \), and synchronization latency \( L \):

$$
T_{\text{superstep}} = w + h \cdot g + L
$$

Earlier, Valiant (1982) invented **randomized oblivious routing** (Valiant's trick): routing packets first to a random intermediate node and then to their true destination provably avoids worst-case congestion on hypercube and mesh interconnects.

## Lasting Impact

- **Machine Learning Theory & Algorithms:** PAC learning laid the mathematical foundation for computational learning theory, directly motivating Kearns and Valiant's *weak-to-strong learning* question that led Schapire and Freund to invent **Boosting (AdaBoost)**.
- **Distributed Graph & Data Processing:** Valiant's BSP model is the direct architectural blueprint for Google's **Pregel**, **Apache Giraph**, **Apache Spark** stage barriers, and synchronous distributed deep-learning training loops.
- **Complexity & Quantum Computing:** #P-completeness and Valiant's permanent theorem underpin Toda's theorem (\( \mathbf{PH} \subseteq \mathbf{P}^{\#\mathbf{P}} \)) and modern quantum supremacy arguments such as BosonSampling.

## Primary References

- Leslie G. Valiant, *A Theory of the Learnable*, Communications of the ACM, Vol. 27, No. 11, pp. 1134–1142 (1984). [BYU CS Mirror PDF](http://axon.cs.byu.edu/~dan/678/papers/Learning%20Theory/Valiant.pdf)
- Leslie G. Valiant, *The Complexity of Computing the Permanent*, Theoretical Computer Science, Vol. 8, No. 2, pp. 189–201 (1979). [ScienceDirect](https://doi.org/10.1016/0304-3975(79)90044-6)
- Leslie G. Valiant, *A Bridging Model for Parallel Computation*, Communications of the ACM, Vol. 33, No. 8, pp. 103–111 (1990). [ACM Digital Library](https://dl.acm.org/doi/10.1145/79173.79181)
- ACM A.M. Turing Award Profile: [Leslie G. Valiant (2010)](https://amturing.acm.org/award_winners/valiant_2612174.cfm)
