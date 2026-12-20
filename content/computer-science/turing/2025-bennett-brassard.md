---
title: "2025 ACM A.M. Turing Award: Charles H. Bennett & Gilles Brassard — Quantum Information Science & Cryptography"
linkTitle: "(2025) Bennett & Brassard — Quantum Information"
weight: 2025
date: 2026-12-20
description: "How Charles H. Bennett and Gilles Brassard founded quantum cryptography and quantum information science through BB84 quantum key distribution, quantum teleportation, and entanglement distillation."
domains: ["Computer Science"]
tags: ["turing-award", "quantum-computing", "cryptography", "information-theory", "quantum-mechanics"]
timeline:
  id: "turing-2025"
  timelines: ["turing"]
  date: "2025"
  display_date: "2025"
  era: "Deep Learning, Quantum, Hardware & Modern Computing (2016–2025)"
  milestone: "Bennett & Brassard: Quantum Cryptography & Information Science"
  builds_on: ["turing-2002", "turing-2012", "turing-2015"]
---

## Executive Summary

Classical public-key cryptography—such as RSA and Diffie–Hellman—rests on unproven *computational* assumptions (for instance, that factoring large integers is hard). If a faster algorithm or a large-scale quantum computer breaks those assumptions, recorded ciphertext can be decrypted retroactively.

In 1984, **Charles H. Bennett** (IBM Research) and **Gilles Brassard** (Université de Montréal) turned the tables by asking: *what if security were guaranteed not by computational difficulty, but by the laws of quantum physics itself?* Building on Stephen Wiesner's earlier ideas on conjugate coding, they introduced **BB84**—the world's first **Quantum Key Distribution (QKD)** protocol—proving that two parties (Alice and Bob) can establish a shared secret key over an insecure quantum channel such that any eavesdropper (Eve) inevitably disturbs the quantum states and betrays her presence.

Far beyond cryptography, Bennett and Brassard catalyzed the entire discipline of **quantum information science**, showing that quantum entanglement is a quantifiable physical resource for communication and computation:

- **BB84 Quantum Key Distribution (1984) & Privacy Amplification:** Enabled information-theoretically secure key agreement, paired with classical error reconciliation and privacy amplification (Bennett, Brassard & Robert, 1988).
- **Quantum Teleportation (1993):** With Claude Crépeau, Richard Jozsa, Asher Peres, and William Wootters, proved that an unknown quantum state can be transmitted using one shared entangled Bell pair and two classical bits—without ever physically sending the particle.
- **Superdense Coding (1992) & Entanglement Distillation (1996):** Showed how entanglement doubles classical channel capacity and how noisy entangled pairs can be purified into high-fidelity entanglement, laying foundations for quantum repeaters and quantum error correction.
- **Reversible Computing (Bennett, 1973):** Earlier, Bennett proved that any Turing machine can be simulated reversibly with zero thermodynamic energy dissipation per logical step, resolving Landauer's thermodynamic limit of computation.

In marking the first Turing Award dedicated to the quantum realm, Bennett and Brassard received the **2025 ACM A.M. Turing Award** for establishing the foundations of quantum information science and quantum cryptography.

## Conceptual Architecture

```mermaid
flowchart LR
    A["Alice: Random Bits b & Bases θ ∈ {+, ×}"] -->|"Prepare Qubits |0⟩, |1⟩, |+⟩, |-⟩"| QCH["Quantum Channel (Fiber / Free Space)"]
    QCH -.->|"Eavesdropper Eve Measures → Introduces ≥25% Error"| QCH
    QCH --> B["Bob: Measure in Random Bases θ' ∈ {+, ×}"]
    A <-->|"Public Authenticated Channel: Sift Matching Bases (θ = θ')"| B
    B --> QBER{"Estimate Quantum Bit Error Rate (QBER)"}
    QBER -->|"QBER Too High"| ABORT["Abort: Eavesdropping Detected"]
    QBER -->|"QBER Below Threshold"| PA["Error Reconciliation & Privacy Amplification → Shared Secret Key"]
```

## Original Paper (PDF)

Use the arrows, click the left/right edges of a page, or focus the viewer and press `←` / `→` to browse the original paper ([local PDF](/pdfs/turing_2025_bennett_brassard.pdf), [canonical PDF](https://arxiv.org/pdf/2003.06557.pdf)):

{{< pdf-slides src="/pdfs/turing_2025_bennett_brassard.pdf" title="Quantum Cryptography: Public Key Distribution and Coin Tossing (Bennett & Brassard, 1984)" aspect="17/22" >}}

## Core Technical & Mathematical Contributions

### 1. The BB84 Protocol and Non-Orthogonal Quantum States

BB84 encodes each random bit \(b \in \{0, 1\}\) into a single qubit using one of two mutually unbiased (conjugate) orthonormal bases—the rectilinear basis \(Z = \{|0\rangle, |1\rangle\}\) or the diagonal basis \(X = \{|+\rangle, |-\rangle\}\), where:

$$
|+\rangle = \frac{|0\rangle + |1\rangle}{\sqrt{2}}, \qquad |-\rangle = \frac{|0\rangle - |1\rangle}{\sqrt{2}}
$$

Because these states are non-orthogonal (\(|\langle 0 | + \rangle|^2 = 1/2\)) and the **no-cloning theorem** forbids copying an unknown quantum state, an eavesdropper Eve who intercepts and measures a qubit in the wrong basis (which occurs with probability \(1/2\)) collapses the state and introduces a \(1/2\) bit-flip error when Bob later measures in Alice's basis. Consequently, an intercept-resend attack produces a detectable **Quantum Bit Error Rate (QBER)** of at least:

$$
\text{QBER}_{\text{intercept-resend}} = \frac{1}{2} \times \frac{1}{2} = 25\%
$$

After discarding mismatched-basis rounds (*sifting*) and testing a random sample for eavesdropping, Alice and Bob apply classical **information reconciliation** (error correction) and **privacy amplification** (universal hashing) to distill a provably secret key whose mutual information with Eve is exponentially small.

### 2. Quantum Teleportation

In *Teleporting an Unknown Quantum State via Dual Classical and Einstein–Podolsky–Rosen Channels* (1993), Bennett, Brassard, Crépeau, Jozsa, Peres, and Wootters showed how Alice can transfer an arbitrary unknown qubit \(|\psi\rangle = \alpha|0\rangle + \beta|1\rangle\) to Bob using a shared maximally entangled Bell state \(|\Phi^+\rangle_{AB} = \frac{1}{\sqrt{2}}(|00\rangle + |11\rangle)\).

Rewriting the three-qubit joint state \(|\psi\rangle_C \otimes |\Phi^+\rangle_{AB}\) in the Bell basis on Alice's qubits \((C, A)\) yields:

$$
|\psi\rangle_C |\Phi^+\rangle_{AB} = \frac{1}{2}\Bigl( |\Phi^+\rangle_{CA} |\psi\rangle_B + |\Phi^-\rangle_{CA} Z|\psi\rangle_B + |\Psi^+\rangle_{CA} X|\psi\rangle_B + |\Psi^-\rangle_{CA} XZ|\psi\rangle_B \Bigr)
$$

Alice performs a joint Bell measurement on \((C, A)\), destroying her copy of \(|\psi\rangle\) (preserving no-cloning), and sends the 2 classical outcome bits to Bob (preserving relativistic causality). Bob applies the corresponding Pauli correction (\(I, Z, X,\) or \(XZ\)) to recover the exact state \(|\psi\rangle\) without ever learning \(\alpha\) or \(\beta\).

### 3. Entanglement Distillation and Quantum Channel Capacities

Real quantum channels are noisy, degrading entangled states into mixed states \(\rho\). Bennett, Brassard, Popescu, Schumacher, Smolin, and Wootters (1996) introduced **entanglement purification (distillation)**—using local operations and classical communication (LOCC) to convert \(n\) noisy entangled pairs into \(m < n\) nearly pure Bell pairs, quantifying entanglement as a fungible information-theoretic currency (the **ebit**) and connecting quantum communication directly to **quantum error-correcting codes**.

## Lasting Impact

- **Birth of Quantum Information Science:** Bennett and Brassard reframed quantum mechanics from a theory of microscopic physics into a theory of information, communication, and computation.
- **Quantum Networks & Satellite QKD:** BB84 and its descendants have been deployed over metropolitan optical fiber networks and satellite-to-ground links (such as the Micius satellite), proving physical-layer quantum security at continental scales.
- **Fault-Tolerant Quantum Computing:** Quantum teleportation (gate teleportation), entanglement distillation, and Bennett's reversible computing theory are core building blocks of modern fault-tolerant quantum computers and quantum repeaters.

## Primary References

- Charles H. Bennett and Gilles Brassard, [*Quantum Cryptography: Public Key Distribution and Coin Tossing*](https://arxiv.org/abs/2003.06557), *Proceedings of IEEE International Conference on Computers, Systems and Signal Processing*, Bangalore, pp. 175–179, December 1984 (reprinted in *Theoretical Computer Science*, Vol. 560, pp. 7–11, 2014).
- Charles H. Bennett, Gilles Brassard, Claude Crépeau, Richard Jozsa, Asher Peres, and William K. Wootters, [*Teleporting an Unknown Quantum State via Dual Classical and Einstein–Podolsky–Rosen Channels*](https://journals.aps.org/prl/abstract/10.1103/PhysRevLett.70.1895), *Physical Review Letters*, Vol. 70, No. 13, pp. 1895–1899, March 1993.
- Charles H. Bennett, Gilles Brassard, Sandu Popescu, Benjamin Schumacher, John A. Smolin, and William K. Wootters, [*Purification of Noisy Entanglement and Faithful Teleportation via Noisy Channels*](https://journals.aps.org/prl/abstract/10.1103/PhysRevLett.76.722), *Physical Review Letters*, Vol. 76, No. 5, pp. 722–725, January 1996.
- ACM A.M. Turing Award Citation: [Charles H. Bennett and Gilles Brassard (2025)](https://amturing.acm.org/).
