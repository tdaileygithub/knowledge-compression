---
title: "Formal Specification and Compositional Testing of QUIC in Ivy (SIGCOMM 2019)"
linkTitle: "(2019) Formal Specification & Testing of QUIC"
weight: 2019
date: 2026-12-29
description: "Deep dive into McMillan & Zuck's SIGCOMM 2019 paper using Ivy for compositional specification-based testing of IETF QUIC implementations—turning RFC requirements into SMT-driven adversarial test generators and oracles."
domains:
  - "Software Development"
tags:
  - "software-specifications"
  - "ivy"
  - "testing"
  - "networking"
  - "quic"
  - "formal-methods"
timeline:
  id: "ivy-quic-2019"
  timelines:
    - "software-specifications"
  date: "2019-08"
  display_date: "Aug 2019"
  era: "Industrial Adoption & Decidable SMT Verification (2015–Present)"
  milestone: "Formal Specification and Testing of QUIC (SIGCOMM 2019)"
  builds_on:
    - "ivy-modularity-liveness-2018"
---

In ***Formal Specification and Testing of QUIC*** (ACM SIGCOMM 2019), **Kenneth L. McMillan** and **Lenore D. Zuck** demonstrated how a single formal wire-protocol specification written in [Ivy](/software-development/software-specifications/ivy/) can automatically synthesize randomized, **SMT-guided adversarial testers** and **runtime conformance oracles** for real-world, black-box implementations of the **IETF QUIC** transport protocol (now standardized in [RFC 9000](https://datatracker.ietf.org/doc/html/rfc9000)). Rather than verifying a toy model or requiring access to source code, their compositional testing methodology directly exercises production C, Go, and Windows QUIC stacks over live UDP sockets—uncovering severe security vulnerabilities, crash bugs, and genuine ambiguities in the IETF drafts themselves.

## Executive Summary

Most formal methods face a sharp trade-off: deductive verifiers prove strong properties about abstract designs or greenfield implementations, while production network stacks are written in millions of lines of unverified C, C++, Rust, or Go against hundreds of pages of English RFC prose.

McMillan and Zuck bridged this gap with **compositional specification-based testing**:

1. **Formalize the wire contract, not the internals:** Instead of modeling congestion control or internal buffer layouts, the Ivy specification captures the *observable* packet- and frame-level rules of QUIC (streams, flow control, acknowledgments, connection IDs, and TLS 1.3 handshake framing) using modular **assume–guarantee** monitors.
2. **Invert the specification to synthesize a tester:** By flipping **guarantees** into **assumptions** (and vice versa), Ivy turns the protocol contract into a **mirror peer**. Z3 solves the tester's send preconditions on the fly to produce valid yet deeply adversarial packet sequences, while the same specification's postconditions check every response emitted by the black-box implementation under test (IUT).
3. **Find bugs that interoperability matrices miss:** Applied to active IETF QUIC implementations (`picoquic`, `quant`, `minq`, and `winquic`), the Ivy tester exposed off-by-one flow-control violations, zero-length frame crashes, an off-path denial-of-service vector, a "Heartbleed"-style memory leak, and underspecified edge cases that prompted clarifications to the IETF QUIC working group drafts.

## Core Concepts & Notation

| Term / Construct | Meaning |
| :--- | :--- |
| **IUT** | **Implementation Under Test**: an unmodified, black-box QUIC client or server binary communicating over UDP |
| **Assume–Guarantee Contract** \((A, G)\) | Specification splitting an endpoint's interface into input **assumptions** \(A\) (what peers may send) and output **guarantees** \(G\) (what the endpoint must obey) |
| **Mirror / Dual Inversion** \((G, A)\) | Swapping assumptions and guarantees so a formal specification of the IUT becomes a **test harness** playing the opposite protocol role |
| `before` / `after` | Ivy action monitors attaching preconditions and state updates to protocol events (e.g., sending or receiving a QUIC frame) |
| `require` / `ensure` | In Ivy's assume–guarantee semantics, `require` constrains the caller (input assumption) while `ensure` constrains the callee (output guarantee) |
| **SMT-Guided Generator** | Runtime loop invoking **Z3** to solve `require` constraints for randomized, protocol-legal stimulus packets |
| **Runtime Protocol Oracle** | Online checker verifying that every decoded packet/frame received from the IUT satisfies all active `ensure` assertions |
| **Network & Crypto Shim** | Thin trusted C++ layer handling UDP I/O, QUIC packet serialization/deserialization (serdes), and TLS 1.3 AEAD encryption/header protection |

## 1. The Protocol Conformance Gap in IETF QUIC

**IETF QUIC** (standardized in RFC 9000 as the transport substrate for HTTP/3) replaces the classic TCP + TLS 1.2 stack with a multiplexed, always-encrypted, connection-migrating protocol over UDP. Its wire surface is vast and tightly coupled:

- **Packet & encryption layers:** Initial, 0-RTT, Handshake, and 1-RTT protected packets with variable-length integers, coalesced UDP datagrams, and per-level packet number spaces.
- **Multiplexed frame semantics:** `STREAM`, `CRYPTO`, `ACK`, `MAX_DATA`, `MAX_STREAM_DATA`, `RESET_STREAM`, `STOP_SENDING`, `NEW_CONNECTION_ID`, and `CONNECTION_CLOSE` frames packed arbitrarily inside encrypted payloads.
- **Embedded TLS 1.3 handshake:** Cryptographic keys derived incrementally from `CRYPTO` frames govern how subsequent packets are encrypted, decrypted, and validated.

During standardization, dozens of independent stacks emerged—including early draft targets such as `picoquic`, `quant`, `minq`, and `winquic`, as well as widely deployed production stacks like `quiche`, `mvfst`, `quic-go`, and `msquic`. Traditionally, protocol committees validate conformance through **interoperability testing**: pairing Client \(X\) with Server \(Y\) in a matrix and running benign HTTP transfers.

Interoperability testing suffers from two structural blind spots:

1. **Benign bias:** Two well-behaved implementations rarely exercise legal-but-unusual corner cases (overlapping stream retransmissions, zero-length `FIN` frames, tight flow-control boundaries, or out-of-order connection-ID retirement), leaving adversarial state-machine paths untested.
2. **Correlated misinterpretation:** When English RFC prose is ambiguous, multiple implementers often make the same tacit assumption—passing pairwise interoperability while silently violating security invariants or failing against stricter peers.

## 2. Compositional Specification-Based Testing & Assume–Guarantee Inversion

Building on Ivy's [modular isolate framework](/software-development/software-specifications/ivy-modularity-and-liveness/), McMillan and Zuck modeled QUIC as a **compositional interface specification** rather than a closed state machine. Each protocol layer (packet protection, frame dispatch, stream state, flow control, and TLS record exchange) is specified as an abstract transition system over **shared interface actions**—such as `packet_event` or `stream_frame.handle`—guarded by `before` and `after` monitors.

Formally, let an endpoint \(M\) (the black-box IUT, e.g., a QUIC server) interact with its environment \(E\) (the peer, e.g., a QUIC client) over a set of input events \(\Sigma_{\text{in}}\) and output events \(\Sigma_{\text{out}}\). The formal protocol specification defines an **assume–guarantee contract** \((A, G)\):

$$
M \models (A, G) \iff \forall \tau \in \text{Traces}(M).\; \text{Pref}(\tau) \models A \implies \tau \models G
$$

where \(A\) constrains the environment's legal inputs (\(\Sigma_{\text{in}}\)) and \(G\) constrains the implementation's legal outputs (\(\Sigma_{\text{out}}\)) given the protocol history.

To test \(M\) without modifying its source code, Ivy applies **compositional role inversion**, synthesizing a mirror tester \(T\) that obeys the dual contract \((G, A)\):

$$
T \text{ generates } e \in \Sigma_{\text{in}} \text{ such that } A(s, e) \text{ holds}, \qquad T \text{ asserts } G(s, e') \text{ on every } e' \in \Sigma_{\text{out}} \text{ from } M
$$

Because every assumption of the server is a guarantee of the client (and vice versa), **one formal specification tests both roles**: flipping which side is isolated as the IUT automatically turns the client spec into a server tester, and the server spec into a client tester.

```mermaid
flowchart LR
    Spec["Ivy QUIC Wire Specification (Assume-Guarantee Monitors)"] --> Inv["Compositional Role Inversion (Swap require / ensure)"]

    Inv --> Gen["SMT-Guided Test Generator (Solve A via Z3)"]
    Inv --> Ora["Runtime Protocol Oracle (Check G on Incoming Frames)"]

    Z3["Z3 SMT Solver (Randomized Model Sampling)"] <--> Gen

    Gen -->|"Abstract Frames & Packets"| Shim["Trusted C++ Shim (Serdes + TLS 1.3 Crypto + UDP)"]
    Shim -->|"Encrypted UDP Datagrams"| IUT["Black-Box QUIC IUT (picoquic / quant / minq / winquic)"]
    IUT -->|"Encrypted UDP Datagrams"| Shim
    Shim -->|"Decoded Frames & Packets"| Ora
    Ora -->|"Update Ghost State"| Gen
    Ora -->|"Assertion Failure"| Bug["Minimal Failing Packet Trace"]
```

Crucially, the specification uses **ghost state** (abstract relations tracking acknowledged packet numbers, cumulative stream bytes sent/received, advertised `MAX_DATA` credits, and stream states) without dictating *how* an implementation schedules packets, manages memory, or computes congestion windows.

## 3. Dual Role of the Specification: SMT-Guided Generator & Runtime Oracle

At test runtime, Ivy compiles the inverted specification into a standalone C++ test executable linked against Z3 and a minimal TLS 1.3 / UDP shim. Each step of a test run executes two tightly coupled roles:

1. **SMT-guided adversarial stimulus generation:** To emit a QUIC packet, the tester chooses an abstract action (e.g., send a `STREAM` frame, `MAX_STREAM_DATA`, or `RESET_STREAM`) and asks Z3 to find concrete field values—stream ID, byte offset, payload length, `FIN` bit, packet number—that satisfy the action's `require` predicates given the current ghost state. By randomizing Z3's model search and applying lightweight coverage biases (such as preferring boundary offsets, zero-length frames, or near-limit flow-control credits), the tester explores legal corner cases that hand-written test suites almost never construct.
2. **Online conformance oracle:** Whenever a UDP datagram arrives from the IUT, the shim decrypts it using keys negotiated via the TLS 1.3 layer, parses the packet header and frames into Ivy datatypes, and invokes the corresponding specification actions. Ivy evaluates every `ensure` condition against the current ghost state in real time; any violation halts the test and logs the exact packet/frame trace that triggered the failure.

```mermaid
sequenceDiagram
    participant Tester as Ivy Mirror Tester
    participant Z3 as Z3 SMT Solver
    participant Shim as TLS / UDP Shim
    participant IUT as Black-Box QUIC IUT

    Tester->>Z3: Query valid frame parameters satisfying require(state)
    Z3-->>Tester: Randomized satisfying model (e.g., corner-case offset & FIN)
    Tester->>Shim: Emit abstract packet & frames (update ghost state)
    Shim->>IUT: Serialize, AEAD-encrypt, send UDP datagram
    IUT-->>Shim: Respond with encrypted UDP datagram
    Shim-->>Tester: Decrypt, deserialize packet & frames
    Tester->>Tester: Evaluate ensure(state, incoming_frames)
    Note over Tester: Pass -> update ghost state and continue; Fail -> report counterexample trace
```

Because **nondeterminism** is central to network protocols—an IUT is free to coalesce frames, delay acknowledgments, or retransmit in any RFC-compliant order—the specification never predicts a single "expected packet." Instead, it accepts *any* response that satisfies the relational invariants, eliminating the brittle golden-trace maintenance that plagues conventional protocol test suites.

## 4. Real-World Bugs, Security Flaws & IETF RFC Impact

Applying the Ivy QUIC tester across four independent draft implementations (`picoquic`, `quant`, `minq`, and `winquic`) uncovered dozens of distinct defects—many of which survived routine interoperability testing:

- **Off-by-one flow-control errors:** Implementations miscalculated cumulative stream or connection data limits (`MAX_STREAM_DATA` / `MAX_DATA`), either rejecting RFC-legal packets right at the flow-control boundary or silently accepting data beyond their advertised credit.
- **Zero-length stream and frame handling crashes:** Z3 routinely synthesized valid zero-length `STREAM` frames (including zero-length frames carrying the `FIN` bit or arriving on newly opened streams), triggering null-pointer dereferences, assertion crashes, and state-machine stalls in multiple stacks.
- **"Heartbleed"-style server memory leak:** By driving unusual stream retransmission and offset/length sequences, the tester caught an implementation bug where a server transmitted more bytes than actually buffered in a retransmitted `STREAM` frame—leaking uninitialized server heap memory onto the wire, closely analogous in effect to OpenSSL's Heartbleed flaw.
- **Off-path denial-of-service (DoS) and amplification vectors:** Testing packet validation and connection-close/stateless-reset handling revealed cases where unauthenticated or forged packets could disrupt active connections or induce disproportionate server responses before address validation completed.
- **Feedback into the IETF QUIC drafts:** Several test failures turned out not to be implementation bugs, but genuine **RFC ambiguities**—cases where the prose draft did not clearly specify whether a corner-case frame sequence (such as certain stream-state transitions or frame ordering constraints) was permitted or forbidden. McMillan and Zuck reported these directly to the IETF QUIC working group, tightening the standard itself before RFC 9000 finalization.

## Worked Example: QUIC `STREAM` Frame & Flow-Control Monitor in Ivy

The abridged Ivy snippet below illustrates how a `STREAM` frame's offset, length, `FIN` semantics, and per-stream flow-control credit are specified using `before` and `after` monitors. Notice how the *same* `require` predicates act as Z3 generation constraints when the tester sends a frame and as runtime oracle assertions when the IUT sends one:

```ivy
#lang ivy1.7

type cid
type stream_id
type stream_pos   # interpreted as non-negative integer offset
type stream_data

# Ghost state tracking per-stream byte progress and flow-control limits
function stream_length(C:cid, S:stream_id) : stream_pos
function stream_max_data(C:cid, S:stream_id) : stream_pos
relation stream_finished(C:cid, S:stream_id)
function stream_final_size(C:cid, S:stream_id) : stream_pos

object quic_stream_frame = {
    type this = struct {
        id     : stream_id,
        offset : stream_pos,
        length : stream_pos,
        fin    : bool,
        data   : stream_data
    }

    action handle(f:this, scid:cid, dcid:cid)

    before handle(f:this, scid:cid, dcid:cid) {
        var end_pos := f.offset + f.length;

        # 1. Flow-control credit check: frame must not exceed peer's MAX_STREAM_DATA
        require end_pos <= stream_max_data(dcid, f.id);

        # 2. Final-size consistency: once FIN is sent, final size cannot change
        if stream_finished(dcid, f.id) {
            require end_pos <= stream_final_size(dcid, f.id);
            if f.fin {
                require end_pos = stream_final_size(dcid, f.id);
            }
        } else if f.fin {
            # FIN cannot establish a final size smaller than bytes already sent
            require stream_length(dcid, f.id) <= end_pos;
        }
    }

    after handle(f:this, scid:cid, dcid:cid) {
        var end_pos := f.offset + f.length;
        if end_pos > stream_length(dcid, f.id) {
            stream_length(dcid, f.id) := end_pos;
        };
        if f.fin {
            stream_finished(dcid, f.id) := true;
            stream_final_size(dcid, f.id) := end_pos;
        }
    }
}
```

When Ivy isolates the remote QUIC server as the black-box IUT:

- On **outbound** frames from the tester, Ivy treats the `require` lines inside `before handle` as **SMT generation constraints**—Z3 freely picks `f.offset`, `f.length` (including `0`), and `f.fin` to probe boundary values right up to `stream_max_data(dcid, f.id)`.
- On **inbound** frames from the IUT, Ivy flips the monitor polarity and evaluates those exact `require` lines as **runtime assertions**, immediately flagging any off-by-one flow-control overflow or inconsistent `FIN` final size.

## Primary Paper (PDF)

Use the arrows, click the left/right edges of a page, or focus the viewer and press `←` / `→` to browse the paper ([local PDF](/pdfs/ivy_2019_quic_sigcomm.pdf), [canonical PDF](https://mcmil.net/pubs/SIGCOMM19.pdf)):

{{< pdf-slides src="/pdfs/ivy_2019_quic_sigcomm.pdf" title="Formal Specification and Testing of QUIC (McMillan & Zuck, SIGCOMM 2019)" aspect="17/22" >}}

## Lineage & Cross-References

- **Foundations of Ivy:** Builds directly on [Ivy (PLDI 2016)](/software-development/software-specifications/ivy/) for decidable SMT reasoning and [Modularity for Decidability & Liveness (2018)](/software-development/software-specifications/ivy-modularity-and-liveness/) for the assume–guarantee `isolate` and `before`/`after` monitor semantics that make role inversion sound.
- **Unified Tool Architecture:** Later consolidated alongside deductive verification, bounded model checking, and C++ code extraction in [Ivy: A Multi-Modal Verification Tool (CAV 2020)](/software-development/software-specifications/ivy-multimodal-verification/).
- **Broader Specification Context:** Contrasts with design-level model checking in [TLA+](/software-development/software-specifications/tla-plus/) and [AWS Formal Methods](/software-development/software-specifications/aws-formal-methods/), closing the specification-to-implementation gap without rewriting production code. Rooted ultimately in assume–guarantee program contracts from [Floyd–Hoare Logic](/software-development/software-specifications/floyd-hoare-logic/). See the full [Software Specifications Timeline](/software-development/software-specifications/timeline/).

## Primary References

| Type | Source | Link |
| :--- | :--- | :--- |
| Primary Paper (SIGCOMM 2019) | K. L. McMillan, L. D. Zuck, *Formal Specification and Testing of QUIC*, ACM SIGCOMM 2019 | [Canonical PDF](https://mcmil.net/pubs/SIGCOMM19.pdf) · [Local PDF](/pdfs/ivy_2019_quic_sigcomm.pdf) · [ACM DL](https://dl.acm.org/doi/10.1145/3341302.3342087) |
| Protocol Standard (IETF) | J. Iyengar, M. Thomson (eds.), *QUIC: A UDP-Based Multiplexed and Secure Transport*, RFC 9000 (2021) | [IETF RFC 9000](https://datatracker.ietf.org/doc/html/rfc9000) |
| Ivy Framework & QUIC Specs | Kenneth L. McMillan, *Ivy Source Repository & QUIC Formal Specification* | [GitHub `kenmcmil/ivy`](https://github.com/kenmcmil/ivy) · [Microsoft Research Project Ivy](https://www.microsoft.com/en-us/research/project/ivy/) |
| Modularity Foundation (PLDI 2018) | M. Taube et al., *Modularity for Decidability of Deductive Verification with Applications to Distributed Systems* | [ACM DL](https://dl.acm.org/doi/10.1145/3192366.3192414) |
| Multi-Modal Tool (CAV 2020) | K. L. McMillan, O. Padon, *Ivy: A Multi-modal Verification Tool for Distributed Algorithms* | [Springer / CAV 2020](https://link.springer.com/chapter/10.1007/978-3-030-53291-8_12) |
