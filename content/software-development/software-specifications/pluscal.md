---
title: "PlusCal: Imperative Pseudocode Compiled to TLA+ for Model Checking & Proof"
linkTitle: "(2009) PlusCal Algorithm Language"
weight: 2009
date: 2026-12-29
description: "Deep dive into Leslie Lamport's PlusCal algorithm language (ICTAC 2009): bridging imperative pseudocode and TLA+, C-syntax vs. P-syntax, labels as atomicity boundaries, program-counter translation, and fair concurrent processes."
domains:
  - "Software Development"
tags:
  - "software-specifications"
  - "tla-plus"
  - "formal-methods"
  - "pluscal"
  - "algorithms"
timeline:
  id: "pluscal-2009"
  timelines:
    - "software-specifications"
  date: "2009"
  display_date: "2009"
  era: "Temporal & Relational Specification Languages (1994–2009)"
  milestone: "PlusCal Algorithm Language"
  builds_on:
    - "tla-plus-1999"
---

**PlusCal** (originally introduced as **+CAL**) is an algorithm specification language designed by **Leslie Lamport** and formally presented in *The PlusCal Algorithm Language* (ICTAC 2009). It replaces informal paper-and-whiteboard pseudocode with an imperative, machine-checkable language that compiles deterministically into [TLA+](/software-development/software-specifications/tla-plus/), giving software engineers familiar control flow (loops, conditionals, procedures, and concurrent processes) while preserving the full mathematical expressiveness of TLA+ expressions and the **TLC**, **Apalache**, and **TLAPS** verification toolchain.

## Executive Summary

When engineers first adopt [TLA+](/software-development/software-specifications/tla-plus/), the sharpest friction point is rarely set theory—it is abandoning sequential control flow. Writing a multi-step algorithm directly as a next-state relation requires manually introducing a program-counter variable, threading it through every action disjunct, and remembering to list every unmodified variable in `UNCHANGED` clauses. Missing a single `UNCHANGED` conjunct silently allows arbitrary state corruption.

PlusCal eliminates that boilerplate without diluting formal rigor:

1. **Imperative control flow over mathematical data:** Algorithms use familiar `while`, `if`, `call`, and `process` constructs, while every expression inside assignments and guards is full untyped TLA+ (sets, functions, records, sequences, and quantifiers).
2. **Explicit atomicity via labels:** Program labels mark exact atomic step boundaries. The `pcal.trans` translator mechanically synthesizes the program counter (`pc`), per-label TLA+ actions, `Init`, `Next`, fairness formulas, and all `UNCHANGED` clauses.
3. **Zero lock-in to a separate verifier:** Because a PlusCal algorithm lives inside a TLA+ comment block and translates into human-readable TLA+ in the same `.tla` file, engineers immediately inherit TLC explicit-state model checking, [Apalache](/software-development/software-specifications/apalache-symbolic-model-checking/) symbolic checking, and TLAPS deductive proofs.

## Core Concepts & Notation

| Construct | Syntax (C-Syntax / P-Syntax) | Compiled TLA+ Semantics |
| :--- | :--- | :--- |
| **Algorithm Block** | `(* --algorithm Name { ... } *)` / `(* --algorithm Name ... end algorithm; *)` | Embedded in a `.tla` comment; `pcal.trans` writes TLA+ between `\* BEGIN TRANSLATION` and `\* END TRANSLATION` |
| **Fair Algorithm** | `--fair algorithm Name` | Adds weak fairness \(\text{WF}_{\text{vars}}(\text{Next})\) for single-process algorithms |
| **Label** | `lbl: stmt;` | Defines one atomic TLA+ action enabled when `pc[self] = "lbl"` |
| **Program Counter** | Synthesized variable `pc` | Scalar string (uniprocess) or function `[ProcSet -> Labels \cup {"Done"}]` (multiprocess) |
| **Nondeterministic Branch** | `either { A } or { B }` | Disjunction \(A_{\text{act}} \lor B_{\text{act}}\) inside the enclosing label's action |
| **Nondeterministic Choice** | `with (x \in S) { ... }` | Existential quantifier \(\exists x \in S : \dots\) (blocks if \(S = \emptyset\)) |
| **Guard / Synchronization** | `await P;` (or `when P;`) | Conjoins predicate \(P\) to the action's enabling condition; step cannot fire while \(\neg P\) |
| **Processes & Fairness** | `process`, `fair process`, `fair+ process` | Unfair (may stutter forever), weakly fair (\(\text{WF}\)), or strongly fair (\(\text{SF}\)) per process |
| **Subroutines** | `macro` vs. `procedure` | `macro` is syntactically inlined (no labels); `procedure` synthesizes a `stack` variable for `call` / `return` |

## 1. Motivation & Dual Syntax: Imperative Control Flow Over Mathematical Data

Lamport observed that algorithms are fundamentally distinct from executable programs: a textbook consensus or graph algorithm operates on abstract sets, partial orders, and mathematical functions rather than byte buffers or pointer arithmetic. Yet traditional programming languages force premature implementation detail, while informal pseudocode has no formal semantics and cannot be model-checked.

PlusCal bridges this gap by offering **two equivalent surface syntaxes** that parse to the same abstract syntax tree and produce identical TLA+ output:

- **P-syntax (Pascal-like):** Keyword-delimited blocks (`begin ... end`, `if ... then ... else ... end if;`, `while ... do ... end while;`), favored in Lamport's papers and *The TLA+ Hyperbook*.
- **C-syntax (brace-delimited):** Curly braces `{ ... }`, `if (...) { ... } else { ... }`, and `while (...) { ... }`, designed for working software engineers accustomed to C, Java, Go, or Rust—and widely adopted in industrial teams such as [Amazon Web Services](/software-development/software-specifications/aws-formal-methods/).

Crucially, PlusCal is not a separate file format. The algorithm sits inside a TLA+ block comment `(* ... *)` within a standard `.tla` module. Running the **`pcal.trans`** translator (via the TLA+ Toolbox, VS Code extension, or CLI) deterministically generates the corresponding TLA+ specification directly below the comment, leaving user-defined constants, helper operators, invariants, and temporal properties outside the translation block untouched.

```mermaid
flowchart LR
    Src["TLA+ Module (.tla)"] --> Comment["PlusCal Block (* --algorithm ... *)"]
    Src --> Props["Invariants & Temporal Properties"]
    Comment -->|"pcal.trans"| Trans["Generated TLA+ (Init, Actions, Next, Spec)"]
    Trans --> SANY["SANY Parser & Semantic Checker"]
    Props --> SANY
    SANY --> TLC["TLC Explicit-State Model Checker"]
    SANY --> Apalache["Apalache SMT Symbolic Checker"]
    SANY --> TLAPS["TLAPS Interactive Proof System"]
    TLC --> Trace["Counterexample Trace (Mapped to pc Labels)"]
    Apalache --> Trace
    TLAPS --> Proof["Unbounded Machine-Checked Proof"]
```

## 2. Labels as Explicit Atomicity Boundaries & Program-Counter Translation

In concurrent algorithms, **granularity of atomicity** determines which interleavings are possible—and therefore which race conditions exist. PlusCal makes atomicity explicit and mandatory through **labels**.

Every label `L` marks the beginning of an **atomic action** whose body runs sequentially until control reaches the next label (or `Done`). To keep translation well-defined and prevent hidden multi-step mutations inside a single atomic transition, `pcal.trans` enforces structural labeling rules:

- A variable may be assigned **at most once** within a single label (unless combined via a simultaneous multi-assignment `x := e1 || y := e2`).
- Every `while` loop header must carry a label so loop iterations are discrete TLA+ steps rather than unboundedly nested substitutions.
- Every `call` and `return` statement must be followed by a label so stack frames transition cleanly across actions.

For a multiprocess algorithm with process set \(P\), global variables \(G\), and per-process local variables \(L_p\), the translator synthesizes a program-counter function `pc` mapping each process \(p \in P\) to its current label (or `"Done"` upon termination). A label \(\ell\) in process \(p\) with guard \(g(p)\), state update \(U_\ell(p)\), and successor label \(\ell_{\text{next}}\) compiles into a TLA+ action of the form:

$$
A_\ell(p) \triangleq (\text{pc}[p] = \text{"}\ell\text{"}) \land g(p) \land U_\ell(p) \land (\text{pc}' = [\text{pc}\ \text{EXCEPT}\ ![p] = \text{"}\ell_{\text{next}}\text{"}]) \land \text{UNCHANGED}\ \text{untouched}_\ell
$$

The translator then assembles each process action as the disjunction of its labels, the global next-state relation as the existential disjunction over all processes, and a stuttering termination disjunct so completed executions do not trigger spurious TLC deadlock errors:

$$
\text{Next} \triangleq \left(\exists p \in P : \bigvee_{\ell \in \text{Labels}(p)} A_\ell(p)\right) \lor \text{Terminating}
$$

$$
\text{Terminating} \triangleq \left(\forall p \in P : \text{pc}[p] = \text{"Done"}\right) \land \text{UNCHANGED}\ \text{vars}
$$

Because `pcal.trans` computes \(\text{untouched}_\ell\) automatically for every label, it eliminates the most common class of manual TLA+ authoring mistakes—omitting a variable from `UNCHANGED`—while keeping the generated TLA+ transparent enough to inspect during debugging or formal proof.

## 3. Nondeterminism, Fair Concurrency & Subroutines

Real distributed and concurrent systems exhibit choices and scheduling behaviors that deterministic programming languages cannot express directly. PlusCal embeds TLA+'s nondeterminism and temporal fairness directly into imperative syntax:

- **Nondeterministic branching (`either ... or`):** Models environment choices such as message loss, node crashes, or arbitrary client requests. Every branch is explored exhaustively by TLC.
- **Bounded choice (`with (x \in S)`):** Nondeterministically selects an element \(x\) from any TLA+ set expression \(S\). If \(S\) is empty, the enclosing action is **disabled** (blocking until \(S\) becomes nonempty), making `with` ideal for modeling message reception from a network bag or set.
- **Synchronization (`await P`):** Blocks the current atomic step unless predicate \(P\) holds. Placing an `await` inside a labeled action means the entire atomic action is enabled only when \(P\) is true—preventing partial execution before the guard is satisfied.
- **Process fairness:**
  - `process`: No fairness assumption; the scheduler may permanently starve the process (useful for modeling crash-stop failures).
  - `fair process`: Conjoins **weak fairness** \(\text{WF}_{\text{vars}}(\text{proc}(p))\) to `Spec`, guaranteeing that if process \(p\) remains continuously enabled, it eventually takes a step. Individual labels can also be annotated (`lbl:+` for strong fairness, `lbl:-` to opt out of fairness).
  - `fair+ process`: Conjoins **strong fairness** \(\text{SF}_{\text{vars}}(\text{proc}(p))\), guaranteeing progress even when a process is repeatedly enabled and disabled by contending peers.
- **Macros vs. procedures:** A `macro` is purely syntactic expansion (cannot contain labels or recursion), keeping atomic actions concise. A `procedure` supports recursion and labeled multi-step bodies by automatically introducing a `stack` variable (a sequence of call records storing saved local variables and return `pc` labels) manipulated by `call` and `return`.

## 4. Worked Example: Peterson's Mutual Exclusion in PlusCal (C-Syntax)

The following self-contained TLA+ module specifies **Peterson's two-process mutual exclusion algorithm** in PlusCal C-syntax. Separating `a1`, `a2`, `a3`, `cs`, and `a4` into distinct labels models fine-grained shared-memory interleavings where each read or write is a separate atomic step:

```tla
---------------------------- MODULE Peterson ----------------------------
EXTENDS Integers

(* --algorithm Peterson {
  variables flag = [i \in {0, 1} |-> FALSE], turn = 0;

  fair process (proc \in {0, 1}) {
    ncs: while (TRUE) {
      a1: flag[self] := TRUE;
      a2: turn := 1 - self;
      a3: await ~flag[1 - self] \/ turn = self;
      cs: skip; \* Critical section
      a4: flag[self] := FALSE;
    }
  }
} *)
\* BEGIN TRANSLATION (excerpt of pcal.trans output)
VARIABLES flag, turn, pc

vars == << flag, turn, pc >>
ProcSet == ({0, 1})

Init ==
  /\ flag = [i \in {0, 1} |-> FALSE]
  /\ turn = 0
  /\ pc = [self \in ProcSet |-> "ncs"]

a2(self) ==
  /\ pc[self] = "a2"
  /\ turn' = 1 - self
  /\ pc' = [pc EXCEPT ![self] = "a3"]
  /\ UNCHANGED flag

a3(self) ==
  /\ pc[self] = "a3"
  /\ ~flag[1 - self] \/ turn = self
  /\ pc' = [pc EXCEPT ![self] = "cs"]
  /\ UNCHANGED << flag, turn >>

proc(self) == ncs(self) \/ a1(self) \/ a2(self) \/ a3(self) \/ cs(self) \/ a4(self)
Next == \E self \in {0, 1} : proc(self)
Spec == Init /\ [][Next]_vars /\ \A self \in {0, 1} : WF_vars(proc(self))
\* END TRANSLATION

\* Safety: both processes are never simultaneously in the critical section.
MutualExclusion == ~(pc[0] = "cs" /\ pc[1] = "cs")

\* Liveness: every process attempting entry eventually enters the critical section.
StarvationFreedom ==
  \A i \in {0, 1} : (pc[i] = "a1") ~> (pc[i] = "cs")
=========================================================================
```

Notice how cleanly the two layers cooperate:

- `a2(self)` and `a3(self)` illustrate `pcal.trans` synthesizing the `pc` guard, the next `pc` value, the `await` enabling condition, and the exact `UNCHANGED` variables.
- Declaring `fair process` automatically appends `\A self \in {0, 1} : WF_vars(proc(self))` to `Spec`, which is required for TLC to verify `StarvationFreedom`.
- If a label is removed—merging `a1` and `a2` into one atomic step—the model becomes coarser; keeping them separate forces TLC to verify every race condition between setting `flag[self]` and yielding `turn`.

## 5. Choosing Between PlusCal and Raw TLA+

PlusCal and raw TLA+ target the same verification engine, so the choice is strictly about **modeling clarity**:

| Dimension | PlusCal | Raw TLA+ |
| :--- | :--- | :--- |
| **Control Flow** | Excels at sequential phases, loops, call stacks, and lock/retry algorithms | Better for flat, event-driven state machines without a fixed step order |
| **Message-Driven Protocols** | Awkward when nodes react to arbitrary message types in any order (forces a single `while (TRUE) { either ... }`) | Natural fit: each message handler is a top-level action disjunct in `Next` |
| **State-Space Size** | Synthesized `pc` (and `stack`) adds state variables that can enlarge TLC's state graph if labels are over-fragmented | Minimal state variables; no program counter unless explicitly needed |
| **Refinement & Composition** | Refinement mappings must account for synthesized `pc` values | Cleanest for abstract high-level specifications and multi-layer refinement proofs |
| **Onboarding Curve** | Low barrier for engineers used to C/Java/Go pseudocode (highlighted in [AWS's formal methods report](/software-development/software-specifications/aws-formal-methods/)) | Steeper initial syntax shift, but more concise once fluent in action logic |

A common industrial pattern is to prototype sequential or thread-based algorithms (such as storage-engine recovery, lock managers, or two-phase commit coordinators) in **PlusCal**, while writing abstract reactive specifications (such as Paxos, Raft, or network consistency models) directly in **TLA+**.

## Primary Paper (PDF)

Use the arrows, click the left/right edges of a page, or focus the viewer and press `←` / `→` to browse the paper ([local PDF](/pdfs/pluscal_2009_lamport.pdf), [canonical PDF](https://lamport.azurewebsites.net/pubs/pluscal.pdf)):

{{< pdf-slides src="/pdfs/pluscal_2009_lamport.pdf" title="The PlusCal Algorithm Language (Leslie Lamport, ICTAC 2009)" aspect="17/22" >}}

## Lineage & Cross-References

- **Foundations:** PlusCal compiles directly to [TLA+](/software-development/software-specifications/tla-plus/) and inherits the action-based temporal semantics of [The Temporal Logic of Actions (1994)](/software-development/software-specifications/temporal-logic-of-actions/) and Lamport's earlier work on [Time, Clocks, and the Ordering of Events (1978)](/software-development/software-specifications/time-clocks-ordering/) (see also [Leslie Lamport — 2013 Turing Award](/computer-science/turing/2013-leslie-lamport/)).
- **Industrial Adoption:** In [How Amazon Web Services Uses Formal Methods (2015)](/software-development/software-specifications/aws-formal-methods/), AWS engineers reported that PlusCal C-syntax dramatically accelerated onboarding for S3 and EBS teams—a pattern echoed in [Industrial Use of TLA+](/software-development/software-specifications/tla-plus-industrial-use/) across Microsoft Azure Storage (uncovering a power-failure data-loss bug in lock-free Paxos ring reconfiguration), Dropbox (modeling two-phase commit and distributed deadlock detection), and rapid half-day practitioner bug discoveries.
- **Verification Backends & Alternatives:** Translated PlusCal modules can be verified with TLC or symbolically via [Apalache](/software-development/software-specifications/apalache-symbolic-model-checking/), while unbounded decidable proofs and executable protocol extraction are explored in [Ivy](/software-development/software-specifications/ivy/). See the full [Software Specifications Timeline](/software-development/software-specifications/timeline/) for historical context.

## Primary References

| Type | Source | Link |
| :--- | :--- | :--- |
| Primary Paper (ICTAC 2009) | Leslie Lamport, *The PlusCal Algorithm Language*, LNCS vol. 5684, pp. 36–60 | [Canonical PDF](https://lamport.azurewebsites.net/pubs/pluscal.pdf) · [Local PDF](/pdfs/pluscal_2009_lamport.pdf) |
| Official Hub | Leslie Lamport, *The PlusCal Algorithm Language* Home Page | [pluscal.html](https://lamport.azurewebsites.net/tla/pluscal.html) |
| C-Syntax Manual | Leslie Lamport, *A PlusCal User's Manual — C-Syntax* | [c-manual.pdf](https://lamport.azurewebsites.net/tla/c-manual.pdf) |
| P-Syntax Manual | Leslie Lamport, *A PlusCal User's Manual — P-Syntax* | [p-manual.pdf](https://lamport.azurewebsites.net/tla/p-manual.pdf) |
| Industrial Experience (2015) | Chris Newcombe et al., *How Amazon Web Services Uses Formal Methods*, CACM 58(4) | [AWS Formal Methods](/software-development/software-specifications/aws-formal-methods/) · [ACM DL](https://dl.acm.org/doi/10.1145/2699417) |
| Parent Specification Language | Leslie Lamport, *Specifying Systems: The TLA+ Language and Tools* (2002) | [TLA+ Deep Dive](/software-development/software-specifications/tla-plus/) · [book.html](https://lamport.azurewebsites.net/tla/book.html) |
