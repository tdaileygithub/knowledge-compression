---
title: "Geometry, Symmetries & Positional Encodings"
linkTitle: "(2021) Geometry & Positional Encodings"
weight: 2021
date: 2026-11-30
description: "Intuitive guide and formal treatment of permutation equivariance in self-attention, Fourier sinusoidal encodings, SO(2) Lie-group rotations in Rotary Position Embeddings (RoPE), and hyperspherical geometry induced by LayerNorm and RMSNorm."
domains:
  - "AI"
tags:
  - "foundations"
  - "mathematics"
  - "geometry"
  - "group-theory"
  - "rope"
timeline:
  id: "roformer-rope-2021"
  timelines:
    - "foundations"
  date: "2021-04"
  display_date: "Apr 2021"
  era: "Modern Deep Learning & LLM Theory"
  milestone: "Geometry, Symmetries & Rotary Positional Encodings (RoPE)"
  builds_on:
    - "mml-linear-algebra-2020"
---

On its own, pure self-attention treats a sentence like a **bag of Scrabble tiles**—without positional clues, `"dog bites man"` and `"man bites dog"` look identical to the attention mechanism! Teaching a Transformer word order in a way that tracks *relative distance* (`"3 words apart"`) and generalizes cleanly to super-long documents is fundamentally a triumph of geometry: spinning word vectors like clock hands (**RoPE**) and keeping activations balanced on the surface of a high-dimensional sphere (**LayerNorm / RMSNorm**).

Formally, pure self-attention is strictly **permutation-equivariant**. Injecting sequence order while preserving translation invariance and long-context extrapolation is a problem of **group theory and differential geometry** — culminating in **Rotary Position Embeddings (RoPE)**, which act on query and key vectors via block-diagonal \( \mathrm{SO}(2) \) rotations in the complex plane, alongside normalization layers that constrain residual representations onto high-dimensional **hyperspheres**.

## How to Read the Symbols on This Page

| Symbol | Spoken As | Plain-English Meaning |
| --- | --- | --- |
| \( S_n \) and \( \Pi \) | "symmetric group, permutation Pi" | The set of all ways to shuffle \( n \) items, represented as shuffling matrices \( \Pi \) |
| \( \mathrm{SO}(2) \) | "S-O-two" | The group of pure 2D rotations (turning an arrow without stretching or flipping it) |
| \( R(\phi) \) | "rotation matrix by angle phi" | A \( 2 \times 2 \) grid that spins a 2D vector counterclockwise by angle \( \phi \) |
| \( \theta_i \) | "theta sub i" | The rotation speed (tick rate) assigned to the \( i \)-th 2D clock face |
| \( q_m, k_n \) | "query at m, key at n" | The query vector for word \( m \) and key vector for word \( n \) |
| \( S^{d-1} \) | "unit hypersphere" | The outer shell of a \( d \)-dimensional ball of radius `1` |
| \( \odot \) | "elementwise product" | Multiply two lists entry-by-entry in matching positions |

## Canonical Source (PDF)

> **Reading tip:** You do not need to read the RoFormer paper first—the sections below explain symmetry, clock-hand rotations, and spheres in plain English with a simple angle example before showing the group-theory formulas.

Browse Jianlin Su, Yu Lu, Shengfeng Pan, Ahmed Murtadha, Bo Wen, and Yunfeng Liu's [*RoFormer: Enhanced Transformer with Rotary Position Embedding*](https://arxiv.org/abs/2104.09864) (`arXiv:2104.09864`), which derived **RoPE** — now the standard positional geometry in Llama, Gemma, Qwen, Mistral, and DeepSeek models. Use the arrows or `←` / `→` keys to navigate:

{{< pdf-slides src="/pdfs/su_2021_roformer_rope.pdf" title="RoFormer: Enhanced Transformer with Rotary Position Embedding (Su et al., 2021)" aspect="17/22" >}}

## Core Concepts: From Intuition to Formal Math

### 1. Group Equivariance & Permutation Symmetry of Self-Attention

**In plain English:** A function is **equivariant** to an action if doing that action *before* the function gives the exact same result as doing it *after*. Pure self-attention compares every word to every other word simultaneously without knowing which came first. That means if you scramble the input words, self-attention simply outputs the exact same transformed vectors in the scrambled order (**permutation-equivariant**)—proving mathematically that without positional encodings, self-attention is blind to word order.

**Formal Mathematics:**

**Definition (Group Equivariance & Invariance).** Let a group \( G \) act on vector spaces \( V \) and \( W \). A map \( f : V \to W \) is *\( G \)-equivariant* if \( f(g \cdot x) = g \cdot f(x) \) for all \( g \in G \), and *\( G \)-invariant* if \( f(g \cdot x) = f(x) \).

Let \( S_n \) be the symmetric group of \( n \times n \) permutation matrices \( \Pi \). For unmasked self-attention \( \mathcal{A}(X) = \mathrm{softmax}(X W_Q W_K^\top X^\top / \sqrt{d_k}) X W_V \):

$$
\mathcal{A}(\Pi X) = \mathrm{softmax}\!\left(\frac{\Pi X W_Q W_K^\top X^\top \Pi^\top}{\sqrt{d_k}}\right) \Pi X W_V = \Pi \,\mathcal{A}(X)
$$

Because \( \mathrm{softmax}(\Pi M \Pi^\top) = \Pi\,\mathrm{softmax}(M)\,\Pi^\top \) and \( \Pi^\top \Pi = I \), unmasked self-attention is **\( S_n \)-equivariant** — permuting input tokens simply permutes the outputs identically, meaning the layer has zero intrinsic notion of token order until positional structure breaks the symmetry.

### 2. Fourier / Sinusoidal Positional Encodings

**In plain English:** How do you give every word a unique position stamp? Imagine wearing a row of clocks ticking at different speeds—a fast second hand spinning every few words, a minute hand, and a super-slow hour hand spanning whole pages. The original Transformer built each position stamp out of sine and cosine waves ticking at geometric speeds and **added** that stamp straight onto each word's meaning vector. While clever, adding position onto meaning creates messy cross-terms when words are compared later, weakening pure relative-distance tracking.

**Formal Mathematics:**

Vaswani et al. (2017) added a fixed multi-frequency Fourier basis \( p_m \in \mathbb{R}^d \) to token position \( m \):

$$
p_{m, 2i} = \sin(m \theta_i), \qquad p_{m, 2i+1} = \cos(m \theta_i), \qquad \theta_i = 10000^{-2i/d}
$$

By the angle-addition identity, shifting by any offset \( k \) is a linear \( 2 \times 2 \) rotation \( R(k \theta_i) \) in each frequency pair:

$$
\begin{pmatrix} \sin((m+k)\theta_i) \\ \cos((m+k)\theta_i) \end{pmatrix} = \begin{pmatrix} \cos(k\theta_i) & \sin(k\theta_i) \\ -\sin(k\theta_i) & \cos(k\theta_i) \end{pmatrix} \begin{pmatrix} \sin(m\theta_i) \\ \cos(m\theta_i) \end{pmatrix}
$$

However, because sinusoidal encodings are *added* to embeddings before \( W_Q, W_K \) projections, cross-terms between content and position mix in the dot product and do not depend purely on relative distance \( m - n \).

### 3. Rotary Position Embeddings (RoPE) & \( \mathrm{SO}(2) \) Group Homomorphism

**In plain English:** **RoPE** fixes that cross-term mess with one clean geometric twist: instead of *adding* a clock stamp onto the word, it **rotates** the query and key vectors directly inside pairs of dimensions—like turning a clock hand by \( m \) ticks for position \( m \). Because the dot product between two arrows only depends on the **angle between them**, rotating one arrow by \( 2 \) ticks and the other by \( 5 \) ticks means their dot product depends *exclusively* on the relative offset `5 − 2 = 3` ticks!

**Worked 2D rotation example:** Suppose a query and key are both pointing East along \( (1, 0) \), and each position rotates by \( 15^\circ \) per token:

- At position \( m = 2 \), the query rotates by \( 2 \times 15^\circ = 30^\circ \).
- At position \( n = 5 \), the key rotates by \( 5 \times 15^\circ = 75^\circ \).
- The angle *between* them is \( 75^\circ - 30^\circ = 45^\circ \), so their dot product is \( \cos(45^\circ) \approx 0.707 \). If you shift *both* tokens `100` words forward (`m = 102`, `n = 105`), their angle difference is *still* \( 45^\circ \)—exact relative-position invariance!

```function-plot
{
  "title": "RoPE 2D Rotation Example: Position m = 2 (30°) vs. Position n = 5 (75°)",
  "xLabel": "Dimension 1 (cos)",
  "yLabel": "Dimension 2 (sin)",
  "xSymbol": "x",
  "ySymbol": "y",
  "equalAspect": true,
  "xRange": [-0.2, 1.25],
  "yRange": [-0.15, 1.15],
  "vectors": [
    { "x2": 1.0, "y2": 0.0, "label": "Unrotated vector (1, 0)", "tipLabel": "0° (unrotated)", "color": "#64748b", "dashed": true, "width": 2, "align": "start", "dx": 8, "dy": -6 },
    { "x2": 0.866, "y2": 0.5, "label": "Query at m = 2 (rotated 30°)", "tipLabel": "q̃₂ (30°)", "color": "#2563eb", "width": 2.75, "align": "start", "dx": 8, "dy": 4 },
    { "x2": 0.259, "y2": 0.966, "label": "Key at n = 5 (rotated 75°; 45° gap)", "tipLabel": "k̃₅ (75°)", "color": "#059669", "width": 2.75, "align": "start", "dx": 8, "dy": 4 }
  ]
}
```

**Formal Mathematics:**

**Definition (Special Orthogonal Group \( \mathrm{SO}(2) \)).** The group of 2D planar rotations \( R(\phi) = \begin{pmatrix} \cos\phi & -\sin\phi \\ \sin\phi & \cos\phi \end{pmatrix} \) satisfies orthogonality (\( R(\phi)^\top = R(-\phi) \)) and the **group homomorphism** property:

$$
R(\phi_1)^\top R(\phi_2) = R(\phi_2 - \phi_1)
$$

**Definition (RoPE).** Partition a \( d \)-dimensional query \( q_m \) (at position \( m \)) and key \( k_n \) (at position \( n \)) into \( d/2 \) two-dimensional subspaces (equivalently, \( \mathbb{C}^{d/2} \)) with geometric angular frequencies \( \theta_i = b^{-2i/d} \) (base \( b = 10{,}000 \) or \( 500{,}000 \) for long context). Define the block-diagonal rotation matrix \( R_{\Theta, m}^d = \mathrm{diag}\!\left(R(m\theta_0), R(m\theta_1), \dots, R(m\theta_{d/2-1})\right) \).

RoPE applies \( \tilde{q}_m = R_{\Theta, m}^d q_m \) and \( \tilde{k}_n = R_{\Theta, n}^d k_n \) directly before the attention inner product:

$$
\langle \tilde{q}_m, \tilde{k}_n \rangle = (R_{\Theta, m}^d q_m)^\top (R_{\Theta, n}^d k_n) = q_m^\top \left(R_{\Theta, m}^d\right)^\top R_{\Theta, n}^d k_n = q_m^\top R_{\Theta, n - m}^d k_n
$$

In complex notation (\( q_m, k_n \in \mathbb{C}^{d/2} \)), this is simply phase multiplication \( \tilde{q}_{m,i} = q_{m,i} e^{i m \theta_i} \), giving:

$$
\langle \tilde{q}_m, \tilde{k}_n \rangle = \mathrm{Re}\!\left[\sum_{j=0}^{d/2-1} q_{m,j} \, k_{n,j}^* \, e^{i (m - n)\theta_j}\right]
$$

```mermaid
flowchart LR
    QM["Query q_m<br/>(position m)"] --> RM["Rotate by R(m·Θ)<br/>in d/2 complex planes"]
    KN["Key k_n<br/>(position n)"] --> RN["Rotate by R(n·Θ)<br/>in d/2 complex planes"]
    RM --> DOT["Inner Product<br/>q̃_mᵀ k̃_n"]
    RN --> DOT
    DOT --> REL["Depends Strictly on<br/>Relative Offset (n − m)<br/>via R((n − m)·Θ)"]
```

*Reading the diagram:* rotating `q_m` by its position angle and `k_n` by its position angle makes their dot product automatically cancel the absolute positions and retain only the relative distance `n - m`.

- **Exact relative-position invariance:** Shifting both tokens by \( \Delta \) leaves \( (n + \Delta) - (m + \Delta) = n - m \) unchanged.
- **Norm preservation:** Because \( R_{\Theta, m}^d \in \mathrm{SO}(d) \) is orthogonal, \( \|\tilde{q}_m\|_2 = \|q_m\|_2 \), preserving activation variance and numerical stability.
- **Long-term decay:** By Abel summation across the geometric frequency spectrum \( \theta_j \), the upper bound on the attention inner product naturally decays as relative distance \( |m - n| \) increases, providing a built-in locality prior.

### Visualizing RoPE Multi-Frequency Rotations

*How to read the plot:* Fast-spinning dimensions (red, `θ = 1.0`) oscillate rapidly over `1`–`4` tokens to distinguish immediate word neighbors, mid-frequency dimensions (blue, `θ = 0.25`) track phrase-level spans, and slow-spinning dimensions (green dashed, `θ = 0.05`) change gently across long stretches of text:

```function-plot
{
  "title": "RoPE Cosine Kernel cos(Δ · θ_j) Across Frequency Bands vs. Relative Distance Δ",
  "xLabel": "Relative Token Distance Δ = |m - n|",
  "yLabel": "Phase Alignment cos(Δ · θ_j)",
  "xSymbol": "Δ",
  "xRange": [0, 32],
  "yRange": [-1.15, 1.15],
  "xTicks": [0, 4, 8, 12, 16, 20, 24, 28, 32],
  "yTicks": [-1, -0.5, 0, 0.5, 1],
  "series": [
    {
      "label": "High frequency (θ = 1.0): local syntax",
      "shortLabel": "θ = 1.0",
      "expr": "cos(x)",
      "color": "#dc2626",
      "width": 2
    },
    {
      "label": "Mid frequency (θ = 0.25): phrase-level span",
      "shortLabel": "θ = 0.25",
      "expr": "cos(0.25 * x)",
      "color": "#2563eb",
      "width": 2.5
    },
    {
      "label": "Low frequency (θ = 0.05): long-range context",
      "shortLabel": "θ = 0.05",
      "expr": "cos(0.05 * x)",
      "color": "#059669",
      "dashed": true,
      "width": 2
    }
  ],
  "hLines": [{ "y": 0, "color": "#64748b" }]
}
```

## Hyperspherical Geometry of Normalization (LayerNorm & RMSNorm)

**In plain English:** As information passes through dozens of residual additions (`h + F(h)`), vector arrows can gradually swell huge or shrink tiny, throwing off downstream layers. **Normalization layers** (`LayerNorm` and `RMSNorm`) act like an automatic volume control that pulls every token vector back onto the surface of a sphere of fixed radius \( \sqrt{d} \). Once every vector sits at the same distance from the center, meaning lives cleanly in **direction** (angles on the sphere) rather than raw magnitude.

**Formal Mathematics:**

Normalization layers project hidden activations \( h \in \mathbb{R}^d \) onto a constrained Riemannian manifold (a sphere of fixed radius \( \sqrt{d} \)):

- **LayerNorm:** Centers \( h \) onto the hyperplane orthogonal to \( \mathbf{1} = (1, \dots, 1)^\top \) and normalizes to radius \( \sqrt{d} \):

$$
\mathrm{LayerNorm}(h) = \gamma \odot \frac{h - \mu(h)\mathbf{1}}{\sqrt{\sigma^2(h) + \varepsilon}} + \beta
$$

- **RMSNorm** (used in Llama, Gemma, Mistral): Omits mean-centering and projects directly onto the hypersphere \( \sqrt{d}\, S^{d-1} \):

$$
\mathrm{RMSNorm}(h) = \gamma \odot \frac{h}{\sqrt{\frac{1}{d}\sum_{i=1}^d h_i^2 + \varepsilon}}
$$

Geometrically, RMSNorm makes each sublayer **scale-invariant** (\( \mathrm{RMSNorm}(c h) = \mathrm{RMSNorm}(h) \) for \( c > 0 \)), so representation semantics live primarily on **angular directions** on the unit hypersphere \( S^{d-1} \).

## Positional Encoding Families Compared

| Method | Plain-English Intuition | Mathematical Mechanism | Relative Distance Property | Long-Context Extrapolation |
| --- | --- | --- | --- | --- |
| **Learned Absolute** | Memorize a separate tag for seat #1, seat #2, ... | Lookup table \( X + P_{\text{abs}} \) | None (fixed max length) | Fails beyond trained context |
| **Sinusoidal (2017)** | Add multi-speed clock stamps onto each word vector | Additive Fourier basis | Approximate via linear shift | Moderate |
| **ALiBi (2022)** | Subtract a simple penalty for words farther apart | Linear logit bias \( -m_h \lvert i - j \rvert \) | Exact additive penalty | Strong (at cost of strict recency bias) |
| **RoPE (2021)** | Spin query and key arrows like clock hands before dot product | Multiplicative \( \mathrm{SO}(2)^{d/2} \) rotation | Exact inner-product invariance | Strong with YaRN / NTK-aware base scaling |

## References & Provenance

| Type | Source | Link |
| --- | --- | --- |
| Canonical Paper (arXiv) | Jianlin Su et al. — *RoFormer: Enhanced Transformer with Rotary Position Embedding* (Neurocomputing 2024, arXiv:2104.09864) | [arXiv PDF](https://arxiv.org/pdf/2104.09864) / [arXiv Abstract](https://arxiv.org/abs/2104.09864) |
| RMSNorm Paper (arXiv) | Biao Zhang & Rico Sennrich — *Root Mean Square Layer Normalization* (NeurIPS 2019, arXiv:1910.07467) | [arXiv PDF](https://arxiv.org/pdf/1910.07467) |
| Wikipedia | Equivariant map, Symmetric group, Fourier series, Rotation matrix, Orthogonal group, n-sphere, Riemannian manifold | [Equivariant map](https://en.wikipedia.org/wiki/Equivariant_map) / [Symmetric group](https://en.wikipedia.org/wiki/Symmetric_group) / [Fourier series](https://en.wikipedia.org/wiki/Fourier_series) / [Rotation matrix](https://en.wikipedia.org/wiki/Rotation_matrix) / [SO(n)](https://en.wikipedia.org/wiki/Orthogonal_group) / [n-sphere](https://en.wikipedia.org/wiki/N-sphere) / [Riemannian manifold](https://en.wikipedia.org/wiki/Riemannian_manifold) |
| Wolfram MathWorld | Formal definitions of Rotation Matrix, Special Orthogonal Group, Fourier Series, and Hypersphere | [Rotation Matrix](https://mathworld.wolfram.com/RotationMatrix.html) / [Special Orthogonal Group](https://mathworld.wolfram.com/SpecialOrthogonalGroup.html) / [Fourier Series](https://mathworld.wolfram.com/FourierSeries.html) / [Hypersphere](https://mathworld.wolfram.com/Hypersphere.html) |
| Wolfram Demonstrations | Interactive visualizations of 2D matrix rotations, composing rotations, and Fourier series | [2D Rotation Using Matrices](https://demonstrations.wolfram.com/2DRotationUsingMatrices/) / [Composing Rotations](https://demonstrations.wolfram.com/ComposingRotations/) / [Fourier Series of Simple Functions](https://demonstrations.wolfram.com/FourierSeriesOfSimpleFunctions/) |
| Related Site Articles | Original sinusoidal positional encodings and vector spaces | [Attention Is All You Need](/ai/deep-learning/attention-is-all-you-need/) / [Linear Algebra & Vector Spaces](/ai/foundations/linear-algebra-and-vector-spaces/) |
