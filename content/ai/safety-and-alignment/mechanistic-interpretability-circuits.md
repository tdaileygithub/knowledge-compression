---
title: "Circuits & Mechanistic Interpretability (Olah 2020 & Transformer Circuits)"
linkTitle: "(2020) Circuits & Mechanistic Interpretability"
weight: 2020
date: 2026-12-12
description: "Deep dive into Circuits and Mechanistic Interpretability—from Olah et al. (2020, Zoom In) and Elhage et al. (2021, Transformer Circuits) to induction heads (Olsson et al., 2022) and reverse-engineering neural network computations."
domains:
  - "AI"
  - "Software Security"
tags:
  - "interpretability"
  - "ai-safety"
  - "transformers"
  - "mechanistic-interpretability"
timeline:
  id: "mechanistic-interpretability-circuits-2020"
  timelines:
    - "safety-and-alignment"
  date: "2020-03"
  display_date: "Mar 2020"
  era: "Alignment, Interpretability & Adversarial Threat Modeling"
  milestone: "Circuits & Mechanistic Interpretability"
  builds_on: []
---

In March 2020, Chris Olah, Nick Cammarata, Ludwig Schubert, Gabriel Goh, Michael Petrov, and Shan Carter published [*Zoom In: An Introduction to Circuits*](https://distill.pub/2020/circuits/zoom-in/) on Distill, proposing that neural networks can be studied like biological or electronic circuits—reverse-engineering individual **features** and the **weighted subgraphs (circuits)** connecting them. In December 2021, Nelson Elhage, Neel Nanda, Catherine Olsson, and colleagues extended this program to language models in [*A Mathematical Framework for Transformer Circuits*](https://transformer-circuits.pub/2021/framework/index.html), followed by [*In-context Learning and Induction Heads*](https://arxiv.org/abs/2209.11895) ([arXiv PDF](https://arxiv.org/pdf/2209.11895), [local PDF](/pdfs/olsson_2022_induction_heads.pdf)) in 2022.

Together, these works founded **mechanistic interpretability**: the effort to understand neural networks from the inside out by decomposing their weights and activations into human-understandable algorithms.

## Companion Paper (PDF) — Induction Heads & Transformer Circuits

Because *Zoom In* (`distill.pub`) and *A Mathematical Framework for Transformer Circuits* (`transformer-circuits.pub`) were published as interactive HTML monographs without official arXiv PDFs, the viewer below embeds their companion Transformer Circuits arXiv paper, **Olsson et al. (2022), *In-context Learning and Induction Heads*** ([local PDF](/pdfs/olsson_2022_induction_heads.pdf), [arXiv PDF](https://arxiv.org/pdf/2209.11895)):

{{< pdf-slides src="/pdfs/olsson_2022_induction_heads.pdf" title="In-context Learning and Induction Heads (Olsson, Elhage, Nanda et al., 2022)" aspect="17/22" >}}

## Simplified in Plain English

Most safety evaluations treat a neural network as a **black box**: feed inputs in, check outputs, and hope nothing hidden goes wrong. Mechanistic interpretability opens the box and asks: *what actual algorithm did gradient descent compile into these weights?*

- **Features** are the meaningful directions in activation space (such as curve detectors in vision CNNs or syntax/entity directions in LLMs).
- **Circuits** are small subgraphs of weights wiring earlier features into later ones (for example, combining oriented curve detectors into a car-wheel detector, or wiring two attention heads to copy repeating token patterns).
- **Universality** hypothesizes that different architectures trained on similar tasks converge on analogous features and circuits—just as independent vision models all learn Gabor filters and curve detectors.

## Core Mathematical Framework for Transformer Circuits

Elhage et al. (2021) reframed the Transformer around the **residual stream** \(x_0, x_1, \dots, x_L\) as a shared linear communication bus: every attention head and MLP reads a low-rank projection from the residual stream and adds its output back into it.

### 1. Separating the QK and OV Circuits

For a single attention head \(h\) with projection matrices \(W_Q^h, W_K^h, W_V^h, W_O^h\), the head's contribution splits cleanly into two independent bilinear circuits:

$$
A^h = \operatorname{softmax}\!\left(x^\top W_{QK}^h x\right), \quad \text{where} \quad W_{QK}^h = \left(W_Q^h\right)^\top W_K^h
$$

$$
\Delta x^h = \left(A^h \otimes W_{OV}^h\right) x, \quad \text{where} \quad W_{OV}^h = W_O^h W_V^h
$$

- **QK circuit (\(W_{QK}^h\)):** Determines *which* earlier source token a destination token attends to.
- **OV circuit (\(W_{OV}^h\)):** Determines *what information* is copied from that source token into the destination token's residual stream (and ultimately the output logits).

### 2. Induction Heads: A Two-Layer Copying Circuit

One of the landmark discoveries of the Transformer Circuits program is the **induction head**—a two-layer attention circuit that implements general pattern completion (`[A][B] ... [A] -> [B]`):

```mermaid
flowchart LR
    T1["Token [A] at pos i"] --> L1["Layer 1: Previous-Token Head (Copies [A] info into pos i+1)"]
    T2["Token [B] at pos i+1"] --> L1
    L1 --> RS["Residual Stream at pos i+1 holds [B] + prev=[A]"]
    T3["Current Token [A] at pos t"] --> L2["Layer 2: Induction Head (QK matches current [A] to prev=[A] at pos i+1)"]
    RS --> L2
    L2 --> OUT["OV Circuit Copies [B] -> Boosts Logit for Next Token [B]"]
```

Olsson et al. (2022) showed that during pretraining, LLMs undergo a sharp **phase change** right when induction heads form—causing a sudden leap in **in-context learning** ability across arbitrary unseen token sequences.

## Key Concepts & Challenges

| Concept | Meaning | Safety & Auditing Implication |
| --- | --- | --- |
| **Polysemanticity** | A single neuron activates for multiple unrelated concepts | Naive neuron-by-neuron inspection can miss hidden behaviors |
| **Superposition** | Networks pack more sparse features than dimensions by storing them as nearly orthogonal directions | Motivated Sparse Autoencoders (SAEs) to recover monosemantic features |
| **K-Composition / Q-Composition / V-Composition** | Later attention heads reading outputs written by earlier heads into the residual stream | Explains how multi-step algorithms (like induction heads) emerge across layers |
| **Path Patching & Activation Patching** | Surgically replacing intermediate activations to verify causal circuit responsibility | Enables causal verification rather than correlational attribution |

## Practical Takeaways

- **White-box auditing complements behavioral red-teaming:** Behavioral benchmarks fail against stealthy backdoors ([Sleeper Agents](/ai/safety-and-alignment/sleeper-agents/) and [Trojan neurons - Lazarus](/ai/safety-and-alignment/microsoft-lazarus-dormant-neuron-backdoors/)), whereas mechanistic weight/activation inspection can flag anomalous circuits directly.
- **Think in terms of the residual stream:** Viewing attention heads and MLPs as independent readers/writers on a shared linear bus makes Transformer mechanics dramatically easier to analyze and debug.
- **Causal intervention over saliency:** Always test hypothesized circuits via ablation or activation patching to confirm they are both necessary and sufficient for the target behavior.

## References & Provenance

| Type | Source | Link |
| --- | --- | --- |
| Foundational Vision Circuits | Olah, Cammarata, Schubert, Goh, Petrov, Carter — *Zoom In: An Introduction to Circuits* (Distill, Mar 2020) | [Distill Article](https://distill.pub/2020/circuits/zoom-in/) |
| Transformer Circuits Framework | Elhage, Nanda, Olsson et al. — *A Mathematical Framework for Transformer Circuits* (Dec 2021) | [Transformer Circuits Thread](https://transformer-circuits.pub/2021/framework/index.html) |
| Companion arXiv Paper | Olsson, Elhage, Nanda et al. — *In-context Learning and Induction Heads* (`arXiv:2209.11895`, Sep 2022) | [arXiv Abstract](https://arxiv.org/abs/2209.11895) / [arXiv PDF](https://arxiv.org/pdf/2209.11895) |
| Local PDF Copy | Repository-hosted PDF embedded via `pdf-slides` viewer | [Local PDF](/pdfs/olsson_2022_induction_heads.pdf) |
| Related Theory | Elhage et al. — *Toy Models of Superposition* (`arXiv:2209.10652`) | [arXiv Abstract](https://arxiv.org/abs/2209.10652) |
| Downstream Security Application | Weight-level inspection of dormant-neuron backdoors | [Trojan neurons - Lazarus](/ai/safety-and-alignment/microsoft-lazarus-dormant-neuron-backdoors/) |
