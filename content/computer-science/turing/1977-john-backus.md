---
title: "John Backus (1977): FORTRAN, BNF, and Functional Programming"
linkTitle: "(1977) John Backus — FORTRAN, BNF & FP"
weight: 1977
date: 2026-12-20
description: "How John Backus led the creation of FORTRAN, co-invented Backus–Naur Form (BNF) for formal syntax specification, and challenged imperative programming in his 1977 Turing Award lecture."
domains:
  - "Computer Science"
tags:
  - "turing-award"
  - "programming-languages"
  - "compilers"
  - "functional-programming"
  - "formal-grammars"
timeline:
  id: "turing-1977"
  timelines:
    - "turing"
  date: "1977"
  display_date: "1977"
  era: "Systems, Databases, Algorithms & Complexity (1976–1985)"
  milestone: "John Backus: FORTRAN, BNF & Functional Programming"
  builds_on:
    - "turing-1966"
    - "turing-1971"
---

## Executive Summary

**John Backus** received the 1977 ACM A.M. Turing Award for profound, influential, and lasting contributions to the design of practical high-level programming systems—most notably **FORTRAN**—and for landmark formal procedures for specifying programming language syntax (**Backus–Naur Form**, or BNF).

In the mid-1950s, most programmers believed that high-level algebraic languages could never match hand-crafted assembly code in speed. Backus's IBM team shattered that belief with the 1957 FORTRAN compiler, proving that aggressive static optimization (register allocation, loop optimization, and common-subexpression elimination) could deliver machine-level efficiency from mathematical formulas. Two years later, while specifying ALGOL 58/60, Backus introduced a context-free metalanguage refined by Peter Naur into **BNF**, giving compiler writers a rigorous notation for syntax. Yet in his provocative 1977 Turing Award lecture, *"Can Programming Be Liberated from the von Neumann Style?"*, Backus critiqued the very imperative paradigm he helped popularize, diagnosing the **von Neumann bottleneck** and proposing **FP**, a point-free functional programming system governed by an algebra of programs.

```mermaid
flowchart TB
    subgraph Imp["Imperative Style (von Neumann Bottleneck)"]
        CPU["CPU / Control"] <-->|"Word-at-a-Time Tube"| MEM["Mutable Store (Memory)"]
    end

    subgraph FP["Backus's Functional Style (FP)"]
        OBJ["Objects (Atoms & Sequences)"] --> FUN["Primitive Functions"]
        FUN --> COMB["Functional Forms (Composition, Apply-to-All, Insert)"]
        COMB --> ALG["Algebra of Programs (Equational Laws)"]
    end

    Imp -. "Critique in 1977 Lecture" .-> FP
```

## Original Paper (PDF)

Use the arrows, click the left/right edges of a page, or focus the viewer and press `←` / `→` to browse the original paper ([local PDF](/pdfs/turing_1977_john_backus.pdf), [canonical PDF](https://raw.githubusercontent.com/sysu/mirror-turing-lectures/master/1977-Can%20programming%20be%20liberated%20from%20the%20von%20Neumann%20style___%20a%20functional%20style%20and%20its%20algebra%20of%20programs.pdf)):

{{< pdf-slides src="/pdfs/turing_1977_john_backus.pdf" title="Can Programming Be Liberated from the von Neumann Style? (John Backus, 1977 Turing Award Lecture)" aspect="17/22" >}}

## Core Technical & Mathematical Contributions

### 1. FORTRAN and Optimizing Compilation (1954–1957)

FORTRAN (*FORmula TRANslating system*) for the IBM 704 was the first widely adopted high-level programming language. Backus's team recognized that adoption hinged entirely on compiled code quality, so they pioneered core compiler passes that remain standard today:

- **Control-flow and loop frequency analysis** (even using Monte Carlo simulation of branch frequencies in early drafts),
- **Index-register allocation** via graph-like lifetime analysis, and
- **Strength reduction** inside `DO` loops, converting expensive array address multiplications into pointer increments.

### 2. Backus–Naur Form (BNF)

To describe the syntax of ALGOL unambiguously, Backus introduced a formal metasyntax (equivalent to Chomsky's context-free grammars) using production rules of the form:

$$\langle \text{expr} \rangle ::= \langle \text{term} \rangle \mid \langle \text{expr} \rangle \; \texttt{+} \; \langle \text{term} \rangle$$

BNF separated **syntax** from **semantics**, enabling automated parser generators (such as Yacc and ANTLR) and standardized language specifications across computer science.

### 3. The von Neumann Bottleneck and the FP Algebra of Programs

In his 1977 Turing lecture, Backus observed that conventional languages mirror the hardware bus connecting the CPU to memory: programs are forced to pump single words back and forth through assignment statements (`x := x + 1`), creating a conceptual **von Neumann bottleneck** that couples control flow to global mutable state and defeats mathematical reasoning.

To liberate programming, Backus defined **FP** (Functional Programming), a *variable-free* (point-free / combinator-based) system consisting of:

1. **Objects \(x\):** atoms, sequences \(\langle x_1, \dots, x_n \rangle\), and bottom \(\bot\) (undefined).
2. **Primitive functions:** arithmetic, selectors (`1`, `2`, ...), `tl`, `distl`, `trans` (matrix transpose).
3. **Functional forms (higher-order combinators):**
   - **Composition:** \((f \circ g) : x = f : (g : x)\)
   - **Construction:** \([f_1, \dots, f_n] : x = \langle f_1 : x, \dots, f_n : x \rangle\)
   - **Apply-to-all (\(\alpha\)):** \((\alpha f) : \langle x_1, \dots, x_n \rangle = \langle f : x_1, \dots, f : x_n \rangle\)
   - **Insert (\(/\)):** \((/ f) : \langle x_1, \dots, x_n \rangle = f : \langle x_1, (/ f) : \langle x_2, \dots, x_n \rangle \rangle\)

For example, the inner product of two vectors is expressed without a single named variable or loop index:

$$\text{IP} \equiv (/ +) \circ (\alpha \times) \circ \text{trans}$$

Because FP programs are built from fixed combining forms, they obey a clean **algebra of programs**—equational identities that allow programmers and compilers to prove correctness and optimize programs by algebraic transformation:

$$[f_1, \dots, f_n] \circ g \equiv [f_1 \circ g, \dots, f_n \circ g]$$

$$(\alpha f) \circ (\alpha g) \equiv \alpha (f \circ g)$$

## Lasting Impact

- **High-Performance Computing:** FORTRAN established the enduring foundation of scientific computing, numerical simulation, and compiler optimization theory.
- **Language Specification:** BNF and its extension EBNF became the universal notation for defining programming languages, data formats, and network protocol grammars (RFCs).
- **Modern Functional Programming:** Backus's 1977 lecture catalyzed decades of research into purely functional languages (Haskell, ML, Miranda), point-free combinator styles, map-reduce dataflow frameworks, and algebraic program transformation (such as stream fusion and Bird–Meertens formalism).

## Primary References

- J. Backus, ["Can Programming Be Liberated from the von Neumann Style? A Functional Style and Its Algebra of Programs" (1977 Turing Award Lecture),](https://dl.acm.org/doi/10.1145/359576.359579) *Communications of the ACM*, vol. 21, no. 8, pp. 613–641, August 1978.
- J. W. Backus et al., ["The FORTRAN Automatic Coding System,"](https://doi.org/10.1145/1455567.1455599) *Proceedings of the Western Joint Computer Conference (IRE-AIEE-ACM)*, pp. 188–198, February 1957.
- J. W. Backus, ["The Syntax and Semantics of the Proposed International Algebraic Language of the Zurich ACM-GAMM Conference,"](https://dl.acm.org/doi/10.1145/367177.367223) *Proceedings of the International Conference on Information Processing (UNESCO)*, pp. 125–132, 1959.
