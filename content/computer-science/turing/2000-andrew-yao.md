---
title: "2000 Turing Award: Andrew Chi-Chih Yao — Computational Complexity, Cryptography & Communication"
linkTitle: "(2000) Andrew Yao — Complexity & Cryptography"
weight: 2000
date: 2026-12-20
description: "Andrew Chi-Chih Yao received the 2000 ACM A.M. Turing Award for fundamental contributions to the theory of computation, including complexity-based pseudorandom number generation, cryptography, and communication complexity."
domains:
  - "Computer Science"
tags:
  - "turing-award"
  - "complexity-theory"
  - "cryptography"
  - "communication-complexity"
  - "secure-computation"
timeline:
  id: "turing-2000"
  timelines:
    - "turing"
  date: "2000"
  display_date: "2000"
  era: "Cryptography, Internet, Concurrency & Modern Software (1996–2005)"
  milestone: "Andrew Yao: Complexity-Based Cryptography & MPC"
  builds_on:
    - "turing-1976"
    - "turing-1982"
    - "turing-1985"
    - "turing-1995"
---

## Executive Summary

**Andrew Chi-Chih Yao** received the 2000 ACM A.M. Turing Award *"in recognition of his fundamental contributions to the theory of computation, including the complexity-based theory of pseudorandom number generation, cryptography, and communication complexity."* Few theorists in computer science have simultaneously founded multiple entire subfields; Yao's work transformed how computer scientists prove lower bounds on randomized algorithms, define cryptographic security, and compute collaboratively on private data.

In 1977, Yao proved **Yao's Minimax Principle**, turning von Neumann's game-theoretic minimax theorem into the primary weapon for proving lower bounds on randomized algorithms. In 1979, he founded **communication complexity**, measuring the minimum number of bits two parties must exchange to evaluate a distributed function. Then, in two astonishing papers at FOCS 1982—[*Theory and Applications of Trapdoor Functions*](https://doi.org/10.1109/SFCS.1982.45) and [*Protocols for Secure Computations*](https://doi.org/10.1109/SFCS.1982.38)—he unified **pseudorandomness** with computational hardness and invented **Secure Multi-Party Computation (MPC)** via the Millionaires' Problem and **Yao's Garbled Circuits**.

## Conceptual Architecture

```mermaid
flowchart TD
    Yao["Andrew Yao's Foundational Frameworks"] --> Minimax["Yao's Minimax Principle (1977): Randomized Lower Bounds"]
    Yao --> Comm["Communication Complexity (1979): Distributed Bit Cost"]
    Yao --> PRG["Computational Pseudorandomness (1982): Next-Bit Test"]
    Yao --> MPC["Secure Computation & Garbled Circuits (1982 / 1986)"]
    PRG --> Derand["Derandomization & Cryptographic PRGs"]
    MPC --> Privacy["Privacy-Preserving Computing & Zero-Knowledge Protocols"]
```

## Core Technical & Mathematical Contributions

### Complexity-Based Pseudorandomness & the Next-Bit Test

Before 1982, pseudorandom number generators were evaluated by ad-hoc statistical tests (such as chi-squared tests). In *Theory and Applications of Trapdoor Functions* (FOCS 1982), building on Manuel Blum and Silvio Micali's work, Yao introduced **computational indistinguishability**: a distribution \(D_n\) over \(\{0,1\}^{\ell(n)}\) is pseudorandom if no polynomial-time distinguisher \(A\) can tell it apart from the uniform distribution \(U_{\ell(n)}\) with non-negligible advantage:

$$
\left| \Pr[A(D_n) = 1] - \Pr[A(U_{\ell(n)}) = 1] \right| \le \text{negl}(n)
$$

Yao proved a landmark equivalence (**Yao's Next-Bit Test**): a generator \(G: \{0,1\}^n \to \{0,1\}^{\ell(n)}\) passes *all* polynomial-time statistical tests if and only if no polynomial-time algorithm can predict the next bit \(G(x)_{i+1}\) from the prefix \(G(x)_1 \dots G(x)_i\) with probability significantly better than \(1/2\). He further showed that the existence of any one-way permutation implies strong pseudorandom generators, establishing the **hardness-versus-randomness** paradigm that links \(\mathsf{BPP}\) derandomization to circuit lower bounds.

### Secure Multi-Party Computation & Garbled Circuits

In *Protocols for Secure Computations* (FOCS 1982), Yao posed the famous **Millionaires' Problem**: Alice has wealth \(x\) and Bob has wealth \(y\); how can they determine whether \(x > y\) without revealing any other information about \(x\) or \(y\)? Yao generalized this to computing *any* polynomial-time function \(f(x, y)\) privately without a trusted third party.

In 1986 (*How to Generate and Exchange Secrets*), Yao introduced **Garbled Circuits**:

1. Represent \(f(x, y)\) as a Boolean circuit.
2. Alice (the garbler) assigns two random cryptographic keys \((k_w^0, k_w^1)\) to each wire \(w\) corresponding to bits \(0\) and \(1\), and encrypts each gate's truth table so that knowing one key per input wire decrypts *only* the matching output wire key.
3. Alice sends the garbled circuit and her input wire keys to Bob.
4. Using **Oblivious Transfer (OT)**, Bob obtains the wire keys for his private input \(y\) without Alice learning \(y\) and without Bob learning the complementary keys.
5. Bob evaluates the circuit gate-by-gate to obtain \(f(x, y)\) while learning nothing about intermediate wire values or Alice's input \(x\).

### Communication Complexity

In *Some Complexity Questions Related to Distributive Computing* (STOC 1979), Yao formalized **two-party communication complexity**: Alice holds \(x \in X\), Bob holds \(y \in Y\), and they exchange bits according to a protocol \(\Pi\) to compute \(f(x, y)\). The deterministic communication complexity \(D(f)\) is the worst-case number of bits exchanged by the optimal protocol. Using **fooling sets** and **matrix rank** of the communication matrix \(M_f[x,y] = f(x,y)\), Yao showed that \(D(f) \ge \log_2 \operatorname{rank}(M_f)\). Communication complexity later became an indispensable lower-bound engine for VLSI chip area-time tradeoffs, streaming algorithms, data structures, and proof complexity.

### Yao's Minimax Principle

In *Probabilistic Computations: Toward a Unified Measure of Complexity* (FOCS 1977), Yao proved that the worst-case expected cost of the best randomized algorithm \(R\) on any input \(x\) equals the best deterministic algorithm \(A\)'s expected cost under the hardest input distribution \(\mu\):

$$
\min_{R} \max_{x} \mathbb{E}[c(R, x)] = \max_{\mu} \min_{A} \mathbb{E}_{x \sim \mu}[c(A, x)]
$$

Consequently, to prove a lower bound on *all* randomized algorithms for a problem, a theorist need only construct a single hard input distribution \(\mu\) and bound the average-case cost of deterministic algorithms on \(\mu\).

## Lasting Impact

Yao's theoretical frameworks underpin both modern theoretical computer science and practical privacy engineering:

- **Modern Cryptography:** Computational indistinguishability, the hybrid argument (also pioneered by Yao), and the Next-Bit Test are the bedrock of provable security in symmetric encryption, stream ciphers, and pseudorandom functions.
- **Privacy-Preserving Computation:** Garbled circuits and MPC have transitioned from theory to production systems for private set intersection, confidential auctions, federated analytics, and threshold cryptographic key custody.
- **Lower Bounds & Quantum Complexity:** Yao's minimax principle and communication complexity remain core tools in streaming, sketching, and quantum query/communication complexity (where Yao himself introduced the quantum circuit model in 1993).

## Primary References

- Andrew C. Yao, [*Theory and Applications of Trapdoor Functions*](https://doi.org/10.1109/SFCS.1982.45), *Proceedings of the 23rd Annual Symposium on Foundations of Computer Science (FOCS)*, IEEE, pp. 80–91, 1982.
- Andrew C. Yao, [*Protocols for Secure Computations*](https://doi.org/10.1109/SFCS.1982.38), *Proceedings of the 23rd Annual Symposium on Foundations of Computer Science (FOCS)*, IEEE, pp. 160–164, 1982.
- Andrew C. Yao, [*Some Complexity Questions Related to Distributive Computing*](https://doi.org/10.1145/800135.804414), *Proceedings of the 11th Annual ACM Symposium on Theory of Computing (STOC)*, pp. 209–213, 1979.
- Andrew C. Yao, [*Probabilistic Computations: Toward a Unified Measure of Complexity*](https://doi.org/10.1109/SFCS.1977.24), *Proceedings of the 18th Annual Symposium on Foundations of Computer Science (FOCS)*, IEEE, pp. 222–227, 1977.
- ACM A.M. Turing Award Profile: [Andrew Chi-Chih Yao (2000)](https://amturing.acm.org/award_winners/yao_1611524.cfm).
