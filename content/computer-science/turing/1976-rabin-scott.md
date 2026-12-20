---
title: "Michael O. Rabin & Dana S. Scott (1976): Finite Automata and Nondeterminism"
linkTitle: "(1976) Rabin & Scott — Finite Automata & NFAs"
weight: 1976
date: 2026-12-20
description: "How Michael O. Rabin and Dana S. Scott formalized deterministic and nondeterministic finite automata, proved their equivalence via the powerset construction, and established the decision theory of regular languages."
domains:
  - "Computer Science"
tags:
  - "turing-award"
  - "automata-theory"
  - "formal-languages"
  - "nondeterminism"
  - "computability"
timeline:
  id: "turing-1976"
  timelines:
    - "turing"
  date: "1976"
  display_date: "1976"
  era: "Systems, Databases, Algorithms & Complexity (1976–1985)"
  milestone: "Rabin & Scott: Finite Automata & Nondeterminism"
  builds_on: []
---

## Executive Summary

In 1976, the ACM A.M. Turing Award was awarded jointly to **Michael O. Rabin** and **Dana S. Scott** for their joint 1959 paper *"Finite Automata and Their Decision Problems"*, which introduced **nondeterministic finite automata (NFAs)** and transformed automata theory into a rigorous mathematical discipline.

Before Rabin and Scott, finite-state machines were studied largely as concrete switching circuits or neural nerve nets. Rabin and Scott stripped away hardware details and defined a finite automaton abstractly as a mathematical tuple operating on strings over a finite alphabet. Their boldest conceptual leap was **nondeterminism**: allowing a machine to entertain multiple possible next states simultaneously and accept an input if *any* valid computation path reaches an accepting state. Remarkably, they proved that nondeterminism adds no expressive power to finite automata—every NFA can be simulated by a deterministic finite automaton (DFA) via the **powerset construction**—while dramatically simplifying proofs of closure properties and algorithmic constructions.

```mermaid
flowchart LR
    RE["Regular Expression / Grammar"] --> NFA["NFA: (Q, Σ, δ, q₀, F)"]
    NFA -->|"Powerset Construction (2^Q)"| DFA["DFA: (2^Q, Σ, δ_D, {q₀}, F_D)"]
    DFA -->|"Minimization (Myhill-Nerode)"| MinDFA["Minimal Canonical DFA"]
    DFA -->|"Decision Procedures"| Dec["Emptiness, Finiteness, Equivalence"]
```

## Original Paper (PDF)

Use the arrows, click the left/right edges of a page, or focus the viewer and press `←` / `→` to browse the original paper ([local PDF](/pdfs/turing_1976_rabin_scott.pdf), [canonical PDF](https://raw.githubusercontent.com/CMU-HoTT/scott/main/pdfs/1959-Rabin-Scott-finite-automata.pdf)):

{{< pdf-slides src="/pdfs/turing_1976_rabin_scott.pdf" title="Finite Automata and Their Decision Problems (Rabin & Scott, 1959)" aspect="17/22" >}}

## Core Technical & Mathematical Contributions

### 1. Deterministic and Nondeterministic Finite Automata

Rabin and Scott formalized a **deterministic finite automaton (DFA)** as a 5-tuple \(M = (Q, \Sigma, \delta, q_0, F)\), where:

- \(Q\) is a finite set of states,
- \(\Sigma\) is a finite input alphabet,
- \(\delta : Q \times \Sigma \to Q\) is the transition function,
- \(q_0 \in Q\) is the initial state, and
- \(F \subseteq Q\) is the set of accepting (final) states.

They then generalized the model to a **nondeterministic finite automaton (NFA)** \(N = (Q, \Sigma, \delta_N, S_0, F)\) by permitting a set of start states \(S_0 \subseteq Q\) and a transition function returning *subsets* of states:

$$\delta_N : Q \times \Sigma \to \mathcal{P}(Q)$$

Extending \(\delta_N\) inductively to strings \(w \in \Sigma^*\), an NFA accepts \(w\) if and only if at least one computation path ends in an accepting state:

$$L(N) = \left\{ w \in \Sigma^* \;\middle|\; \hat{\delta}_N(S_0, w) \cap F \neq \emptyset \right\}$$

### 2. The Powerset Construction (Rabin–Scott Theorem)

The paper's centerpiece theorem establishes that NFAs and DFAs recognize the exact same class of languages (the **regular languages**). Given an NFA \(N = (Q, \Sigma, \delta_N, S_0, F)\), one constructs an equivalent DFA \(D = (\mathcal{P}(Q), \Sigma, \delta_D, S_0, F_D)\) whose states are subsets \(R \subseteq Q\) of NFA states:

$$\delta_D(R, a) = \bigcup_{q \in R} \delta_N(q, a), \qquad F_D = \{ R \subseteq Q \mid R \cap F \neq \emptyset \}$$

By structural induction on the input string length, \(\hat{\delta}_D(S_0, w) = \hat{\delta}_N(S_0, w)\) for all \(w \in \Sigma^*\), proving \(L(D) = L(N)\). While the powerset construction incurs a worst-case exponential blowup of \(2^{|Q|}\) states—which is tight for families of languages such as strings whose \(n\)-th symbol from the end is `1`—NFAs provide an exponentially more succinct representation for regular-expression matching and closure proofs.

### 3. Closure Properties and Decision Problems

Using both deterministic and nondeterministic representations, Rabin and Scott systematically resolved the core decision problems for finite automata:

| Property / Problem | Mechanism | Decidability |
| :--- | :--- | :--- |
| **Boolean Closure** | Product automaton (intersection) and state complementation on DFAs | Closed |
| **Concatenation & Kleene Star** | Nondeterministic branching between sub-automata | Closed |
| **Emptiness (\(L(M) = \emptyset\))** | Graph reachability from \(q_0\) to \(F\) (length \(< \lvert Q \rvert\)) | Decidable |
| **Finiteness (\(\lvert L(M) \rvert < \infty\))** | Pumping argument: cycle on a path from \(q_0\) to \(F\) | Decidable |
| **Equivalence (\(L(M_1) = L(M_2)\))** | Test emptiness of symmetric difference \((L(M_1) \triangle L(M_2))\) | Decidable |

### 4. Two-Way Finite Automata and Multi-Tape Models

Rabin and Scott also introduced **two-way finite automata (2DFAs)**, which can move their read head both left and right across the input tape. Using crossing-sequence arguments (independently refined by Shepherdson), they proved that two-way read-only finite automata still recognize only regular languages. In contrast, when they extended the model to **two-tape automata** (reading two independent tapes), the intersection emptiness problem became **undecidable**, sharply delineating the boundary between decidable finite-state reasoning and Turing-complete undecidability.

## Lasting Impact

- **Nondeterminism across Complexity Theory:** The conceptual framework of nondeterministic computation introduced here directly inspired the definition of nondeterministic Turing machines and the complexity class \(\mathbf{NP}\) (central to Stephen Cook's 1971 theorem and Richard Karp's 1972 reductions).
- **Compilers and Text Processing:** Lexical analyzers (`lex`, `flex`), regular-expression engines (such as Ken Thompson's NFA simulation in UNIX `grep`), and network packet-inspection hardware rely directly on NFA construction and subset determinization.
- **Formal Verification and Model Checking:** Finite-state automata over infinite words (Büchi and Rabin automata) form the mathematical backbone of temporal-logic model checking and hardware verification.
- **Broader Contributions of the Laureates:** Beyond this paper, Michael Rabin pioneered randomized algorithms (Miller–Rabin primality testing, Rabin–Karp string matching) and public-key cryptography (Rabin cryptosystem), while Dana Scott co-founded denotational semantics and domain theory for programming languages.

## Primary References

- M. O. Rabin and D. Scott, ["Finite Automata and Their Decision Problems,"](https://doi.org/10.1147/rd.32.0114) *IBM Journal of Research and Development*, vol. 3, no. 2, pp. 114–125, April 1959.
- M. O. Rabin, ["Complexity of Computations" (1976 Turing Award Lecture),](https://dl.acm.org/doi/10.1145/359810.359816) *Communications of the ACM*, vol. 20, no. 9, pp. 625–633, September 1977.
- D. S. Scott, ["Logic and Programming Languages" (1976 Turing Award Lecture),](https://dl.acm.org/doi/10.1145/359810.359826) *Communications of the ACM*, vol. 20, no. 9, pp. 634–641, September 1977.
