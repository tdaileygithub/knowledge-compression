---
title: "1975 — Allen Newell & Herbert A. Simon: Physical Symbol Systems and Heuristic Search"
linkTitle: "(1975) Newell & Simon — Symbols & Heuristic Search"
weight: 1975
date: 2026-12-20
description: "1975 ACM A.M. Turing Award: Allen Newell and Herbert A. Simon's foundational work in artificial intelligence, cognitive psychology, list processing, and the Physical Symbol System Hypothesis."
domains: ["Computer Science"]
tags: ["turing-award", "artificial-intelligence", "cognitive-science", "heuristic-search"]
timeline:
  id: "turing-1975"
  timelines: ["turing"]
  date: "1975"
  display_date: "1975"
  era: "Foundations of Programming, Compilers & Theory (1966–1975)"
  milestone: "Newell & Simon: Physical Symbol Systems & Search"
  builds_on: ["turing-1969", "turing-1971"]
---

## Executive Summary

**Allen Newell** and **Herbert A. Simon** jointly received the 1975 **A.M. Turing Award** for basic contributions to **artificial intelligence**, the **psychology of human cognition**, and **list processing**. Together with J. C. Shaw at RAND and Carnegie Tech (later Carnegie Mellon University), they built the **Logic Theorist** (1956)—widely considered the first working AI program, which proved 38 of the first 52 theorems of Whitehead and Russell's *Principia Mathematica*—and the **General Problem Solver (GPS)** (1957).

In their landmark Turing Award lecture, *Computer Science as Empirical Inquiry: Symbols and Search* (published in 1976), Newell and Simon argued that computer science is an **empirical science** whose experimental artifacts are programs and machines. They distilled two decades of AI and cognitive science research into two sweeping laws of qualitative structure: the **Physical Symbol System Hypothesis** and the **Heuristic Search Hypothesis**.

## Conceptual Architecture

Newell and Simon's **Means-Ends Analysis** (at the heart of the General Problem Solver) iteratively reduces the difference between the current state and the goal state by selecting operators and spawning subgoals when preconditions are unmet.

```mermaid
flowchart TD
    Start["Current State s & Goal State g"] --> Diff["Compute Difference d = diff(s, g)"]
    Diff -->|"d = 0 (Goal Reached)"| Done["Return Solution Path"]
    Diff -->|"d != 0"| Select["Select Relevant Operator op from Difference Table"]
    Select --> Pre{"Are Preconditions of op Satisfied in s?"}
    Pre -->|"Yes"| Apply["Apply op -> New State s'"]
    Apply --> Start
    Pre -->|"No"| Sub["Spawn Subgoal: Transform s -> Precondition(op)"]
    Sub --> Start
```

## Original Paper (PDF)

Use the arrows, click the left/right edges of a page, or focus the viewer and press `←` / `→` to browse the original paper ([local PDF](/pdfs/turing_1975_allen_newell_herbert_simon.pdf), [canonical PDF](https://raw.githubusercontent.com/sysu/mirror-turing-lectures/master/1975-Computer%20science%20as%20empirical%20inquiry_%20symbols%20and%20search-.pdf)):

{{< pdf-slides src="/pdfs/turing_1975_allen_newell_herbert_simon.pdf" title="Computer Science as Empirical Inquiry: Symbols and Search (Newell & Simon, 1975 Turing Award Lecture)" aspect="17/22" >}}

## Core Technical & Mathematical Contributions

### 1. The Physical Symbol System Hypothesis (PSSH)

In *Computer Science as Empirical Inquiry*, Newell and Simon defined a **Physical Symbol System** as a physical machine that manipulates collections of **symbols** (physical patterns) organized into **expressions** (symbol structures) using a finite set of processes (creation, modification, reproduction, and destruction) to produce new expressions over time. They stated the **Physical Symbol System Hypothesis**:

> *A physical symbol system has the necessary and sufficient means for general intelligent action.*

- **Necessity:** Any entity exhibiting general intelligence—human or artificial—must, at an appropriate level of abstraction, be an instance of a physical symbol system.
- **Sufficiency:** Any physical symbol system of sufficient size and organization can be programmed to exhibit general intelligence.

This hypothesis provided the philosophical and architectural backbone of symbolic AI ("GOFAI") and cognitive architectures such as **Soar** and **ACT-R**, while sparking decades of productive scientific debate with connectionist and embodied AI paradigms.

### 2. The Heuristic Search Hypothesis and Means-Ends Analysis

While physical symbol systems define the *medium* of intelligence, **heuristic search** defines its *mechanism*. Newell and Simon formulated the **Heuristic Search Hypothesis**:

> *The solutions to problems are represented as symbol structures. A physical symbol system exercises its intelligence in problem solving by search—that is, by generating and progressively modifying symbol structures until it produces a solution structure.*

Because real-world state spaces grow exponentially (\(O(b^d)\)), blind generate-and-test is infeasible. In the **General Problem Solver (GPS)**, Newell, Shaw, and Simon introduced **means-ends analysis**: given a current state \(s\), a goal state \(g\), and a set of operators \(\mathcal{O}\), the system computes a symbolic difference \(\Delta(s, g)\), indexes a table of differences to find an operator \(o \in \mathcal{O}\) that reduces \(\Delta\), and recursively establishes subgoals to satisfy \(o\)'s preconditions.

### 3. List Processing Languages (IPL)

To implement the Logic Theorist and GPS on 1950s hardware built for numerical arrays, Newell, Shaw, and Simon invented **IPL (Information Processing Language)** (1956)—the first **list-processing** programming language. IPL introduced linked lists, dynamic memory allocation from a free-space list, recursion via an explicit pushdown stack, and property lists (association lists). These ideas directly influenced John McCarthy's design of Lisp (1958–1960).

### 4. Bounded Rationality and Human Problem Solving

Bridging computer science and cognitive psychology, Newell and Simon used **think-aloud verbal protocols** to compare human problem-solving traces directly against computer simulations, culminating in *Human Problem Solving* (1972). Combined with Simon's theory of **bounded rationality** and **satisficing** (which earned Simon the 1978 Nobel Memorial Prize in Economic Sciences), their work modeled intelligence as adaptive search under finite memory and time constraints.

## Lasting Impact

- **Automated Planning & Heuristic Search:** Means-ends analysis directly inspired STRIPS (1971), modern automated planners, and heuristic search algorithms (A\*, alpha-beta pruning, Monte Carlo Tree Search).
- **Cognitive Science & Architectures:** Newell and Simon co-founded cognitive science as an interdisciplinary field; Newell's **Soar** architecture and Simon's production-system models remain benchmarks in computational cognitive modeling.
- **List Processing & Data Structures:** Linked lists, stacks, and dynamic symbol tables pioneered in IPL became standard primitives across all of computer science.

## Primary References

- Newell, Allen, & Simon, Herbert A. (1976). *Computer Science as Empirical Inquiry: Symbols and Search* (1975 ACM Turing Award Lecture). *Communications of the ACM*, 19(3), 113–126. [DOI: 10.1145/360018.360022](https://doi.org/10.1145/360018.360022)
- Newell, Allen, & Simon, Herbert A. (1956). *The Logic Theory Machine: A Complex Information Processing System*. *IRE Transactions on Information Theory*, 2(3), 61–79.
- Newell, Allen, Shaw, J. C., & Simon, Herbert A. (1959). *Report on a General Problem-Solving Program*. *Proceedings of the International Conference on Information Processing (UNESCO)*, pp. 256–264.
- Newell, Allen, & Simon, Herbert A. (1972). *Human Problem Solving*. Prentice-Hall.
