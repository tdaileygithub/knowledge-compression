---
title: "Universal Approximation, Functional Analysis & Transformer Expressivity"
linkTitle: "Universal Approximation & Expressivity"
weight: 50
date: 2026-11-30
description: "Formal statements of the Cybenko–Hornik universal approximation theorem, depth-vs-width separation, Yun et al.'s Transformer sequence-to-sequence universality, continuous integral-operator views of attention, and circuit complexity bounds (TC⁰ vs. Chain-of-Thought)."
domains:
  - "AI"
tags:
  - "foundations"
  - "mathematics"
  - "functional-analysis"
  - "universal-approximation"
  - "transformers"
---

Before asking whether an LLM can *learn* a function from finite data, mathematical theory asks whether the architecture can *represent* it at all. **Functional analysis** establishes that both feedforward MLPs and Transformers are universal approximators on compact function spaces; **depth-separation theorems** explain why deep networks represent hierarchical functions exponentially more compactly than shallow ones; and **circuit complexity** characterizes the exact computational boundary between a single forward pass and autoregressive **Chain-of-Thought** reasoning.

## Canonical Source (PDF)

Browse Chulhee Yun, Srinadh Bhojanapalli, Ankit Singh Rawat, Sashank J. Reddi, and Sanjiv Kumar's ICLR 2020 paper [*Are Transformers universal approximators of sequence-to-sequence functions?*](https://arxiv.org/abs/1912.10077) (`arXiv:1912.10077`), which proved that multi-head self-attention combined with position-wise FFNs and positional encodings is dense in continuous sequence-to-sequence mappings. Use the arrows or `←` / `→` keys to navigate:

{{< pdf-slides src="/pdfs/yun_2019_transformer_universality.pdf" title="Are Transformers universal approximators of sequence-to-sequence functions? (Yun et al., 2019/2020)" aspect="17/22" >}}

## Formal Theorems

### 1. Classical Universal Approximation (Cybenko 1989; Hornik 1991; Leshno et al. 1993)

Let \( K \subset \mathbb{R}^d \) be a compact set and \( C(K) \) the Banach space of continuous real-valued functions on \( K \) equipped with the supremum norm \( \|f\|_\infty = \sup_{x \in K} |f(x)| \).

**Theorem (Universal Approximation for Single-Hidden-Layer MLPs).** Let \( \sigma : \mathbb{R} \to \mathbb{R} \) be a continuous activation function. The set of finite single-hidden-layer neural networks

$$
\mathcal{N}_\sigma = \left\{ x \mapsto \sum_{i=1}^{m} c_i \,\sigma(w_i^\top x + b_i) \;\middle|\; m \in \mathbb{N},\; c_i, b_i \in \mathbb{R},\; w_i \in \mathbb{R}^d \right\}
$$

is dense in \( C(K) \) (i.e., for every \( f \in C(K) \) and \( \varepsilon > 0 \), there exists \( g \in \mathcal{N}_\sigma \) with \( \|f - g\|_\infty < \varepsilon \)) **if and only if** \( \sigma \) is *not a polynomial*.

- **Proof idea (Cybenko):** Apply the **Hahn–Banach theorem** and **Riesz representation theorem** — if the closure of \( \mathcal{N}_\sigma \) were a proper subspace of \( C(K) \), there would exist a nonzero signed Borel measure \( \mu \) orthogonal to every \( \sigma(w^\top x + b) \), contradicting the discriminatory property of non-polynomial activations.

### 2. Depth vs. Width Separation (Compositional Efficiency)

While width-only networks are universal in the limit, depth yields an **exponential reduction in required parameters** for compositional functions.

**Theorem (Piecewise-Linear Region Counting — Montúfar et al., 2014; Telgarsky, 2016).** A ReLU network of width \( w \) and depth \( L \) partitions \( \mathbb{R}^d \) into up to \( \Omega\!\left((w/d)^{(L-1)d} w^d\right) \) linear regions — growing **exponentially in depth \( L \)** while only **polynomially in width \( w \)**. Specifically, Telgarsky constructed 1D sawtooth functions computable by an \( O(L) \)-layer, constant-width ReLU network that require \( \Omega(2^L) \) neurons in any shallow (\( o(L) \)-layer) network.

```function-plot
{
  "title": "Depth Separation Intuition: Linear Regions vs. Depth (Width w = 4, d = 1)",
  "xLabel": "Network Depth L (Hidden Layers)",
  "yLabel": "Log₁₀ Max Linear Regions (log₁₀(w^L))",
  "xSymbol": "L",
  "xRange": [1, 10],
  "yRange": [0, 6.5],
  "xTicks": [1, 2, 4, 6, 8, 10],
  "yTicks": [0, 1, 2, 3, 4, 5, 6],
  "series": [
    {
      "label": "Deep ReLU network: log₁₀(4^L) = L · log₁₀(4) (exponential)",
      "shortLabel": "Deep (4^L)",
      "expr": "x * ln(4) / ln(10)",
      "color": "#2563eb",
      "width": 2.5
    },
    {
      "label": "Shallow network with same param budget (4L units): log₁₀(4L)",
      "shortLabel": "Shallow (4L)",
      "expr": "ln(4 * x) / ln(10)",
      "color": "#d97706",
      "dashed": true,
      "width": 2
    }
  ],
  "points": [
    { "x": 8, "y": 4.816, "label": "L = 8: 65,536 regions", "color": "#2563eb", "align": "end", "dy": -12 }
  ]
}
```

### 3. Sequence-to-Sequence Universality of Transformers (Yun et al., 2020)

Let \( \mathcal{F}_{\mathrm{CD}} \) be the class of continuous functions \( f : \mathbb{R}^{n \times d} \to \mathbb{R}^{n \times d} \) with compact support, and \( \mathcal{F}_{\mathrm{PE}} \subset \mathcal{F}_{\mathrm{CD}} \) the subset of **permutation-equivariant** functions (\( f(\Pi X) = \Pi f(X) \) for every permutation matrix \( \Pi \)).

**Theorem (Yun et al., 2020).** For any \( p \in [1, \infty) \) and \( \varepsilon > 0 \):

1. Pure Transformer blocks (2-head self-attention of head size 1 + position-wise ReLU FFNs of hidden width 4) are dense in \( \mathcal{F}_{\mathrm{PE}} \) in the \( L^p \) norm.
2. Adding **positional encodings** \( X + E \) breaks permutation equivariance and makes Transformers universal approximators of **all** continuous sequence-to-sequence functions \( \mathcal{F}_{\mathrm{CD}} \).

The constructive proof reveals a clean division of labor inside every Transformer block:

- **Self-attention layers** perform *contextual mapping*, hashing each token's surrounding sequence context into a unique code vector.
- **Feed-forward layers** act as *key-value lookup memories*, mapping each contextualized code to the desired output value.

## Continuous-Domain View: Attention as an Integral Operator

In the continuous limit as sequence length \( n \to \infty \) and depth \( L \to \infty \), a deep residual Transformer block \( x^{(\ell+1)} = x^{(\ell)} + \Delta t \, \mathcal{A}(x^{(\ell)}) \) discretizes a **non-local integro-differential equation (Neural ODE / interacting particle system)**:

$$
\frac{\partial u(s, t)}{\partial t} = \frac{\int_\Omega \exp\!\left(\frac{\langle W_Q u(s,t),\, W_K u(s',t)\rangle}{\sqrt{d_k}}\right) W_V u(s', t)\, ds'}{\int_\Omega \exp\!\left(\frac{\langle W_Q u(s,t),\, W_K u(s',t)\rangle}{\sqrt{d_k}}\right) ds'}
$$

Here self-attention is a **Nadaraya–Watson kernel smoother** with a learned asymmetric exponential kernel \( \kappa(q, k) = \exp(q^\top k / \sqrt{d_k}) \), transporting token particles along a continuous flow field (Geshkovski et al., 2023 show that pure self-attention dynamics induce metastable clustering of tokens on the unit sphere).

## Formal Expressivity & Circuit Complexity (\( \mathrm{TC}^0 \) vs. Chain-of-Thought)

Expressivity over *fixed-precision* finite-depth Transformers reveals why **inference-time token generation (Chain-of-Thought)** fundamentally expands computational power:

```mermaid
flowchart LR
    FP["Fixed-Depth Transformer<br/>(Single Forward Pass)"] --> TC0["Uniform TC⁰<br/>(Constant-Depth Threshold Circuits)"]
    TC0 -->|"Cannot solve in 1 step<br/>(under TC⁰ ≠ NC¹)"| LIM["Parity, Arbitrary Automata,<br/>Deep Graph Reachability"]
    FP -->|"Autoregressive Loop<br/>+ T(n) CoT Scratchpad Tokens"| COT["Chain-of-Thought<br/>Transformer"]
    COT --> TM["Polynomial-Time /<br/>Turing-Complete Computation"]
```

| Computation Regime | Formal Complexity Class | What It Can Compute |
| --- | --- | --- |
| **Fixed-depth Transformer (1 pass, log-precision)** | Uniform \( \mathrm{TC}^0 \) (Merrill & Sabharwal, 2023) | Parallelizable aggregation, bounded-depth arithmetic, pattern matching |
| **Transformer + \( O(\log n) \) CoT steps** | Beyond \( \mathrm{TC}^0 \) (approaches \( \mathrm{NC}^1 \) / \( \mathrm{L} \)) | Regular languages, balanced parentheses, deeper tree evaluation |
| **Transformer + \( \mathrm{poly}(n) \) CoT steps** | \( \mathrm{P} \) (Turing-complete for unbounded steps; Pérez et al., 2021; Feng et al., 2023) | Arbitrary polynomial-time algorithms, dynamic programming, state-machine simulation |

## References & Provenance

| Type | Source | Link |
| --- | --- | --- |
| Canonical Paper (arXiv) | Chulhee Yun et al. — *Are Transformers universal approximators of sequence-to-sequence functions?* (ICLR 2020, arXiv:1912.10077) | [arXiv PDF](https://arxiv.org/pdf/1912.10077) / [arXiv Abstract](https://arxiv.org/abs/1912.10077) |
| CoT & Expressivity (arXiv) | Guhao Feng et al. — *Towards Revealing the Mystery behind Chain of Thought: A Theoretical Perspective* (NeurIPS 2023, arXiv:2305.15408) | [arXiv PDF](https://arxiv.org/pdf/2305.15408) |
| Wikipedia | Universal approximation theorem, Functional analysis, TC⁰ (complexity), Nadaraya–Watson estimator | [Universal approximation theorem](https://en.wikipedia.org/wiki/Universal_approximation_theorem) / [Functional analysis](https://en.wikipedia.org/wiki/Functional_analysis) / [TC⁰](https://en.wikipedia.org/wiki/TC0) |
| Wolfram MathWorld (Mathematica) | Formal definitions of Banach Space, Hahn–Banach Theorem, and Dense Set | [Banach Space](https://mathworld.wolfram.com/BanachSpace.html) / [Hahn–Banach Theorem](https://mathworld.wolfram.com/Hahn-BanachTheorem.html) / [Dense Set](https://mathworld.wolfram.com/DenseSet.html) |
| Related Site Articles | Transformer architecture and positional symmetry breaking | [Attention Is All You Need](/ai/deep-learning/attention-is-all-you-need/) / [Geometry & Positional Structures](/ai/foundations/geometry-and-positional-structures/) |
