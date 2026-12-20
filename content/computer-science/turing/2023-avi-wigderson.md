---
title: "2023 ACM A.M. Turing Award: Avi Wigderson — Randomness, Derandomization & Theory of Computation"
linkTitle: "(2023) Avi Wigderson — Randomness & Complexity"
weight: 2023
date: 2026-12-20
description: "How Avi Wigderson reshaped our understanding of the role of randomness in computation, hardness-versus-randomness derandomization, expander graphs, and zero-knowledge proofs."
domains: ["Computer Science"]
tags: ["turing-award", "complexity-theory", "randomness", "cryptography", "algorithms"]
timeline:
  id: "turing-2023"
  timelines: ["turing"]
  date: "2023"
  display_date: "2023"
  era: "Deep Learning, Quantum, Hardware & Modern Computing (2016–2025)"
  milestone: "Avi Wigderson: Randomness, Derandomization & Complexity"
  builds_on: ["turing-1976", "turing-1982", "turing-1985", "turing-2000", "turing-2012"]
---

## Executive Summary

Since the 1970s, randomized algorithms—algorithms that flip coins during execution—have often appeared dramatically faster and simpler than deterministic ones, raising one of the deepest questions in computer science: **is true randomness fundamentally necessary for efficient computation, or can every randomized algorithm be made deterministic without significant slowdown (\(\mathsf{P} = \mathsf{BPP}\))?**

**Avi Wigderson** (Institute for Advanced Study, Princeton) transformed our understanding of this question—and nearly every major subfield of theoretical computer science—by revealing a profound duality: **computational hardness is a resource that can be converted directly into pseudorandomness**.

Together with Noam Nisan (1988/1994) and Russell Impagliazzo (1997), Wigderson proved that if there exists *any* problem in exponential time (\(\mathsf{E}\)) that requires exponential-size Boolean circuits, then **every** probabilistic polynomial-time algorithm can be completely derandomized (\(\mathsf{P} = \mathsf{BPP}\)). Rather than being an obstacle, computational intractability becomes the engine of deterministic efficiency.

Wigderson's extraordinary breadth spans the entire landscape of complexity theory and mathematics:

- **Zero-Knowledge Proofs:** With Oded Goldreich and Silvio Micali (1986), proved that **every statement in \(\mathsf{NP}\) has a zero-knowledge proof** (assuming one-way functions), turning zero-knowledge from a number-theoretic curiosity into a universal cryptographic primitive.
- **Expander Graphs & Space Complexity:** With Omer Reingold and Salil Vadhan (2000), invented the **zig-zag graph product**, yielding explicit constant-degree expanders and laying the key tool for proving \(\mathsf{SL} = \mathsf{L}\) (undirected graph connectivity in deterministic log-space).
- **Multi-Prover Interactive Proofs, Circuit Lower Bounds & Proof Complexity:** Pioneered foundational results in \(\mathsf{MIP}\), \(\mathsf{PCP}\), monotone circuit lower bounds, and algebraic complexity.

For foundational contributions to the theory of computation, including reshaping our understanding of the role of randomness in computation, and for decades of intellectual leadership in theoretical computer science, Wigderson received the **2023 ACM A.M. Turing Award** (making him the first person to win both the Abel Prize and the Turing Award).

## Conceptual Architecture

```mermaid
flowchart LR
    H["Hard Boolean Function f ∈ E (Exponential Circuit Lower Bound)"] --> NW["Nisan–Wigderson Pseudorandom Generator G: {0,1}^ℓ → {0,1}^m"]
    NW -->|"Short Seed ℓ = O(log n)"| ENUM["Enumerate All 2^ℓ = poly(n) Seeds Deterministically"]
    ENUM --> SIM["Simulate Randomized Algorithm A(x, G(s)) & Take Majority"]
    SIM --> DERAND["Deterministic Poly-Time Simulation: P = BPP"]
    EXP["Zig-Zag Expander Graphs"] -.->|"Randomness Extraction & Error Reduction"| NW
```

## Original Paper (PDF)

Use the arrows, click the left/right edges of a page, or focus the viewer and press `←` / `→` to browse the original paper ([local PDF](/pdfs/turing_2023_avi_wigderson.pdf), [canonical PDF](https://arxiv.org/pdf/1710.09780.pdf)):

{{< pdf-slides src="/pdfs/turing_2023_avi_wigderson.pdf" title="Interactions of Computational Complexity Theory and Mathematics (Avi Wigderson, 2017)" aspect="17/22" >}}

## Core Technical & Mathematical Contributions

### 1. Hardness vs. Randomness and the Nisan–Wigderson PRG

A probabilistic polynomial-time algorithm \(A(x, r)\) uses \(m = \operatorname{poly}(n)\) truly random bits \(r \in \{0, 1\}^m\) to decide \(x \in L\) with error \(\le 1/3\) (the class \(\mathsf{BPP}\)). To derandomize \(A\), it suffices to construct a **pseudorandom generator (PRG)** \(G : \{0, 1\}^\ell \to \{0, 1\}^m\) with logarithmic seed length \(\ell = O(\log m)\) that fools all circuits \(C\) of size \(m\):

$$
\left|\, \Pr_{s \sim U_\ell}[C(G(s)) = 1] - \Pr_{r \sim U_m}[C(r) = 1] \,\right| \le \frac{1}{6}
$$

Because \(2^\ell = \operatorname{poly}(n)\), a deterministic algorithm can simply iterate over all \(2^\ell\) seeds \(s\) and take the majority vote of \(A(x, G(s))\).

Nisan and Wigderson (1988/1994) constructed \(G\) from any average-case hard Boolean function \(f : \{0, 1\}^k \to \{0, 1\}\) using a **combinatorial design**—a family of \(m\) subsets \(S_1, \dots, S_m \subset [\ell]\) each of size \(k\) with pairwise intersections \(|S_i \cap S_j| \le \log m\):

$$
G_f(s) = \bigl(f(s|_{S_1}),\; f(s|_{S_2}),\; \dots,\; f(s|_{S_m})\bigr)
$$

Impagliazzo and Wigderson (1997) then proved worst-case-to-average-case hardness amplification, establishing the landmark theorem:

$$
\exists\, f \in \mathsf{E} \text{ requiring circuits of size } 2^{\Omega(n)} \quad \Longrightarrow \quad \mathsf{P} = \mathsf{BPP}
$$

### 2. Zero-Knowledge Proofs for All of \(\mathsf{NP}\)

In 1986, Goldreich, Micali, and Wigderson proved that if one-way functions exist, **every language in \(\mathsf{NP}\) admits a computational zero-knowledge interactive proof**. By reducing any \(\mathsf{NP}\) statement to **Graph 3-Colorability**, the prover commits to a random permutation of a valid 3-coloring and reveals only the two colors of a single verifier-chosen edge \((u, v)\). Repeating this protocol \(O(|E|)\) times convinces the verifier with overwhelming probability while leaking zero information beyond the existence of a valid coloring.

### 3. The Zig-Zag Product and Expander Graphs

**Expander graphs** are sparse yet highly connected graphs whose normalized adjacency matrix \(A\) has a large spectral gap \(1 - \lambda_2(A)\), meaning random walks mix rapidly in \(O(\log n)\) steps. Earlier explicit constructions relied on deep algebraic number theory (Ramanujan graphs).

Reingold, Vadhan, and Wigderson (2000) introduced a purely combinatorial **zig-zag product** \(G \mathbin{\text{\textcircled{z}}} H\) combining a large graph \(G\) of degree \(D\) with a small expander \(H\) on \(D\) vertices of degree \(d \ll D\):

- Each step in \(G \mathbin{\text{\textcircled{z}}} H\) takes a short step in \(H\), a deterministic step in \(G\), and another short step in \(H\).
- The resulting graph preserves expansion while reducing degree from \(D\) to \(d^2\).

Iterating graph squaring and the zig-zag product produces explicit constant-degree expanders directly and enabled Reingold's celebrated proof that undirected \(s\)-\(t\) connectivity lies in deterministic log-space (\(\mathsf{SL} = \mathsf{L}\)).

### 4. Unifying Mathematics and Computation

In his widely read open book *Mathematics and Computation* (2019), Wigderson articulated how computational complexity acts as a unifying lens across mathematics—connecting error-correcting codes, additive combinatorics, invariant theory, quantum information, and optimization.

## Lasting Impact

- **Modern Cryptography & Zero-Knowledge Systems:** The Goldreich–Micali–Wigderson theorem is the theoretical bedrock of modern zero-knowledge proofs (zk-SNARKs, zk-STARKs) and secure multi-party computation (MPC).
- **Derandomization & Pseudorandomness:** The hardness-vs.-randomness paradigm reshaped complexity theory, proving that randomness is likely a tool for algorithmic convenience rather than a fundamental computational barrier.
- **Coding Theory & Network Design:** Expander graphs and randomness extractors co-developed by Wigderson underpin modern LDPC error-correcting codes, hash functions, and fault-tolerant communication networks.

## Primary References

- Noam Nisan and Avi Wigderson, [*Hardness vs. Randomness*](https://doi.org/10.1016/S0022-0000(05)80043-1), *Journal of Computer and System Sciences*, Vol. 49, No. 2, pp. 149–167, October 1994 (originally FOCS 1988).
- Russell Impagliazzo and Avi Wigderson, [*P = BPP if E Requires Exponential Circuits: Derandomizing the XOR Lemma*](https://dl.acm.org/doi/10.1145/258533.258590), *STOC*, pp. 220–229, 1997.
- Oded Goldreich, Silvio Micali, and Avi Wigderson, [*Proofs that Yield Nothing But Their Validity or All Languages in NP Have Zero-Knowledge Proof Systems*](https://dl.acm.org/doi/10.1145/116825.116852), *Journal of the ACM*, Vol. 38, No. 3, pp. 690–728, 1991.
- Shlomo Hoory, Nathan Linial, and Avi Wigderson, [*Expander Graphs and Their Applications*](https://www.ams.org/journals/bull/2006-43-04/S0273-0979-06-01126-8/), *Bulletin of the American Mathematical Society*, Vol. 43, No. 4, pp. 439–561, 2006.
- Avi Wigderson, [*Mathematics and Computation: A Theory Revolutionizing Technology and Science*](https://www.math.ias.edu/~avi/book.html), Princeton University Press, 2019.
- ACM A.M. Turing Award Citation: [Avi Wigderson (2023)](https://amturing.acm.org/award_winners/wigderson_1529500.cfm).
