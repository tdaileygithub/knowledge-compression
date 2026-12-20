---
title: "Fernando J. Corbató (1990): Time-Sharing, CTSS & Multics"
linkTitle: "(1990) Fernando Corbató — CTSS & Multics"
weight: 1990
date: 2026-12-20
description: "Deep dive into the 1990 ACM Turing Award laureate Fernando J. Corbató for pioneering large-scale time-sharing and resource-sharing operating systems (CTSS and Multics)."
domains:
  - "Computer Science"
tags:
  - "turing-award"
  - "operating-systems"
  - "time-sharing"
  - "multics"
  - "security"
timeline:
  id: "turing-1990"
  timelines:
    - "turing"
  date: "1990"
  display_date: "1990"
  era: "Logic, Architecture, Verification & AI (1986–1995)"
  milestone: "Fernando J. Corbató: Time-Sharing Operating Systems (CTSS & Multics)"
  builds_on:
    - "turing-1967"
    - "turing-1971"
---

Fernando J. ("Corby") Corbató received the **1990 ACM A.M. Turing Award** *"for his pioneering work organizing the concepts and leading the development of the general-purpose, large-scale, time-sharing and resource-sharing computer systems, CTSS and Multics."* By turning solitary batch-processing mainframes into interactive, multi-user **computing utilities**, Corbató invented the operating system architecture—hierarchical file systems, virtual memory segmentation, protection rings, dynamic linking, and multi-level feedback scheduling—that underpins modern OS kernels from UNIX and Linux to Windows and macOS.

In his Turing Award Lecture [*On Building Systems That Will Fail*](https://dl.acm.org/doi/10.1145/114669.114686) (*Communications of the ACM*, 1991), Corbató distilled three decades of systems engineering into enduring lessons on managing complexity, designing for graceful degradation, and treating human–machine interaction as a first-class systems constraint.

## Executive Summary

In the late 1950s, a university mainframe was an isolated fortress: programmers submitted decks of punched cards to operators and waited hours—or days—for a printed stack of output, only to discover a single syntax error. Inspired by John McCarthy's 1959 memorandum proposing **time-sharing**, Corbató led the MIT Computation Center team that built the **Compatible Time-Sharing System (CTSS)**, first demonstrated in November 1961 on an IBM 709 and expanded to the IBM 7094.

CTSS proved that dozens of users at teletypewriter terminals could interactively edit, compile, and debug programs simultaneously while batch jobs ran in the background. It also introduced the **computer password** (to protect private user files on shared disks), early email (`MAIL`), and text formatting (`RUNOFF`).

Building on CTSS under MIT's **Project MAC**, Corbató joined forces with Bell Labs and General Electric in 1964 to design **Multics** (*Multiplexed Information and Computing Service*). Multics aimed to make computing as reliable and ubiquitous as an electrical power utility—24/7 availability, hardware-enforced security, online reconfiguration, and a single-level store where memory and files were unified.

## Conceptual Overview

```mermaid
flowchart TD
    USERS["Interactive Teletype Terminals (N Users)"] --> SCHED["Multi-Level Feedback Queue (MLFQ) Scheduler"]
    SCHED --> PROC["Process Execution in Hardware Protection Rings (0 to 7)"]
    PROC --> SEG["Segmented Virtual Memory (Single-Level Store)"]
    SEG --> PAGE["Demand Paging Hardware (GE-645)"]
    SEG --> FS["Hierarchical Directory Tree & Access Control Lists (ACLs)"]
    PROC --> DYN["Dynamic Linking on First Segment Fault"]
```

## Core Technical & Mathematical Contributions

### 1. Multi-Level Feedback Queue (MLFQ) Scheduling

In CTSS (*An Experimental Time-Sharing System*, 1962), Corbató, Merwin-Daggett, and Daley faced a core scheduling dilemma: interactive users needed sub-second response times, while CPU-bound batch jobs needed high throughput without excessive swapping overhead. Their solution—the **Multi-Level Feedback Queue**—assigned each job to a priority queue \( q \in \{0, 1, \dots, Q-1\} \) with an exponentially increasing time quantum:

$$
\tau_q = 2^q \cdot \tau_0
$$

New or newly interactive processes entered queue \( q = 0 \) with the shortest quantum \( \tau_0 \) and highest priority. If a process consumed its entire quantum without blocking for I/O, it was demoted to queue \( q + 1 \), doubling its quantum while lowering its scheduling priority. Formally, if the arrival rate of interactive commands is \( \lambda \) and swap/context-switch overhead is \( s \), MLFQ keeps expected interactive response time \( \mathbb{E}[R_{\text{int}}] \) bounded even under heavy CPU-bound load, while limiting swapping overhead on long jobs to a vanishing fraction \( s / (2^q \tau_0) \).

### 2. Segmented Virtual Memory and the Single-Level Store

Multics (designed with Victor Vyssotsky, Robert Daley, and Jack Dennis) eliminated the traditional boundary between primary RAM and secondary disk files. Every file was a **segment** mapped directly into a process's two-dimensional virtual address space \( (s, w) \), where \( s \) identified the segment number and \( w \) the word offset within that segment.

The GE-645 hardware translated \( (s, w) \) via a per-process **descriptor segment** (segment table) into a **page table**, and finally into physical frames via a translation lookaside buffer (TLB). Accessing a file required no explicit `read()` or `write()` syscalls—referencing a virtual address triggered a page fault that transparently demand-paged the segment from disk. Similarly, **dynamic linking** deferred resolving external procedure references until the first call triggered a linkage fault.

### 3. Hardware Protection Rings and Multilevel Security

To enforce isolation in a shared utility without forcing every trusted service into a monolithic kernel, Multics introduced **concentric protection rings** (initially 64 in software, then 8 hardware rings \( r \in \{0, 1, \dots, 7\} \) on the Honeywell 6180). Every segment carried an access bracket \( (r_1, r_2, r_3) \) with \( r_1 \le r_2 \le r_3 \):

- A process executing in ring \( r \) could write the segment if \( r \le r_1 \) and read it if \( r \le r_2 \).
- A process in ring \( r \in (r_2, r_3] \) could invoke the segment only through controlled **gate** entry points, safely escalating privilege to ring \( r_1 \) without exposing arbitrary memory.

Combined with **Access Control Lists (ACLs)** on a hierarchical directory tree, Multics became the first general-purpose operating system to achieve a **B2** security rating under the U.S. Department of Defense Orange Book.

### 4. High-Level Systems Implementation

Rejecting the prevailing dogma that operating systems had to be written in assembly language, Corbató insisted that Multics be written in **PL/I** (an ambitious high-level language). Although compiler immaturity delayed Multics by years, the decision proved that portable, maintainable operating systems could be engineered in high-level languages—a lesson immediately adopted by Ken Thompson and Dennis Ritchie when rewriting UNIX in C.

## Lasting Impact

Even though Multics never achieved mass commercial dominance, its conceptual DNA lives in nearly every operating system built since:

- **UNIX & POSIX:** Bell Labs researchers Ken Thompson and Dennis Ritchie participated in Multics before creating UNIX (whose very name was a pun on *Multics*—"Uniplexed" vs. "Multiplexed"), preserving its hierarchical file system, shell concept, and high-level implementation language while radicalizing its simplicity.
- **CPU Architecture:** Intel's x86 protection rings (Rings 0–3), hardware segmentation/paging, and memory-mapped files (`mmap`) directly trace their lineage to Multics.
- **Cloud & Multi-Tenant Computing:** Corbató's vision of computing as a shared, always-on, multi-tenant utility with strict isolation and online maintenance is the exact architectural model of modern cloud computing.

## Primary References

- F. J. Corbató, [*On Building Systems That Will Fail*](https://dl.acm.org/doi/10.1145/114669.114686) (1990 Turing Award Lecture), *Communications of the ACM*, Vol. 34, No. 9, pp. 72–81, September 1991.
- F. J. Corbató, M. Merwin-Daggett, & R. C. Daley, [*An Experimental Time-Sharing System*](https://people.csail.mit.edu/saltzer/multics/sjcc62/), *Proceedings of the Spring Joint Computer Conference (AFIPS)*, pp. 335–344, May 1962.
- F. J. Corbató & V. A. Vyssotsky, [*Introduction and Overview of the Multics System*](https://www.multicians.org/fjcc1.html), *Proceedings of the Fall Joint Computer Conference (AFIPS)*, pp. 185–196, 1965.
- M. D. Schroeder & J. H. Saltzer, [*A Hardware Architecture for Implementing Protection Rings*](https://dl.acm.org/doi/10.1145/361268.361275), *Communications of the ACM*, Vol. 15, No. 3, pp. 157–170, 1972.
- E. I. Organick, *The Multics System: An Examination of Its Structure*, MIT Press, 1972.
