---
title: "Reverse-Mode Autodiff & Backpropagation: Learning Internal Representations"
linkTitle: "(1986) Backpropagation & Reverse-Mode Autodiff"
weight: 1986
date: 2026-12-12
description: "Summary of Rumelhart, Hinton, and Williams's landmark 1986 Nature paper Learning representations by back-propagating errors, reverse-mode automatic differentiation, vector–Jacobian products (VJPs), and the gradient engine behind modern deep learning."
domains:
  - "AI"
tags:
  - "foundations"
  - "mathematics"
  - "calculus"
  - "optimization"
  - "backpropagation"
  - "autodiff"
timeline:
  id: "backprop-1986"
  timelines:
    - "foundations"
  date: "1986-10"
  display_date: "Oct 1986"
  era: "Statistical Learning, Compression & Expressivity"
  milestone: "Reverse-Mode Autodiff & Backpropagation"
  builds_on: []
---

In October 1986, **David E. Rumelhart**, **Geoffrey E. Hinton**, and **Ronald J. Williams** published [*Learning representations by back-propagating errors*](https://doi.org/10.1038/323533a0) in *Nature* (Vol. 323, pp. 533–536). Building on earlier discoveries of reverse-mode automatic differentiation (notably Seppo Linnainmaa's 1970 master's thesis and Paul Werbos's 1974 Ph.D. dissertation), the 1986 paper demonstrated conclusively that multi-layer neural networks can **automatically invent useful internal feature representations** in hidden layers—shattering the single-layer Perceptron bottleneck that had stalled neural network research for nearly two decades.

Backpropagation is a specialized application of **reverse-mode automatic differentiation (AD)** to scalar neural network losses \( \mathcal{L} : \mathbb{R}^P \to \mathbb{R} \). Its computational miracle rests on two principles:

1. **Exact Gradients in \( O(1) \) Forward-Pass Cost:** Computing all \( P \) partial derivatives \( \nabla_\theta \mathcal{L} \) via finite differences or forward-mode AD takes \( O(P) \) passes (billions of passes for an LLM). Reverse-mode AD computes the **exact** gradient for all \( P \) weights simultaneously in a single backward pass costing roughly `2×` one forward pass.
2. **Modular Local Credit Assignment (VJPs):** Every layer only needs to know how to multiply an incoming upstream gradient by its own local Jacobian (**vector–Jacobian product**, or VJP), enabling arbitrary deep architectures like CNNs, RNNs, and Transformers to be trained end-to-end.

## How to Read the Symbols on This Page

| Symbol | Spoken As | Plain-English Meaning |
| --- | --- | --- |
| \( \mathcal{L}(\theta) \) | "scalar loss L of theta" | Single error number measuring how far predictions are from targets |
| \( z^{(\ell)}, a^{(\ell)} \) | "pre-activation z, activation a" | Linear output \( z^{(\ell)} = W^{(\ell)} a^{(\ell-1)} + b^{(\ell)} \) and nonlinear output \( a^{(\ell)} = \sigma(z^{(\ell)}) \) of layer \( \ell \) |
| \( \delta^{(\ell)} = \frac{\partial \mathcal{L}}{\partial z^{(\ell)}} \) | "adjoint / error signal delta-l" | Sensitivity of the final loss to nudging layer \( \ell \)'s pre-activations |
| \( \sigma'(z) \) | "derivative of activation sigma" | Local slope of the nonlinearity (controls how strongly gradients pass through) |
| \( \odot \) | "Hadamard (elementwise) product" | Multiply matching entries of two vectors element-by-element |
| \( \bar{v} = \frac{\partial \mathcal{L}}{\partial v} \) | "adjoint of node v" | Total derivative of the final scalar loss with respect to intermediate variable \( v \) |

## Original Paper & arXiv Companion (PDF)

> **Reading tip:** Rumelhart, Hinton & Williams's 1986 *Nature* paper is archived under DOI [`10.1038/323533a0`](https://doi.org/10.1038/323533a0). For the definitive open-access mathematical reference connecting backpropagation to forward-mode vs. reverse-mode automatic differentiation and modern deep learning frameworks (PyTorch, JAX), browse Atılım Güneş Baydin, Barak A. Pearlmutter, Alexey Andreyevich Radul, and Jeffrey Mark Siskind's [*Automatic Differentiation in Machine Learning: a Survey*](https://arxiv.org/abs/1502.05767) (`arXiv:1502.05767`, JMLR 2018), alongside the [Wikipedia article on Backpropagation](https://en.wikipedia.org/wiki/Backpropagation).

Use the arrows, click the left/right edges of a page, or focus the viewer and press `←` / `→` to browse Baydin et al.'s autodiff survey ([arXiv PDF](https://arxiv.org/pdf/1502.05767.pdf), [local PDF](/pdfs/baydin_2015_autodiff_survey.pdf)):

{{< pdf-slides src="/pdfs/baydin_2015_autodiff_survey.pdf" title="Automatic Differentiation in Machine Learning: a Survey (Baydin et al., arXiv:1502.05767)" aspect="17/22" >}}

To download the open-access arXiv companion PDF locally into `static/pdfs/`:

```bash
curl -fL "https://arxiv.org/pdf/1502.05767.pdf" -o static/pdfs/baydin_2015_autodiff_survey.pdf
```

## 1. Forward Pass vs. Backward Pass (Reverse-Mode AD)

**In plain English:** Picture an assembly line of `100` workers, where each worker slightly modifies a product before handing it to the next, and a quality inspector at the end assigns a single error score \( \mathcal{L} \). Instead of testing every worker one by one from the front (`100` separate runs), the inspector walks **backward** from the end of the line: each worker takes the error feedback from the worker ahead of them, multiplies it by their own local sensitivity, updates their own knob, and hands the remaining feedback to the worker behind them.

```mermaid
flowchart LR
    subgraph FWD["Forward Pass (cache activations a⁽ˡ⁾)"]
        X["Input x = a⁽⁰⁾"] --> L1["Layer 1<br/>z⁽¹⁾ = W⁽¹⁾a⁽⁰⁾ + b⁽¹⁾<br/>a⁽¹⁾ = σ(z⁽¹⁾)"]
        L1 --> L2["Layer 2<br/>z⁽²⁾ = W⁽²⁾a⁽¹⁾ + b⁽²⁾<br/>a⁽²⁾ = σ(z⁽²⁾)"]
        L2 --> LOSS["Scalar Loss ℒ(a⁽²⁾, y)"]
    end

    subgraph BWD["Backward Pass (propagate adjoints δ⁽ˡ⁾)"]
        D2["δ⁽²⁾ = ∂ℒ/∂z⁽²⁾"] --> D1["δ⁽¹⁾ = (W⁽²⁾ᵀ δ⁽²⁾) ⊙ σ'(z⁽¹⁾)"]
        D1 --> GW["Parameter Gradients<br/>∂ℒ/∂W⁽ˡ⁾ = δ⁽ˡ⁾ (a⁽ˡ⁻¹⁾)ᵀ"]
    end

    LOSS -.->|"Start reverse sweep"| D2
```

*Reading the diagram:* Forward execution caches intermediate activations \( a^{(\ell)} \) in memory; the backward sweep reuses those cached activations to compute every layer's adjoint \( \delta^{(\ell)} \) and weight gradient \( \nabla_{W^{(\ell)}} \mathcal{L} \) in one pass.

## 2. The Backpropagation Equations & Worked Example

**Formal Mathematics:**

For an \( L \)-layer feedforward network with \( z^{(\ell)} = W^{(\ell)} a^{(\ell-1)} + b^{(\ell)} \) and \( a^{(\ell)} = \sigma(z^{(\ell)}) \), the multivariate chain rule yields the four **backpropagation equations**:

1. **Output Error Signal:**
   $$
   \delta^{(L)} = \nabla_{a^{(L)}} \mathcal{L} \odot \sigma'(z^{(L)})
   $$
2. **Backward Recursion (Vector–Jacobian Product):**
   $$
   \delta^{(\ell)} = \left((W^{(\ell+1)})^\top \delta^{(\ell+1)}\right) \odot \sigma'(z^{(\ell)}) \qquad (\ell = L-1, \dots, 1)
   $$
3. **Weight & Bias Gradients:**
   $$
   \frac{\partial \mathcal{L}}{\partial W^{(\ell)}} = \delta^{(\ell)} \left(a^{(\ell-1)}\right)^\top, \qquad \frac{\partial \mathcal{L}}{\partial b^{(\ell)}} = \delta^{(\ell)}
   $$

### Worked Scalar Trace

Consider a tiny 2-weight chain \( z = w_1 x \), \( \hat{y} = w_2 z \), \( \mathcal{L} = \frac{1}{2}(\hat{y} - y)^2 \) with \( x = 2, \; w_1 = 3, \; w_2 = 0.5, \; y = 1 \):

- **Forward pass:** \( z = 3 \times 2 = 6 \), \( \hat{y} = 0.5 \times 6 = 3 \), \( \mathcal{L} = \frac{1}{2}(3 - 1)^2 = 2 \).
- **Backward pass:**
  - \( \bar{\hat{y}} = \frac{\partial \mathcal{L}}{\partial \hat{y}} = \hat{y} - y = 2 \)
  - \( \frac{\partial \mathcal{L}}{\partial w_2} = \bar{\hat{y}} \cdot z = 2 \times 6 = 12 \)
  - \( \bar{z} = \bar{\hat{y}} \cdot w_2 = 2 \times 0.5 = 1 \)
  - \( \frac{\partial \mathcal{L}}{\partial w_1} = \bar{z} \cdot x = 1 \times 2 = 2 \)

Both gradients are exact in a single backward sweep, with zero numerical finite-difference error!

## 3. Why Sigmoid Derivatives Caused Vanishing Gradients

In 1986, Rumelhart, Hinton, and Williams used the **logistic sigmoid** \( \sigma(z) = \frac{1}{1 + e^{-z}} \), whose derivative \( \sigma'(z) = \sigma(z)(1 - \sigma(z)) \) has a maximum value of only **`0.25`** at \( z = 0 \) and collapses near `0` for \( |z| > 4 \). Multiplying \( \sigma'(z) \le 0.25 \) repeatedly across \( L \) layers causes gradients to shrink exponentially (\( 0.25^{10} < 10^{-6} \))—the classic **vanishing gradient problem** later solved by `ReLU`/`GELU` activations, LSTM gating, normalization, and ResNet skip connections.

```function-plot
{
  "title": "Logistic Sigmoid σ(z) vs. Its Derivative σ'(z) = σ(z)(1 - σ(z))",
  "xLabel": "Pre-Activation z",
  "yLabel": "Output Value / Gradient Scale",
  "xSymbol": "z",
  "xRange": [-6, 6],
  "yRange": [-0.05, 1.08],
  "xTicks": [-6, -4, -2, 0, 2, 4, 6],
  "yTicks": [0, 0.25, 0.5, 0.75, 1.0],
  "series": [
    {
      "label": "Sigmoid σ(z) = 1 / (1 + e⁻ᶻ)",
      "shortLabel": "σ(z)",
      "expr": "1 / (1 + exp(-x))",
      "color": "#2563eb",
      "width": 2.5
    },
    {
      "label": "Sigmoid Derivative σ'(z) ≤ 0.25",
      "shortLabel": "σ'(z)",
      "expr": "(1 / (1 + exp(-x))) * (1 - 1 / (1 + exp(-x)))",
      "color": "#dc2626",
      "dashed": true,
      "width": 2.3
    }
  ],
  "vLines": [
    { "x": 0, "label": "z = 0 (max slope 0.25)", "color": "#64748b" }
  ],
  "points": [
    { "x": 0, "y": 0.5, "label": "σ(0) = 0.5", "color": "#2563eb", "align": "start", "dy": -12 },
    { "x": 0, "y": 0.25, "label": "Peak σ'(0) = 0.25", "color": "#dc2626", "align": "start", "dy": -12 }
  ]
}
```

## 4. From 1986 Backpropagation to Modern LLM Training

| Concept | Rumelhart, Hinton & Williams (1986) | Modern Deep Learning & LLMs |
| --- | --- | --- |
| **Algorithmic Engine** | Hand-derived layer-by-layer chain rule for MLPs | Dynamic/compiled **reverse-mode AD** (`torch.autograd`, `jax.grad`) with custom fused GPU VJPs (FlashAttention) |
| **Memory–Compute Trade-off** | Cache all activations for small networks | **Activation checkpointing** recomputes forward blocks during backprop to fit 100B+ parameter LLMs in HBM |
| **Internal Representations** | Hidden units learned distributed features for family trees & XOR | Residual stream representations encode syntax, world knowledge, and reasoning circuits |
| **Gradient Stability** | Sigmoid saturation limited depth to 2–3 layers | Pre-Norm Residual highways \( x_{\ell+1} = x_\ell + F_\ell(x_\ell) \) plus `AdamW` enable 100+ layer Transformers |

Continue to [Multivariable Calculus, Backpropagation & Non-Convex Optimization](/ai/foundations/calculus-backpropagation-and-optimization/) to explore Jacobians, Hessians, residual gradient flow, and `AdamW` optimization.

## References & Provenance

| Type | Source | Link |
| --- | --- | --- |
| Primary Paper | David E. Rumelhart, Geoffrey E. Hinton & Ronald J. Williams — *Learning representations by back-propagating errors*, *Nature*, Vol. 323, Oct 1986, pp. 533–536 | [DOI: 10.1038/323533a0](https://doi.org/10.1038/323533a0) |
| arXiv Companion (PDF) | Atılım Güneş Baydin, Barak A. Pearlmutter, Alexey Andreyevich Radul & Jeffrey Mark Siskind — *Automatic Differentiation in Machine Learning: a Survey* (JMLR 2018) | [arXiv:1502.05767 PDF](https://arxiv.org/pdf/1502.05767.pdf) / [Local PDF](/pdfs/baydin_2015_autodiff_survey.pdf) |
| Concept Reference | Wikipedia — *Backpropagation* & *Automatic differentiation* | [Backpropagation](https://en.wikipedia.org/wiki/Backpropagation) / [Automatic differentiation](https://en.wikipedia.org/wiki/Automatic_differentiation) |
| Direct Successors | AdamW & Non-Convex Optimization (2017), Word2Vec (2013) | [Calculus & Optimization](/ai/foundations/calculus-backpropagation-and-optimization/) |
