---
title: "The Temporal Logic of Actions (TLA): Stuttering Invariance & Refinement Mappings"
linkTitle: "(1994) The Temporal Logic of Actions (TLA)"
weight: 1994
date: 2026-12-29
description: "Deep dive into Leslie Lamport's 1994 ACM TOPLAS paper defining TLA: actions as primed/unprimed predicates, stuttering invariance, why the next-state operator breaks refinement, existential hiding, and refinement as logical implication."
domains:
  - "Software Development"
tags:
  - "software-specifications"
  - "tla-plus"
  - "temporal-logic"
  - "formal-methods"
  - "refinement"
timeline:
  id: "tla-1994"
  timelines:
    - "software-specifications"
  date: "1994-05"
  display_date: "May 1994"
  era: "Temporal & Relational Specification Languages (1994–2009)"
  milestone: "The Temporal Logic of Actions (TLA)"
  builds_on:
    - "pnueli-temporal-logic-1977"
    - "lamport-time-clocks-1978"
---

In May 1994, **Leslie Lamport** published ***The Temporal Logic of Actions*** in *ACM Transactions on Programming Languages and Systems* (TOPLAS 16(3), pp. 872–923), establishing the formal logical foundation for [TLA+](/software-development/software-specifications/tla-plus/). Rather than inventing another programming notation with a separate temporal property language bolted on top, Lamport unified programs, specifications, and properties inside a single minimalist logic whose defining principle is **stuttering invariance**—making hierarchical system refinement nothing more than **logical implication**.

## Executive Summary

Before TLA, formal verification of concurrent systems suffered from a persistent split: systems were written in operational languages (guarded commands, process calculi, or state-transition diagrams), while properties were written in [linear temporal logic (LTL)](/software-development/software-specifications/temporal-logic-of-programs/). Even worse, standard LTL's next-state operator (\( \bigcirc \)) broke top-down refinement: a concrete implementation taking two internal steps for every single abstract step violated the abstract specification's next-state assertions.

Lamport resolved both obstacles in one stroke:

1. **Actions replace the next-state operator:** State transitions are written directly as Boolean predicates over unprimed (current-state) and primed (next-state) variables, always guarded by a stuttering disjunct \( [A]_f \triangleq A \lor (f' = f) \).
2. **One logic for systems and properties:** A system specification is a temporal formula \( \text{Init} \land \Box[\text{Next}]_v \land L \). Checking that a system satisfies a property \( P \) or implements a higher-level specification \( \Pi_{\text{spec}} \) is simply proving validity of an implication: \( \Pi_{\text{impl}} \implies \Pi_{\text{spec}} \).
3. **Existential hiding enables modular abstraction:** Internal implementation variables are hidden with temporal existential quantification \( \exists x : F \), discharged in practice by constructing an **Abadi–Lamport refinement mapping**.

## Core Concepts & Notation

| Symbol / Construct | Formal Definition | Meaning in TLA |
| :--- | :--- | :--- |
| **State** (\( s \)) | \( s : \text{Var} \to \text{Val} \) | Assignment of values to all state variables |
| **Behavior** (\( \sigma \)) | \( \langle s_0, s_1, s_2, \dots \rangle \) | Infinite sequence of states representing one execution |
| **State function** (\( f \)) | Expression over unprimed variables | Evaluates to a value \( s\llbracket f \rrbracket \) in a single state \( s \) |
| **Action** (\( A \)) | Boolean predicate over unprimed and primed variables | Evaluates on a step \( \langle s, t \rangle \); \( x \) reads \( s(x) \), \( x' \) reads \( t(x) \) |
| **Stuttering action** (\( [A]_f \)) | \( A \lor (f' = f) \) | Either action \( A \) occurs, or state function \( f \) is unchanged |
| **Non-stuttering action** (\( \langle A \rangle_f \)) | \( A \land (f' \neq f) \) | Dual of \( [A]_f \): action \( A \) occurs and strictly changes \( f \) |
| **Always / Eventually** | \( \Box F \),\; \( \Diamond F \triangleq \neg \Box \neg F \) | \( F \) holds on every suffix / at least one suffix of a behavior |
| **Enabledness** (\( \text{Enabled}\, A \)) | \( s \models \text{Enabled}\, A \iff \exists t : \langle s, t \rangle \models A \) | State predicate true when action \( A \) can be taken from \( s \) |
| **Weak Fairness** (\( \text{WF}_f(A) \)) | \( \Box\Diamond\langle A \rangle_f \lor \Box\Diamond\neg\text{Enabled}\langle A \rangle_f \) | If \( \langle A \rangle_f \) remains continuously enabled, it must eventually occur |
| **Strong Fairness** (\( \text{SF}_f(A) \)) | \( \Box\Diamond\langle A \rangle_f \lor \Diamond\Box\neg\text{Enabled}\langle A \rangle_f \) | If \( \langle A \rangle_f \) is enabled infinitely often, it must eventually occur |
| **Stuttering compression** (\( \natural \sigma \)) | Collapse consecutive identical states in \( \sigma \) | Canonical stutter-free trace; \( \sigma \simeq \tau \iff \natural\sigma = \natural\tau \) |
| **Temporal hiding** (\( \exists x : F \)) | \( \sigma \models \exists x : F \) iff \( \exists \tau \simeq \sigma \) differing only on \( x \) | Hides internal state variable \( x \) while preserving stuttering invariance |

## 1. Why Standard LTL Breaks Hierarchical Refinement

In Amir Pnueli's 1977 [Temporal Logic of Programs](/software-development/software-specifications/temporal-logic-of-programs/), linear temporal logic includes the unary **next-state operator** \( \bigcirc \) ("in the immediately following state"). Suppose an abstract specification states that variable \( x \) starts at \( 0 \) and increments to \( 1 \) in one step:

$$
\Phi_{\text{LTL}} \triangleq (x = 0) \land \bigcirc(x = 1)
$$

Now consider a refined implementation that computes the new value using an internal scratchpad variable \( y \): first it sets \( y \leftarrow x + 1 \) (leaving \( x = 0 \)), and on the next step it copies \( x \leftarrow y \). Its execution sequence projects onto \( (x, y) \) as:

$$
(0, 0) \;\longrightarrow\; (0, 1) \;\longrightarrow\; (1, 1) \;\longrightarrow\; \dots
$$

In state \( s_1 = (0, 1) \), the abstract variable \( x \) is still \( 0 \), so the concrete behavior **violates** \( \bigcirc(x = 1) \). Because \( \bigcirc \) counts discrete ticks of the global step clock, any specification written with \( \bigcirc \) is brittle against changes in granularity, interleaving with other components, or adding internal state.

As Lamport observed in *What Good Is Temporal Logic?* (1983) and formalized in TLA (1994), a specification of an open or refinable system should never distinguish between a behavior \( \sigma \) and a behavior obtained by inserting or removing finite sequences of **stuttering steps** (consecutive states in which the specification's variables do not change). A temporal formula \( F \) is **invariant under stuttering** iff:

$$
\forall \sigma, \tau : \quad (\natural \sigma = \natural \tau) \implies (\sigma \models F \iff \tau \models F)
$$

TLA enforces stuttering invariance **by syntax**: the operator \( \bigcirc \) is abolished altogether.

## 2. Actions, Stuttering Brackets & Canonical Specifications

In TLA, the semantics of a formula is defined over infinite behaviors \( \sigma = \langle s_0, s_1, s_2, \dots \rangle \). An **action** \( A \) is a Boolean formula built from unprimed variables (evaluated in \( s_i \)) and primed variables (evaluated in \( s_{i+1} \)). For example, \( x' = x + 1 \) holds on step \( \langle s_i, s_{i+1} \rangle \) iff \( s_{i+1}(x) = s_i(x) + 1 \).

Writing \( \Box(x' = x + 1) \) directly would forbid stuttering steps where \( x \) remains unchanged—reintroducing the exact flaw of \( \bigcirc \). TLA therefore forbids raw actions from appearing directly as temporal formulas. Instead, an action \( A \) may appear in a temporal formula only wrapped in the **stuttering bracket** \( [A]_f \) (or its dual \( \langle A \rangle_f \) inside fairness operators):

$$
[A]_f \triangleq A \lor (f' = f), \qquad \langle A \rangle_f \triangleq A \land (f' \neq f)
$$

Here \( f \) is typically the tuple of all specification variables \( v = \langle x_1, \dots, x_n \rangle \), so \( v' = v \) means every specification variable keeps its value. The temporal formula \( \Box[A]_v \) asserts that every step \( \langle s_i, s_{i+1} \rangle \) either satisfies \( A \) or leaves \( v \) unchanged.

Because \( \Box[A]_v \) allows finite or infinite stuttering, a complete TLA specification takes the **canonical form**:

$$
\Pi \triangleq \text{Init} \land \Box[\text{Next}]_v \land L
$$

- **\( \text{Init} \)** is a state predicate constraining \( s_0 \).
- **\( \Box[\text{Next}]_v \)** is the **safety** part: every transition is either a legal `Next` action or a stuttering step on \( v \).
- **\( L \)** is the **liveness** part: a conjunction of fairness formulas ruling out behaviors that stutter forever when progress is possible.

Crucially, there is no syntactic boundary between a "program" and a "property": both are TLA formulas. Safety invariance is \( \Pi \implies \Box I \), and progress is \( \Pi \implies (P \leadsto Q) \) where \( P \leadsto Q \triangleq \Box(P \implies \Diamond Q) \).

## 3. Fairness & Liveness in TLA

Because \( \Box[\text{Next}]_v \) permits infinite stuttering, safety alone can never guarantee that a system actually does anything. TLA expresses liveness using **weak fairness** and **strong fairness**, both defined over non-stuttering actions \( \langle A \rangle_f \):

$$
\text{WF}_f(A) \triangleq \Diamond\Box\,\text{Enabled}\langle A \rangle_f \implies \Box\Diamond\langle A \rangle_f \;\equiv\; \Box\Diamond\langle A \rangle_f \lor \Box\Diamond\neg\text{Enabled}\langle A \rangle_f
$$

$$
\text{SF}_f(A) \triangleq \Box\Diamond\,\text{Enabled}\langle A \rangle_f \implies \Box\Diamond\langle A \rangle_f \;\equiv\; \Box\Diamond\langle A \rangle_f \lor \Diamond\Box\neg\text{Enabled}\langle A \rangle_f
$$

Using \( \langle A \rangle_f \) rather than bare \( A \) is essential for two reasons:

1. **Stuttering invariance:** If \( A \) could be satisfied by a stuttering step (\( f' = f \)), a fairness assumption would be sensitive to whether an idle step occurred, breaking invariance under \( \natural \).
2. **Preventing vacuous progress:** Requiring \( \langle A \rangle_f \) ensures that taking the action genuinely advances the state \( f \), rather than discharging fairness with a no-op transition.

Weak fairness is sufficient for independent processes that remain enabled until executed; strong fairness is required when an action is repeatedly enabled and disabled by competing processes (such as acquiring a contended mutex or delivering messages over a lossy channel that succeeds infinitely often).

## 4. Refinement as Implication, Existential Hiding & Refinement Mappings

With stuttering invariance built into the logic, **implementation is logical implication**. A lower-level specification \( \Pi_{\text{impl}} \) implements a higher-level specification \( \Pi_{\text{spec}} \) whenever every behavior allowed by \( \Pi_{\text{impl}} \) is also allowed by \( \Pi_{\text{spec}} \):

$$
\Pi_{\text{impl}} \implies \Pi_{\text{spec}}
$$

In practice, \( \Pi_{\text{spec}} \) may itself use internal state variables \( x \) (for example, an abstract queue or clock state) that do not appear in the interface, while \( \Pi_{\text{impl}} \) uses concrete variables \( y \). TLA hides internal variables using **temporal existential quantification** \( \exists x : F \). Roughly, \( \sigma \models \exists x : F \) holds iff there exists a behavior \( \tau \) such that \( \sigma \) and \( \tau \) are stuttering-equivalent on all variables other than \( x \), and \( \tau \models F \).

```mermaid
flowchart TD
    Impl["Concrete Spec: Init_C and Always([Next_C]_y) and L_C"] --> Map["Refinement Mapping (Substitute x <- x_bar(y))"]
    Map --> InitProof["1. Initiation: Init_C => Init_A[x <- x_bar]"]
    Map --> StepProof["2. Step Simulation: I and Next_C => [Next_A]_x[x <- x_bar]"]
    Map --> LiveProof["3. Liveness: L_C and Safety_C => L_A[x <- x_bar]"]
    InitProof --> Imply["Substituted Implication: Pi_impl => Pi_spec[x <- x_bar]"]
    StepProof --> Imply
    LiveProof --> Imply
    Imply --> Hide["Existential Intro: Pi_impl => Exists x : Pi_spec"]
```

To prove \( \Pi_{\text{impl}} \implies \exists x : \Pi_{\text{spec}} \), one does not reason directly about existential behaviors. Instead, following Abadi and Lamport (*The Existence of Refinement Mappings*, 1991), one exhibits a **refinement mapping**—a state function \( \bar{x} \) expressed in terms of the concrete variables \( y \)—and proves the substituted implication:

$$
\Pi_{\text{impl}} \implies \overline{\Pi}_{\text{spec}} \qquad \text{where } \overline{\Pi}_{\text{spec}} \triangleq \Pi_{\text{spec}}[x \leftarrow \bar{x}]
$$

By the existential introduction rule of TLA (\( F[x \leftarrow \bar{x}] \implies \exists x : F \)), proving the substituted implication immediately establishes \( \Pi_{\text{impl}} \implies \exists x : \Pi_{\text{spec}} \). The proof decomposes into three finite, state-level obligations (aided by an inductive invariant \( I \) of \( \Pi_{\text{impl}} \)):

1. **Initial states:** \( \text{Init}_C \implies \overline{\text{Init}}_A \).
2. **Step simulation:** \( I \land \text{Next}_C \implies [\overline{\text{Next}}_A]_{\bar{x}} \) (concrete internal steps map to stuttering steps \( \bar{x}' = \bar{x} \)).
3. **Liveness preservation:** \( \Pi_{\text{impl}} \implies \overline{L}_A \).

Abadi and Lamport proved that whenever a machine-closed implementation refines a specification, a refinement mapping is guaranteed to exist once the concrete system is augmented with **history variables** (recording past choices) and **prophecy variables** (predicting future nondeterministic choices).

## 5. Worked Example: Refining an Hour Clock with an Hour-Minute Clock

Lamport's signature example in the 1994 TOPLAS paper is a 12-hour clock refined by a more detailed clock tracking both hours and minutes.

### Abstract Specification: The Hour Clock

The abstract clock has a single visible variable \( hr \in \{1, \dots, 12\} \):

$$
\text{HCini} \triangleq hr \in \{1, \dots, 12\}
$$

$$
\text{HCnxt} \triangleq hr' = (hr \bmod 12) + 1
$$

$$
\text{HC} \triangleq \text{HCini} \land \Box[\text{HCnxt}]_{hr} \land \text{WF}_{hr}(\text{HCnxt})
$$

### Concrete Implementation: The Hour-Minute Clock

The concrete clock adds an internal minute counter \( min \in \{0, \dots, 59\} \) and advances one minute per step, rolling the hour over only when \( min = 59 \):

$$
\text{HMCini} \triangleq hr \in \{1, \dots, 12\} \land min \in \{0, \dots, 59\}
$$

$$
\text{HMCnxt} \triangleq
\begin{cases}
min' = min + 1 \land hr' = hr & \text{if } min < 59 \\
min' = 0 \land hr' = (hr \bmod 12) + 1 & \text{if } min = 59
\end{cases}
$$

$$
\text{HMC} \triangleq \text{HMCini} \land \Box[\text{HMCnxt}]_{\langle hr, min \rangle} \land \text{WF}_{\langle hr, min \rangle}(\text{HMCnxt})
$$

```mermaid
flowchart LR
    subgraph Concrete["Concrete Behavior (Hour-Minute Clock)"]
        C0["hr=12, min=58"] -->|"HMCnxt (min < 59)"| C1["hr=12, min=59"]
        C1 -->|"HMCnxt (min = 59)"| C2["hr=1, min=0"]
        C2 -->|"HMCnxt (min < 59)"| C3["hr=1, min=1"]
    end

    subgraph Abstract["Abstract Projection (Hour Clock)"]
        A0["hr=12"] -->|"Stutter (hr' = hr)"| A1["hr=12"]
        A1 -->|"HCnxt (hr' = 1)"| A2["hr=1"]
        A2 -->|"Stutter (hr' = hr)"| A3["hr=1"]
    end

    C0 -.->|"Project hr"| A0
    C1 -.->|"Project hr"| A1
    C2 -.->|"Project hr"| A2
    C3 -.->|"Project hr"| A3
```

### Proof of Refinement: \( (\exists min : \text{HMC}) \implies \text{HC} \)

With the identity refinement mapping \( hr \leftarrow hr \), we verify that \( \text{HMC} \implies \text{HC} \):

1. **Initiation:** \( \text{HMCini} \implies \text{HCini} \) holds trivially since \( hr \in \{1, \dots, 12\} \) is a conjunct of \( \text{HMCini} \).
2. **Step simulation:** Under the inductive invariant \( min \in \{0, \dots, 59\} \), every \( \text{HMCnxt} \) step falls into one of two cases:
   - If \( min < 59 \), then \( hr' = hr \), which satisfies the stuttering disjunct of \( [\text{HCnxt}]_{hr} \).
   - If \( min = 59 \), then \( hr' = (hr \bmod 12) + 1 \), which satisfies \( \text{HCnxt} \) directly.
   Therefore \( \Box[\text{HMCnxt}]_{\langle hr, min \rangle} \implies \Box[\text{HCnxt}]_{hr} \).
3. **Liveness:** Because \( \text{HMCnxt} \) is always enabled and changes \( \langle hr, min \rangle \), weak fairness \( \text{WF}_{\langle hr, min \rangle}(\text{HMCnxt}) \) forces \( \text{HMCnxt} \) to occur infinitely often. Since the well-founded variant \( 59 - min \in \mathbb{N} \) strictly decreases on every minute tick until \( min = 59 \), a rollover step changing \( hr \) must occur infinitely often—establishing \( \Box\Diamond\langle \text{HCnxt} \rangle_{hr} \), and hence \( \text{WF}_{hr}(\text{HCnxt}) \).

Finally, because \( min \) does not occur free in \( \text{HC} \), existential elimination yields \( (\exists min : \text{HMC}) \implies \text{HC} \): hiding the minute hand leaves a valid hour clock.

## Primary Paper (PDF)

Use the arrows, click the left/right edges of a page, or focus the viewer and press `←` / `→` to browse the paper ([local PDF](/pdfs/tla_1994_lamport.pdf), [canonical PDF](https://lamport.azurewebsites.net/pubs/lamport-actions.pdf)):

{{< pdf-slides src="/pdfs/tla_1994_lamport.pdf" title="The Temporal Logic of Actions (Leslie Lamport, ACM TOPLAS 1994)" aspect="17/22" >}}

## Lineage & Cross-References

- **Foundations it builds on:** TLA directly adapts [Pnueli's 1977 Temporal Logic of Programs](/software-development/software-specifications/temporal-logic-of-programs/) by removing \( \bigcirc \) for stuttering invariance, and formalizes the state-machine view of concurrent protocols introduced in Lamport's 1978 [Time, Clocks, and the Ordering of Events](/software-development/software-specifications/time-clocks-ordering/) (see also [Leslie Lamport's 2013 Turing Award overview](/computer-science/turing/2013-leslie-lamport/)).
- **Direct descendants:** Lamport paired TLA with untyped ZF set theory and a module system to create [TLA+](/software-development/software-specifications/tla-plus/) (1999), later adding imperative algorithm authoring via [PlusCal](/software-development/software-specifications/pluscal/) (2009) and SMT-based symbolic checking via [Apalache](/software-development/software-specifications/apalache-symbolic-model-checking/) (2019).
- **Contrasting approaches:** Whereas TLA achieves modularity through stuttering-invariant refinement mappings and temporal hiding, [Ivy](/software-development/software-specifications/ivy/) achieves modular decidable verification through assume–guarantee `isolate`s inside stratified first-order logic (EPR).

## Primary References

| Type | Source | Link |
| :--- | :--- | :--- |
| Primary Paper (1994) | Leslie Lamport, *The Temporal Logic of Actions*, ACM TOPLAS 16(3), pp. 872–923 | [Canonical PDF](https://lamport.azurewebsites.net/pubs/lamport-actions.pdf) · [Local PDF](/pdfs/tla_1994_lamport.pdf) · [ACM DL](https://dl.acm.org/doi/10.1145/177492.177726) |
| Refinement Completeness (1991) | Martín Abadi & Leslie Lamport, *The Existence of Refinement Mappings*, Theoretical Computer Science 82(2), pp. 253–284 | [ScienceDirect](https://www.sciencedirect.com/science/article/pii/030439759190224P) |
| Stuttering Motivation (1983) | Leslie Lamport, *What Good Is Temporal Logic?*, IFIP Congress 1983, pp. 657–668 | [Author Publications](https://lamport.azurewebsites.net/pubs/pubs.html) |
| Reference Book (2002) | Leslie Lamport, *Specifying Systems: The TLA+ Language and Tools* | [Book Page](https://lamport.azurewebsites.net/tla/book.html) |
| Related Deep Dives | Temporal Logic of Programs (1977) · Time, Clocks (1978) · TLA+ (1999) | [LTL](/software-development/software-specifications/temporal-logic-of-programs/) · [Time & Clocks](/software-development/software-specifications/time-clocks-ordering/) · [TLA+](/software-development/software-specifications/tla-plus/) |
