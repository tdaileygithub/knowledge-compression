---
title: "Random Matrix Theory, Initialization & Feature Learning"
linkTitle: "(2018) Random Matrix Theory & NTK"
weight: 2018
date: 2026-11-30
description: "Intuitive guide and formal analysis of variance-preserving initialization (Xavier, He, 1/√d_k), Marchenko–Pastur spectral distributions, the Neural Tangent Kernel (NTK) infinite-width limit, and Maximal Update Parametrization (μP) for LLM scale transfer."
domains:
  - "AI"
tags:
  - "foundations"
  - "mathematics"
  - "random-matrix-theory"
  - "ntk"
  - "mup"
timeline:
  id: "ntk-2018"
  timelines:
    - "foundations"
  date: "2018-06"
  display_date: "Jun 2018"
  era: "Modern Deep Learning & LLM Theory"
  milestone: "Random Matrix Theory, NTK & Signal Propagation"
  builds_on:
    - "marchenko-pastur-1967"
    - "adamw-2017"
---

Imagine passing a spoken message down a chain of `80` people: if each person speaks slightly too softly, the message fades into silence before reaching the end; if each speaks slightly too loudly, it turns into deafening static. Before a neural network learns a single word, its giant weight tables start as **random numbers**—and **Random Matrix Theory (RMT)** is the mathematics of how those random tables behave. It tells us how to calibrate starting volume so signals stay crystal clear (`variance-preserving initialization`), how to tell *real learned knowledge* apart from *random noise* (`Marchenko–Pastur law`), and how to tune a cheap `40M`-parameter prototype so its exact settings work out-of-the-box on a `10B+`-parameter frontier LLM (`μP`).

Formally, at initialization and throughout training, deep neural networks multiply high-dimensional activation vectors by large random or learned matrices \( W \in \mathbb{R}^{n \times m} \). **Random Matrix Theory (RMT)** governs the eigenvalue spectra of these matrices, **mean-field signal propagation** derives exact initialization variances so activations and gradients neither vanish nor explode, and **infinite-width scaling limits** distinguish between *lazy kernel learning* (**NTK**) and *rich feature learning* (**\(\mu P\)**), enabling zero-shot hyperparameter transfer from tiny proxy models to frontier LLMs.

## How to Read the Symbols on This Page

| Symbol | Spoken As | Plain-English Meaning |
| --- | --- | --- |
| \( \mathrm{Var}(x) \) | "variance of x" | How widely spread out a random signal is around zero ("signal volume") |
| \( \sigma_W^2 \) | "sigma-W squared" | The variance used when picking random starting weights in matrix \( W \) |
| \( n_{\text{in}}, n_{\text{out}} \) | "fan-in, fan-out" | Number of inputs entering a layer (`n_in`) and outputs leaving it (`n_out`) |
| \( \gamma = m / n \) | "gamma, aspect ratio" | Shape ratio of a rectangular matrix (`rows / columns`) |
| \( \lambda_{\pm} \) | "lambda plus / minus" | The upper and lower edge of where pure random matrix eigenvalues live |
| \( \rho_{\mathrm{MP}}(\lambda) \) | "Marchenko–Pastur density" | The exact bell-like curve describing how random eigenvalues pile up |
| \( \Theta_t(x, x') \) | "N-T-K at step t" | How strongly updating on example \( x \) shifts the network's output on \( x' \) |
| \( \mu P \) | "mu-P" (Maximal Update Parametrization) | A scaling rule ensuring wide models learn rich features with consistent hyperparameters |

## Canonical Source (PDF)

> **Reading tip:** You do not need to read the NTK paper first—the sections below explain variance scaling, random noise ceilings, and `μP` in plain English with a simple numerical example before showing the formal equations.

Browse Arthur Jacot, Franck Gabriel, and Clément Hongler's NeurIPS 2018 paper [*Neural Tangent Kernel: Convergence and Generalization in Neural Networks*](https://arxiv.org/abs/1806.07572) (`arXiv:1806.07572`), which established the exact infinite-width functional dynamics of gradient descent in deep networks. Use the arrows or `←` / `→` keys to navigate:

{{< pdf-slides src="/pdfs/jacot_2018_ntk.pdf" title="Neural Tangent Kernel: Convergence and Generalization in Neural Networks (Jacot, Gabriel, & Hongler, 2018)" aspect="17/22" >}}

## Core Concepts: From Intuition to Formal Math

### 1. Variance-Preserving Signal Propagation

**In plain English:** Every time a signal passes through a matrix multiplication \( y = W x \), each output number adds together `n_in` random terms. Just as taking `100` random coin-flip steps spreads you out `10×` (`√100`) wider than `1` step, adding `n_in` inputs blows up the variance by a factor of `n_in`. To keep signal volume steady (`variance = 1`) across dozens of layers, initialization recipes (`Xavier`, `He`, residual `1/√2L`, and attention `1/√d_k`) shrink each random weight's variance in proportion to `1 / n_in`—like turning down the microphone gain as more speakers join the room.

**Worked variance example:** Suppose a layer takes `n_in = 100` inputs, each with variance `v_x = 1`. If we sample random weights with variance `σ_W^2 = 1 / 100 = 0.01`, then the output variance is `100 × 0.01 × 1 = 1`—volume preserved cleanly! (If we used `σ_W^2 = 1` instead, after just `10` layers the variance would explode to `100^10 = 10^20`.)

**Formal Mathematics:**

Consider a linear layer \( y = W x \) where \( x \in \mathbb{R}^{n_{\text{in}}} \) has independent zero-mean entries with variance \( \mathrm{Var}(x_j) = v_x \), and \( W \in \mathbb{R}^{n_{\text{out}} \times n_{\text{in}}} \) has independent zero-mean entries with variance \( \sigma_W^2 \). Then:

$$
\mathrm{Var}(y_i) = \sum_{j=1}^{n_{\text{in}}} \mathrm{Var}(W_{ij}) \, \mathrm{Var}(x_j) = n_{\text{in}} \, \sigma_W^2 \, v_x
$$

To preserve unit signal variance across \( L \) layers (preventing exponential decay \( c^L \to 0 \) or explosion \( c^L \to \infty \)):

- **Xavier / Glorot initialization (linear / tanh):** \( \sigma_W^2 = \frac{2}{n_{\text{in}} + n_{\text{out}}} \) balances forward and backward variance.
- **Kaiming / He initialization (ReLU):** Because ReLU zeroes half the symmetric distribution, \( \sigma_W^2 = \frac{2}{n_{\text{in}}} \) restores unit variance.
- **Residual branch scaling (GPT-2 / deep Transformers):** Summing \( L \) residual blocks accumulates variance linearly as \( 1 + L \sigma_{\text{res}}^2 \), so output projections \( W^O \) and \( W_2 \) are scaled by \( 1 / \sqrt{2L} \).
- **Attention logit scaling (\( 1/\sqrt{d_k} \)):** For independent unit-variance \( q, k \in \mathbb{R}^{d_k} \), \( \mathrm{Var}(q^\top k) = d_k \); dividing by \( \sqrt{d_k} \) restores unit logit variance before softmax.

### 2. Marchenko–Pastur Spectral Law

**In plain English:** What does *pure random noise* look like inside a giant weight matrix? Remarkably, random matrices do not produce scattered, unpredictable eigenvalues—when a matrix grows large, its eigenvalues pack neatly inside a sharp, deterministic window between \( \lambda_- \) and \( \lambda_+ \) described by the **Marchenko–Pastur law**. Think of \( \lambda_+ \) as the **noise ceiling**: in a trained LLM, anything sitting below \( \lambda_+ \) behaves like random background static, while isolated spikes shooting *above* \( \lambda_+ \) represent real, structured concepts the model has learned.

**Formal Mathematics:**

**Theorem (Marchenko–Pastur Law, 1967).** Let \( W \in \mathbb{R}^{m \times n} \) have i.i.d. entries with mean \( 0 \) and variance \( \sigma^2 = 1/n \), and let the aspect ratio converge to \( \gamma = m / n \in (0, 1] \) as \( m, n \to \infty \). Then the empirical eigenvalue distribution of the sample covariance / Gram matrix \( \Sigma = W W^\top \) converges almost surely to the deterministic **Marchenko–Pastur density**:

$$
\rho_{\mathrm{MP}}(\lambda) = \frac{1}{2\pi \gamma \lambda} \sqrt{(\lambda_+ - \lambda)(\lambda - \lambda_-)} \;\mathbf{1}_{[\lambda_-, \lambda_+]}(\lambda), \qquad \lambda_{\pm} = (1 \pm \sqrt{\gamma})^2
$$

For a square random matrix (\( \gamma = 1 \)), eigenvalues occupy \( [0, 4] \), meaning singular values of \( W \) lie in \( [0, 2] \). During LLM training, learned weight matrices develop **heavy-tailed spectral outliers** above the Marchenko–Pastur bulk edge \( \lambda_+ \) — corresponding to the low-rank semantic subspaces that encode task knowledge (directly connecting to SVD and LoRA in [Linear Algebra & Vector Spaces](/ai/foundations/linear-algebra-and-vector-spaces/)).

*How to read the plot:* Each curve shows where the eigenvalues of a purely random matrix pile up for different matrix shapes (`γ = rows / columns`). For a square matrix (`γ = 1`, amber dashed), random noise spans `(0, 4]`; for narrower rectangular matrices (`γ = 0.25`, blue), random noise is squeezed into `[0.25, 2.25]`. Real learned features in trained LLMs appear as spikes to the *right* of the noise boundary `λ₊`:

```function-plot
{
  "title": "Marchenko–Pastur Eigenvalue Density ρ_MP(λ) for Random Weight Matrices (γ = m / n)",
  "xLabel": "Eigenvalue λ of W Wᵀ",
  "yLabel": "Spectral Density ρ_MP(λ)",
  "xSymbol": "λ",
  "xRange": [0.05, 4.1],
  "yRange": [0, 1.3],
  "xTicks": [0.5, 1.0, 1.5, 2.0, 2.5, 3.0, 3.5, 4.0],
  "yTicks": [0, 0.25, 0.5, 0.75, 1.0, 1.25],
  "series": [
    {
      "label": "γ = 0.25 (rectangular 1:4, support [0.25, 2.25])",
      "shortLabel": "γ = 0.25",
      "expr": "sqrt(max(0, (2.25 - x) * (x - 0.25))) / (2 * pi * 0.25 * x)",
      "color": "#2563eb",
      "width": 2.5
    },
    {
      "label": "γ = 0.50 (rectangular 1:2, support [0.086, 2.914])",
      "shortLabel": "γ = 0.50",
      "expr": "sqrt(max(0, (2.9142 - x) * (x - 0.0858))) / (2 * pi * 0.5 * x)",
      "color": "#059669",
      "width": 2.5
    },
    {
      "label": "γ = 1.00 (square, support (0, 4])",
      "shortLabel": "γ = 1.00",
      "expr": "min(1.25, sqrt(max(0, (4 - x) * x)) / (2 * pi * x))",
      "color": "#d97706",
      "dashed": true,
      "width": 2
    }
  ],
  "vLines": [
    { "x": 2.25, "label": "λ₊ (γ=0.25)", "color": "#2563eb" }
  ]
}
```

### 3. Neural Tangent Kernel (NTK) vs. Feature Learning (\(\mu P\))

**In plain English:** When you make a neural network astronomically wide under naive `1/√width` scaling, something unexpected happens: each individual weight barely needs to budge to fit the training data, so internal representations stay practically frozen at their random starting values (**NTK "lazy" regime**). The network acts like a glorified curve-fitter over fixed random features rather than inventing new concepts.

To make giant models genuinely *learn* rich internal features (**rich regime**)—and behave consistently whether a layer is `256` neurons wide or `8,192` neurons wide—**Maximal Update Parametrization (`μP`)** adjusts learning rates and initialization variances per layer so internal activations change by a steady amount (`Θ(1)`) at every scale. That lets engineering teams tune hyperparameters cheaply on a tiny ~40M-parameter model and copy those exact numbers straight onto a 10B+ LLM!

**Formal Mathematics:**

**Definition (Empirical Neural Tangent Kernel).** For a network \( f_\theta(x) \), the *Neural Tangent Kernel* is the inner product of parameter gradients:

$$
\Theta_t(x, x') = \nabla_\theta f_{\theta_t}(x)^\top \nabla_\theta f_{\theta_t}(x')
$$

Under continuous-time gradient flow \( \frac{d\theta_t}{dt} = -\nabla_\theta \mathcal{L}(\theta_t) \), the network output evolves according to:

$$
\frac{d f_{\theta_t}(x)}{dt} = -\sum_{i=1}^{n} \Theta_t(x, x_i) \, \frac{\partial \mathcal{L}}{\partial f_{\theta_t}(x_i)}
$$

**Theorem (NTK Limit — Jacot et al., 2018).** Under standard \( 1/\sqrt{\text{width}} \) ("NTK") parameterization, as hidden width \( d \to \infty \), \( \Theta_t(x, x') \to \Theta_\infty(x, x') \) becomes **deterministic and frozen** throughout training! Thus, training reduces to **linear kernel regression** with a fixed kernel — the network converges globally to zero loss, but hidden features barely move (*lazy regime*).

**Maximal Update Parametrization (\(\mu P\) — Yang et al., 2022):** Real LLMs succeed because they learn *new features* rather than staying in the lazy NTK regime. Tensor Programs theory derives the unique width-scaling of initialization variances and per-layer learning rates (\(\mu P\)) such that hidden activation updates remain \( \Theta(1) \) as width \( d \to \infty \):

```mermaid
flowchart LR
    INIT["Infinite-Width Limit<br/>(width d → ∞)"] --> NTK["NTK Parametrization<br/>(Standard Scaling)"]
    INIT --> MUP["Maximal Update (μP)<br/>(Feature-Learning Scaling)"]
    NTK --> LAZY["Lazy Regime:<br/>Kernel Θ_t frozen;<br/>no feature learning"]
    MUP --> RICH["Rich Regime:<br/>Δh = Θ(1) across widths;<br/>optimal HP transfers 0-shot"]
```

*Reading the diagram:* as network width scales up, standard scaling (`top branch`) freezes internal features into a fixed linear kernel, whereas `μP` (`bottom branch`) keeps internal updates steady so hyperparameters transfer across sizes.

## Parametrization Scaling Comparison (AdamW, Width \( d \))

| Layer Group | Plain-English Role | Standard (SP) Init Var | Standard (SP) LR | \( \mu P \) Init Var | \( \mu P \) LR (Adam) |
| --- | --- | --- | --- | --- | --- |
| **Input / Embedding** | Turn token IDs into initial feature vectors | \( \Theta(1) \) | \( \Theta(1) \) | \( \Theta(1) \) | \( \Theta(1) \) |
| **Hidden Weights (\( d \times d \))** | Transform and mix internal representations | \( \Theta(1/d) \) | \( \Theta(1) \) | \( \Theta(1/d) \) | \( \Theta(1/d) \) |
| **Output / Unembedding** | Project final vector back into vocabulary logits | \( \Theta(1/d) \) | \( \Theta(1) \) | \( \Theta(1/d^2) \) | \( \Theta(1/d) \) |
| **Attention Logit Scale** | Keep query-key scores from blowing up with head size | \( 1/\sqrt{d_k} \) | — | \( 1/d_k \) | — |

In practice, \( \mu P \) allows teams to tune learning rates and initialization on a cheap ~40M-parameter model and transfer those exact hyperparameters to a 10B+ parameter LLM without expensive grid sweeps.

## References & Provenance

| Type | Source | Link |
| --- | --- | --- |
| Canonical Paper (arXiv) | Arthur Jacot, Franck Gabriel, Clément Hongler — *Neural Tangent Kernel: Convergence and Generalization in Neural Networks* (NeurIPS 2018, arXiv:1806.07572) | [arXiv PDF](https://arxiv.org/pdf/1806.07572) / [arXiv Abstract](https://arxiv.org/abs/1806.07572) |
| Feature Learning & \( \mu P \) (arXiv) | Greg Yang et al. — *Tensor Programs V: Tuning Large Neural Networks via Zero-Shot Hyperparameter Transfer* (arXiv:2203.03466) | [arXiv PDF](https://arxiv.org/pdf/2203.03466) |
| Wikipedia | Random matrix, Marchenko–Pastur distribution, Neural tangent kernel, Weight initialization, Variance, Kernel method, Gradient descent | [Random matrix](https://en.wikipedia.org/wiki/Random_matrix) / [Marchenko–Pastur](https://en.wikipedia.org/wiki/Marchenko%E2%80%93Pastur_distribution) / [NTK](https://en.wikipedia.org/wiki/Neural_tangent_kernel) / [Weight initialization](https://en.wikipedia.org/wiki/Weight_initialization) / [Variance](https://en.wikipedia.org/wiki/Variance) / [Kernel method](https://en.wikipedia.org/wiki/Kernel_method) / [Gradient descent](https://en.wikipedia.org/wiki/Gradient_descent) |
| Wolfram MathWorld | Formal definitions of Random Matrix, Marchenko–Pastur Distribution, Wigner's Semicircle Law, and Eigenvalue | [Random Matrix](https://mathworld.wolfram.com/RandomMatrix.html) / [Marchenko–Pastur Distribution](https://mathworld.wolfram.com/Marchenko-PasturDistribution.html) / [Wigner's Semicircle Law](https://mathworld.wolfram.com/WignersSemicircleLaw.html) / [Eigenvalue](https://mathworld.wolfram.com/Eigenvalue.html) |
| Wolfram Demonstrations | Interactive visualizations of random matrix spectra, Gaussian noise thresholding, and 2D eigenvectors | [Random Matrix Theory and Gaussian Noise Thresholding](https://demonstrations.wolfram.com/RandomMatrixTheoryAndGaussianNoiseThresholding/) / [Circular Law for Random Matrices](https://demonstrations.wolfram.com/CircularLawForRandomMatrices/) / [Eigenvectors in 2D](https://demonstrations.wolfram.com/EigenvectorsIn2D/) |
| Related Site Articles | Attention variance scaling and optimization dynamics | [Attention Is All You Need](/ai/deep-learning/attention-is-all-you-need/) / [Calculus & Optimization](/ai/foundations/calculus-backpropagation-and-optimization/) |
