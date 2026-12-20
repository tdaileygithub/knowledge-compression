---
title: "2005 Turing Award: Peter Naur — ALGOL 60, Backus–Naur Form & Compiler Design"
linkTitle: "(2005) Peter Naur — ALGOL 60 & BNF"
weight: 2005
date: 2026-12-20
description: "Peter Naur received the 2005 ACM A.M. Turing Award for fundamental contributions to programming language design and the definition of Algol 60, to compiler design, and to the art and practice of computer programming."
domains:
  - "Computer Science"
tags:
  - "turing-award"
  - "programming-languages"
  - "algol-60"
  - "bnf"
  - "compilers"
timeline:
  id: "turing-2005"
  timelines:
    - "turing"
  date: "2005"
  display_date: "2005"
  era: "Cryptography, Internet, Concurrency & Modern Software (1996–2005)"
  milestone: "Peter Naur: ALGOL 60 Report & Backus–Naur Form"
  builds_on:
    - "turing-1966"
    - "turing-1977"
    - "turing-1984"
---

## Executive Summary

**Peter Naur** received the 2005 ACM A.M. Turing Award *"for fundamental contributions to programming language design and the definition of Algol 60, to compiler design, and to the art and practice of computer programming."* Originally trained as an astronomer at the University of Copenhagen, Naur entered computing through numerical orbit calculations and became the sole editor of the landmark *Report on the Algorithmic Language ALGOL 60* (1960) and the [*Revised Report on the Algorithmic Language ALGOL 60*](https://doi.org/10.1145/366193.366201) (1963)—arguably the most influential programming language specification ever written.

Rather than describing syntax through ambiguous English prose, Naur refined and popularized John Backus's metalanguage notation into what Donald Knuth later named **Backus–Naur Form (BNF)**, giving computer science a precise context-free grammar formalism for defining programming languages and constructing parsers. Alongside editing the report, Naur led the creation of the **GIER ALGOL** compiler at Regnecentralen in Denmark, co-invented **program verification via General Snapshots**, coined the Nordic term **datalogy** (computer science), and authored the influential philosophical essay *Programming as Theory Building* (1985).

## Conceptual Architecture

```mermaid
flowchart LR
    BNF["Backus-Naur Form (Context-Free Grammar G = V, Sigma, R, S)"] --> Spec["ALGOL 60 Revised Report (1963)"]
    Spec --> Features["Core Language Features (Block Structure, Lexical Scope, Recursion)"]
    Spec --> Parser["Syntax-Directed Parsing & Compiler Generators"]
    Features --> GIER["GIER ALGOL Compiler (Multi-Pass, Runtime Stack & Call-by-Name)"]
    Features --> Descendants["Modern Languages (Simula, Pascal, C, Ada, Java, Rust)"]
```

## Original Paper (PDF)

Use the arrows, click the left/right edges of a page, or focus the viewer and press `←` / `→` to browse the original paper ([local PDF](/pdfs/turing_2005_peter_naur.pdf), [canonical PDF](https://pages.cs.wisc.edu/~remzi/Naur.pdf)):

{{< pdf-slides src="/pdfs/turing_2005_peter_naur.pdf" title="Programming as Theory Building (Peter Naur, 1985)" aspect="17/22" >}}

## Core Technical & Conceptual Contributions

### Backus–Naur Form (BNF) and Formal Syntax

During the 1959–1960 international meetings that produced ALGOL 60, John Backus (1977 Turing Award) proposed a formal notation for syntax rules. Naur edited the ALGOL 60 report, streamlined Backus's notation—replacing overbars and `or` with angle brackets `<...>` for non-terminals, `::=` for production rules, and `|` for alternation—and applied it systematically to specify the **entire syntax** of ALGOL 60.

Mathematically, a BNF specification defines a **context-free grammar** \(G = (V, \Sigma, R, S)\), where \(V\) is the finite set of non-terminal syntactic categories, \(\Sigma\) is the set of terminal tokens, \(S \in V\) is the start symbol, and \(R \subseteq V \times (V \cup \Sigma)^*\) is the set of production rules. For example, arithmetic expressions in the ALGOL 60 report are defined recursively:

```bnf
<adding operator> ::= + | -
<simple arithmetic expression> ::= <term>
                                | <adding operator> <term>
                                | <simple arithmetic expression> <adding operator> <term>
```

This compact notation immediately unified programming-language design with Noam Chomsky's formal language hierarchy, making syntax-directed compilation, automated parser generators (such as Yacc and ANTLR), and unambiguous language standards possible.

### The ALGOL 60 Language Specification

C.A.R. Hoare famously remarked of ALGOL 60 that *"here was a language so far ahead of its time that it was not only an improvement on its predecessors but also on nearly all its successors."* Under Naur's editorial clarity, the 17-page *Revised Report* established the blueprint for modern imperative programming:

- **Block Structure & Lexical Scoping:** Compound `begin ... end` blocks with local variable declarations and nested visibility rules, freeing programmers from flat global namespaces.
- **Recursive Procedures:** First-class support for procedures calling themselves recursively, necessitating stack-based activation records.
- **Structured Control Flow:** Nested `if ... then ... else` statements and general `for` loops, laying the foundation for structured programming.
- **Parameter Passing Semantics:** Explicit specification of both **call-by-value** and **call-by-name** (evaluated via compiler-generated *thunks*, enabling Jensen's Device).

### Compiler Engineering, Verification, and Programming as Theory Building

At Regnecentralen in Copenhagen, Naur and Jørn Jensen built the **GIER ALGOL** compiler (1962) for a machine with only 1,024 words of core memory—a masterpiece of multi-pass compilation, automatic overlay paging, and runtime stack management.

In 1966, Naur published *Proof of Algorithms by General Snapshots*, independently formulating the inductive assertion method for proving program correctness alongside Robert Floyd (1978 Turing Award). Later, in his 1985 essay *Programming as Theory Building*, Naur argued that the primary artifact of software development is **not** the source code or documentation, but the living **mental theory** held by programmers about how the program maps onto the real world—explaining why replacing an original development team often causes software quality to decay even when all code and comments are preserved.

## Lasting Impact

Peter Naur's work sits at the linguistic and methodological root of computer science:

- **Universal Grammar Notation:** BNF and its extension EBNF are used in virtually every programming language reference manual, network protocol RFC, and compiler textbook worldwide.
- **The ALGOL Family Tree:** Simula, Pascal, C, Modula, Ada, Java, Go, and Rust all inherit ALGOL 60's block structure, lexical scoping, and recursive procedure model.
- **Software Engineering Epistemology:** *Programming as Theory Building* became a foundational text of agile software development and modern software architecture, cited extensively by Alistair Cockburn, Martin Fowler, and Fred Brooks.

## Primary References

- Peter Naur (ed.), [*Revised Report on the Algorithmic Language ALGOL 60*](https://doi.org/10.1145/366193.366201), *Communications of the ACM*, Vol. 6, No. 1, pp. 1–17, January 1963 (also published in *Numerische Mathematik*, Vol. 4, pp. 420–453, and *The Computer Journal*, Vol. 5, No. 4, pp. 349–367).
- Peter Naur, [*Proof of Algorithms by General Snapshots*](https://doi.org/10.1007/BF01966091), *BIT Numerical Mathematics*, Vol. 6, No. 4, pp. 310–316, December 1966.
- Peter Naur, *Programming as Theory Building*, *Microprocessing and Microprogramming*, Vol. 15, No. 5, pp. 253–261, May 1985.
- ACM A.M. Turing Award Profile: [Peter Naur (2005)](https://amturing.acm.org/award_winners/naur_1024454.cfm).
