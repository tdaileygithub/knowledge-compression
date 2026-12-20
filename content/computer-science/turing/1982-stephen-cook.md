---
title: "Stephen A. Cook (1982): NP-Completeness and the Cook–Levin Theorem"
linkTitle: "(1982) Stephen Cook — NP-Completeness"
weight: 1982
date: 2026-12-20
description: "How Stephen A. Cook founded the theory of NP-completeness, proved Boolean Satisfiability (SAT) is NP-complete, and formulated the P vs. NP problem."
domains:
  - "Computer Science"
tags:
  - "turing-award"
  - "complexity-theory"
  - "np-completeness"
  - "satisfiability"
  - "theoretical-cs"
timeline:
  id: "turing-1982"
  timelines:
    - "turing"
  date: "1982"
  display_date: "1982"
  era: "Systems, Databases, Algorithms & Complexity (1976–1985)"
  milestone: "Stephen A. Cook: Cook–Levin Theorem & NP-Completeness"
  builds_on:
    - "turing-1974"
    - "turing-1976"
---

## Executive Summary

**Stephen A. Cook** received the 1982 ACM A.M. Turing Award for advancing our understanding of the complexity of computation in a significant and profound way. His 1971 STOC paper *"The Complexity of Theorem-Proving Procedures"* laid the mathematical foundation for the theory of **NP-completeness**—one of the most consequential discoveries in twentieth-century mathematics and computer science.

Before 1971, algorithm designers encountered numerous combinatorial problems (such as graph coloring, traveling salesman, and theorem proving) that resisted efficient algorithms, yet nobody knew how to relate their difficulty to one another. Cook formalized polynomial-time reducibility and proved that **Boolean Satisfiability (`SAT`)**—and equivalently tautology checking in propositional logic—is a "universal" problem for the class \(\mathbf{NP}\) of nondeterministic polynomial-time problems. Independently discovered in the Soviet Union by Leonid Levin (1973), the **Cook–Levin Theorem** established that if a polynomial-time algorithm exists for `SAT`, then *every* problem in \(\mathbf{NP}\) has a polynomial-time algorithm (\(\mathbf{P} = \mathbf{NP}\)).

```mermaid
flowchart LR
    NTM["Any Problem L ∈ NP (Nondeterministic TM M, Poly-Time p(n))"] --> Tab["Computation Tableau (p(n) × p(n) Grid of Configurations)"]
    Tab --> CNF["Polynomial-Size Boolean Formula Φ(M, x) in 3-CNF"]
    CNF --> SAT["SAT / 3-SAT (Satisfiable ⇔ M Accepts x)"]
    SAT --> Red["Polynomial-Time Reductions to Thousands of NP-Complete Problems"]
```

## Original Paper (PDF)

Use the arrows, click the left/right edges of a page, or focus the viewer and press `←` / `→` to browse the original paper ([local PDF](/pdfs/turing_1982_stephen_cook.pdf), [canonical PDF](https://www.cs.toronto.edu/~sacook/homepage/1971.pdf)):

{{< pdf-slides src="/pdfs/turing_1982_stephen_cook.pdf" title="The Complexity of Theorem-Proving Procedures (Stephen A. Cook, 1971)" aspect="17/22" >}}

## Core Technical & Mathematical Contributions

### 1. Polynomial-Time Reducibility and the Classes \(\mathbf{P}\) and \(\mathbf{NP}\)

Cook studied decision problems (languages \(L \subseteq \Sigma^*\)) solvable by deterministic and nondeterministic Turing machines bounded by a polynomial \(p(n)\) in input length \(n = |x|\):

- **\(\mathbf{P}\):** Languages decidable in deterministic polynomial time.
- **\(\mathbf{NP}\):** Languages decidable in nondeterministic polynomial time—equivalently, languages whose "yes" instances admit a polynomial-length certificate \(y\) verifiable in deterministic polynomial time.

A language \(A\) is **polynomial-time reducible** to \(B\) (Cook used polynomial-time Turing reductions \(A \le_T^P B\); Karp later popularized many-one reductions \(A \le_m^P B\)) if an oracle for \(B\) enables deciding \(A\) in polynomial time. A language \(B\) is **\(\mathbf{NP}\)-complete** if:

$$B \in \mathbf{NP} \quad \text{and} \quad \forall A \in \mathbf{NP},\; A \le_P B$$

### 2. The Cook–Levin Theorem (`SAT` is \(\mathbf{NP}\)-Complete)

Cook's centerpiece theorem proves that every language \(L \in \mathbf{NP}\) reduces in polynomial time to **Satisfiability** (`SAT`)—and in fact to **3-SAT** (conjunctive normal form with at most 3 literals per clause).

**Proof Sketch (The Computation Tableau):**
Let \(M\) be a nondeterministic Turing machine deciding \(L\) in time \(T(n) = p(n)\). For any input \(x\) of length \(n\), an accepting computation of \(M\) on \(x\) can be written as a \((T(n)+1) \times (T(n)+1)\) **tableau**, where row \(t\) encodes the tape contents, head position, and machine state at step \(t\). Cook introduced Boolean variables representing:

- \(P_{s,t}^i\): at time \(t\), tape cell \(s\) contains symbol \(\sigma_i\),
- \(Q_t^k\): at time \(t\), machine \(M\) is in state \(q_k\), and
- \(S_{s,t}\): at time \(t\), the read/write head scans cell \(s\).

He then constructed a polynomial-size CNF formula \(\Phi_{M,x}\) as the conjunction of four groups of local constraints:

$$\Phi_{M,x} = \Phi_{\text{cell}} \land \Phi_{\text{start}} \land \Phi_{\text{move}} \land \Phi_{\text{accept}}$$

1. **\(\Phi_{\text{cell}}\):** At each time step, every tape cell holds exactly one symbol, the machine is in exactly one state, and the head is at exactly one position.
2. **\(\Phi_{\text{start}}\):** Row \(0\) encodes the initial configuration with input \(x\).
3. **\(\Phi_{\text{move}}\):** Each \(2 \times 3\) window between rows \(t\) and \(t+1\) is consistent with the transition relation \(\delta\) of \(M\) (local consistency!).
4. **\(\Phi_{\text{accept}}\):** The final row contains an accepting state \(q_{\text{accept}}\).

Because the tableau has \(O(p(n)^2)\) cells and each constraint involves only a constant number of variables, \(\Phi_{M,x}\) has polynomial size \(O(p(n)^2)\) (or \(O(p(n) \log p(n))\) via oblivious TMs) and is satisfiable **if and only if** \(M\) accepts \(x\).

### 3. The \(\mathbf{P}\) vs. \(\mathbf{NP}\) Question

Cook's paper immediately crystallized the central open problem of theoretical computer science (later named one of the seven Clay Mathematics Institute **Millennium Prize Problems**):

$$\mathbf{P} \stackrel{?}{=} \mathbf{NP}$$

Moreover, Cook already included in his 1971 paper reductions from `SAT` to `3-SAT`, `Subgraph Isomorphism`, and `Clique`, demonstrating the general methodology that Richard Karp expanded to 21 classic problems the very next year.

## Lasting Impact

- **Complexity Classification:** NP-completeness gave every working computer scientist a practical diagnostic tool: when a problem resists polynomial-time algorithms, proving it NP-hard immediately redirects effort toward **approximation algorithms**, **fixed-parameter tractability**, **heuristics**, or **SAT/ILP solvers**.
- **Modern SAT Solvers:** Ironically, because `SAT` is universal for \(\mathbf{NP}\), decades of engineering into conflict-driven clause learning (CDCL) SAT solvers have turned Cook's reduction in reverse—allowing hardware verification, package managers, and formal proof systems to solve massive industrial problems by compiling them *into* `SAT`.
- **Proof Complexity & Cryptography:** Cook's later work founded **proof complexity** (relating propositional proof lengths to \(\mathbf{NP} \neq \mathbf{coNP}\)), and modern public-key cryptography rests on the assumption that \(\mathbf{P} \neq \mathbf{NP}\) (and stronger average-case hardness assumptions).

## Primary References

- S. A. Cook, ["The Complexity of Theorem-Proving Procedures,"](https://doi.org/10.1145/800157.805047) *Proceedings of the 3rd Annual ACM Symposium on Theory of Computing (STOC '71)*, pp. 151–158, May 1971.
- S. A. Cook, ["An Overview of Computational Complexity" (1982 Turing Award Lecture),](https://dl.acm.org/doi/10.1145/358141.358144) *Communications of the ACM*, vol. 26, no. 6, pp. 400–408, June 1983.
- L. A. Levin, "Universal Sequential Search Problems," *Problems of Information Transmission*, vol. 9, no. 3, pp. 265–266, 1973.
