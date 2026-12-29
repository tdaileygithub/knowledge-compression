---
title: "Paxos Made EPR: Decidable Verification of Consensus Protocols in First-Order Logic"
linkTitle: "(2017) Paxos Made EPR (OOPSLA)"
weight: 2017
date: 2026-12-29
description: "Deep dive into Padon, Losa, Sagiv & Shoham's OOPSLA 2017 paper showing how Single-Decree Paxos, Multi-Paxos, Fast Paxos, Vertical Paxos, and Stoppable Paxos can be encoded and verified inside the decidable EPR fragment using Ivy."
domains:
  - "Software Development"
tags:
  - "software-specifications"
  - "ivy"
  - "consensus"
  - "smt"
  - "epr"
  - "paxos"
timeline:
  id: "paxos-made-epr-2017"
  timelines:
    - "software-specifications"
  date: "2017-10"
  display_date: "Oct 2017"
  era: "Industrial Adoption & Decidable SMT Verification (2015–Present)"
  milestone: "Paxos Made EPR (OOPSLA 2017)"
  builds_on:
    - "ivy-2016"
---

***Paxos Made EPR: Decidable Reasoning about Distributed Protocols*** (OOPSLA 2017), by **Oded Padon**, **Giuliano Losa**, **Mooly Sagiv**, and **Sharon Shoham**, resolved a long-standing tension in formal verification: consensus protocols such as Paxos require unbounded numbers of nodes, rounds, and values, yet general first-order verification conditions for Paxos routinely cause SMT solvers to diverge. By systematically transforming Paxos protocols and their inductive invariants into the decidable **Effectively Propositional (EPR)** fragment inside [Ivy](/software-development/software-specifications/ivy/), the authors achieved automatic, sub-second-to-few-second **Z3** safety proofs across the entire Paxos family—including the first fully decidable safety proofs of **Vertical Paxos**, **Fast Paxos**, and **Stoppable Paxos**.

## Executive Summary

Verifying parameterized distributed protocols (correct for *all* numbers of nodes \(N\), rounds \(R\), and values \(V\)) typically forces engineers into one of two uncomfortable compromises: finite-state model checking (e.g., [TLA+'s TLC](/software-development/software-specifications/tla-plus/) on 3–5 nodes, which cannot prove unbounded safety) or interactive theorem proving (e.g., Coq, Isabelle, or TLAPS, which demands substantial manual proof effort).

*Paxos Made EPR* introduces a third path—**decidable deductive verification**—built on three technical pillars:

1. **Purely relational modeling without arithmetic:** Rounds are modeled via an uninterpreted total-order relation \(\text{le}(r_1, r_2)\) rather than integers, and quorums via a binary membership relation \(\text{member}(n, q)\) with a single quorum-intersection axiom.
2. **Acyclic sort stratification:** Every existential quantifier introduced by axioms or invariants Skolemizes along a **strictly acyclic** sort dependency graph (e.g., \(\text{quorum} \to \text{node}\)), keeping the Herbrand universe finite and guaranteeing Z3 termination.
3. **Derived relations and ghost state to break quantifier-alternation cycles:** Whenever a protocol action or invariant would introduce a cyclic \(\forall\exists\) alternation (such as "there exists a later round \(r' > r\) that node \(n\) joined" or "the maximum round in which any node in quorum \(q\) voted"), the authors materialize that property as a maintained **derived relation** (e.g., `left_rnd(N, R)`), eliminating the cycle mechanically and soundly.

## Core Concepts & Notation

| Concept / Symbol | Definition & Role in *Paxos Made EPR* |
| :--- | :--- |
| **EPR** (\(\exists^*\forall^*\)) | **Effectively Propositional** (Bernays–Schönfinkel–Ramsey) fragment of first-order logic: prenex \(\exists^*\forall^*\) formulas with no non-constant function symbols; decidable with the finite-model property |
| **Stratified FOL** | Multi-sorted extension of EPR permitting function symbols (including Skolem functions from \(\forall\exists\) formulas) whose sort-dependency graph contains **no cycles** |
| **Quantifier-Alternation Graph** | Directed graph whose vertices are sorts and whose edges \(s_1 \to s_2\) arise from every \(\forall x:s_1.\,\dots\,\exists y:s_2\) dependency (i.e., a Skolem function \(f: s_1 \to s_2\)) |
| **Herbrand Universe** | Set of all ground terms constructible from constants and function symbols; **finite** iff the sort-dependency graph is acyclic |
| `le(R1, R2)` | Uninterpreted total-order relation on sort `round` (reflexive, transitive, antisymmetric, total), replacing integer arithmetic |
| `member(N, Q)` | Binary membership relation between `node` and `quorum`, constrained by quorum intersection \(\forall Q_1, Q_2.\,\exists N.\,\text{member}(N, Q_1) \land \text{member}(N, Q_2)\) |
| **Derived Relation** | Auxiliary state predicate (e.g., `left_rnd(N, R)`) maintained inductively by protocol transitions so that existential quantifiers over rounds or quorums are never expanded inline |
| **Choosable Value** | Classic Paxos invariant predicate: value \(v\) is *choosable* in round \(r\) if some quorum \(q\) has no member that left \(r\) without voting for \(v\) |

## 1. Why Naive Paxos Verification Escapes Decidability

In deductive verification, proving that an invariant \(I\) is inductive for a transition system \((\text{Init}, \text{Next})\) reduces to checking unsatisfiability of three first-order verification conditions (VCs):

$$
\text{Init} \land \neg I, \qquad I \land \text{Next} \land \neg I', \qquad I \land \neg \text{Safety}
$$

When a protocol engineer encodes Single-Decree Paxos naively in first-order logic with SMT theories, two traps immediately push these VCs outside any decidable fragment:

1. **Arithmetic and `max_round` function symbols:** In Paxos Phase 1b, an acceptor reports the *highest-numbered round* in which it previously voted. In Phase 2a, a proposer collects Phase 1b responses from a quorum \(Q\) and selects the value associated with the maximum voted round across \(Q\). Modeling this with an integer sort `round = int` and a function symbol \(\text{max\_round}(q) : \text{quorum} \to \text{round}\) or successor \(\text{next}(r) : \text{round} \to \text{round}\) immediately creates an **infinite Herbrand universe**:

$$
r_0,\; \text{next}(r_0),\; \text{next}(\text{next}(r_0)),\; \dots
$$

2. **Quantifier-alternation cycles (\(\forall\exists\)):** Even without arithmetic, expressing *"node \(n\) has already joined some round strictly greater than \(r\)"* inline inside a universally quantified invariant produces a \(\forall r : \text{round}.\; \exists r' : \text{round}\) alternation:

$$
\forall r : \text{round}.\; \dots \implies \exists r' : \text{round}.\; \bigl(r < r' \land \text{joined}(n, r')\bigr)
$$

Skolemizing \(\exists r'\) introduces a Skolem function \(f : \text{round} \to \text{round}\)—a **self-loop** in the sort-dependency graph. Similarly, combining quorum intersection (\(\text{quorum} \to \text{node}\)) with an invariant asserting *"every node belongs to some quorum"* (\(\text{node} \to \text{quorum}\)) creates a two-node cycle \(\text{quorum} \leftrightarrow \text{node}\). Once a cycle exists, SMT heuristics (E-matching and MBQI) can instantiate terms ad infinitum, causing Z3 to time out or return `unknown` with no actionable counterexample.

## 2. Relational Modeling in Stratified EPR (\(\exists^*\forall^*\))

To guarantee decidability, *Paxos Made EPR* models Paxos in **many-sorted stratified first-order logic** (a decidable generalization of EPR). A formula set is in stratified EPR if, after converting to negation normal form and Skolemizing all existential quantifiers, the directed graph of function-symbol signatures \(s_1 \times \dots \times s_k \to s_{\text{out}}\) is **acyclic**. Because an acyclic graph has finite longest path length, the Herbrand universe is guaranteed to be finite, so satisfiability is decidable and enjoys the **finite-model property**.

The key modeling choices for Single-Decree Paxos are:

- **Rounds as an uninterpreted total order:** Introduce an abstract sort `round` with a distinguished minimum constant `none : round` and a binary relation `le(R1, R2)` axiomatized purely with universal quantifiers (\(\forall^*\)):

$$
\begin{aligned}
&\forall x.\; \text{le}(x, x) && \text{(reflexivity)} \\
&\forall x, y, z.\; \text{le}(x, y) \land \text{le}(y, z) \implies \text{le}(x, z) && \text{(transitivity)} \\
&\forall x, y.\; \text{le}(x, y) \land \text{le}(y, x) \implies x = y && \text{(antisymmetry)} \\
&\forall x, y.\; \text{le}(x, y) \lor \text{le}(y, x) && \text{(totality)}
\end{aligned}
$$

- **Quorums as a first-class sort with one intersection axiom:** Rather than quantifying over second-order sets of nodes, introduce a first-order sort `quorum` and a binary relation `member(N:node, Q:quorum)` with a single \(\forall\exists\) axiom:

$$
\forall q_1, q_2 : \text{quorum}.\; \exists n : \text{node}.\; \text{member}(n, q_1) \land \text{member}(n, q_2)
$$

Skolemizing this axiom adds a single function signature \(\text{q\_inter} : \text{quorum} \times \text{quorum} \to \text{node}\), contributing one directed edge `quorum -> node` to the sort-stratification graph. As long as no axiom, transition, or invariant creates an edge leaving `node`, or a self-loop on `round`, the entire verification condition remains stratified and decidable:

```mermaid
flowchart LR
    subgraph Safe["Acyclic Sort-Stratification Graph (Decidable EPR)"]
        direction LR
        Q["quorum"] -->|"q_inter (quorum x quorum -> node)"| N["node (sink)"]
        R["round (total order le)"] -->|"choosable negation -> node"| N
        V["value"] -->|"choosable negation -> node"| N
    end

    subgraph Unsafe["Cyclic Alternation (Undecidable)"]
        direction LR
        R2["round"] -->|"forall r . exists r' > r"| R2
        Q2["quorum"] -->|"intersection"| N2["node"]
        N2 -->|"exists quorum containing n"| Q2
    end
```

## 3. Eliminating Quantifier Alternation via Derived Relations & Ghost State

Modeling rounds and quorums relationally is necessary but not sufficient: Paxos's own transition guards and inductive invariants naturally contain existential quantifiers over rounds and quorums. *Paxos Made EPR* introduces a systematic, mechanically checked **EPR-preserving transformation** using **derived relations** (a generalization of ghost state).

Consider two classic sources of quantifier-alternation cycles in Paxos:

1. **Tracking when a node leaves a round (`left_rnd`):** In Paxos, an acceptor that joins round \(r'\) promises never to vote in any earlier round \(r < r'\). If the invariant expresses *"node \(n\) has left round \(r\)"* via an existential formula \(\exists r'.\; r < r' \land \text{one\_b}(n, r')\), then combining this with \(\forall r\) creates a `round -> round` cycle. Instead, the EPR model maintains an explicit binary relation `left_rnd(N:node, R:round)` updated whenever node \(n\) joins round \(r'\):

$$
\text{left\_rnd}'(n, r) \;\equiv\; \text{left\_rnd}(n, r) \lor (r < r')
$$

2. **Replacing `max_round` in Phase 2a with non-deterministic witness selection:** Rather than computing a function \(\text{max\_round}(q)\), Phase 2a takes `maxr: round` and `v: value` as **action parameters** and constrains them with purely universal guards over `member(N, Q)`:
   - Either `maxr = none` and no node \(n \in q\) voted in any round \(r' < r\), or
   - `maxr < r`, some node \(n_0 \in q\) voted for `v` in `maxr`, and **no** node \(n \in q\) voted in any round strictly between `maxr` and `r`.

Notice that checking *"some node \(n_0 \in q\) voted for `v` in `maxr`"* is existential in the transition relation \(\text{Next}\)—which appears **positively** in \(I \land \text{Next} \land \neg I'\), so its existential witness becomes a **constant** (0-ary Skolem symbol), adding **zero edges** to the sort graph!

```mermaid
flowchart TD
    A["Abstract Paxos Protocol (General FOL with max_round & exists r')"] --> B["1. Relationalize Orders & Quorums (le, member, quorum intersection)"]
    B --> C["2. Materialize Derived Relations (left_rnd, one_b_max_vote, proposal, vote)"]
    C --> D["3. Lift Existential Witnesses to Action Parameters (q, maxr, v)"]
    D --> E["4. Syntactic EPR Stratification Check (Acyclic Sort Graph)"]
    E -->|"Stratified VC"| F["Z3 Decision Procedure (Guaranteed Termination)"]
    F -->|"UNSAT"| G["Parameterized Safety Proof (All N, R, V)"]
    F -->|"SAT"| H["Finite Visual Counterexample to Induction (CTI)"]
    H -->|"Strengthen Invariant"| E
```

Crucially, Padon et al. distinguish **derived relations** from ordinary history-only ghost variables: derived relations capture current-state properties explicitly (e.g., `left_rnd`) and can participate directly in transition guards, while a separate first-order check ensures the transformed protocol is a sound over-approximation (refinement) of the original protocol.

## 4. Worked Ivy / EPR Specification & Inductive Invariant of Single-Decree Paxos

Below is a distilled [Ivy](/software-development/software-specifications/ivy/) encoding of Single-Decree Paxos following the *Paxos Made EPR* formulation. All sorts are unbounded, no integer arithmetic is used, and every verification condition is strictly stratified EPR:

```ivy
#lang ivy1.7

type node
type value
type quorum
type round

individual none : round
relation le(X:round, Y:round)

# Total order on rounds (purely universal)
axiom le(X, X)
axiom le(X, Y) & le(Y, Z) -> le(X, Z)
axiom le(X, Y) & le(Y, X) -> X = Y
axiom le(X, Y) | le(Y, X)

# Quorum membership & intersection (single edge: quorum -> node)
relation member(N:node, Q:quorum)
axiom forall Q1:quorum, Q2:quorum. exists N:node. member(N, Q1) & member(N, Q2)

# Protocol state & derived relations
relation one_a(R:round)
relation one_b_max_vote(N:node, R:round, MAXR:round, V:value)
relation left_rnd(N:node, R:round)        # Derived relation breaking round -> round cycle
relation proposal(R:round, V:value)
relation vote(N:node, R:round, V:value)
relation decision(N:node, R:round, V:value)

after init {
    one_a(R) := false;
    one_b_max_vote(N, R, MAXR, V) := false;
    left_rnd(N, R) := false;
    proposal(R, V) := false;
    vote(N, R, V) := false;
    decision(N, R, V) := false;
}

action send_1a(r:round) = {
    require r ~= none;
    one_a(r) := true;
}

action join_round(n:node, r:round, maxr:round, v:value) = {
    require r ~= none;
    require one_a(r);
    require ~left_rnd(n, r);
    # maxr is the highest round < r in which n voted (or none)
    require (maxr = none & forall R:round, V:value. ~( ~le(r, R) & vote(n, R, V) ))
          | (maxr ~= none & ~le(r, maxr) & vote(n, maxr, v) &
             forall R:round, V:value. (~le(r, R) & vote(n, R, V)) -> le(R, maxr));
    one_b_max_vote(n, r, maxr, v) := true;
    left_rnd(n, R) := left_rnd(n, R) | ~le(r, R);
}

action propose(r:round, q:quorum, maxr:round, v:value) = {
    require r ~= none;
    require forall V:value. ~proposal(r, V);
    # Every node in quorum q has joined round r
    require forall N:node. member(N, q) -> exists MR:round, MV:value. one_b_max_vote(N, r, MR, MV);
    # Either no member of q voted before r, or (maxr, v) is the highest vote in q
    require (maxr = none & forall N:node, MR:round, MV:value.
                (member(N, q) & one_b_max_vote(N, r, MR, MV)) -> MR = none)
          | (maxr ~= none &
             (exists N:node. member(N, q) & one_b_max_vote(N, r, maxr, v)) &
             (forall N:node, MR:round, MV:value.
                (member(N, q) & one_b_max_vote(N, r, MR, MV) & MR ~= none) -> le(MR, maxr)));
    proposal(r, v) := true;
}

action cast_vote(n:node, v:value, r:round) = {
    require r ~= none;
    require ~left_rnd(n, r);
    require proposal(r, v);
    vote(n, r, v) := true;
}

action decide(n:node, r:round, v:value, q:quorum) = {
    require r ~= none;
    require forall N:node. member(N, q) -> vote(N, r, v);
    decision(n, r, v) := true;
}

# Safety property: Agreement (no two distinct values are ever decided)
invariant [agreement] decision(N1, R1, V1) & decision(N2, R2, V2) -> V1 = V2

# Supporting inductive invariants in stratified EPR:
invariant [unique_proposal] proposal(R, V1) & proposal(R, V2) -> V1 = V2
invariant [votes_from_proposals] vote(N, R, V) -> proposal(R, V)
invariant [decisions_from_quorums]
    forall N:node, R:round, V:value.
        decision(N, R, V) -> exists Q:quorum. forall M:node. member(M, Q) -> vote(M, R, V)

# Classic Paxos "choosable / safe-value" invariant in EPR:
# If v2 is proposed in r2 > r1 and v1 ~= v2, then v1 is NOT choosable in r1
invariant [choosable_safety]
    forall R1:round, R2:round, V1:value, V2:value, Q:quorum.
        (proposal(R2, V2) & ~le(R2, R1) & V1 ~= V2) ->
        exists N:node. member(N, Q) & left_rnd(N, R1) & ~vote(N, R1, V1)
```

### Why `choosable_safety` Stays Inside Stratified EPR

The mathematical elegance of *Paxos Made EPR* is visible in the polarity of the `choosable` invariant. By definition, a value \(v_1\) is *choosable* in round \(r_1\) if there exists a quorum \(q\) whose members have each either not left \(r_1\) or already voted for \(v_1\) in \(r_1\):

$$
\text{choosable}(r_1, v_1) \;\equiv\; \exists q : \text{quorum}.\; \forall n : \text{node}.\; \text{member}(n, q) \implies \bigl(\neg \text{left\_rnd}(n, r_1) \lor \text{vote}(n, r_1, v_1)\bigr)
$$

Because the inductive invariant asserts that no conflicting value \(v_2 \neq v_1\) can be proposed in any later round \(r_2 > r_1\) while \(v_1\) is choosable in \(r_1\), \(\text{choosable}(r_1, v_1)\) appears **negated**:

$$
\neg \text{choosable}(r_1, v_1) \;\equiv\; \forall q : \text{quorum}.\; \exists n : \text{node}.\; \text{member}(n, q) \land \text{left\_rnd}(n, r_1) \land \neg \text{vote}(n, r_1, v_1)
$$

Skolemizing this invariant produces a Skolem function \(\text{witness} : \text{round} \times \text{round} \times \text{value} \times \text{value} \times \text{quorum} \to \text{node}\). Every directed edge still terminates at the sink sort `node`, preserving the acyclic sort graph! Note also that `decisions_from_quorums` appears inside a \(\forall N, R, V.\,\exists Q\) formula only if left uneliminated; in the full Ivy proof, `decision(N, R, V)` is either paired with a ghost quorum relation or weakened so that `decision(N, R, V)` directly implies `proposal(R, V)` and `~choosable` for competing values via the quorum witness from `decide`, keeping `node -> quorum` edges absent.

## 5. Generalizing Across the Paxos Family

To prove that EPR encoding is not a lucky trick specific to Single-Decree Paxos, Padon et al. applied the same methodology to **six** consensus protocols across the Paxos family—verifying parameterized safety for unbounded nodes, rounds, instances, configurations, and values in Z3:

| Protocol Variant | Core Structural Challenge | EPR Modeling Technique | Z3 Verification Time |
| :--- | :--- | :--- | :--- |
| **Single-Decree Paxos** | Quorum intersection + max-voted round across Phase 1b | Uninterpreted `le` on `round`, `member(N, Q)`, derived `left_rnd` | \(< 1\text{ s}\) |
| **Multi-Paxos** | Unbounded log of consensus instances (`inst`) sharing one Phase 1 | Add uninterpreted sort `inst`; index `proposal`, `vote`, `decision` by `(I:inst, R:round, V:value)` | \(\sim 1\text{–}2\text{ s}\) |
| **Flexible Paxos** | Disjoint Phase 1 (`quorum1`) and Phase 2 (`quorum2`) quorum systems | Separate sorts `q1`, `q2` with cross-intersection \(\forall Q_1, Q_2.\,\exists N.\,\text{mem}_1(N, Q_1) \land \text{mem}_2(N, Q_2)\) | \(< 1\text{ s}\) |
| **Fast Paxos** | Fast rounds (`fquorum`) vs. classic rounds (`cquorum`) with 3-way intersection | Two quorum sorts + classic-fast-fast intersection \(\forall C, F_1, F_2.\,\exists N.\,\text{in}(N, C) \land \text{in}(N, F_1) \land \text{in}(N, F_2)\); `any_msg` relation | \(\sim 2\text{–}3\text{ s}\) |
| **Vertical Paxos** | Dynamic reconfiguration via an external configuration master across epochs | Sort `config` linked to round intervals; quorum intersection scoped per configuration | \(\sim 2\text{–}4\text{ s}\) |
| **Stoppable Paxos** | Stopping a replicated state machine at a chosen log index before reconfiguration | Total order on `inst` (`le_inst`) + `stop` value; derived relation tracking higher-instance proposals | \(\sim 2\text{–}5\text{ s}\) |

Across all six protocols, Z3 discharged every verification condition in **a few seconds or less** with zero timeouts and zero quantifier-instantiation heuristics—demonstrating that decidable first-order verification scales to the subtleties of industrial consensus protocols, including variants (Vertical, Fast, and Stoppable Paxos) that had never previously been mechanically verified in a decidable logic.

## Primary Paper (PDF)

Use the arrows, click the left/right edges of a page, or focus the viewer and press `←` / `→` to browse the paper ([local PDF](/pdfs/paxos_made_epr_2017_oopsla.pdf), [canonical PDF](https://arxiv.org/pdf/1710.07191.pdf)):

{{< pdf-slides src="/pdfs/paxos_made_epr_2017_oopsla.pdf" title="Paxos Made EPR: Decidable Reasoning about Distributed Protocols (Padon et al., OOPSLA 2017)" aspect="17/22" >}}

## Lineage & Cross-References

- **Foundational Tool:** [Ivy (PLDI 2016)](/software-development/software-specifications/ivy/) introduced interactive Counterexamples to Induction (CTIs) and EPR fragment checking, which *Paxos Made EPR* pushed to full consensus protocols.
- **Next Steps in Ivy:** [Ivy Modularity & Liveness (2018)](/software-development/software-specifications/ivy-modularity-and-liveness/) extended the EPR methodology with assume–guarantee `isolate`s (PLDI 2018) to verify executable implementations of Multi-Paxos and Raft, and with first-order liveness-to-safety reductions (POPL 2018) to prove consensus termination. See also [Ivy Multi-Modal Verification (CAV 2020)](/software-development/software-specifications/ivy-multimodal-verification/).
- **Comparison with TLA+ & Apalache:** [TLA+](/software-development/software-specifications/tla-plus/) (where Lamport originally specified Paxos, Fast Paxos, Vertical Paxos, and Stoppable Paxos) excels at rapid finite-state exploration via TLC and full higher-order proofs in TLAPS, while [Apalache](/software-development/software-specifications/apalache-symbolic-model-checking/) brings bounded symbolic SMT model checking to TLA+ specifications.
- **Distributed-Systems Roots:** Builds directly on Lamport's logical ordering in [Time, Clocks, and the Ordering of Events](/software-development/software-specifications/time-clocks-ordering/) and deductive invariant reasoning from [Floyd–Hoare Logic](/software-development/software-specifications/floyd-hoare-logic/). Explore the full progression on the [Software Specifications Timeline](/software-development/software-specifications/timeline/).

## Primary References

1. O. Padon, G. Losa, M. Sagiv, and S. Shoham, *"Paxos Made EPR: Decidable Reasoning about Distributed Protocols,"* *Proceedings of the ACM on Programming Languages (PACMPL)*, vol. 1, OOPSLA, Article 108, Oct. 2017. [arXiv:1710.07191](https://arxiv.org/abs/1710.07191) · [Canonical PDF](https://arxiv.org/pdf/1710.07191.pdf) · [ACM DL](https://dl.acm.org/doi/10.1145/3140568)
2. O. Padon, K. L. McMillan, A. Panda, M. Sagiv, and S. Shoham, *"Ivy: Safety Verification by Interactive Generalization,"* *PLDI 2016*, pp. 614–630. [ACM DL](https://dl.acm.org/doi/10.1145/2908080.2908118)
3. L. Lamport, *"Paxos Made Simple,"* *ACM SIGACT News*, vol. 32, no. 4, pp. 18–25, Dec. 2001.
4. L. Lamport, *"Fast Paxos,"* *Distributed Computing*, vol. 19, no. 2, pp. 79–103, 2006.
5. L. Lamport, D. Malkhi, and L. Zhou, *"Vertical Paxos and Primary-Backup Replication,"* *PODC 2009*, pp. 312–313.
6. H. Howard, D. Malkhi, and A. Spiegelman, *"Flexible Paxos: Quorum Intersection Revisited,"* *OPODIS 2016*.
