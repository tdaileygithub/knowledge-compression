---
title: "Ivy (CAV 2020): A Multi-modal Verification Tool for Distributed Algorithms"
linkTitle: "(2020) Ivy Multi-modal Verification (CAV)"
weight: 2020
date: 2026-12-29
description: "Deep dive into McMillan & Padon's CAV 2020 paper unifying Ivy's four assurance modes—decidable deductive verification, bounded model checking, compositional specification-based testing, and verified C++ code extraction—in one specification framework."
domains:
  - "Software Development"
tags:
  - "software-specifications"
  - "ivy"
  - "formal-methods"
  - "verification"
  - "code-extraction"
timeline:
  id: "ivy-multimodal-2020"
  timelines:
    - "software-specifications"
  date: "2020-07"
  display_date: "Jul 2020"
  era: "Industrial Adoption & Decidable SMT Verification (2015–Present)"
  milestone: "Ivy: A Multi-modal Verification Tool (CAV 2020)"
  builds_on:
    - "ivy-modularity-liveness-2018"
    - "ivy-quic-2019"
---

In ***Ivy: A Multi-modal Verification Tool for Distributed Algorithms*** (CAV 2020, LNCS 12225, pp. 190–202), **Kenneth L. McMillan** and **Oded Padon** present the unified architecture of **Ivy** ([Springer Open Access PDF](https://link.springer.com/content/pdf/10.1007/978-3-030-53291-8_12.pdf), [DOI `10.1007/978-3-030-53291-8_12`](https://doi.org/10.1007/978-3-030-53291-8_12)). Rather than forcing distributed-systems engineers to choose between lightweight bug-finders, heavy interactive theorem provers, black-box fuzzers, or unverified production code, CAV 2020 consolidates four distinct assurance modes—**deductive verification**, **bounded model checking and abstraction**, **compositional specification-based testing**, and **executable C++ code extraction**—over a single modular formal specification language.

## Executive Summary

A persistent failure mode in formal methods is **tool-to-lifecycle mismatch**:

- **Early design exploration** needs rapid, low-friction bug-finding before the engineer knows what the inductive invariant even looks like.
- **Core protocol assurance** (e.g., Paxos, Raft, or distributed lock managers) demands **unbounded, parameterized proofs** of safety and liveness across arbitrary network sizes.
- **Interoperating with third-party implementations** (such as production C, Rust, or Go network stacks) requires **black-box conformance testing** where source-code verification is impossible.
- **Production deployment** demands fast, deterministic native binaries without manually translating a verified specification into error-prone hand-written code.

Ivy's **multi-modal thesis** is that all four stages should share **one formal model** structured as assume–guarantee `isolate`s. Every mode consumes the same relational state, imperative `action`s, and `before`/`after` specification monitors—preserving **predictability and transparency** through syntactic decidable-fragment checking, finite counterexamples, and explicit natural-deduction escape hatches when decidability boundaries are crossed.

## Core Concepts & Notation

| Term / Construct | Role in Ivy (CAV 2020) |
| :--- | :--- |
| **EPR / FAU Fragment** | **Effectively Propositional** (\(\exists^*\forall^*\)) and **Finite Almost Uninterpreted** fragments of multi-sorted first-order logic; syntactically checked to guarantee Z3 termination and finite counterexamples |
| **`isolate`** | Modular assume–guarantee unit hiding internal state and theories behind abstract relational specifications so each verification condition stays decidable |
| **CTI** | **Counterexample to Induction**: a finite state transition \(s \to s'\) where \(s \models I\) but \(s' \not\models I\), visualized interactively to guide invariant strengthening |
| **BMC (`ivy_mc`)** | **Bounded Model Checking** and abstraction engine for finding shallow counterexample traces up to depth \(k\) before attempting unbounded inductive proofs |
| **`theorem` / `proof` / `tactic`** | Explicit **natural-deduction** proof layer allowing engineers to discharge helper lemmas (e.g., arithmetic induction or liveness-to-safety) outside FAU without destabilizing Z3 |
| **Compositional Testing** | Inverting an isolate's assume–guarantee contract so SMT solves input constraints (`require`) to drive black-box implementations while checking output guarantees (`ensure`) |
| **`extract`** | Compiler directive translating verified executable isolates directly into standalone **C++** (`ivy_to_cpp`) with value semantics and concrete data-structure bindings |

## 1. The Multi-Modal Architecture

In Ivy, a distributed system is written as a hierarchy of objects and `isolate`s combining declarative relational state, imperative actions, and assume–guarantee monitors (`before` / `after` specifications with `require` preconditions and `ensure` postconditions). Because the same specification encodes both the **transition system** and its **environment assumptions**, four independent engines can operate directly on it without rewriting the model:

```mermaid
flowchart TD
    Spec["Single Ivy Specification (Types, Relations, Actions, Monitors)"] --> Iso["Modular Isolate Decomposition (Assume–Guarantee)"]

    Iso --> M1["Mode 1: Deductive Verification (FAU / EPR + Z3 + Natural Deduction)"]
    Iso --> M2["Mode 2: Bounded Model Checking & Abstraction (ivy_mc)"]
    Iso --> M3["Mode 3: Compositional Testing (Inverted SMT Tester & Oracle)"]
    Iso --> M4["Mode 4: Code Extraction (extract to Standalone C++)"]

    M1 -->|"Visual CTIs"| Refine["Strengthen Invariants or Fix Protocol"]
    M2 -->|"Shallow Trace Counterexamples"| Refine
    M3 -->|"Wire-Level Bug Traces (e.g. QUIC)"| Impl["Third-Party Implementations (C / Rust / Go)"]
    M4 -->|"Verified Native Binary"| Prod["Production Distributed Deployment"]

    Refine --> Spec
```

This closed loop changes the economics of formal verification. Engineers start with **Mode 2** to catch obvious protocol bugs in seconds, graduate to **Mode 1** to prove unbounded safety and liveness once the design stabilizes, apply **Mode 3** to test external peers against the exact same wire specification, and invoke **Mode 4** to emit production C++ directly from verified isolates.

## 2. The Four Assurance Modes in Detail

### Mode 1: Decidable Deductive Verification & Visual CTIs

To prove parameterized safety for *all* node counts, message histories, and ballot numbers, Ivy checks standard inductive invariant obligations:

$$
\text{Init} \implies I, \qquad I \land \text{Next} \implies I', \qquad I \implies P
$$

Before invoking Z3, Ivy's **fragment checker** verifies syntactically that every verification condition (VC) falls within the **Finite Almost Uninterpreted (FAU)** fragment—a generalization of [EPR](/software-development/software-specifications/ivy/) that allows stratified (acyclic) function symbols alongside decidable interpreted theories such as linear integer arithmetic and bitvectors, provided quantified variables are never applied to interpreted functions in cyclic ways.

Because FAU is decidable and enjoys the **finite-model property**, Z3 never diverges into heuristic E-matching loops. Whenever consecution (\(I \land \text{Next} \implies I'\)) fails, Ivy extracts a concrete finite **Counterexample to Induction (CTI)** and renders it graphically so the engineer can inspect unreachable state patterns and generalize them into stronger universal invariants.

### Mode 2: Bounded Model Checking & Abstraction

Writing a complete inductive invariant on day one is slow—especially when the protocol itself still contains subtle race conditions. Ivy's second mode integrates **bounded model checking (BMC)** and **abstraction-based model checking** (`ivy_mc`) directly over the same specification.

For a finite domain instantiation and unrolling bound \(k\), BMC searches for a concrete failing execution trace:

$$
\text{Init}(s_0) \land \bigwedge_{i=0}^{k-1} \text{Next}(s_i, s_{i+1}) \land \neg P(s_k)
$$

By translating finite-state instances to bit-level/word-level model checkers (such as ABC) or SMT unrollings, Mode 2 surfaces shallow bugs immediately and lets engineers sanity-check candidate invariants before investing in full deductive proofs. When combined with predicate abstraction and finite-state abstractions of `isolate` interfaces, model checking can also discharge invariants automatically for smaller control-intensive components.

### Mode 3: Compositional Specification-Based Testing

When the target system is an existing, unverified third-party implementation—as in McMillan and Zuck's [SIGCOMM 2019 verification of IETF QUIC](/software-development/software-specifications/ivy-quic-testing/)—deductive source verification is infeasible. Ivy's third mode compiles an isolate into a **compositional specification-based tester**:

- **Contract inversion:** For an isolate representing the protocol under test, its *environment assumptions* (`require` clauses on incoming actions) define the exact set of legal inputs the tester may generate, while its *guarantees* (`ensure` clauses on outgoing actions) become runtime assertions.
- **Online SMT test generation:** At each step, the tester queries Z3 to synthesize a randomized, constraint-satisfying packet or API call that explores corner cases of the specification while respecting protocol state (such as sequence numbers, flow-control windows, and cryptographic framing).
- **Zero manual test scripts:** Because the tester is synthesized directly from the formal specification, any discrepancy between the implementation and the RFC/spec produces a minimal, reproducible trace.

### Mode 4: Verified Executable Code Extraction

Traditional design-level tools such as [TLA+](/software-development/software-specifications/tla-plus/) verify an abstract specification, leaving engineers to rewrite the algorithm manually in C++, Rust, or Go. Ivy closes this specification-to-implementation gap via **`extract`** (`ivy_to_cpp`), which compiles verified isolates in Ivy's executable subset directly into standalone **C++**:

- **Value semantics & ownership:** Ivy avoids raw pointers and shared mutable aliasing in its core language. State updates obey clean value semantics—compiled with copy-on-write and move optimizations in C++—so first-order verification conditions remain free of heap-separation boilerplate while generated binaries avoid garbage-collection pauses.
- **Concrete data-structure binding:** Abstract relational types verified inside high-level isolates (such as finite maps, ordered arrays, or bitvectors) are linked to concrete, parameterized C++ library implementations (`collections`, `order`, `udp`) whose interfaces are themselves specified as assume–guarantee isolates.
- **Minimal trusted computing base (TCB):** Only the C++ compiler, the `ivy_to_cpp` translator, and thin OS shims (e.g., POSIX UDP sockets and event-loop timers) sit outside the formal proof.

### Comparing Ivy's Four Assurance Modes

| Dimension | Mode 1: Deductive Verification | Mode 2: BMC & Abstraction | Mode 3: Compositional Testing | Mode 4: Code Extraction |
| :--- | :--- | :--- | :--- | :--- |
| **Primary Goal** | Unbounded parameterized safety & liveness proofs | Rapid bug-finding & invariant sanity-checking | Conformance & adversarial fuzzing of external code | Generating fast, verified production binaries |
| **Core Engine** | Z3 (FAU / EPR) + Natural Deduction | SAT / SMT unrolling & ABC (`ivy_mc`) | Inverted SMT constraint solver + runtime oracle | `ivy_to_cpp` compiler + C++ runtime shims |
| **Unbounded Guarantee?** | Yes (all \(N\), all traces) | No (bounded depth \(k\) / finite domain) | No (randomized trace sampling) | Preserves Mode 1 proofs for extracted code |
| **Needs Inductive Invariant?** | Yes (guided by visual CTIs) | No | No | Yes (for the verified isolates being extracted) |
| **Target Artifact** | Ivy formal model / isolates | Ivy formal model / isolates | Black-box C / Rust / Go implementations | Standalone executable C++ system |
| **Best Lifecycle Stage** | Core protocol verification | Early prototyping & refactoring | Interop & RFC compliance (e.g., QUIC) | Production deployment |

## 3. Natural Deduction & Proof Tactics: Escaping Decidable Fragments Safely

A key contribution of CAV 2020 is solving a classic dilemma of decidable verification: **what happens when a necessary lemma genuinely cannot be expressed in FAU/EPR?** Examples include mathematical induction over \(\mathbb{N}\), cardinality bounds on finite sets, nonlinear arithmetic, or temporal [liveness-to-safety reductions](/software-development/software-specifications/ivy-modularity-and-liveness/).

In unconstrained SMT verifiers, engineers add such facts as global quantified axioms—often triggering catastrophic Z3 timeouts across unrelated proofs. Ivy instead embeds a lightweight **natural-deduction proof system** (`theorem`, `property`, `proof`, `apply`, `instantiate`, `tactic`) directly into the language:

1. **Scoped Proof Obligations:** A lemma outside FAU is declared as a `theorem` or `property` and proved locally inside a `proof { ... }` block.
2. **Explicit Rule Application:** Inside the proof block, the user applies classical natural-deduction schemas—such as universal instantiation (`instantiate`), modus ponens, case analysis, or induction over natural numbers:

$$
\frac{\Gamma \vdash P(0) \qquad \Gamma \vdash \forall n.\, P(n) \implies P(n + 1)}{\Gamma \vdash \forall n.\, P(n)} \quad (\text{Nat-Ind})
$$

3. **Tactical Reduction Back to FAU:** Built-in **tactics** (such as `tactic l2s` for liveness-to-safety dynamic abstraction or `tactic skolemize`) transform complex or temporal proof goals into a finite set of first-order subgoals, each of which is checked by the FAU fragment checker and discharged automatically by Z3.

```mermaid
flowchart LR
    VC["Verification Condition / Theorem"] --> Check{"In FAU Decidable Fragment?"}
    Check -->|"Yes"| Z3["Z3 SMT Solver (Guaranteed Termination)"]
    Check -->|"No (Cycle / Induction / Temporal)"| ND["Natural Deduction Layer (proof / instantiate / tactic)"]
    ND -->|"Decompose into Decidable Subgoals"| Check
    Z3 -->|"UNSAT"| Valid["Discharged Proof"]
    Z3 -->|"SAT"| CTI["Finite Concrete Counterexample (CTI)"]
```

This hybrid design preserves **the best of both worlds**: 95% of protocol verification remains push-button and decidable inside Z3, while the remaining 5% requiring induction or higher-level mathematical reasoning is isolated cleanly in explicit, auditable proof scripts that never pollute the global solver context.

## 4. Worked Multi-Modal Example: Verified & Extractable Protocol Isolate

The Ivy 1.7 snippet below illustrates how a single specification combines an abstract `isolate` contract, an inductive invariant (Mode 1 / Mode 2), a local natural-deduction `theorem` with explicit instantiation, and an `extract` directive compiling the verified component to C++ (Mode 4):

```ivy
#lang ivy1.7

include order

instance seq_t : unbounded_sequence

object proto = {
    individual last_sent : seq_t
    individual last_ack  : seq_t

    after init {
        last_sent := 0;
        last_ack  := 0;
    }

    action send_next returns (s:seq_t) = {
        last_sent := last_sent.next;
        s := last_sent;
    }

    action recv_ack(s:seq_t) = {
        require s <= last_sent;
        if last_ack < s {
            last_ack := s;
        }
    }

    export send_next
    export recv_ack

    # Safety & inductive invariant (discharged in FAU by Z3)
    invariant [ack_bounded] last_ack <= last_sent
}

# Helper lemma using explicit natural-deduction instantiation
theorem [trans_le] {
    property forall X:seq_t, Y:seq_t, Z:seq_t. (X <= Y & Y <= Z) -> X <= Z
} proof {
    tactic skolemize
}

# Modular verification unit isolating proto with seq_t's abstract order properties
isolate iso_proto = proto with seq_t

# Mode 4: Compile the verified isolate into standalone executable C++
extract iso_impl = proto, seq_t
```

From this single file, an engineer can invoke every mode of Ivy:

1. **Mode 2 (BMC):** Run `ivy_mc` on a bounded finite instantiation of `seq_t` to catch transition or precondition mistakes immediately.
2. **Mode 1 (Deductive Verification):** Run `ivy_check` on `iso_proto` to prove `ack_bounded` for *unbounded* sequence numbers in milliseconds via Z3, using `seq_t`'s abstract order axioms and any local `proof` blocks.
3. **Mode 3 (Compositional Testing):** Invert `recv_ack`'s `require s <= last_sent` and `send_next`'s guarantees to fuzz an external peer implementation over the wire.
4. **Mode 4 (Code Extraction):** Run `ivy_to_cpp` on `extract iso_impl = proto, seq_t`, binding `unbounded_sequence` to a concrete C++ integer/bignum implementation and emitting a standalone native binary.

## Primary Paper

Read McMillan and Padon's CAV 2020 paper via [Springer Open Access](https://link.springer.com/chapter/10.1007/978-3-030-53291-8_12) (*Ivy: A Multi-modal Verification Tool for Distributed Algorithms*, LNCS Vol. 12225, pp. 190–202; [PubMed Central OA Mirror](https://pmc.ncbi.nlm.nih.gov/articles/PMC7363183/)).

## Lineage & Cross-References

- **Foundational Ivy & Interactive CTIs:** [Ivy: Decidable Verification, Interactive Generalization & Compositional Testing](/software-development/software-specifications/ivy/) covers the PLDI 2016 visual generalization loop and EPR foundations that underpin Mode 1.
- **Consensus in EPR:** [Paxos Made EPR](/software-development/software-specifications/paxos-made-epr/) demonstrates how relational quorum modeling keeps complex consensus protocols inside Z3's decidable fragment.
- **Modularity & Liveness:** [Ivy Modularity & Liveness-to-Safety](/software-development/software-specifications/ivy-modularity-and-liveness/) details the PLDI 2018 `isolate` theory and POPL 2018 dynamic abstraction (`tactic l2s`) integrated into CAV 2020's proof engine.
- **Compositional Testing at Scale:** [Formal Specification and Testing of QUIC](/software-development/software-specifications/ivy-quic-testing/) is the flagship industrial case study of Mode 3 (SIGCOMM 2019).
- **Adjacent Specification Paradigms:** Compare Ivy's multi-modal FAU workflow with [TLA+](/software-development/software-specifications/tla-plus/) (design-level temporal logic), [Apalache Symbolic Model Checking](/software-development/software-specifications/apalache-symbolic-model-checking/) (SMT-backed bounded/inductive checking for TLA+), [Floyd–Hoare Logic](/software-development/software-specifications/floyd-hoare-logic/) (axiomatic preconditions/postconditions), and the broader [Software Specifications Timeline](/software-development/software-specifications/timeline/) alongside [Leslie Lamport's 2013 Turing Award overview](/computer-science/turing/2013-leslie-lamport/).

## Primary References

| Type | Citation | Link |
| :--- | :--- | :--- |
| Primary Paper (CAV 2020) | K. L. McMillan, O. Padon, *Ivy: A Multi-modal Verification Tool for Distributed Algorithms*, CAV 2020, LNCS 12225, pp. 190–202 | [Springer OA PDF](https://link.springer.com/content/pdf/10.1007/978-3-030-53291-8_12.pdf) · [DOI](https://doi.org/10.1007/978-3-030-53291-8_12) · [PMC Mirror](https://pmc.ncbi.nlm.nih.gov/articles/PMC7363183/) |
| Foundational Paper (PLDI 2016) | O. Padon, K. L. McMillan, A. Panda, M. Sagiv, S. Shoham, *Ivy: Safety Verification by Interactive Generalization*, PLDI 2016 | [ACM DL](https://dl.acm.org/doi/10.1145/2908080.2908118) · [Local Note](/software-development/software-specifications/ivy/) |
| Consensus in EPR (OOPSLA 2017) | O. Padon, G. Losa, M. Sagiv, S. Shoham, *Paxos Made EPR: Decidable Reasoning about Distributed Protocols*, OOPSLA 2017 | [ACM DL](https://dl.acm.org/doi/10.1145/3140568) · [Local Note](/software-development/software-specifications/paxos-made-epr/) |
| Modularity (PLDI 2018) | M. Taube et al., *Modularity for Decidability of Deductive Verification with Applications to Distributed Systems*, PLDI 2018 | [ACM DL](https://dl.acm.org/doi/10.1145/3192366.3192414) · [Local Note](/software-development/software-specifications/ivy-modularity-and-liveness/) |
| Liveness (POPL 2018) | O. Padon, J. Hoenicke, G. Losa, A. Podelski, M. Sagiv, S. Shoham, *Reducing Liveness to Safety in First-Order Logic*, POPL 2018 | [ACM DL](https://dl.acm.org/doi/10.1145/3158114) · [Local Note](/software-development/software-specifications/ivy-modularity-and-liveness/) |
| Conformance Testing (SIGCOMM 2019) | K. L. McMillan, L. D. Zuck, *Formal Specification and Testing of QUIC*, SIGCOMM 2019 | [ACM DL](https://dl.acm.org/doi/10.1145/3341302.3342087) · [Local Note](/software-development/software-specifications/ivy-quic-testing/) |
| Source Code & Documentation | Ivy Open-Source Tool & Compiler (`ivy_check`, `ivy_mc`, `ivy_to_cpp`) | [kenmcmil/ivy](https://github.com/kenmcmil/ivy) · [microsoft/ivy](https://github.com/microsoft/ivy) |
