---
title: "Apalache: SMT-Backed Symbolic Model Checking for TLA+"
linkTitle: "(2019) Apalache Symbolic Model Checker"
weight: 2019
date: 2026-12-29
description: "Deep dive into Konnov, Kukovec & Tran's OOPSLA 2019 paper introducing Apalache—an SMT-backed symbolic model checker for TLA+ featuring Snowcat type inference, KerA+ arena encoding, bounded model checking, and inductive invariant checking."
domains:
  - "Software Development"
tags:
  - "software-specifications"
  - "tla-plus"
  - "smt"
  - "model-checking"
  - "apalache"
timeline:
  id: "apalache-2019"
  timelines:
    - "software-specifications"
  date: "2019-10"
  display_date: "Oct 2019"
  era: "Industrial Adoption & Decidable SMT Verification (2015–Present)"
  milestone: "Apalache Symbolic Model Checker for TLA+"
  builds_on:
    - "tla-plus-1999"
    - "aws-tla-plus-2015"
---

**Apalache** is an SMT-backed symbolic model checker for [TLA+](/software-development/software-specifications/tla-plus/) introduced by **Igor Konnov**, **Jure Kukovec**, and **Thanh-Hai Tran** in their OOPSLA 2019 paper, [*TLA+ Model Checking Made Symbolic*](https://dl.acm.org/doi/10.1145/3360549). Developed initially at TU Wien and Inria and later advanced by Informal Systems, Apalache translates untyped, set-theoretic TLA+ specifications into quantifier-free constraints solved by **Z3**—bringing symbolic bounded model checking, inductive invariant checking, and model-based test generation directly to the TLA+ ecosystem.

## Executive Summary

For two decades, **TLC** has been the workhorse of [industrial TLA+ adoption](/software-development/software-specifications/aws-formal-methods/), catching deep concurrency and consensus bugs through exhaustive breadth-first enumeration. Yet TLC is an **explicit-state** model checker: every reachable state and every concrete value in `Init` must be materialized in memory. When a specification uses large integer domains, unbounded timestamps, power sets (`SUBSET S`), or rich nondeterministic initial states (such as checking whether a candidate invariant is inductive), TLC hits a combinatorial wall.

Apalache breaks through this explicit-state barrier without abandoning TLA+ syntax by introducing a three-stage symbolic compilation pipeline:

1. **Snowcat type inference:** Recovers static types from untyped ZF-set-theoretic TLA+ via lightweight `@type` annotations so values map cleanly into many-sorted SMT-LIB theories.
2. **Assignment extraction & transition partitioning:** Decomposes declarative TLA+ actions into discrete symbolic transitions (`x' := e`), preventing monolithic formula blowup across unrolled steps.
3. **KerA+ rewriting & arena encoding:** Lowers finite sets, functions, records, tuples, and sequences into finite directed acyclic **arenas** of typed SMT cells and membership predicates, keeping the generated Z3 queries **quantifier-free**.

## Core Concepts & Notation

| Concept / Construct | Meaning |
| :--- | :--- |
| **Snowcat** (`@type: ...`) | Apalache's static type checker and inference engine; annotates untyped TLA+ operators and variables with sorts (`Int`, `Bool`, `Set(a)`, `a -> b`, records, sequences) |
| **Assignment** (`x' := e`) | Extracted next-state binding derived from declarative TLA+ predicates `x' = e` or `x' \in S` during preprocessing |
| **Symbolic Transition** (\( T_j \)) | One partitioned disjunct of `Init` or `Next` in which every state variable has a well-defined symbolic assignment |
| **KerA+** | Kernel language of TLA+ expressions produced by the *Keramelizer* pass after eliminating syntactic sugar and higher-order macros |
| **Arena** (\( \mathcal{A} = (V, E) \)) | Finite DAG of typed SMT **cells** (\( V \)) and structural containment edges (\( E \)) overapproximating finite TLA+ data structures |
| **Membership Predicate** (`in(c, S)`) | Boolean SMT constant deciding whether cell \( c \) is actually a member of set cell \( S \) in the current symbolic state |
| **Bounded Model Checking (BMC)** | Unrolling `Init` and `Next` symbolically for \( k \) steps to search for invariant violations of length \( \le k \) |
| **Inductive Invariant Check** | Verifying \( \text{Inv}(s_0) \land \text{Next}(s_0, s_1) \implies \text{Inv}(s_1) \) in a single symbolic step (`--init=Inv --length=1`) |
| **`Apalache!Gen(n)`** | Symbolic generator constraining the cardinality of finite sets, functions, or sequences to at most \( n \) elements without enumerating them |

## 1. The Explicit-State Wall in TLC

Explicit-state model checkers (see [Algorithmic Model Checking](/software-development/software-specifications/algorithmic-model-checking/)) explore a system's state graph \( G = (S, R) \) by storing concrete visited states in a hash table. This works remarkably well when state variables range over tiny finite sets, but breaks down along three axes common in distributed systems:

1. **Large or unbounded integer domains:** Modeling sequence numbers, block heights, or timeouts with `ts \in Int` is impossible in TLC without artificially shrinking the domain to e.g. `0..3`, which can mask arithmetic wraparound or threshold bugs.
2. **Combinatorial initial states:** Checking an inductive invariant `Inv` in TLC requires enumerating *every* state satisfying `Inv` as an initial state. Even for a modest protocol with \( N = 5 \) nodes and a state function \( f \in [\text{Proc} \to \text{SUBSET Proc}] \), the domain contains \( (2^5)^5 = 2^{25} \approx 3.3 \times 10^7 \) concrete functions before a single transition fires.
3. **Deep nondeterministic branching:** Actions with existential choices over sets of messages or subsets (`\E Q \in SUBSET Proc : ...`) multiply the explicit branching factor exponentially at every step.

Apalache replaces explicit state enumeration with **symbolic constraint solving**. Rather than enumerating \( 2^{25} \) functions, Apalache allocates a single symbolic representation whose constraints are passed to Z3. Integer variables remain true mathematical integers (`Int` in SMT-LIB Linear Integer Arithmetic), and nondeterministic choices become free SMT variables constrained by logical assertions.

## 2. Architecture of Apalache (OOPSLA 2019)

Apalache compiles a TLA+ module into an incremental sequence of SMT-LIB queries through a modular pipeline:

```mermaid
flowchart LR
    Spec["TLA+ Module (.tla)"] --> SANY["SANY Parser"]
    SANY --> Snowcat["Snowcat Type Checker (@type)"]
    Snowcat --> Part["Assignment Extraction & Transition Partitioner"]
    Part --> KerA["KerA+ Rewriter (Keramelizer)"]
    KerA --> Arena["Arena-Based SMT Encoder"]
    Arena --> Z3["Z3 SMT Solver"]
    Z3 -->|"SAT"| CEX["Counterexample Trace (ITF / TLA+)"]
    Z3 -->|"UNSAT"| OK["Safe up to Bound k / Inductive"]
```

### 2.1 Snowcat Type Inference

In Lamport's TLA+, every value is an untyped set in Zermelo–Fraenkel set theory; expressions such as `{1, "a"}` are syntactically valid. SMT solvers, by contrast, operate over **many-sorted first-order logic** where every term must have a fixed sort (`Int`, `Bool`, uninterpreted sorts, or arrays).

Apalache's **Snowcat** type checker bridges this gap using a Hindley–Milner-inspired constraint solver guided by structured comments (`\* @type: ...`). Engineers annotate `CONSTANTS`, `VARIABLES`, and operator signatures with types such as `Int`, `Bool`, `Str`, `Set(a)`, `a -> b` (functions), `[src: Str, ts: Int]` (records), `<<Int, Bool>>` (tuples), and `Seq(a)` (sequences). Snowcat infers types for all subexpressions and rejects ill-typed heterogeneous sets before translation begins.

### 2.2 Preprocessing & Assignment Extraction

In TLA+, `Next` is not an imperative program—it is an arbitrary boolean formula over unprimed variables \( \bar{x} \) and primed variables \( \bar{x}' \). Naively translating `Next` as one monolithic formula forces the SMT solver to reason about all disabled branches simultaneously at every unrolled step.

Apalache first performs **assignment extraction** and **transition partitioning**:

- It rewrites top-level existential quantifiers and disjunctions in `Init` and `Next` into a finite list of **symbolic transitions** \( T_1, T_2, \dots, T_m \).
- Within each transition \( T_j \), Apalache identifies the **assignment site** for every state variable—transforming the first occurrence of `x' = e` or `x' \in S` into an explicit symbolic assignment `x' := e` (or `x' :\in S`), while treating subsequent occurrences of `x'` as ordinary equality constraints.
- At each step \( i \) of bounded unrolling, Apalache evaluates which transitions \( T_j \) are enabled and lazily encodes only the active arena updates, dramatically shrinking Z3's formula size.

### 2.3 KerA+ Rewriting & SMT Arena Encoding

Before generating SMT constraints, the *Keramelizer* reduces rich TLA+ constructs (such as `CASE`, `CHOOSE`, `EXCEPT`, `LET`, and set comprehensions) into **KerA+**, a minimal kernel language of typed expressions.

The central innovation of Konnov, Kukovec, and Tran (2019) is encoding finite KerA+ data structures into **quantifier-free SMT** via an **arena**. Encoding TLA+ sets directly with SMT quantifiers (`forall x. ...`) quickly triggers solver timeouts and `unknown` results. Instead, Apalache maintains a finite directed acyclic graph called an **arena**:

$$
\mathcal{A} = (V, E)
$$

where vertices \( V \) are typed **cells** (each corresponding to a fresh SMT constant of the appropriate sort) and directed edges \( (c_S, c_e) \in E \) overapproximate structural containment (e.g., potential elements of a set, domain/codomain pairs of a function, or fields of a record).

To capture exact dynamic membership without quantifiers, each edge \( (c_S, c_i) \in E \) is paired with a Boolean SMT predicate \( \text{in}(c_i, c_S) \). Set operations translate into quantifier-free propositional constraints over the arena's cells:

$$
\text{in}(c_i, S \cap T) \iff \text{in}(c_i, S) \land \text{in}(c_i, T)
$$

$$
\llbracket x \in S \rrbracket_{\mathcal{A}} \triangleq \bigvee_{(c_S, c_i) \in E} \Bigl(\text{in}(c_i, c_S) \land \llbracket x = c_i \rrbracket_{\mathcal{A}}\Bigr)
$$

Functions \( f \in [D \to R] \) are represented as finite relations (sets of domain–codomain cell pairs) or SMT arrays backed by arena cells, allowing function updates (`[f EXCEPT ![k] = v]`) and record field access (`m.ts`) to remain completely quantifier-free.

```mermaid
flowchart TD
    SetCell["Set Cell c_msgs (Type: Set(Rec))"]
    SetCell -->|"in(c_m1, c_msgs) : Bool"| Rec1["Record Cell c_m1"]
    SetCell -->|"in(c_m2, c_msgs) : Bool"| Rec2["Record Cell c_m2"]
    Rec1 -->|"field src"| Src1["Cell c_p1 (Str)"]
    Rec1 -->|"field ts"| Ts1["Cell c_t1 (Int)"]
    Rec2 -->|"field src"| Src2["Cell c_p2 (Str)"]
    Rec2 -->|"field ts"| Ts2["Cell c_t2 (Int)"]
```

## 3. Verification Modes & Industrial Practice

Apalache supports three primary workflows on the exact same TLA+ specification:

### 3.1 Bounded Model Checking (`apalache-mc check --length=k`)

Unrolls the symbolic transition relation for \( k \) steps and queries Z3 for satisfiability of:

$$
\text{Init}(s_0) \land \bigwedge_{i=0}^{k-1} \text{Next}(s_i, s_{i+1}) \land \bigvee_{i=0}^{k} \neg \text{Inv}(s_i)
$$

If Z3 returns `SAT`, Apalache extracts the model from the arena cells and reconstructs a concrete TLA+ counterexample trace.

### 3.2 Inductive Invariant Checking (`--init=Inv --inv=Inv --length=1`)

Rather than exploring reachable states from `Init`, Apalache verifies the two proof obligations of mathematical induction for fixed finite parameters (e.g., \( N \) processes) over **unbounded** integer state spaces:

$$
\text{Init}(s_0) \implies \text{Inv}(s_0), \qquad \text{Inv}(s_0) \land \text{Next}(s_0, s_1) \implies \text{Inv}(s_1)
$$

Unlike [Ivy](/software-development/software-specifications/ivy/), which proves parameterized safety for arbitrary \( N \) in decidable EPR logic, Apalache checks inductiveness for fixed finite node counts while handling arbitrary TLA+ integer arithmetic and complex nested data structures natively.

### 3.3 Symbolic Trace & Model-Based Test Generation

By negating a target property (e.g., "consensus never commits a block in round 2"), Apalache forces Z3 to synthesize concrete execution traces exported in the **Informal Trace Format (ITF)** JSON schema. Informal Systems used this workflow extensively to verify and conformance-test **Tendermint / CometBFT** Byzantine consensus, light-client fork detection, and **Cosmos IBC** cross-chain protocols against production Go and Rust implementations.

## 4. Worked Example: Typed TLA+ & Inductive Checking

The following TLA+ module models a monotonic distributed clock with **unbounded** integer timestamps (`Int`)—a specification TLC cannot exhaustively check without truncating the clock domain. Using Snowcat `@type` annotations and `Apalache!Gen`, Apalache checks both initiation and single-step inductiveness symbolically:

```tla
------------------------ MODULE SymbolicClocks ------------------------
EXTENDS Integers, Apalache

CONSTANTS
    \* @type: Set(Str);
    Proc

VARIABLES
    \* @type: Str -> Int;
    clock,
    \* @type: Set([src: Str, ts: Int]);
    msgs

Init ==
    /\ clock = [p \in Proc |-> 0]
    /\ msgs  = {}

Send(p) ==
    \E delta \in Int :
        /\ delta > 0
        /\ LET nextT == clock[p] + delta
           IN  /\ clock' = [clock EXCEPT ![p] = nextT]
               /\ msgs'  = msgs \cup {[src |-> p, ts |-> nextT]}

Recv(p) ==
    \E m \in msgs :
        /\ LET nextT == IF clock[p] > m.ts THEN clock[p] + 1 ELSE m.ts + 1
           IN  /\ clock' = [clock EXCEPT ![p] = nextT]
               /\ msgs'  = msgs \ {m}

Next ==
    \E p \in Proc : Send(p) \/ Recv(p)

\* Candidate inductive invariant: all clocks non-negative, all messages causally bounded
Inv ==
    /\ \A p \in Proc : clock[p] >= 0
    /\ \A m \in msgs : m.src \in Proc /\ m.ts >= 0 /\ m.ts <= clock[m.src]

\* Symbolic initial-state generator for inductive check (up to 4 in-flight messages)
InvInit ==
    /\ clock \in [Proc -> Int]
    /\ msgs  = Gen(4)
    /\ Inv
=======================================================================
```

With `Proc = {"p1", "p2", "p3"}`, Apalache checks `Init => Inv` and `InvInit /\ Next => Inv'` in two symbolic passes (`apalache-mc check --length=0 --inv=Inv` and `apalache-mc check --init=InvInit --inv=Inv --length=1`), verifying the causal bound across **all** non-negative integer timestamps and arbitrary positive `delta` increments without enumerating a single integer value.

### TLC (Explicit-State) vs. Apalache (Symbolic SMT)

| Dimension | TLC (Explicit-State) | Apalache (Symbolic SMT) |
| :--- | :--- | :--- |
| **State Representation** | Concrete states enumerated in BFS hash table | Symbolic SMT constraints over KerA+ arenas |
| **Large / Unbounded `Int` Domains** | Must truncate to tiny ranges (e.g., `0..4`) | Native SMT Linear Integer Arithmetic (`Int`) |
| **Nondeterministic `Init` & `SUBSET`** | Enumerates every concrete initial state upfront | Allocates symbolic arena cells lazily via `Gen(n)` |
| **Inductive Invariant Checking** | Intractable when `Inv` has millions of states | First-class workflow (`--init=InvInit --length=1`) |
| **Temporal Liveness (`<>`, `~>`)** | Native full checking under fairness (`WF`/`SF`) | Primarily safety, bounded checks, and trace generation |
| **Best Fit** | Fast exhaustive exploration of small finite state graphs and liveness | Large integer domains, inductive invariants, and symbolic test generation |

## Primary Paper (PDF)

Use the arrows, click the left/right edges of a page, or focus the viewer and press `←` / `→` to browse the OOPSLA 2019 Apalache paper ([local PDF](/pdfs/apalache_2019_oopsla.pdf), [canonical PDF](https://dl.acm.org/doi/pdf/10.1145/3360549)):

{{< pdf-slides src="/pdfs/apalache_2019_oopsla.pdf" title="TLA+ Model Checking Made Symbolic (Konnov, Kukovec & Tran, OOPSLA 2019)" aspect="17/22" >}}

## Lineage & Cross-References

- **Foundations:** Built directly on Leslie Lamport's [TLA+](/software-development/software-specifications/tla-plus/) specification language and motivated by the state-explosion limits encountered during [AWS's industrial TLA+ deployments](/software-development/software-specifications/aws-formal-methods/) and classical [Algorithmic Model Checking](/software-development/software-specifications/algorithmic-model-checking/).
- **Related SMT & Bounded Tools:** Shares bounded symbolic constraint-solving heritage with Daniel Jackson's [Alloy Relational Modeling](/software-development/software-specifications/alloy-relational-modeling/) (SAT-backed relational bounds) and complements [Ivy](/software-development/software-specifications/ivy/) and [Ivy's Multi-Modal Verification](/software-development/software-specifications/ivy-multimodal-verification/), which achieve unbounded parameterized proofs by restricting specifications to decidable EPR logic rather than untyped TLA+.
- **Timeline:** See the full [Software Specifications Timeline](/software-development/software-specifications/timeline/) for how Apalache fits into the modern era of SMT-backed verification.

## Primary References

| Type | Source | Link |
| :--- | :--- | :--- |
| Primary Paper (OOPSLA 2019) | I. Konnov, J. Kukovec, T.-H. Tran, *TLA+ Model Checking Made Symbolic*, PACMPL 3(OOPSLA), Art. 123 | [ACM DL PDF](https://dl.acm.org/doi/pdf/10.1145/3360549) · [HAL Open Access](https://hal.science/hal-02280888/document) · [Local PDF](/pdfs/apalache_2019_oopsla.pdf) |
| Artifact Package | OOPSLA 2019 Artifact Evaluation VM & Benchmarks | [Zenodo (DOI: 10.5281/zenodo.3370063)](https://doi.org/10.5281/zenodo.3370063) |
| Official Documentation | Apalache Manual (Snowcat Type System, KerA+, Inductive Checking, ITF) | [apalache-mc.org](https://apalache-mc.org/docs/apalache/) |
| Source Repository | Apalache Open-Source Symbolic Model Checker for TLA+ | [github.com/apalache-mc/apalache](https://github.com/apalache-mc/apalache) |
| Industrial Case Study | I. Konnov et al., *Model-Based Testing of Tendermint / CometBFT & Cosmos IBC with Apalache* | [Informal Systems / Apalache Docs](https://apalache-mc.org/) |
