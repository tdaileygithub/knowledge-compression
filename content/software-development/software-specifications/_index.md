---
title: "Software Specifications"
linkTitle: "Software Specifications"
weight: 60
description: "Formal specification languages, temporal logic, decidable first-order verification, model checking, and specification-based testing."
domains:
  - "Software Development"
tags:
  - "software-specifications"
  - "formal-methods"
  - "verification"
---

Formal software specifications replace ambiguous prose design documents with mathematically precise models of what a system must (and must never) do. By modeling concurrency, state transitions, and protocol invariants above the code level, engineers can exhaustively check designs, construct machine-checked proofs, generate adversarial conformance tests, and even extract verified implementations.

Browse the [Software Specifications Timeline](/software-development/software-specifications/timeline/) for a chronological lineage from Floyd–Hoare logic and Leslie Lamport's 1978 *Time, Clocks* paper through TLA+ and Microsoft Research's Ivy, or read our survey of [Industrial Use of TLA+](/software-development/software-specifications/tla-plus-industrial-use/) covering 25 years of commercial deployments across Compaq/Intel hardware, ESA OpenComRTOS, AWS, Microsoft Azure, Oracle OCI, MongoDB, and Google.

```mermaid
flowchart LR
    Problem["Concurrent & Distributed Protocol Design"] --> TLA["State-Machine & Temporal Logic (TLA+)"]
    Problem --> Ivy["Decidable First-Order / EPR Logic (Ivy)"]

    TLA --> TLC["Explicit & Symbolic Model Checking (TLC / Apalache)"]
    TLA --> TLAPS["Deductive Proofs (TLAPS)"]

    Ivy --> Z3["Interactive Inductive Invariants (Z3 / CTIs)"]
    Ivy --> Testing["Compositional Conformance Testing (e.g. QUIC)"]
    Ivy --> Extract["Executable Code Extraction (C++)"]
```
