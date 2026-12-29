---
title: "Time, Clocks, and the Ordering of Events in a Distributed System (Lamport, 1978)"
linkTitle: "(1978) Time, Clocks & Distributed Ordering"
weight: 1978
date: 2026-12-29
description: "Deep dive into Leslie Lamport's 1978 CACM paper defining the happened-before causal partial order, logical clocks, total ordering, distributed mutual exclusion, physical clock synchronization bounds, and replicated state machines."
domains:
  - "Software Development"
tags:
  - "software-specifications"
  - "distributed-systems"
  - "formal-methods"
  - "state-machines"
  - "logical-clocks"
timeline:
  id: "lamport-time-clocks-1978"
  timelines:
    - "software-specifications"
  date: "1978-07"
  display_date: "Jul 1978"
  era: "Axiomatic Logic & Distributed Ordering (1969–1981)"
  milestone: "Time, Clocks, and the Ordering of Events in a Distributed System"
  builds_on: []
---

Published in the July 1978 issue of *Communications of the ACM* (Vol. 21, No. 7, pp. 558–565), **Leslie Lamport**'s *Time, Clocks, and the Ordering of Events in a Distributed System* is one of the foundational papers of computer science. In eight remarkably compact pages, Lamport reframed time in distributed computing as a **causal partial order**, introduced **logical clocks**, derived a general **replicated state machine** construction via total event ordering, and proved quantitative bounds for **physical clock synchronization**—laying the conceptual groundwork for both modern distributed consensus and his later specification language [TLA+](/software-development/software-specifications/tla-plus/) (see also our [Leslie Lamport 2013 Turing Award overview](/computer-science/turing/2013-leslie-lamport/)).

## Executive Summary

On a single computer, a shared hardware clock imposes a natural total order on every instruction. In a distributed system—defined by Lamport as a collection of distinct processes where message transmission delay is **not negligible** compared to the time between local events—asking "which of two events happened first?" using wall-clock time is physically ill-posed. Independent quartz oscillators drift apart, and network latencies vary unpredictably.

Lamport resolved this by separating **logical causality** from **physical time**:

1. **Causal Partial Order (\( \to \)):** Define "happened before" strictly through local program order and message send/receive chains—analogous to causal light cones in Einstein's special relativity.
2. **Logical Clocks & Total Order (\( \Rightarrow \)):** Assign monotonically increasing integer timestamps satisfying the **Clock Condition**, then break ties by process ID to obtain a globally consistent total order over all events.
3. **Replicated State Machines:** Feed totally ordered commands into identical deterministic state machines at every node, turning any centralized state machine into a distributed algorithm (demonstrated on distributed mutual exclusion).
4. **Physical Clock Synchronization:** When causality also flows *outside* the network (e.g., a phone call between users), synchronize continuous physical clocks within a provable skew bound \( \varepsilon \approx d(2\kappa\tau + \xi) \) to eliminate external ordering anomalies.

## Core Concepts & Notation

| Symbol / Term | Formal Definition / Meaning |
| :--- | :--- |
| \( a \to b \) | **Happened-before** strict partial order: \( a \) causally precedes \( b \) |
| \( a \parallel b \) | **Concurrency**: neither \( a \to b \) nor \( b \to a \) holds |
| \( C_i(a),\ C(a) \) | **Logical clock** value assigned by process \( P_i \) to event \( a \) |
| **IR1, IR2** | Local increment and message-timestamp update rules implementing logical clocks |
| \( a \Rightarrow b \) | **Total ordering** extending \( \to \) via deterministic process-ID tie-breaking (\( \prec \)) |
| \( T_m : P_i \) | Resource request from process \( P_i \) carrying logical timestamp \( T_m \) |
| \( C_i(t) \) | Continuous **physical clock** reading of \( P_i \) at Newtonian physical time \( t \) |
| **PC1** (\( \kappa \)) | Bounded physical clock drift rate: \( \lvert dC_i(t)/dt - 1 \rvert < \kappa \) |
| **PC2** (\( \varepsilon \)) | Bounded physical clock skew: \( \lvert C_i(t) - C_j(t) \rvert < \varepsilon \) |
| \( \mu,\ \xi,\ \tau,\ d \) | Minimum transit delay, unpredictable delay bound, message period, and network diameter |

## 1. The Partial Ordering: Happened-Before & Space-Time Diagrams

Lamport models a distributed system as a finite collection of processes \( P_1, \dots, P_N \), where each process consists of a totally ordered sequence of discrete **events** (local computation steps, sending a message, or receiving a message). Rather than assuming a global clock, Lamport defines the **happened-before** relation \( \to \) as the smallest relation on the set of events satisfying three axioms:

1. **Program order:** If \( a \) and \( b \) are events in the same process \( P_i \) and \( a \) comes before \( b \), then \( a \to b \).
2. **Message causality:** If \( a \) is the sending of a message by one process and \( b \) is the receipt of that same message by another process, then \( a \to b \).
3. **Transitivity:** If \( a \to b \) and \( b \to c \), then \( a \to c \).

Assuming no event can precede itself (\( a \not\to a \)), \( \to \) is an **irreflexive (strict) partial order**. Two distinct events \( a \) and \( b \) are **concurrent**, written \( a \parallel b \), if neither can causally influence the other:

$$
a \parallel b \iff (a \not\to b) \land (b \not\to a)
$$

Lamport explicitly invokes **special relativity** through **space-time diagrams**: processes run vertically along the time axis while messages travel diagonally across space and time. In this view, \( a \to b \) holds if and only if there is a directed causal path from \( a \) to \( b \) moving forward along process timelines and message arrows—precisely analogous to \( b \) lying inside the future light cone of \( a \). Importantly, \( a \to b \) captures *potential* causality: \( a \) *could* have influenced \( b \), even if \( b \) did not actually depend on \( a \)'s payload.

## 2. Logical Clocks, the Clock Condition & Total Ordering

To represent causal precedence numerically without physical time, each process \( P_i \) maintains a **logical clock** \( C_i \), a function assigning a number \( C_i(a) \) to each event \( a \) in \( P_i \). The system-wide clock \( C \) is defined by \( C(b) = C_j(b) \) whenever \( b \) occurs in \( P_j \). A valid system of logical clocks must satisfy the **Clock Condition**:

$$
\forall a, b:\quad a \to b \implies C(a) < C(b)
$$

By induction on the definition of \( \to \), the Clock Condition holds if and only if two local conditions hold:

- **C1 (Local monotonicity):** If \( a \) and \( b \) are events in \( P_i \) and \( a \) precedes \( b \), then \( C_i(a) < C_i(b) \).
- **C2 (Message monotonicity):** If \( a \) is the sending of message \( m \) by \( P_i \) and \( b \) is the receipt of \( m \) by \( P_j \), then \( C_i(a) < C_j(b) \).

Lamport gives two simple **Implementation Rules** that guarantee C1 and C2:

- **IR1:** Each process \( P_i \) increments \( C_i \) between any two successive local events.
- **IR2:** (a) If event \( a \) is the sending of message \( m \) by \( P_i \), then \( m \) carries timestamp \( T_m = C_i(a) \). (b) Upon receiving \( m \), process \( P_j \) advances its clock so that it is at least its current value and strictly greater than \( T_m \):

$$
C_j \leftarrow \max(C_j, T_m) + 1
$$

### Why the Converse Fails

Crucially, the Clock Condition is a **one-way implication**:

$$
C(a) < C(b) \not\implies a \to b
$$

Two concurrent events \( a \parallel b \) can easily receive distinct scalar timestamps \( C(a) < C(b) \). In the diagram below, \( e_1 \) on \( P_1 \) has \( C(e_1) = 1 \) and \( e_4 \) on \( P_3 \) has \( C(e_4) = 2 \), yet \( e_1 \parallel e_4 \) because no causal chain connects them until \( P_2 \)'s message arrives at \( e_5 \).

```mermaid
sequenceDiagram
    participant P1 as Process P1 (C1)
    participant P2 as Process P2 (C2)
    participant P3 as Process P3 (C3)

    Note over P1: e1: Local send (C1 = 1)
    Note over P3: e3: Local step (C3 = 1)
    P1->>P2: m1 (Tm = 1)
    Note over P2: e2: max(0, 1) + 1 = 2
    Note over P3: e4: Local step (C3 = 2, concurrent with e1 & e2)
    P2->>P3: m2 (Tm = 2)
    Note over P3: e5: max(2, 2) + 1 = 3 (e1 -> e2 -> e5)
```

Scalar Lamport clocks therefore preserve causality but cannot *detect* concurrency—a limitation that later motivated **Vector Clocks** (independently introduced by Fidge and Mattern in 1988), which replace each integer with an \( N \)-element vector satisfying the biconditional \( a \to b \iff V(a) < V(b) \).

### Extending to a Total Order

Although \( \to \) is only a partial order, any system of logical clocks satisfying C1 and C2 can be extended to a strict **total order** \( \Rightarrow \) over all events by fixing an arbitrary strict total order \( \prec \) on process identifiers (e.g., \( P_1 \prec P_2 \prec \dots \prec P_N \)):

$$
a \Rightarrow b \iff \bigl(C_i(a) < C_j(b)\bigr) \lor \bigl(C_i(a) = C_j(b) \land P_i \prec P_j\bigr)
$$

Because \( a \to b \implies C(a) < C(b) \implies a \Rightarrow b \), the relation \( \Rightarrow \) is a valid linear extension of \( \to \). Note that \( \Rightarrow \) is **not unique**: choosing different clock increments or a different tie-breaking order \( \prec \) produces a different total order consistent with causality.

## 3. Worked Protocol: Distributed Mutual Exclusion & Replicated State Machines

To demonstrate the power of the total order \( \Rightarrow \), Lamport solves the **distributed mutual exclusion** problem without a central coordinator. A fixed set of \( N \) processes share a single resource, subject to three requirements:

1. **Mutual Exclusion:** A process holding the resource must release it before it can be granted to another process.
2. **Causal Fairness:** Different requests must be granted in the causal order in which they are made (\( a \to b \implies a \) is granted before \( b \)).
3. **Progress (Liveness):** If every process that is granted the resource eventually releases it, then every request is eventually granted.

Assuming reliable, FIFO point-to-point channels between every pair of processes and no process crashes, each process \( P_i \) maintains a local **request queue** ordered by \( \Rightarrow \), initially containing a single dummy request \( T_0 : P_0 \) (where \( P_0 \) initially holds the resource and \( T_0 \) is less than any initial clock value).

### The Five Protocol Rules

1. **Request:** To request the resource, \( P_i \) sends a message `request` \( (T_m : P_i) \) to every other process and inserts \( T_m : P_i \) into its own request queue (where \( T_m \) is the message's logical timestamp).
2. **Receive Request & Acknowledge:** When \( P_j \) receives `request` \( (T_m : P_i) \), it places \( T_m : P_i \) in its request queue and sends a timestamped `acknowledgment` back to \( P_i \).
3. **Release:** To release the resource, \( P_i \) removes any \( T_m : P_i \) from its request queue and sends a timestamped `release` message to every other process.
4. **Receive Release:** When \( P_j \) receives `release` from \( P_i \), it removes any \( T_m : P_i \) from its request queue.
5. **Grant Condition:** Process \( P_i \) is granted the resource when both conditions hold simultaneously:
   - **(i)** There is a request \( T_m : P_i \) in \( P_i \)'s queue that is ordered before every other request in its queue according to \( \Rightarrow \).
   - **(ii)** \( P_i \) has received a message from *every* other process \( P_j \) with a timestamp strictly greater than \( T_m \).

### Correctness & Generalization to State Machine Replication

Why does Rule 5 guarantee mutual exclusion? Because channels are FIFO and logical clocks are monotonically increasing (IR1–IR2), once \( P_i \) has received a message from every \( P_j \) timestamped later than \( T_m \), \( P_i \) is guaranteed to have already received *every* `request` sent by any \( P_j \) with timestamp \( \le T_m \). Hence, if \( T_m : P_i \) is at the head of \( P_i \)'s queue, it is strictly earlier in \( \Rightarrow \) than every other outstanding request in the entire system. Two processes cannot both hold the minimum request simultaneously. Each critical section entry requires \( 3(N - 1) \) messages (\( N - 1 \) requests, \( N - 1 \) acknowledgments, \( N - 1 \) releases).

Lamport then makes a sweeping architectural leap: **the same mechanism implements any arbitrary distributed state machine.** Let \( \mathcal{M} = (S, \mathcal{C}, \delta, s_0) \) be a deterministic state machine with state set \( S \), command set \( \mathcal{C} \), transition function \( \delta : S \times \mathcal{C} \to S \), and initial state \( s_0 \). Every process keeps a local copy of \( \mathcal{M} \) and broadcasts timestamped commands. A process executes command \( c \) (with timestamp \( T_c \)) as soon as it has received a message timestamped later than \( T_c \) from every other process, processing commands in \( \Rightarrow \) order. Because every replica applies the exact same sequence of commands to the same deterministic \( \delta \), all replicas remain in identical states.

Lamport explicitly warns that this 1978 protocol is **not fault-tolerant**: a single crashed process stops sending acknowledgments and halts the entire system. Solving fault-tolerant **State Machine Replication (SMR)** became the driving problem of his subsequent decade, leading to the **Byzantine Generals Problem** (1982) and **Paxos** (1989/1998).

## 4. Anomalous Behavior & Physical Clock Synchronization

Even with a valid total order \( \Rightarrow \), logical clocks can produce **anomalous behavior** when causality travels *outside* the computer network. Suppose user \( A \) submits request \( a \) to \( P_i \), then telephones user \( B \), who submits request \( b \) to \( P_j \). In the physical world, \( a \) caused \( b \), yet no network message links \( a \) to \( b \)—so \( a \not\to b \) inside the system, and logical clocks may assign \( C(b) < C(a) \), granting \( b \) before \( a \).

To prevent external anomalies, Lamport introduces the **Strong Clock Condition** over the extended set of all physical events \( \mathcal{E} \): \( a \to b \implies C(a) < C(b) \) even when causal links leave the network. Rather than requiring every external interaction to carry a timestamp, Lamport shows how to achieve this with synchronized **physical clocks**.

Let \( C_i(t) \) denote the continuous, differentiable reading of process \( P_i \)'s physical clock at Newtonian time \( t \). Lamport requires two conditions:

- **PC1 (Bounded drift rate):** There exists a constant \( \kappa \ll 1 \) (typically \( \kappa \le 10^{-6} \) for crystal-controlled clocks) such that for all \( i \) and \( t \):

$$
\left|\frac{dC_i(t)}{dt} - 1\right| < \kappa
$$

- **PC2 (Bounded skew):** There exists a small constant \( \varepsilon \) such that for all \( i, j \) and \( t \):

$$
|C_i(t) - C_j(t)| < \varepsilon
$$

If any external causal chain between two system events takes at least \( \mu_{\text{ext}} \) seconds of physical time, then no anomalous ordering can occur provided:

$$
\frac{\varepsilon}{1 - \kappa} \le \mu_{\text{ext}}
$$

### Physical Clock Synchronization Algorithm & Bound

To maintain PC2 across a network without ever stepping a clock backward (preserving monotonicity), Lamport adapts IR1 and IR2 to physical time:

- **IR1':** For each \( i \), if \( P_i \) does not receive a message at physical time \( t \), then \( C_i \) runs continuously satisfying PC1.
- **IR2':** When \( P_i \) sends message \( m \) at physical time \( t \), it attaches \( T_m = C_i(t) \). Upon receiving \( m \) at physical time \( t' \), \( P_j \) advances its clock using the known minimum transmission delay \( \mu_m \ge 0 \):

$$
C_j(t') \leftarrow \max\bigl(C_j(t'),\, T_m + \mu_m\bigr)
$$

Let every message have total transit delay \( \nu_m = \mu_m + \xi_m \), where \( \xi_m \le \xi \) is the unpredictable delay component. Suppose the communication graph is strongly connected with diameter \( d \), and along every directed edge a message is sent at least once every \( \tau \) seconds. Lamport proves that for all \( t \ge t_0 + \tau d \) (assuming \( \kappa \ll 1 \) and \( \mu + \xi \ll \tau \)), the maximum skew between any two physical clocks is bounded by:

$$
|C_i(t) - C_j(t)| < \varepsilon \approx d(2\kappa\tau + \xi)
$$

This theorem anticipates modern clock-synchronization protocols—from NTP to Google Spanner's TrueTime—by quantifying exactly how drift (\( \kappa \)), heartbeat period (\( \tau \)), network jitter (\( \xi \)), and graph diameter (\( d \)) govern global time uncertainty.

## 5. From 1978 State Machines to TLA and TLA+

The 1978 paper's deepest methodological legacy extends beyond clocks: it established **state machines executing totally ordered discrete steps** as the canonical mathematical model of distributed systems. Once a distributed algorithm is viewed as a state transition system whose executions are sequences of states (behaviors), verifying correctness reduces to proving **safety** invariants (such as mutual exclusion) and **liveness** properties (such as eventual grant) over all legal interleavings.

```mermaid
flowchart LR
    TC["Time, Clocks & Ordering (1978)"] --> SMR["Replicated State Machines (SMR)"]
    TC --> Sync["Physical Clock Bounds (PC1, PC2)"]
    SMR --> Cons["Fault-Tolerant Consensus (Byzantine 1982, Paxos 1989)"]
    SMR --> TLA["TLA: Temporal Logic of Actions (1994)"]
    TLA --> TLAPlus["TLA+ & TLC / TLAPS (1999)"]
```

Over the following two decades, Lamport distilled this state-machine worldview into [The Temporal Logic of Actions (1994)](/software-development/software-specifications/temporal-logic-of-actions/) and [TLA+ (1999)](/software-development/software-specifications/tla-plus/), where every distributed protocol is specified directly as \( \text{Init} \land \Box[\text{Next}]_v \land L \).

## Primary Paper (PDF)

Use the arrows, click the left/right edges of a page, or focus the viewer and press `←` / `→` to browse the paper ([local PDF](/pdfs/turing_2013_leslie_lamport.pdf), [canonical PDF](https://www.microsoft.com/en-us/research/wp-content/uploads/2016/12/Time-Clocks-and-the-Ordering-of-Events-in-a-Distributed-System.pdf)):

{{< pdf-slides src="/pdfs/turing_2013_leslie_lamport.pdf" title="Time, Clocks, and the Ordering of Events in a Distributed System (Leslie Lamport, 1978)" aspect="17/22" >}}

## Lineage & Cross-References

- **Chronological context:** See the [Software Specifications Timeline](/software-development/software-specifications/timeline/) for how Lamport (1978) sits alongside [Pnueli's Temporal Logic of Programs (1977)](/software-development/software-specifications/temporal-logic-of-programs/) and [Hoare's Communicating Sequential Processes (1978)](/software-development/software-specifications/communicating-sequential-processes/).
- **Direct descendants in formal specification:** [The Temporal Logic of Actions (1994)](/software-development/software-specifications/temporal-logic-of-actions/), [TLA+ (1999)](/software-development/software-specifications/tla-plus/) (which includes a complete executable TLA+ specification of Lamport logical clocks), and [Paxos Made EPR (2017)](/software-development/software-specifications/paxos-made-epr/).
- **Broader career overview:** [Leslie Lamport — 2013 ACM A.M. Turing Award](/computer-science/turing/2013-leslie-lamport/).

## Primary References

| Type | Source | Link |
| :--- | :--- | :--- |
| Primary Paper (1978) | Leslie Lamport, *Time, Clocks, and the Ordering of Events in a Distributed System*, CACM 21(7), pp. 558–565 | [Microsoft Research](https://www.microsoft.com/en-us/research/publication/time-clocks-ordering-events-distributed-system/) · [Canonical PDF](https://www.microsoft.com/en-us/research/wp-content/uploads/2016/12/Time-Clocks-and-the-Ordering-of-Events-in-a-Distributed-System.pdf) · [Local PDF](/pdfs/turing_2013_leslie_lamport.pdf) |
| Vector Clocks (1988–1989) | Colin J. Fidge, *Timestamps in Message-Passing Systems That Preserve the Partial Ordering* (ACSC 1988); Friedemann Mattern, *Virtual Time and Global States of Distributed Systems* (1989) | [Mattern (1989) ETH Zurich](https://vs.inf.ethz.ch/publ/papers/VirtTimeGlobStates.pdf) |
| State Machine Survey (1990) | Fred B. Schneider, *Implementing Fault-Tolerant Services Using the State Machine Approach: A Tutorial*, ACM Computing Surveys 22(4) | [ACM Digital Library](https://dl.acm.org/doi/10.1145/98163.98167) |
| Fault-Tolerant Consensus | Leslie Lamport, *The Part-Time Parliament* (Paxos), ACM TOCS 16(2), 1998 | [ACM Digital Library](https://dl.acm.org/doi/10.1145/279227.279229) |
| Temporal Logic of Actions (1994) | Leslie Lamport, *The Temporal Logic of Actions*, ACM TOPLAS 16(3), pp. 872–923 | [Author PDF](https://lamport.azurewebsites.net/pubs/lamport-actions.pdf) |
| Related Site Note | Leslie Lamport — 2013 ACM A.M. Turing Award | [2013-leslie-lamport.md](/computer-science/turing/2013-leslie-lamport/) |
