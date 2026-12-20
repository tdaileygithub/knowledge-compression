---
title: "Juris Hartmanis & Richard E. Stearns (1993): Computational Complexity Theory"
linkTitle: "(1993) Hartmanis & Stearns — Complexity Theory"
weight: 1993
date: 2026-12-20
description: "Deep dive into the 1993 ACM Turing Award laureates Juris Hartmanis and Richard E. Stearns for establishing the foundations of computational complexity theory and the Time Hierarchy Theorem."
domains:
  - "Computer Science"
tags:
  - "turing-award"
  - "complexity-theory"
  - "theoretical-cs"
  - "turing-machines"
  - "hierarchy-theorems"
timeline:
  id: "turing-1993"
  timelines:
    - "turing"
  date: "1993"
  display_date: "1993"
  era: "Logic, Architecture, Verification & AI (1986–1995)"
  milestone: "Juris Hartmanis & Richard E. Stearns: Computational Complexity Theory"
  builds_on:
    - "turing-1976"
---

Juris Hartmanis and Richard E. Stearns received the **1993 ACM A.M. Turing Award** *"in recognition of their seminal paper which established the foundations for the field of computational complexity theory."* In that landmark 1965 paper, [*On the Computational Complexity of Algorithms*](https://www.ams.org/journals/tran/1965-117-00/S0002-9947-1965-0170805-7/) (*Transactions of the American Mathematical Society*, Vol. 117, pp. 285–306), written while both were researchers at the General Electric Research Laboratory, they shifted theoretical computer science from asking *"What is computable in principle?"* to asking *"How much time and space does a computation intrinsically require?"*

## Executive Summary

Prior to 1965, recursion theory—built by Alan Turing, Alonzo Church, and Kurt Gödel—classified problems into a binary divide: **decidable** versus **undecidable**. Yet in practice, a decidable problem that takes \( 2^n \) steps is just as intractable on real inputs as an undecidable one.

Hartmanis and Stearns coined the term **"computational complexity"** and introduced a quantitative framework for classifying computable problems by the asymptotic growth rate of the resources (steps or tape cells) needed by a multitape Turing machine as a function of input length \( n \). Their 1965 paper proved three foundational results that launched modern complexity theory:

1. **The Linear Speedup Theorem:** Any Turing machine running in time \( T(n) \) can be accelerated by an arbitrary constant factor \( c > 0 \) (down to \( c \cdot T(n) + n + 2 \)) by enlarging its tape alphabet—proving that asymptotic big-O notation, not constant factors, is the mathematically intrinsic unit of complexity.
2. **The Time Hierarchy Theorem:** Giving a Turing machine asymptotically more time strictly increases the set of problems it can solve—there is an infinite, finely graded ladder of harder and harder decidable problems.
3. **Simulation Bounds:** A single-tape Turing machine can simulate a \( k \)-tape machine running in time \( T(n) \) in at most \( O\big(T(n)^2\big) \) steps—establishing polynomial equivalence across machine models.

## Conceptual Overview

```mermaid
flowchart TD
    COMP["Computability Theory (Decidable vs. Undecidable)"] --> HS["Hartmanis & Stearns (1965): Quantitative Resource Bounds"]
    HS --> TIME["Time Complexity Classes: DTIME(T(n))"]
    HS --> SPACE["Space Complexity Classes: DSPACE(S(n)) (with P. Lewis)"]
    TIME --> SPEED["Linear Speedup Theorem: Constant Factors Don't Matter"]
    TIME --> HIER["Time Hierarchy Theorem: DTIME(f(n)) ⊊ DTIME(g(n))"]
    TIME --> SIM["Multitape-to-Single-Tape Simulation: O(T(n)^2)"]
    HIER --> LATER["Later Landmarks: P vs. NP (Cook-Karp), PSPACE, Interactive Proofs"]
```

## Core Technical & Mathematical Contributions

### 1. Time Complexity Classes and Time-Constructible Functions

Hartmanis and Stearns originally framed complexity in terms of computing the \( n \)-th binary digit of a real number \( \alpha \) within \( T(n) \) steps on a multitape Turing machine, defining the complexity class \( S_T \) (now denoted \( \mathrm{DTIME}(T(n)) \) for decision problems). To avoid pathological functions whose own computation dominates the budget, they introduced **real-time countable** (now **time-constructible**) functions \( T(n) \)—functions for which a Turing machine can mark off \( T(n) \) steps on input of length \( n \) in \( O(T(n)) \) time.

### 2. The Linear Speedup Theorem

For any language \( L \in \mathrm{DTIME}(T(n)) \) with \( \lim_{n \to \infty} \frac{T(n)}{n} = \infty \) and any constant \( \varepsilon > 0 \):

$$
\mathrm{DTIME}(T(n)) = \mathrm{DTIME}(\varepsilon \cdot T(n))
$$

The proof packs \( m \) adjacent tape symbols into a single mega-symbol over an alphabet of size \( |\Sigma|^m \), allowing the machine to simulate \( m \) steps of the original machine in a constant number of head sweeps. This theorem mathematically justified measuring algorithmic complexity up to constant factors (\( O(\cdot) \)).

### 3. The Time Hierarchy Theorem

Using **time-bounded diagonalization**, Hartmanis and Stearns proved that strictly more time strictly enlarges the set of computable functions. In its refined form (incorporating the Hennie–Stearns 1966 \( O(T(n) \log T(n)) \) universal simulation), if \( f(n) \) and \( g(n) \) are time-constructible functions satisfying:

$$
\lim_{n \to \infty} \frac{f(n) \log f(n)}{g(n)} = 0
$$

then:

$$
\mathrm{DTIME}(f(n)) \subsetneq \mathrm{DTIME}(g(n))
$$

The diagonalizing machine \( D \) takes an encoded machine \( \langle M \rangle \) as input, simulates \( M(\langle M \rangle) \) for up to \( g(n) \) steps using a universal Turing machine (incurring only a logarithmic simulation overhead), and outputs the opposite answer if \( M \) halts in time. Thus \( L(D) \in \mathrm{DTIME}(g(n)) \setminus \mathrm{DTIME}(f(n)) \).

### 4. Space Complexity and the Space Hierarchy (1965)

Later the same year, joined by Philip M. Lewis II, Hartmanis and Stearns published *Hierarchies of Memory Limited Computations* (IEEE FOCS 1965), defining **space complexity classes** \( \mathrm{DSPACE}(S(n)) \), proving the **Space Hierarchy Theorem**, and demonstrating that even sublinear \( O(\log \log n) \) space is the sharp threshold for recognizing non-regular languages.

### 5. Structural Complexity and the Berman–Hartmanis Conjecture

In subsequent decades, Hartmanis pioneered **structural complexity theory**, formulating with Leonard Berman (1977) the famous **Berman–Hartmanis Isomorphism Conjecture**: all NP-complete languages are polynomial-time isomorphic to one another (meaning they are all merely polynomial-time re-encodings of SAT).

## Lasting Impact

Hartmanis and Stearns's 1965 paper gave computer science its central theoretical vocabulary:

- **The Complexity Zoo:** Every major complexity class—\( \mathrm{P} \), \( \mathrm{NP} \), \( \mathrm{PSPACE} \), \( \mathrm{EXPTIME} \), \( \mathrm{BPP} \), \( \mathrm{BQP} \)—and the Millennium Prize problem \( \mathrm{P} \stackrel{?}{=} \mathrm{NP} \) live directly inside the resource-bounded framework created by Hartmanis and Stearns.
- **Cryptography & Hardness:** Modern cryptography relies on the existence of problems inside \( \mathrm{NP} \) that lie outside polynomial-time classes, a distinction meaningless without quantitative complexity.
- **Algorithm Analysis:** The Linear Speedup Theorem and model-simulation bounds established asymptotic analysis as the universal language for comparing algorithms independent of hardware clock speed.

## Primary References

- J. Hartmanis & R. E. Stearns, [*On the Computational Complexity of Algorithms*](https://www.ams.org/journals/tran/1965-117-00/S0002-9947-1965-0170805-7/), *Transactions of the American Mathematical Society*, Vol. 117, pp. 285–306, May 1965 ([AMS direct PDF](https://www.ams.org/journals/tran/1965-117-00/S0002-9947-1965-0170805-7/S0002-9947-1965-0170805-7.pdf)).
- R. E. Stearns, J. Hartmanis, & P. M. Lewis II, [*Hierarchies of Memory Limited Computations*](https://doi.org/10.1109/FOCS.1965.11), *IEEE Conference Record on Switching Circuit Theory and Logical Design (FOCS)*, pp. 179–190, 1965.
- F. C. Hennie & R. E. Stearns, [*Two-Tape Simulation of Multitape Turing Machines*](https://dl.acm.org/doi/10.1145/321356.321362), *Journal of the ACM*, Vol. 13, No. 4, pp. 533–546, 1966.
- J. Hartmanis, [*On Computational Complexity and the Nature of Computer Science*](https://dl.acm.org/doi/10.1145/194313.214781) (1993 Turing Award Lecture), *Communications of the ACM*, Vol. 37, No. 10, pp. 37–43, October 1994.
- R. E. Stearns, [*It's Time to Reconsider Time*](https://dl.acm.org/doi/10.1145/198366.198368) (1993 Turing Award Lecture), *Communications of the ACM*, Vol. 37, No. 11, pp. 95–99, November 1994.
