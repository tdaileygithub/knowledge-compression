---
title: "Modular Decidable Verification & First-Order Liveness-to-Safety in Ivy (2018)"
linkTitle: "(2018) Ivy Modularity & Liveness"
weight: 2018
date: 2026-12-29
description: "Deep dive into Ivy's two 2018 breakthroughs: Taube et al. (PLDI 2018) on isolate-based assume–guarantee modularity for decidability, and Padon et al. (POPL 2018) on reducing infinite-state liveness to first-order safety invariants."
domains:
  - "Software Development"
tags:
  - "software-specifications"
  - "ivy"
  - "verification"
  - "distributed-systems"
  - "liveness"
  - "smt"
timeline:
  id: "ivy-modularity-liveness-2018"
  timelines:
    - "software-specifications"
  date: "2018-06"
  display_date: "Jun 2018"
  era: "Industrial Adoption & Decidable SMT Verification (2015–Present)"
  milestone: "Modular Decidable Verification & Liveness-to-Safety in Ivy"
  builds_on:
    - "ivy-2016"
    - "paxos-made-epr-2017"
---

In 2018, two landmark papers transformed [Ivy](/software-development/software-specifications/ivy/) from a verification workbench for idealized safety models into a full-spectrum verification and code-extraction framework for real distributed systems. At **PLDI 2018**, Marcelo Taube, Giuliano Losa, Kenneth L. McMillan, Oded Padon, Mooly Sagiv, Sharon Shoham, James R. Wilcox, and Doug Woos introduced **modularity for decidability**, using assume–guarantee `isolate`s to keep verification conditions inside decidable SMT fragments all the way down to executable C++ implementations. Five months earlier at **POPL 2018**, Oded Padon, Jochen Hoenicke, Giuliano Losa, Andreas Podelski, Mooly Sagiv, and Sharon Shoham solved the complementary challenge of **progress**, showing how **dynamic abstraction** reduces infinite-state temporal liveness properties to first-order safety invariants without numerical ranking functions.

## Executive Summary

By late 2017, [Paxos Made EPR](/software-development/software-specifications/paxos-made-epr/) had demonstrated that intricate consensus algorithms could be verified predictably inside the decidable **Effectively Propositional (EPR)** fragment of first-order logic. Yet two fundamental barriers remained before Ivy could verify production-grade distributed protocols end to end:

1. **The Implementation Barrier (PLDI 2018):** Real distributed systems cannot live inside a single monolithic EPR formula. Production implementations combine abstract consensus quorums with **integer sequence numbers**, **arrays and hash tables**, **serialization**, and **unreliable UDP network shims**. Mixing quantified first-order axioms with interpreted theories like integer arithmetic immediately breaks decidability and triggers Z3 quantifier-instantiation divergence.
2. **The Liveness Barrier (POPL 2018):** Safety invariants prove that a protocol never decides conflicting values, but not that it ever **makes progress** (e.g., eventual decision or lock acquisition under fairness). Classical liveness-to-safety reductions rely on finite-state lasso detection, while classical deductive liveness proofs rely on well-founded ranking functions—neither of which fits cleanly inside decidable first-order logic for unbounded, infinite-state protocols.

Together, the 2018 PLDI and POPL papers resolved both barriers while preserving Ivy's core invariant: **every proof obligation discharged by Z3 stays inside a decidable logic**.

## Core Concepts & Notation

| Concept / Construct | Formal Role & Meaning |
| :--- | :--- |
| **FAU / Stratified FOL** | **Finite Almost Uninterpreted** fragment: multi-sorted first-order logic with acyclic function-symbol dependencies and decidable background theories (e.g., linear arithmetic) |
| `isolate` | Modular verification unit bounding the state, axioms, and theories visible to Z3 during a proof |
| `before` / `after` | Action monitors attaching **assume–guarantee** contracts to module interface calls |
| `require` / `ensure` | Preconditions and postconditions whose proof obligation swaps roles (assumption vs. guarantee) across caller and callee isolates |
| `with` | Explicit dependency clause declaring which sibling specifications and theory interpretations an isolate may rely on |
| `extract` | Compiler directive translating verified executable Ivy isolates into standalone C++ linked against minimal runtime shims |
| **Fair Cycle (Lasso)** | An infinite execution prefix followed by a repeating cycle that satisfies every fairness constraint, witnessing a liveness violation |
| **Dynamic Abstraction** (\( \Delta \)) | A dynamically computed finite projection (footprint) of the infinite domain used to collapse infinite-state executions into finite-state abstract lassos |
| **Saved State** (\( s_{\text{saved}} \)) | Ghost snapshot taken non-deterministically along a trace to reduce fair-cycle detection to a reachable first-order safety violation |

## 1. Modularity for Decidability (Taube et al., PLDI 2018)

### Why Monolithic Implementations Break Decidability

In abstract protocol verification, rounds or sequence numbers can be modeled as an uninterpreted totally ordered sort `round` with a relational order `le(R1, R2)`. Because no arithmetic operators or cyclic functions appear, every verification condition stays inside **EPR** (\( \exists^* \forall^* \)), where Herbrand's theorem guarantees a finite search space.

In an **executable implementation**, however, a node must increment round numbers (`r := r + 1`), index into log arrays, serialize packets into byte buffers, and dispatch messages over UDP sockets. When all of these components are verified together as one monolithic formula, two undecidability triggers arise simultaneously:

- **Function-symbol cycles:** Combining `next(r) = r + 1` with universally quantified consensus invariants creates unbounded ground term chains \( r, \text{next}(r), \text{next}(\text{next}(r)), \dots \).
- **Quantifiers over interpreted theories:** Mixing universal quantifiers over quorums or logs with linear integer arithmetic (LIA) and array theories pushes the verification condition outside Z3's complete decision procedures, causing unpredictable timeouts and `unknown` results.

### Assume–Guarantee Decomposition via `isolate`s

Taube et al.'s key insight is that **modularity is not merely an organizational convenience—it is a mechanism for preserving decidability**. Rather than asking Z3 to reason about arithmetic, arrays, and quantified consensus axioms at the same time, the engineer decomposes the system into **isolates** separated by abstract relational specifications.

For each isolate \( M_i \) with implementation \( \text{Impl}_i \) and interface specification \( \text{Spec}_i \), Ivy verifies \( M_i \) using only the **abstract specifications** of the components listed in its `with` clause, hiding their concrete implementations and background theories:

$$
\forall i \in \{1, \dots, k\}:\quad \Big(\bigwedge_{j \neq i} \text{Spec}_j\Big) \land \text{Impl}_i \models \text{Spec}_i \quad\Longrightarrow\quad \bigwedge_{i=1}^{k} \text{Impl}_i \models \bigwedge_{i=1}^{k} \text{Spec}_i
$$

At every call boundary, `before` and `after` monitors encode **assume–guarantee** polarity:

- When verifying the **callee** isolate, a `before` `require` is an **assumption** (the caller promised it) and an `after` `ensure` is a **guarantee** (the callee must prove it).
- When verifying the **caller** isolate, the roles invert: the callee's `before` `require` becomes a **guarantee** the caller must establish, while the callee's `after` `ensure` becomes an **assumption** the caller may use.

```mermaid
flowchart TD
    subgraph Iso1["Isolate 1: Consensus Protocol (Pure EPR)"]
        CImpl["Multi-Paxos / Raft Logic (Uninterpreted Sorts: node, quorum, seq)"]
        CInv["Inductive Safety Invariant (Quantified Relations, No Arithmetic)"]
        CImpl --> CInv
    end

    subgraph Iso2["Isolate 2: Sequence & Log Module (Quantifier-Free LIA)"]
        SImpl["Concrete Integers (interpret seq -> int, r + 1, Array Indexing)"]
        SProp["Proves Abstract Total-Order & Monotonicity Axioms"]
        SImpl --> SProp
    end

    subgraph Iso3["Isolate 3: Network & UDP Shim (Concrete Framing)"]
        NImpl["Packet Serialization, Retransmission & Socket Callbacks"]
    end

    Iso2 -->|"Abstract Interface (before/after, with seq_spec)"| Iso1
    Iso3 -->|"Abstract Network Spec (Message Delivery Relation)"| Iso1

    Iso1 --> Z3A["Z3 Decidable Check (EPR)"]
    Iso2 --> Z3B["Z3 Decidable Check (QF-LIA)"]
    Iso3 --> Z3C["Z3 Decidable Check (FAU)"]

    Z3A --> Extract["Ivy extract -> Verified Standalone C++ Binary"]
    Z3B --> Extract
    Z3C --> Extract
```

### Verified Executable Distributed Systems

Using isolate-based modularity, Taube et al. verified and extracted complete, runnable C++ implementations of three nontrivial distributed systems—**Multi-Paxos**, **Raft-style leader election**, and a **sharded key-value store** with dynamic shard migration:

- **Decidability preserved throughout:** Every single isolate generated verification conditions in a decidable fragment (EPR or quantifier-free linear arithmetic / FAU), eliminating Z3 instability and yielding fast, repeatable proof times.
- **Competitive execution performance:** Extracted C++ binaries linked against a thin trusted UDP/timer runtime achieved throughput and latency comparable to unverified reference implementations, demonstrating that decidable deductive verification can reach executable systems code.

## 2. Reducing Liveness to Safety in First-Order Logic (Padon et al., POPL 2018)

### Why Finite-State Liveness-to-Safety Fails on Infinite Systems

A temporal liveness property—such as "every client request is eventually decided" or "every waiting thread eventually enters the critical section"—is verified by showing that **no infinite execution** satisfies both the fairness assumptions and the negation of the liveness goal.

In finite-state model checking (Biere, Artho, and Schuppan, 2002), liveness reduces cleanly to safety: because the state space \( S \) is finite, every infinite fair counterexample must eventually repeat some state \( s_{\text{saved}} \), forming a **fair lasso** (a finite stem followed by a cycle along which every fairness condition fires). Saving \( s_{\text{saved}} \) in ghost state turns fair-cycle detection into a pure reachability (safety) check.

In **infinite-state** distributed protocols, however, naive lasso detection is **unsound** for two independent reasons:

1. **Unbounded state drift:** An infinite counterexample trace may never revisit the exact same concrete state—for example, nodes may keep issuing strictly increasing ticket numbers or ballot rounds forever while starving a waiting process.
2. **Infinitely many fairness constraints:** Parameterized protocols carry universally quantified fairness assumptions such as \( \forall x.\, \Box\Diamond\, \text{scheduled}(x) \), which cannot be tracked with a finite vector of boolean flags over an unbounded domain.

Conversely, classical deductive liveness proofs rely on **well-founded ranking functions** mapping states into ordinals or natural numbers, which reintroduce arithmetic and destroy EPR decidability.

### Dynamic Abstraction & Saved-State Snapshots

Padon et al. (POPL 2018) resolved this impasse by lifting liveness-to-safety directly into **first-order logic** through **dynamic abstraction**. Instead of waiting for an exact concrete state \( s \) to repeat, the reduction projects each infinite state onto a **dynamically chosen finite footprint** \( \Delta \) of domain elements (for instance, the starving process \( p^* \), its ticket \( t^* \), and the finite set of processes holding tickets \( t \le t^* \)).

Let \( \mathcal{A}_\Delta(s) \) denote the finite first-order substructure obtained by restricting state \( s \) to the finite domain \( \Delta \). Two infinite states \( s_1, s_2 \) are **abstractly equivalent** on \( \Delta \) when their projected substructures are identical:

$$
s_1 \equiv_\Delta s_2 \iff \mathcal{A}_\Delta(s_1) = \mathcal{A}_\Delta(s_2)
$$

Because \( \Delta \) is finite and the vocabulary is finite, the set of possible abstract states \( \{ \mathcal{A}_\Delta(s) \} \) is **finite**. Therefore, by the pigeonhole principle, any infinite fair execution whose dynamic footprint stabilizes to a finite set \( \Delta \) must eventually revisit the same abstract state infinitely often—forming a **fair abstract lasso**.

The liveness-to-safety transformation augments the protocol with ghost variables—`saved` (boolean), `shadow` copies of every relation restricted to \( \Delta \), and `fair_seen` flags for each fairness obligation projected onto \( \Delta \)—and checks a single first-order **safety invariant**:

$$
\text{NoFairCycle} \;\triangleq\; \neg\Big(\text{saved} \;\land\; \big(\mathcal{A}_\Delta(s) = \mathcal{A}_\Delta(s_{\text{saved}})\big) \;\land\; \forall x \in \Delta.\, \text{fair\_seen}(x)\Big)
$$

```mermaid
flowchart LR
    Init["Initial State s0 (saved = false)"] --> Step["Normal Protocol Steps (Infinite State Space)"]
    Step -->|"Non-deterministic Snapshot"| Save["Save Snapshot s_saved & Freeze Finite Footprint Delta"]
    Save --> Track["Continue Protocol Steps; Mark fair_seen(x) for x in Delta"]
    Track --> Check{"s ==_Delta s_saved AND All fair_seen(x) on Delta?"}
    Check -->|"No"| Track
    Check -->|"Yes"| Bad["Reachable Safety Violation (Fair Abstract Lasso)"]
    Bad -->|"Prove Unreachable via EPR Invariant"| Live["Original Temporal Liveness Proved!"]
```

If an inductive invariant in EPR proves that `NoFairCycle` holds in every reachable state of the augmented transition system, then **no infinite fair counterexample can exist**, establishing the original temporal liveness property for arbitrary domain sizes.

### Case Studies Without Ranking Functions

Padon et al. mechanized first-order liveness proofs in Ivy for several benchmark concurrent and distributed protocols—without writing a single numerical ranking function:

- **Ticket lock protocol:** Proved starvation-freedom by projecting onto the finite set of tickets no greater than the starving thread's ticket.
- **Alternating Bit Protocol (ABP):** Proved eventual message delivery over lossy, reordering channels under channel fairness.
- **TLB Shootdown Protocol:** Proved eventual completion of cross-processor translation-lookaside-buffer invalidation.
- **Stoppable Paxos & Paxos variants:** Proved eventual consensus decision under partial synchrony and stable leader assumptions, staying cleanly inside decidable EPR.

## 3. Worked Example: Assume–Guarantee `isolate` Boundary in Ivy

The following Ivy (`#lang ivy1.7`) specification illustrates the PLDI 2018 modularity pattern: `ballot_num` implements concrete integer arithmetic (`interpret t -> int`) in its own isolate to prove abstract total-order and increment properties, while `consensus` imports only `ballot_num`'s abstract relational specification via `with ballot_num` and stays purely in decidable EPR.

```ivy
#lang ivy1.7

isolate ballot_num = {
    type t
    relation le(X:t, Y:t)
    action next(x:t) returns (y:t)

    specification {
        # Abstract total-order axioms visible to clients (pure EPR)
        property le(X, X)
        property le(X, Y) & le(Y, Z) -> le(X, Z)
        property le(X, Y) & le(Y, X) -> X = Y
        property le(X, Y) | le(Y, X)

        after next {
            ensure le(x, y) & x ~= y
        }
    }

    implementation {
        # Concrete integer arithmetic hidden inside this isolate
        interpret t -> int
        definition le(X:t, Y:t) = (X <= Y)

        implement next {
            y := x + 1
        }
    }
}

isolate consensus = {
    type node
    type val

    relation voted(N:node, B:ballot_num.t, V:val)
    relation max_ballot(N:node, B:ballot_num.t)

    after init {
        voted(N, B, V) := false;
    }

    action cast_vote(n:node, b:ballot_num.t, v:val) = {
        require forall B. max_ballot(n, B) -> ballot_num.le(B, b);
        require forall V. ~voted(n, b, V);
        voted(n, b, v) := true;
        max_ballot(n, b) := true;
    }

    export cast_vote

    # Safety: a node never votes for two distinct values in the same ballot
    invariant [unique_vote] voted(N, B, V1) & voted(N, B, V2) -> V1 = V2
} with ballot_num
```

When Ivy checks `ballot_num`, Z3 uses quantifier-free linear integer arithmetic to discharge the total-order properties and `y = x + 1`. When Ivy checks `consensus`, Z3 **never sees `int` or `+`**: it sees only the uninterpreted sort `ballot_num.t` and the abstract relational axioms in `ballot_num`'s specification block, keeping the entire consensus proof strictly inside EPR.

## Primary Papers

- **Modularity for Decidability (Taube et al., PLDI 2018):** *Modularity for Decidability of Deductive Verification with Applications to Distributed Systems*, PLDI 2018 ([ACM DL](https://dl.acm.org/doi/10.1145/3192366.3192414)).
- **Reducing Liveness to Safety in First-Order Logic (Padon et al., POPL 2018):** *Reducing Liveness to Safety in First-Order Logic*, PACMPL Vol. 2 (POPL 2018), Article 26 ([ACM DL](https://dl.acm.org/doi/10.1145/3158114)).

## Lineage & Cross-References

- **Foundations in Ivy:** Builds directly on [Ivy (PLDI 2016)](/software-development/software-specifications/ivy/) for interactive CTI-guided invariant discovery and [Paxos Made EPR (OOPSLA 2017)](/software-development/software-specifications/paxos-made-epr/) for encoding consensus in decidable relational logic.
- **Temporal & Liveness Roots:** Connects Pnueli's [Temporal Logic of Programs (1977)](/software-development/software-specifications/temporal-logic-of-programs/) and Lamport's [Temporal Logic of Actions (1994)](/software-development/software-specifications/temporal-logic-of-actions/) / [TLA+](/software-development/software-specifications/tla-plus/) (see also [Leslie Lamport — 2013 Turing Award](/computer-science/turing/2013-leslie-lamport/)) to decidable first-order verification.
- **Downstream Ivy Milestones:** The `isolate` assume–guarantee architecture directly enabled [Formal Specification and Testing of QUIC (SIGCOMM 2019)](/software-development/software-specifications/ivy-quic-testing/)—where inverting an isolate's assumptions and guarantees synthesizes adversarial black-box testers—and the unified four-mode architecture in [Ivy: Multi-Modal Verification (CAV 2020)](/software-development/software-specifications/ivy-multimodal-verification/).
- **Full Chronology:** See the [Software Specifications Timeline](/software-development/software-specifications/timeline/).

## Primary References

| Type | Source | Link |
| :--- | :--- | :--- |
| PLDI 2018 Paper | M. Taube, G. Losa, K. L. McMillan, O. Padon, M. Sagiv, S. Shoham, J. R. Wilcox, D. Woos, *Modularity for Decidability of Deductive Verification with Applications to Distributed Systems*, PLDI 2018 | [ACM DL](https://dl.acm.org/doi/10.1145/3192366.3192414) |
| POPL 2018 Paper | O. Padon, J. Hoenicke, G. Losa, A. Podelski, M. Sagiv, S. Shoham, *Reducing Liveness to Safety in First-Order Logic*, PACMPL 2 (POPL 2018), Article 26 | [ACM DL](https://dl.acm.org/doi/10.1145/3158114) |
| Finite-State Liveness-to-Safety | A. Biere, C. Artho, V. Schuppan, *Liveness Checking as Safety Checking*, FMICS 2002 (ENTCS 66(2)) | [ScienceDirect / DOI](https://doi.org/10.1016/S1571-0661(04)80410-9) |
| Ivy Repository | Kenneth L. McMillan & Contributors, *Ivy Verification Tool* | [GitHub `kenmcmil/ivy`](https://github.com/kenmcmil/ivy) · [Microsoft Research Project Ivy](https://www.microsoft.com/en-us/research/project/ivy/) |
