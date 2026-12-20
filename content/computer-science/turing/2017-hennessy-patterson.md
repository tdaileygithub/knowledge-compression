---
title: "2017 ACM A.M. Turing Award: John L. Hennessy & David A. Patterson — Quantitative Computer Architecture & RISC"
linkTitle: "(2017) Hennessy & Patterson — RISC & Architecture"
weight: 2017
date: 2026-12-20
description: "How John L. Hennessy and David A. Patterson pioneered a systematic, quantitative approach to computer architecture, RISC microprocessors, and domain-specific hardware."
domains: ["Computer Science"]
tags: ["turing-award", "computer-architecture", "risc", "hardware", "microprocessors"]
timeline:
  id: "turing-2017"
  timelines: ["turing"]
  date: "2017"
  display_date: "2017"
  era: "Deep Learning, Quantum, Hardware & Modern Computing (2016–2025)"
  milestone: "Hennessy & Patterson: Quantitative Computer Architecture & RISC"
  builds_on: ["turing-1967", "turing-1987", "turing-1999"]
---

## Executive Summary

Before the 1980s, computer architecture was largely practiced as an art of intuition and ad hoc complexity: designers added ever more intricate instructions to Complex Instruction Set Computers (CISC) to bridge the perceived "semantic gap" between high-level languages and hardware, relying on slow, multi-cycle microcode ROMs.

**John L. Hennessy** (at Stanford, leading the **MIPS** project) and **David A. Patterson** (at UC Berkeley, leading the **RISC** project) revolutionized the field by replacing intuition with **systematic, quantitative measurement**. By profiling real compiled programs, they discovered that compilers overwhelmingly used simple load, store, branch, and register-to-register arithmetic operations, while complex microcoded instructions were rarely emitted and slowed down the entire processor.

Their **Reduced Instruction Set Computer (RISC)** philosophy—fixed-length instructions, load-store memory architectures, large register files, and clean hardware pipelines—unlocked dramatic performance gains and became the foundation of nearly every modern processor, from ARM smartphones to RISC-V microcontrollers and even the internal micro-op engines of modern x86 CPUs. Through their canonical textbook *Computer Architecture: A Quantitative Approach* (1990) and their 2018 Turing Lecture *A New Golden Age for Computer Architecture*, they established both the science of microprocessor design and the post-Moore's Law roadmap of **Domain-Specific Architectures (DSAs)**.

## Conceptual Architecture

```mermaid
flowchart TD
    M["Workload Profiling & Benchmarks"] --> Q["Quantitative Iron Law (IC × CPI × Cycle Time)"]
    Q --> R["RISC Pipeline (IF → ID → EX → MEM → WB)"]
    R --> C["Classic Era: ILP, Caches & Superscalar"]
    C --> W["End of Dennard Scaling & Moore's Law Slowdown"]
    W --> DSA["Domain-Specific Architectures (TPUs, GPUs, NPUs)"]
    W --> RISCV["Open ISAs (RISC-V) & Agile Chip Design"]
    W --> SEC["Hardware-Enforced Security"]
```

## Original Paper (PDF)

Use the arrows, click the left/right edges of a page, or focus the viewer and press `←` / `→` to browse the original paper ([local PDF](/pdfs/turing_2017_hennessy_patterson.pdf), [canonical PDF](https://www2.eecs.berkeley.edu/Pubs/TechRpts/2014/Archive/EECS-2014-146.pdf)):

{{< pdf-slides src="/pdfs/turing_2017_hennessy_patterson.pdf" title="Instruction Sets Should Be Free: The Case For RISC-V (Asanović & Patterson, 2014)" aspect="17/22" >}}

## Turing Lecture Slides (PDF)

Use the arrows, click the left/right edges of a slide, or focus the viewer and press `←` / `→` to browse John L. Hennessy and David A. Patterson's ISCA 2018 ACM Turing Award Lecture slides ([local slides PDF](/pdfs/turing_2017_hennessy_patterson_slides.pdf), [canonical slides PDF](https://iscaconf.org/isca2018/docs/HennessyPattersonTuringLectureISCA4June2018.pdf)):

{{< pdf-slides src="/pdfs/turing_2017_hennessy_patterson_slides.pdf" title="A New Golden Age for Computer Architecture (Hennessy & Patterson, ISCA 2018 Turing Lecture Slides)" aspect="16/9" >}}

## Core Technical & Mathematical Contributions

### 1. The Iron Law of Processor Performance

Hennessy and Patterson anchored architectural trade-offs in the **Iron Law of CPU Performance**, decomposing program execution time \(T_{\text{exec}}\) into three measurable, interacting factors:

$$
T_{\text{exec}} = \text{IC} \times \text{CPI} \times T_{\text{clk}} = \frac{\text{IC} \times \text{CPI}}{f_{\text{clk}}}
$$

where \(\text{IC}\) is the dynamic instruction count (determined by the ISA and compiler), \(\text{CPI}\) is the average clock cycles per instruction (determined by microarchitecture, pipelining, and memory hierarchy), and \(T_{\text{clk}} = 1/f_{\text{clk}}\) is the clock cycle time (determined by circuit technology and pipeline depth).

CISC designs minimized \(\text{IC}\) at the severe expense of \(\text{CPI}\) and \(T_{\text{clk}}\). RISC architectures accepted a modestly higher \(\text{IC}\) in exchange for a much smaller \(\text{CPI} \approx 1\) via single-cycle pipelined execution and a dramatically shorter \(T_{\text{clk}}\).

### 2. Amdahl's Law and Balanced System Design

To guide transistor budgets across caches, branch predictors, and accelerators, Hennessy and Patterson codified **Amdahl's Law** as the central quantitative discipline—*"make the common case fast."* If a fraction \(f \in [0, 1]\) of execution time is accelerated by a factor \(s > 1\), the overall speedup \(S\) is bounded by:

$$
S(f, s) = \frac{1}{(1 - f) + \frac{f}{s}} \le \frac{1}{1 - f}
$$

This law exposes why general-purpose single-core scaling hit diminishing returns once unaccelerated serial fractions, memory latency, and branch mispredictions dominated runtime.

### 3. Berkeley RISC, Stanford MIPS, and Pipelining

- **Berkeley RISC (RISC-I / RISC-II, 1981–1983):** Patterson's team eliminated microcode in favor of hardwired control, a strict load-store architecture, fixed 32-bit instructions, and overlapping **register windows** to accelerate procedure calls.
- **Stanford MIPS (1981–1984):** Hennessy's team ("Microprocessor without Interlocked Pipeline Stages") shifted hazard resolution and instruction scheduling from complex hardware interlocks into optimizing compilers, proving that hardware-software co-design could maximize pipeline utilization.

### 4. Memory Hierarchy, RAID, and Domain-Specific Architectures

Beyond CPUs, Patterson co-invented **RAID** (Redundant Arrays of Inexpensive Disks) and **NOW** (Networks of Workstations), while Hennessy led the **DASH** scalable cache-coherent shared-memory multiprocessor.

In *A New Golden Age for Computer Architecture* (2019), they observed that the end of **Dennard scaling** (around 2006) and the slowing of **Moore's Law** ended the era of free general-purpose performance scaling. Their prescription rests on four pillars:

1. **Domain-Specific Architectures (DSAs):** Tailoring dataflow, memory hierarchies, and reduced-precision arithmetic (e.g., `bfloat16`, `int8` systolic arrays in TPUs) to narrow domains like deep learning to achieve \(10\times\)–\(1000\times\) energy-efficiency gains.
2. **Open Instruction Sets:** Freeing silicon innovation through open ISAs such as **RISC-V**.
3. **Hardware-Level Security:** Closing speculative-execution side channels (e.g., Spectre/Meltdown) at the microarchitectural boundary.
4. **Agile Hardware Development:** Adopting high-level hardware construction languages (such as Chisel) and open-source EDA flows.

## Lasting Impact

- **Ubiquity of RISC:** Over 99% of microprocessors shipped annually (ARM in mobile/edge/cloud servers, RISC-V in embedded/AI controllers) directly descend from RISC principles, and modern x86 CPUs dynamically translate CISC instructions into RISC-like micro-ops.
- **Architectural Education:** *Computer Architecture: A Quantitative Approach* and *Computer Organization and Design* trained generations of computer architects worldwide.
- **The AI Hardware Boom:** Their DSA thesis directly anticipated and framed the modern landscape of AI accelerators, GPUs, and custom hyperscaler silicon.

## Primary References

- John L. Hennessy and David A. Patterson, [*A New Golden Age for Computer Architecture*](https://dl.acm.org/doi/10.1145/3282307), *Communications of the ACM*, Vol. 62, No. 2, pp. 48–60, February 2019.
- John L. Hennessy and David A. Patterson, *Computer Architecture: A Quantitative Approach* (6th ed.), Morgan Kaufmann, 2017.
- David A. Patterson and Carlo H. Séquin, [*RISC I: A Reduced Instruction Set VLSI Computer*](https://dl.acm.org/doi/10.1145/800052.801895), *ISCA*, 1981.
- ACM A.M. Turing Award Citation: [John L. Hennessy and David A. Patterson (2017)](https://amturing.acm.org/award_winners/hennessy_1426931.cfm).
