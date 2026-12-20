---
title: "1972 — Edsger W. Dijkstra: Structured Programming, Algorithms, and Concurrency"
linkTitle: "(1972) Edsger W. Dijkstra — Structured Programming"
weight: 1972
date: 2026-12-20
description: "1972 ACM A.M. Turing Award: Edsger W. Dijkstra's foundational contributions to structured programming, shortest-path algorithms, ALGOL compilation, and concurrency."
domains: ["Computer Science"]
tags: ["turing-award", "algorithms", "structured-programming", "concurrency"]
timeline:
  id: "turing-1972"
  timelines: ["turing"]
  date: "1972"
  display_date: "1972"
  era: "Foundations of Programming, Compilers & Theory (1966–1975)"
  milestone: "Edsger W. Dijkstra: Structured Programming & Concurrency"
  builds_on: ["turing-1966", "turing-1967"]
---

## Executive Summary

**Edsger W. Dijkstra** received the 1972 **A.M. Turing Award** for fundamental contributions to programming as a high, intellectual challenge, for eloquent insistence and practical demonstration that programs should be composed correctly rather than merely debugged into correctness, and for illuminating perception of problems at the foundations of program design. Rarely has a single computer scientist shaped so many core subfields simultaneously: **graph algorithms**, **compilers**, **operating systems**, **concurrency**, and **formal verification**.

In his famous 1968 letter *Go To Statement Considered Harmful*, Dijkstra argued that unconstrained jumps destroy the correspondence between static program text and dynamic execution. In his 1972 Turing Award lecture, *The Humble Programmer* (EWD340), he reflected on the "software crisis" brought on by exploding hardware power, famously declaring that *"program testing can be a very effective way to show the presence of bugs, but is hopelessly inadequate for showing their absence."* True mastery, he argued, begins with intellectual humility before the limits of the human mind.

## Conceptual Architecture

Dijkstra's **THE multiprogramming system** (1968) organized an operating system into strict hierarchical layers of abstraction, synchronized via semaphores so each layer could be verified independently.

```mermaid
flowchart TB
    L5["Layer 5: User Programs"] --> L4["Layer 4: Buffering of I/O Devices"]
    L4 --> L3["Layer 3: Operator Console (Virtual Terminals)"]
    L3 --> L2["Layer 2: Drum / Virtual Memory Paging"]
    L2 --> L1["Layer 1: Processor Allocation & Semaphores (P / V)"]
    L1 --> L0["Layer 0: Physical Hardware & Interrupts"]
```

## Original Paper (PDF)

Use the arrows, click the left/right edges of a page, or focus the viewer and press `←` / `→` to browse the original paper ([local PDF](/pdfs/turing_1972_edsger_dijkstra.pdf), [canonical PDF](https://www.cs.utexas.edu/users/EWD/ewd03xx/EWD340.PDF)):

{{< pdf-slides src="/pdfs/turing_1972_edsger_dijkstra.pdf" title="The Humble Programmer (Dijkstra, 1972)" aspect="17/22" >}}

## Core Technical & Mathematical Contributions

### 1. Shortest-Path Algorithm (1959)

In a three-page 1959 paper, *A Note on Two Problems in Connexion with Graphs*, Dijkstra presented both a minimum spanning tree algorithm and his celebrated **single-source shortest-path algorithm** for graphs \(G = (V, E)\) with non-negative edge weights \(w(u, v) \ge 0\).

Maintaining a settled set \(S \subseteq V\) and tentative distance estimates \(d[v]\), the algorithm repeatedly extracts the unsettled vertex \(u \in V \setminus S\) minimizing \(d[u]\) and relaxes each outgoing edge \((u, v)\):

$$
d[v] \leftarrow \min\!\bigl(d[v], \; d[u] + w(u, v)\bigr)
$$

Because edge weights are non-negative, when \(u\) is extracted its distance \(d[u]\) is provably optimal. With a binary heap, the running time is \(O((|V| + |E|) \log |V|)\); with a Fibonacci heap, it improves to \(O(|E| + |V| \log |V|)\).

### 2. ALGOL 60 Compilation and the Shunting-Yard Algorithm

With Jaap Zonneveld, Dijkstra built the first complete **ALGOL 60 compiler** (1960), inventing the **display** mechanism to access non-local variables in nested lexical scopes and the **shunting-yard algorithm** (1961) to parse infix mathematical expressions into Reverse Polish Notation (postfix) in \(O(n)\) time using an operator stack.

### 3. Concurrency, Mutual Exclusion, and Semaphores

In *Cooperating Sequential Processes* (1965) and the **THE** operating system, Dijkstra established the theoretical foundations of concurrent programming:

- **Mutual Exclusion & Dining Philosophers:** Formalized race conditions, deadlock, and starvation, introducing the Dining Philosophers problem and the **Banker's Algorithm** for deadlock avoidance.
- **Semaphores (`P` and `V`):** Defined an atomic integer synchronization primitive \(S\) with two indivisible operations:
  - \(P(S)\) (*proberen*, test/decrement): wait until \(S > 0\), then atomically set \(S \leftarrow S - 1\).
  - \(V(S)\) (*verhogen*, increment): atomically set \(S \leftarrow S + 1\), waking a waiting process.

Semaphores replaced busy-waiting spinlocks with clean blocking synchronization and underpinned monitors, mutexes, and modern OS kernels.

### 4. Structured Programming and Weakest Preconditions

In *Go To Statement Considered Harmful* (1968) and *A Discipline of Programming* (1976), Dijkstra advocated building programs solely from single-entry, single-exit control structures (sequence, selection, iteration) so that program correctness can be proved alongside construction. He formalized this through **predicate transformers**—specifically the **weakest precondition** \(\text{wp}(S, R)\), defined as the weakest condition on the initial state guaranteeing that statement \(S\) terminates in a final state satisfying postcondition \(R\):

$$
\text{wp}(S_1; S_2, \; R) = \text{wp}\bigl(S_1, \; \text{wp}(S_2, R)\bigr)
$$

For an assignment \(x := E\), \(\text{wp}(x := E, R) = R[x \leftarrow E]\), and for a loop, correctness reduces to finding a **loop invariant** and a decreasing **variant function** bounded below.

## Lasting Impact

- **Network Routing & Navigation:** Dijkstra's shortest-path algorithm powers Internet routing protocols (OSPF, IS-IS), GPS navigation, and countless graph engines.
- **Modern Software Engineering:** Structured control flow, layered system architecture, and separation of concerns became universal principles of software design.
- **Concurrent & Distributed Systems:** Semaphores, mutual exclusion, and Dijkstra's later work on **self-stabilization** (1974) remain core pillars of operating systems and distributed computing.

## Primary References

- Dijkstra, Edsger W. (1972). *The Humble Programmer* (1972 ACM Turing Award Lecture, EWD340). *Communications of the ACM*, 15(10), 859–866. [UT Austin EWD340 PDF](https://www.cs.utexas.edu/users/EWD/ewd03xx/EWD340.PDF) · [HTML Transcription](https://www.cs.utexas.edu/users/EWD/transcriptions/EWD03xx/EWD340.html)
- Dijkstra, Edsger W. (1968). *Go To Statement Considered Harmful*. *Communications of the ACM*, 11(3), 147–148. [CWI PDF Scan](https://infocenter.cwi.nl/infocenter/binary/58807/58807A.pdf)
- Dijkstra, Edsger W. (1959). *A Note on Two Problems in Connexion with Graphs*. *Numerische Mathematik*, 1(1), 269–271.
- Dijkstra, Edsger W. (1968). *The Structure of the "THE"-Multiprogramming System*. *Communications of the ACM*, 11(5), 341–346.
