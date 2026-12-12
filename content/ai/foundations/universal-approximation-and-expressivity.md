---
title: "Universal Approximation, Functional Analysis & Transformer Expressivity"
linkTitle: "(2019) Universal Approximation & Expressivity"
weight: 2019
date: 2026-11-30
description: "Intuitive guide and formal statements of the Cybenko–Hornik universal approximation theorem, depth-vs-width separation, Yun et al.'s Transformer sequence-to-sequence universality, continuous integral-operator views of attention, and circuit complexity bounds (TC⁰ vs. Chain-of-Thought)."
domains:
  - "AI"
tags:
  - "foundations"
  - "mathematics"
  - "functional-analysis"
  - "universal-approximation"
  - "transformers"
timeline:
  id: "transformer-universality-2019"
  timelines:
    - "foundations"
  date: "2019-12"
  display_date: "Dec 2019"
  era: "Modern Deep Learning & LLM Theory"
  milestone: "Universal Approximation & Transformer Expressivity"
  builds_on:
    - "cybenko-uat-1989"
---

Before asking whether an LLM can *learn* a rule from training data, mathematicians first ask a more basic question: **can the architecture even represent that rule in principle?** Think of neural network layers like LEGO bricks. **Universal approximation** proves that with enough simple bricks, neural networks and Transformers can match almost any continuous input-output pattern. **Depth separation** explains why stacking layers vertically builds complex patterns exponentially faster than laying bricks in one flat row. Finally, **circuit complexity** reveals why letting an LLM write out step-by-step **Chain-of-Thought** scratchpad notes gives it vastly more reasoning power than answering in a single instant pass.

Formally, **functional analysis** establishes that both feedforward MLPs and Transformers are universal approximators on compact function spaces; **depth-separation theorems** explain why deep networks represent hierarchical functions exponentially more compactly than shallow ones; and **circuit complexity** characterizes the exact computational boundary between a single forward pass and autoregressive **Chain-of-Thought** reasoning.

## How to Read the Symbols on This Page

| Symbol | Spoken As | Plain-English Meaning |
| --- | --- | --- |
| \( K \subset \mathbb{R}^d \) | "compact set K" | A bounded, closed input region (no inputs running off to infinity) |
| \( C(K) \) | "continuous functions on K" | All smooth or unbroken functions defined over region \( K \) |
| \( \|f\|_\infty \) | "infinity norm of f" | The single worst-case gap (maximum error) between two functions on \( K \) |
| \( \sigma \) | "sigma" | A nonlinear activation function (such as `ReLU` or `sigmoid`) |
| \( L \) and \( w \) | "depth L, width w" | How many layers tall (`L`) vs. how many neurons wide (`w`) a network is |
| \( \mathcal{F}_{\mathrm{PE}} \) | "permutation-equivariant functions" | Sequence maps whose output scrambles identically if you scramble the input order |
| \( \mathrm{TC}^0 \) | "T-C zero" | Problems solvable by a fixed-depth circuit of parallel majority/threshold gates |
| \( \mathrm{P} \) | "complexity class P" | Problems solvable by a step-by-step algorithm in polynomial time |

## Canonical Source (PDF)

> **Reading tip:** You do not need to read Yun et al.'s proof first—the sections below translate every theorem into everyday analogies before showing the formal functional analysis and complexity statements.

Browse Chulhee Yun, Srinadh Bhojanapalli, Ankit Singh Rawat, Sashank J. Reddi, and Sanjiv Kumar's ICLR 2020 paper [*Are Transformers universal approximators of sequence-to-sequence functions?*](https://arxiv.org/abs/1912.10077) (`arXiv:1912.10077`), which proved that multi-head self-attention combined with position-wise FFNs and positional encodings is dense in continuous sequence-to-sequence mappings. Use the arrows or `←` / `→` keys to navigate:

{{< pdf-slides src="/pdfs/yun_2019_transformer_universality.pdf" title="Are Transformers universal approximators of sequence-to-sequence functions? (Yun et al., 2019/2020)" aspect="17/22" >}}

## Core Concepts: From Intuition to Formal Math

### 1. Classical Universal Approximation (Cybenko 1989; Hornik 1991; Leshno et al. 1993)

**In plain English:** You can trace almost any smooth curved hillside out of enough tiny rectangular step-blocks. In the exact same way, a neural network with just **one wide hidden layer** can approximate any continuous function on a bounded domain as closely as you want—**provided** its activation function \( \sigma \) has a genuine non-polynomial bend (like `ReLU` or `sigmoid`). If \( \sigma \) were merely a polynomial (say \( x^2 \)), combining polynomials could only ever produce polynomials of bounded degree—never arbitrary shapes!

**Worked 1D bump intuition:** Two `ReLU` hinges combined as `relu(x) - relu(x - 1)` create a simple ramp that flattens at height `1`. Subtracting a shifted ramp creates a localized tent/bump. By lining up enough narrow bumps at different heights, a single hidden layer can hug *any* continuous curve within tolerance \( \varepsilon \).

**Formal Mathematics:**

Let \( K \subset \mathbb{R}^d \) be a compact set and \( C(K) \) the Banach space of continuous real-valued functions on \( K \) equipped with the supremum norm \( \|f\|_\infty = \sup_{x \in K} |f(x)| \).

**Theorem (Universal Approximation for Single-Hidden-Layer MLPs).** Let \( \sigma : \mathbb{R} \to \mathbb{R} \) be a continuous activation function. The set of finite single-hidden-layer neural networks

$$
\mathcal{N}_\sigma = \left\{ x \mapsto \sum_{i=1}^{m} c_i \,\sigma(w_i^\top x + b_i) \;\middle|\; m \in \mathbb{N},\; c_i, b_i \in \mathbb{R},\; w_i \in \mathbb{R}^d \right\}
$$

is dense in \( C(K) \) (i.e., for every \( f \in C(K) \) and \( \varepsilon > 0 \), there exists \( g \in \mathcal{N}_\sigma \) with \( \|f - g\|_\infty < \varepsilon \)) **if and only if** \( \sigma \) is *not a polynomial*.

- **Proof idea (Cybenko):** Apply the **Hahn–Banach theorem** and **Riesz representation theorem** — if the closure of \( \mathcal{N}_\sigma \) were a proper subspace of \( C(K) \), there would exist a nonzero signed Borel measure \( \mu \) orthogonal to every \( \sigma(w^\top x + b) \), contradicting the discriminatory property of non-polynomial activations.

### 2. Depth vs. Width Separation (Compositional Efficiency)

**In plain English:** If a single hidden layer can approximate anything, why do modern networks stack dozens of layers? Think of **folding a sheet of paper**: one fold gives `2` layers, two folds give `4`, and ten folds give `1,024` (`2^10`). Deep neural networks work the exact same way—each new layer folds the linear pieces created by the previous layer, multiplying the number of regions **exponentially** with depth \( L \), whereas adding neurons side-by-side in a flat layer only adds pieces one at a time.

**Formal Mathematics:**

While width-only networks are universal in the limit, depth yields an **exponential reduction in required parameters** for compositional functions.

**Theorem (Piecewise-Linear Region Counting — Montúfar et al., 2014; Telgarsky, 2016).** A ReLU network of width \( w \) and depth \( L \) partitions \( \mathbb{R}^d \) into up to \( \Omega\!\left((w/d)^{(L-1)d} w^d\right) \) linear regions — growing **exponentially in depth \( L \)** while only **polynomially in width \( w \)**. Specifically, Telgarsky constructed 1D sawtooth functions computable by an \( O(L) \)-layer, constant-width ReLU network that require \( \Omega(2^L) \) neurons in any shallow (\( o(L) \)-layer) network.

*How to read the plot:* The vertical axis uses a base-10 log scale (`1` = 10 regions, `4` = 10,000 regions, `6` = 1,000,000 regions). Stacking `8` narrow layers (`w = 4`, blue curve) carves **65,536** regions, whereas spending the same parameter budget in one flat layer (amber dashed) produces only **32**!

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

**In plain English:** Inside every Transformer block, two halves split the job cleanly:

1. **Self-attention** acts as a **context tagger**—it scans the whole sentence and stamps each token with a fingerprint of the words around it.
2. **Feed-forward (MLP) layers** act as a **lookup dictionary**—they read each token's contextual fingerprint and look up the right transformed value.

Without position numbers, attention treats a sentence like an unordered bag of words (`permutation-equivariant`); once you add **positional encodings**, Transformers become universal approximators for *every* continuous sequence-to-sequence function.

**Formal Mathematics:**

Let \( \mathcal{F}_{\mathrm{CD}} \) be the class of continuous functions \( f : \mathbb{R}^{n \times d} \to \mathbb{R}^{n \times d} \) with compact support, and \( \mathcal{F}_{\mathrm{PE}} \subset \mathcal{F}_{\mathrm{CD}} \) the subset of **permutation-equivariant** functions (\( f(\Pi X) = \Pi f(X) \) for every permutation matrix \( \Pi \)).

**Theorem (Yun et al., 2020).** For any \( p \in [1, \infty) \) and \( \varepsilon > 0 \):

1. Pure Transformer blocks (2-head self-attention of head size 1 + position-wise ReLU FFNs of hidden width 4) are dense in \( \mathcal{F}_{\mathrm{PE}} \) in the \( L^p \) norm.
2. Adding **positional encodings** \( X + E \) breaks permutation equivariance and makes Transformers universal approximators of **all** continuous sequence-to-sequence functions \( \mathcal{F}_{\mathrm{CD}} \).

The constructive proof reveals a clean division of labor inside every Transformer block:

- **Self-attention layers** perform *contextual mapping*, hashing each token's surrounding sequence context into a unique code vector.
- **Feed-forward layers** act as *key-value lookup memories*, mapping each contextualized code to the desired output value.

## Continuous-Domain View: Attention as an Integral Operator

**In plain English:** Imagine zooming out from discrete layers and tokens to watch thousands of tokens moving like particles in a continuous fluid. Each attention layer acts like a **smooth weighted average** (a gentle gravitational pull) where tokens with matching queries and keys pull each other closer—naturally forming clusters of related ideas.

**Formal Mathematics:**

In the continuous limit as sequence length \( n \to \infty \) and depth \( L \to \infty \), a deep residual Transformer block \( x^{(\ell+1)} = x^{(\ell)} + \Delta t \, \mathcal{A}(x^{(\ell)}) \) discretizes a **non-local integro-differential equation (Neural ODE / interacting particle system)**:

$$
\frac{\partial u(s, t)}{\partial t} = \frac{\int_\Omega \exp\!\left(\frac{\langle W_Q u(s,t),\, W_K u(s',t)\rangle}{\sqrt{d_k}}\right) W_V u(s', t)\, ds'}{\int_\Omega \exp\!\left(\frac{\langle W_Q u(s,t),\, W_K u(s',t)\rangle}{\sqrt{d_k}}\right) ds'}
$$

Here self-attention is a **Nadaraya–Watson kernel smoother** with a learned asymmetric exponential kernel \( \kappa(q, k) = \exp(q^\top k / \sqrt{d_k}) \), transporting token particles along a continuous flow field (Geshkovski et al., 2023 show that pure self-attention dynamics induce metastable clustering of tokens on the unit sphere).

## Formal Expressivity & Circuit Complexity (\( \mathrm{TC}^0 \) vs. Chain-of-Thought)

**In plain English:** Universal approximation assumes precision and size can grow without limit, whereas a real GPU runs at **fixed precision** (`16`-bit or `8`-bit floats) and **fixed depth** (`L` layers). In that realistic setting, a single forward pass is like taking **one instant glance** at a chessboard: you can spot global patterns in parallel (`TC⁰`), but you cannot trace a 50-step chain of deductions in one instant.

Letting the LLM generate **Chain-of-Thought (CoT)** tokens acts like handing it **scratch paper**: each word it writes out becomes part of the input for its next forward pass, turning a shallow parallel pattern matcher into a general step-by-step computer (`P` / Turing-complete).

**Formal Mathematics:**

Expressivity over *fixed-precision* finite-depth Transformers reveals why **inference-time token generation (Chain-of-Thought)** fundamentally expands computational power:

```mermaid
flowchart LR
    FP["Fixed-Depth Transformer<br/>(Single Forward Pass)"] --> TC0["Uniform TC⁰<br/>(Constant-Depth Threshold Circuits)"]
    TC0 -->|"Cannot solve in 1 step<br/>(under TC⁰ ≠ NC¹)"| LIM["Parity, Arbitrary Automata,<br/>Deep Graph Reachability"]
    FP -->|"Autoregressive Loop<br/>+ T(n) CoT Scratchpad Tokens"| COT["Chain-of-Thought<br/>Transformer"]
    COT --> TM["Polynomial-Time /<br/>Turing-Complete Computation"]
```

*Reading the diagram:* a single forward pass is capped at constant-depth parallel circuits (`TC⁰`), whereas feeding intermediate Chain-of-Thought tokens back into the model unlocks full sequential polynomial-time computation.

| Computation Regime | Plain-English Capability | Formal Complexity Class | What It Can Compute |
| --- | --- | --- | --- |
| **Fixed-depth Transformer (1 pass, log-precision)** | Instant parallel glance over the whole prompt | Uniform \( \mathrm{TC}^0 \) (Merrill & Sabharwal, 2023) | Parallelizable aggregation, bounded-depth arithmetic, pattern matching |
| **Transformer + \( O(\log n) \) CoT steps** | Short scratchpad for nested structure | Beyond \( \mathrm{TC}^0 \) (approaches \( \mathrm{NC}^1 \) / \( \mathrm{L} \)) | Regular languages, balanced parentheses, deeper tree evaluation |
| **Transformer + \( \mathrm{poly}(n) \) CoT steps** | Full multi-step algorithm execution on scratch paper | \( \mathrm{P} \) (Turing-complete for unbounded steps; Pérez et al., 2021; Feng et al., 2023) | Arbitrary polynomial-time algorithms, dynamic programming, state-machine simulation |

## References & Provenance

| Type | Source | Link |
| --- | --- | --- |
| Canonical Paper (arXiv) | Chulhee Yun et al. — *Are Transformers universal approximators of sequence-to-sequence functions?* (ICLR 2020, arXiv:1912.10077) | [arXiv PDF](https://arxiv.org/pdf/1912.10077) / [arXiv Abstract](https://arxiv.org/abs/1912.10077) |
| CoT & Expressivity (arXiv) | Guhao Feng et al. — *Towards Revealing the Mystery behind Chain of Thought: A Theoretical Perspective* (NeurIPS 2023, arXiv:2305.15408) | [arXiv PDF](https://arxiv.org/pdf/2305.15408) |
| Wikipedia | Universal approximation theorem, Functional analysis, Banach space, Hahn–Banach theorem, Kernel regression, Neural differential equation, TC⁰ (complexity), P (complexity) | [Universal approximation theorem](https://en.wikipedia.org/wiki/Universal_approximation_theorem) / [Functional analysis](https://en.wikipedia.org/wiki/Functional_analysis) / [Banach space](https://en.wikipedia.org/wiki/Banach_space) / [Hahn–Banach](https://en.wikipedia.org/wiki/Hahn%E2%80%93Banach_theorem) / [Kernel regression](https://en.wikipedia.org/wiki/Kernel_regression) / [Neural ODE](https://en.wikipedia.org/wiki/Neural_differential_equation) / [TC⁰](https://en.wikipedia.org/wiki/TC0) / [P (complexity)](https://en.wikipedia.org/wiki/P_(complexity)) |
| Wolfram MathWorld | Formal definitions of Banach Space, Hahn–Banach Theorem, and Dense Set | [Banach Space](https://mathworld.wolfram.com/BanachSpace.html) / [Hahn–Banach Theorem](https://mathworld.wolfram.com/Hahn-BanachTheorem.html) / [Dense Set](https://mathworld.wolfram.com/DenseSet.html) |
| Wolfram Demonstrations | Interactive neural-network classification and sigmoid function visualizations | [Solving the Hole-in-the-Square Problem with a Neural Network](https://demonstrations.wolfram.com/SolvingTheHoleInTheSquareProblemWithANeuralNetwork/) / [The Gompertz Sigmoid Function and Its Derivative](https://demonstrations.wolfram.com/TheGompertzSigmoidFunctionAndItsDerivative/) |
| Related Site Articles | Transformer architecture and positional symmetry breaking | [Attention Is All You Need](/ai/deep-learning/attention-is-all-you-need/) / [Geometry & Positional Structures](/ai/foundations/geometry-and-positional-structures/) |
