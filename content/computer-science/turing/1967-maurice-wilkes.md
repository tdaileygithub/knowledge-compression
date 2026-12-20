---
title: "1967 — Maurice V. Wilkes: EDSAC, Microprogramming, and Subroutine Libraries"
linkTitle: "(1967) Maurice V. Wilkes — EDSAC & Microprogramming"
weight: 1967
date: 2026-12-20
description: "1967 ACM A.M. Turing Award: Maurice V. Wilkes's construction of EDSAC, the invention of microprogramming, and the foundational practice of subroutine libraries."
domains: ["Computer Science"]
tags: ["turing-award", "computer-architecture", "edsac", "microprogramming"]
timeline:
  id: "turing-1967"
  timelines: ["turing"]
  date: "1967"
  display_date: "1967"
  era: "Foundations of Programming, Compilers & Theory (1966–1975)"
  milestone: "Maurice V. Wilkes: EDSAC & Microprogramming"
  builds_on: []
---

## Executive Summary

**Sir Maurice V. Wilkes** received the 1967 **A.M. Turing Award** as the builder and designer of **EDSAC** (*Electronic Delay Storage Automatic Calculator*), the first stored-program computer placed into regular, practical computing service. Completed at the University of Cambridge Mathematical Laboratory in May 1949, EDSAC translated the architectural vision of the EDVAC report into a working machine used daily by physicists, chemists, and mathematicians.

Beyond hardware construction, Wilkes and his Cambridge colleagues—notably **David Wheeler** and **Stanley Gill**—invented the foundational software engineering practices of the stored-program era: **closed subroutines**, **relocating loaders**, **symbolic assembly**, and **reusable subroutine libraries**, documented in the world's first programming textbook (1951). In the same year, Wilkes introduced **microprogramming**, transforming CPU control-unit design from a tangled web of ad-hoc logic gates into a systematic, programmable table of micro-instructions.

## Conceptual Architecture

Wilkes's microprogrammed control unit replaced irregular hardwired control logic with two diode matrices: one generating control signals for the datapath and one computing the next micro-instruction address.

```mermaid
flowchart LR
    IR["Instruction Register (Opcode)"] --> Addr["Micro-Address Register"]
    Addr --> Decode["Decoding Tree"]
    Decode --> MatrixA["Control Matrix A (Datapath Signals)"]
    Decode --> MatrixB["Sequencing Matrix B (Next Micro-Address)"]
    MatrixA --> ALU["ALU, Registers & Memory Bus"]
    Cond["Condition Flags (Zero / Sign)"] --> MatrixB
    MatrixB --> Addr
```

## Original Paper (PDF)

Use the arrows, click the left/right edges of a page, or focus the viewer and press `←` / `→` to browse the original paper ([local PDF](/pdfs/turing_1967_maurice_wilkes.pdf), [canonical PDF](https://raw.githubusercontent.com/sysu/mirror-turing-lectures/master/1967-Computers%20then%20and%20now.pdf)):

{{< pdf-slides src="/pdfs/turing_1967_maurice_wilkes.pdf" title="Computers Then and Now (Maurice V. Wilkes, 1967 Turing Award Lecture)" aspect="17/22" >}}

## Core Technical & Mathematical Contributions

### 1. EDSAC and Practical Stored-Program Computing

Inspired by attending the 1946 Moore School Lectures in Philadelphia, Wilkes designed EDSAC around **mercury acoustic delay-line memory** rather than waiting for experimental electrostatic tubes. Each delay line circulated ultrasonic pulses through a five-foot tube of liquid mercury, storing bits sequentially in time:

- **Memory capacity:** 512 words of 18 bits (later expanded to 1024 words), with 17 usable bits per short word (and 35 bits for double-length words).
- **Instruction format:** A single-address architecture where each instruction specified a 5-bit opcode and an address operand, operating against an accumulator register.
- **Bootstrap loader ("Initial Orders"):** Hardwired into a bank of uniselector switches, Wheeler's Initial Orders read paper tape and assembled mnemonic instructions directly into memory—an early precursor to modern assemblers and bootloaders.

### 2. Subroutine Libraries and the Wheeler Jump

Programming EDSAC revealed an immediate engineering crisis: writing every mathematical function from scratch was slow and error-prone. Wilkes, Wheeler, and Gill pioneered the **subroutine library**, stored on paper tapes that could be spliced into any program.

Because early hardware lacked a dedicated call stack, they invented the **Wheeler Jump** (closed subroutine linkage):

1. The caller places its current instruction address (plus an offset) into the accumulator.
2. The caller jumps to the entry point of the subroutine.
3. The subroutine's first instruction writes that return address into the jump instruction at the subroutine's own exit, enabling clean return to arbitrary call sites.

To allow library routines to reside anywhere in memory, they introduced **relative addressing** and **relocating assembly**, concepts formalized in *The Preparation of Programs for an Electronic Digital Computer* (1951).

### 3. Microprogramming (1951)

In his landmark 1951 lecture *The Best Way to Design an Automatic Calculating Machine*, Wilkes addressed the growing complexity of designing CPU control units. Instead of wiring bespoke combinational logic for every machine instruction, Wilkes proposed storing the control sequence for each instruction in a regular **control store** (read-only diode matrix):

- Each machine instruction \(I_k\) maps to a sequence of micro-operations \(\mu_{k,1}, \mu_{k,2}, \dots, \mu_{k,m}\).
- Each micro-instruction word consists of two fields: a control bit-vector \(C \in \{0, 1\}^w\) activating datapath gates, and a next-address field \(N\) (optionally conditioned on ALU status bits).
- If a processor supports \(M\) machine instructions with average micro-sequence length \(\bar{m}\), total control-store size scales regularly as \(O(M \cdot \bar{m} \cdot w)\) rather than growing as an unstructured tangle of discrete gates.

This insight made complex instruction sets economically feasible—most famously enabling the **IBM System/360** family (1964) to present a single uniform Instruction Set Architecture (ISA) across wildly different hardware price points.

### 4. Early Debugging and Hardware-Software Co-Design

Wilkes famously recounted the exact moment on the stairs of the Cambridge laboratory when he realized that a large part of his remaining life would be spent finding mistakes in his own programs. His 1967 Turing Award lecture, *Computers Then and Now*, reflected on two decades of computing evolution—from single-user vacuum-tube machines to time-sharing operating systems (where Wilkes also contributed to the Cambridge Multiple-Access System) and cache memory architectures (Wilkes proposed the "slave memory" concept in 1965, an early formulation of the CPU cache).

## Lasting Impact

- **Modern CPU Design:** Microcode remains embedded in complex x86 processors for legacy instruction translation, trap handling, and post-silicon errata patching, while Wilkes's "slave memory" evolved into multi-level CPU caches.
- **Software Modularity:** Closed subroutines, standard libraries, symbolic assemblers, and relocating loaders became universal building blocks of software engineering.
- **First Programming Textbook:** *The Preparation of Programs for an Electronic Digital Computer* (1951) established the pedagogy and vocabulary of computer programming for a generation.

## Primary References

- Wilkes, Maurice V. (1968). *Computers Then and Now* (1967 ACM Turing Award Lecture). *Journal of the ACM*, 15(1), 1–7. [DOI: 10.1145/321439.321440](https://doi.org/10.1145/321439.321440)
- Wilkes, Maurice V., Wheeler, David J., & Gill, Stanley (1951). *The Preparation of Programs for an Electronic Digital Computer*. Addison-Wesley. [Internet Archive Digitized Edition](https://archive.org/details/ThePreparationOfProgramsForAnElectronicDigitalComputer)
- Wilkes, Maurice V. (1951). *The Best Way to Design an Automatic Calculating Machine*. Report of the Manchester University Computer Inaugural Conference, pp. 16–18.
- Wilkes, Maurice V. (1965). *Slave Memories and Dynamic Storage Allocation*. *IEEE Transactions on Electronic Computers*, EC-14(2), 270–271.
