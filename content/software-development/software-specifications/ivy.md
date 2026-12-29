---
title: "Ivy: Decidable Verification, Interactive Generalization & Compositional Testing"
linkTitle: "(2016) Ivy — Decidable Protocol Verification"
weight: 2016
date: 2026-12-29
description: "Deep dive into Microsoft Research's Ivy framework for designing, verifying, testing, and extracting distributed protocols using decidable EPR logic, interactive counterexamples to induction, modular isolates, and compositional conformance testing."
domains:
  - "Software Development"
tags:
  - "software-specifications"
  - "formal-methods"
  - "ivy"
  - "smt"
  - "distributed-systems"
  - "verification"
timeline:
  id: "ivy-2016"
  timelines:
    - "software-specifications"
  date: "2016-06"
  display_date: "Jun 2016"
  era: "Industrial Adoption & Decidable SMT Verification (2015–Present)"
  milestone: "Ivy: Safety Verification by Interactive Generalization (PLDI 2016)"
  builds_on:
    - "floyd-hoare-1969"
    - "tla-plus-1999"
---

**Ivy** (often styled **IVy**) is a formal specification language and multi-modal verification tool developed at **Microsoft Research** by **Kenneth L. McMillan** in collaboration with **Oded Padon**, **Mooly Sagiv**, **Sharon Shoham**, **Aurojit Panda**, **Giuliano Losa**, **Lenore D. Zuck**, and colleagues ([Microsoft Research Project Ivy](https://www.microsoft.com/en-us/research/project/ivy/), [GitHub `microsoft/ivy`](https://github.com/microsoft/ivy), [active fork `kenmcmil/ivy`](https://github.com/kenmcmil/ivy)). Designed specifically for distributed protocols and networked systems, Ivy combines **decidable first-order logic**, **interactive invariant discovery**, **modular assume–guarantee reasoning**, **compositional conformance testing**, and **executable C++ code extraction**.

## Executive Summary

Automated program verifiers powered by SMT solvers such as **Z3** can prove properties of infinite-state systems, yet in practice they frequently suffer from **proof instability**: adding a single quantified axiom can send the solver into an unpredictable quantifier-instantiation loop, returning `unknown` or timing out without explaining why.

Ivy's core design philosophy is **predictability, transparency, and stability** ([PLDI 2016 PDF](https://www.cs.utexas.edu/~kenmcmil/papers/pldi16.pdf)):

1. **Stay inside decidable logic:** Ivy checks syntactically that every verification condition falls into a **decidable fragment** of first-order logic (primarily **EPR** / stratified first-order logic), guaranteeing that Z3 always terminates with either a proof or a **finite, concrete counterexample**.
2. **Keep the human in the loop visually:** When an inductive invariant fails, Ivy renders the **Counterexample to Induction (CTI)** graphically as a small finite relational structure, letting the engineer interactively generalize facts to strengthen the invariant.
3. **Reuse one formal model across four modes:** Beyond deductive verification, the same Ivy specification drives **bounded model checking**, **compositional specification-based testing** of real black-box network implementations (notably IETF QUIC), and **extraction to executable C++**.

## How to Read Ivy & EPR Concepts

| Term / Construct | Meaning |
| :--- | :--- |
| **EPR** (\(\exists^*\forall^*\)) | **Effectively Propositional** (Bernays–Schönfinkel–Ramsey) fragment of first-order logic; decidable with the finite-model property |
| **Stratified FOL** | Multi-sorted first-order logic whose function-symbol dependency graph has no cycles, preserving decidability |
| **Inductive Invariant** (\(I\)) | Predicate satisfying initiation (\(\text{Init} \implies I\)), consecution (\(I \land \text{Next} \implies I'\)), and safety (\(I \implies P\)) |
| **CTI** | **Counterexample to Induction**: a finite state \(s\) satisfying \(I\) that transitions to \(s'\) violating \(I\) |
| `isolate` | Modular verification unit bounding what state and assumptions Z3 sees, preserving decidability at scale |
| `before` / `after` | Action monitors encoding **assume–guarantee** preconditions (`require`) and postconditions (`ensure`) |
| `extract` | Compiler directive generating standalone executable C++ code from verified Ivy components |

## 1. Decidable Verification via EPR & Stratified First-Order Logic

In arbitrary first-order logic, validity is undecidable. Modern SMT solvers handle quantifiers using heuristic E-matching and MBQI (model-based quantifier instantiation), which can diverge when function symbols create unbounded ground terms (e.g., \(x, f(x), f(f(x)), \dots\)).

Ivy eliminates this fragility by enforcing **fragment checking** before calling Z3. A formula lies in the **Effectively Propositional (EPR)** fragment when, in prenex normal form, all existential quantifiers precede all universal quantifiers and no non-constant function symbols appear:

$$
\exists x_1 \dots \exists x_m \; \forall y_1 \dots \forall y_n \; \varphi(x_1, \dots, x_m, y_1, \dots, y_n)
$$

Because Herbrand's theorem bounds the number of ground terms to a finite set, satisfiability of EPR is **decidable** and enjoys the **finite-model property**: if a verification condition fails, a finite counterexample always exists. Ivy generalizes EPR to **stratified first-order logic** (allowing functions whose sort graph is acyclic) combined with decidable theories such as linear arithmetic inside isolated modules.

In ***Paxos Made EPR*** (OOPSLA 2017), Padon, Losa, Sagiv, and Shoham showed that even intricate consensus protocols—including Single-Decree Paxos, Multi-Paxos, Fast Paxos, and Vertical Paxos—can be encoded cleanly in EPR by representing quorums and total orders relationally (e.g., a binary relation `le(R1, R2)` over rounds and a `member(N, Q)` relation with a quorum-intersection axiom \(\forall Q_1, Q_2.\, \exists N.\, \text{member}(N, Q_1) \land \text{member}(N, Q_2)\)), enabling fully decidable safety proofs for **arbitrary numbers of nodes and ballots**.

## 2. Interactive Safety Verification by Generalization (PLDI 2016)

Unlike explicit-state model checkers (such as [TLA+'s TLC](/software-development/software-specifications/tla-plus/)), which verify finite instances (e.g., 3 nodes), Ivy proves **parameterized safety** for *all* network sizes by establishing an inductive invariant \(I\):

$$
\text{Init} \implies I, \qquad I \land \text{Next} \implies I', \qquad I \implies \text{Safety}
$$

Finding an inductive invariant is the hardest step in deductive verification because a safety property is rarely inductive on its own. Ivy's PLDI 2016 workflow turns invariant discovery into a tight visual loop:

1. Ivy queries Z3 for a **Counterexample to Induction (CTI)**—a small finite transition \(s \to s'\) where \(s \models I\) but \(s' \not\models I\).
2. Ivy displays the finite state \(s\) as an interactive graph of nodes, messages, and relations.
3. The user inspects why \(s\) is unreachable, highlights the relevant relational pattern, and generalizes it into a candidate universal conjunct (e.g., "no two nodes can hold a lock token simultaneously with an in-flight grant message").
4. Ivy immediately verifies whether the strengthened invariant is inductive—and if not, presents the next CTI—until all obligations discharge cleanly.

### Foundational Ivy Paper (PDF)

Use the arrows, click the left/right edges of a page, or focus the viewer and press `←` / `→` to browse the PLDI 2016 Ivy paper ([local PDF](/pdfs/ivy_2016_pldi.pdf), [canonical PDF](https://www.cs.utexas.edu/~kenmcmil/papers/pldi16.pdf)):

{{< pdf-slides src="/pdfs/ivy_2016_pldi.pdf" title="Ivy: Safety Verification by Interactive Generalization (Padon et al., PLDI 2016)" aspect="17/22" >}}

## 3. Modularity, Assume–Guarantee `isolate`s & Liveness (2018)

Large distributed implementations cannot stay inside pure EPR as a single monolithic formula: real systems mix consensus logic with integer sequence numbers, hash tables, timers, and unreliable UDP packets.

- **Modularity for Decidability (PLDI 2018):** Taube et al. introduced **`isolate`s**—assume–guarantee verification units that hide implementation internals behind abstract relational specifications. One isolate can use linear arithmetic to verify a network shim or key-value shard, while another isolate verifies consensus over an abstract uninterpreted sort. Each isolate's verification condition stays decidable even when the combined system would not be.
- **Liveness-to-Safety in First-Order Logic (POPL 2018):** Padon et al. extended Ivy from safety to **liveness** (progress) by dynamically reducing liveness properties of infinite-state protocols to first-order safety invariants over a saved-state ("dynamic abstraction") construction.

## 4. Multi-Modal Verification, QUIC Testing & Code Extraction (2019–2020)

In ***Ivy: A Multi-modal Verification Tool for Distributed Algorithms*** (CAV 2020), McMillan and Padon unified Ivy's architecture so that a single formal specification drives four complementary assurance techniques:

```mermaid
flowchart TD
    Spec["Ivy Formal Specification (Types, Relations, Actions, Monitors)"] --> Iso["Modular Isolate Decomposition (Assume–Guarantee)"]

    Iso --> M1["1. Deductive Verification (Z3 / Stratified EPR + CTIs)"]
    Iso --> M2["2. Bounded Model Checking (Finite Trace Search)"]
    Iso --> M3["3. Compositional Conformance Testing (Adversarial SMT Tester)"]
    Iso --> M4["4. Code Extraction (Verified C++ Executable)"]

    M3 --> QUIC["Real Implementations Under Test (e.g. IETF QUIC Stacks)"]
    M4 --> Prod["Standalone Distributed Protocol Binary"]
```

### Compositional Specification-Based Testing of QUIC (SIGCOMM 2019)

In [*Formal Specification and Testing of QUIC*](https://mcmil.net/pubs/SIGCOMM19.pdf) (SIGCOMM 2019), McMillan and Zuck demonstrated that Ivy specifications are valuable even when the implementation is **unverified third-party C/Rust/Go code**:

- They formalized the IETF **QUIC** transport protocol wire specification as assume–guarantee contracts in Ivy.
- By **inverting** the specification—treating the protocol's *assumptions* as constraints on what the tester is allowed to send, and the protocol's *guarantees* as assertions checked on every packet received from the implementation—Ivy automatically synthesized randomized, SMT-guided adversarial testers.
- Testing multiple production QUIC stacks uncovered severe specification violations, off-path denial-of-service vulnerabilities, and memory/information-leak bugs that traditional interoperability test suites had missed.

#### QUIC Specification & Testing Paper (PDF)

Use the arrows, click the left/right edges of a page, or focus the viewer and press `←` / `→` to browse the SIGCOMM 2019 QUIC paper ([local PDF](/pdfs/ivy_2019_quic_sigcomm.pdf), [author PDF](https://mcmil.net/pubs/SIGCOMM19.pdf)):

{{< pdf-slides src="/pdfs/ivy_2019_quic_sigcomm.pdf" title="Formal Specification and Testing of QUIC (McMillan & Zuck, SIGCOMM 2019)" aspect="17/22" >}}

### Executable Code Extraction

For systems written directly inside Ivy's executable subset, the `extract` command compiles verified isolates into **C++** code linked against minimal, trusted runtime shims (e.g., UDP sockets and timers), closing the specification-to-implementation gap.

## Worked Example: Modular Protocol Specification in Ivy

The snippet below illustrates Ivy's relational modeling, `before` assume–guarantee monitor, and inductive safety invariant for a simple distributed lock-transfer protocol:

```ivy
#lang ivy1.7

type node

relation holds_lock(N:node)
relation grant_msg(N:node)

after init {
    holds_lock(N) := false;
    grant_msg(N)  := false;
    # Initialize lock on one distinguished node via an axiom or initial step
}

action transfer(src:node, dst:node) = {
    require holds_lock(src);
    holds_lock(src) := false;
    grant_msg(dst)  := true;
}

action accept(n:node) = {
    require grant_msg(n);
    grant_msg(n)  := false;
    holds_lock(n) := true;
}

export transfer
export accept

# Safety property: mutual exclusion
invariant [mutex] holds_lock(N1) & holds_lock(N2) -> N1 = N2

# Supporting inductive invariants discovered via CTIs:
invariant [no_msg_with_lock] ~(holds_lock(N1) & grant_msg(N2))
invariant [unique_msg]       grant_msg(N1) & grant_msg(N2) -> N1 = N2
```

Notice that every formula above is quantifier-free (implicitly universally quantified over `N1, N2`) with no function symbols—placing the entire verification condition cleanly in **EPR**. Z3 proves mutual exclusion for *any* number of nodes in milliseconds.

## TLA+ vs. Ivy: Choosing the Right Specification Tool

| Dimension | TLA+ | Ivy |
| :--- | :--- | :--- |
| **Underlying Logic** | Untyped ZF set theory + Temporal Logic of Actions | Multi-sorted First-Order Logic restricted to decidable fragments (EPR / stratified FOL) |
| **Primary Verification Mode** | Explicit-state finite model checking (**TLC**), symbolic (**Apalache**), interactive proof (**TLAPS**) | Decidable **Z3** deductive verification with visual CTIs, bounded checking, compositional testing, C++ extraction |
| **Parameterized (Unbounded \(N\)) Proofs** | Requires TLAPS interactive proofs | Native workflow via inductive invariants in EPR |
| **Solver Predictability** | Explicit enumeration is deterministic (bounded by state explosion) | Syntactically enforced decidability prevents Z3 quantifier-instantiation loops |
| **Modularity** | Refinement mappings via stuttering invariance | Assume–guarantee `isolate`s with `before`/`after` monitors |
| **Implementation Assurance** | Design-level only (manual translation to code) | Black-box conformance testing (e.g., QUIC) **and** direct C++ code extraction |
| **Best Fit** | Rapidly exploring and debugging high-level distributed algorithms before coding | Proving unbounded protocol invariants, conformance-testing wire protocols, or extracting verified protocol code |

## References & Provenance

| Type | Source | Link |
| :--- | :--- | :--- |
| Project Hub | Microsoft Research — *Project Ivy* | [microsoft.com/en-us/research/project/ivy](https://www.microsoft.com/en-us/research/project/ivy/) |
| Source Code & Docs | Ivy Open-Source Repositories & Tutorials | [microsoft/ivy](https://github.com/microsoft/ivy) · [kenmcmil/ivy](https://github.com/kenmcmil/ivy) |
| Foundational Paper (PLDI 2016) | O. Padon, K. L. McMillan, A. Panda, M. Sagiv, S. Shoham, *Ivy: Safety Verification by Interactive Generalization* | [NYU PDF](https://www.cs.utexas.edu/~kenmcmil/papers/pldi16.pdf) · [Local PDF](/pdfs/ivy_2016_pldi.pdf) · [ACM DL](https://dl.acm.org/doi/10.1145/2908080.2908118) |
| Consensus in EPR (OOPSLA 2017) | O. Padon, G. Losa, M. Sagiv, S. Shoham, *Paxos Made EPR: Decidable Reasoning about Distributed Protocols* | [ACM DL](https://dl.acm.org/doi/10.1145/3140568) |
| Modularity (PLDI 2018) | M. Taube, G. Losa, K. L. McMillan, O. Padon, M. Sagiv, S. Shoham, J. R. Wilcox, D. Woos, *Modularity for Decidability of Deductive Verification with Applications to Distributed Systems* | [ACM DL](https://dl.acm.org/doi/10.1145/3192366.3192414) |
| Liveness (POPL 2018) | O. Padon, J. Hoenicke, G. Losa, A. Podelski, M. Sagiv, S. Shoham, *Reducing Liveness to Safety in First-Order Logic* | [ACM DL](https://dl.acm.org/doi/10.1145/3158114) |
| Conformance Testing (SIGCOMM 2019) | K. L. McMillan, L. D. Zuck, *Formal Specification and Testing of QUIC* | [Author PDF](https://mcmil.net/pubs/SIGCOMM19.pdf) · [Local PDF](/pdfs/ivy_2019_quic_sigcomm.pdf) · [ACM DL](https://dl.acm.org/doi/10.1145/3341302.3342087) |
| Multi-Modal Tool (CAV 2020) | K. L. McMillan, O. Padon, *Ivy: A Multi-modal Verification Tool for Distributed Algorithms* | [Springer / CAV 2020](https://link.springer.com/chapter/10.1007/978-3-030-53291-8_12) |
| Related Site Note | TLA+ & Temporal Logic of Actions | [tla-plus.md](/software-development/software-specifications/tla-plus/) |
