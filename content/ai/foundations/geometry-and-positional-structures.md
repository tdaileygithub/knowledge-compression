---
title: "Geometry, Symmetries & Positional Encodings"
linkTitle: "Geometry & Positional Structures"
weight: 60
date: 2026-11-30
description: "Formal treatment of permutation equivariance in self-attention, Fourier sinusoidal encodings, SO(2) Lie-group rotations in Rotary Position Embeddings (RoPE), and hyperspherical geometry induced by LayerNorm and RMSNorm."
domains:
  - "AI"
tags:
  - "foundations"
  - "mathematics"
  - "geometry"
  - "group-theory"
  - "rope"
---

Unlike recurrent networks or convolutions, pure self-attention treats its input as an unordered *set* of tokens: it is strictly **permutation-equivariant**. Injecting sequence order while preserving translation invariance and long-context extrapolation is fundamentally a problem of **group theory and differential geometry** — culminating in **Rotary Position Embeddings (RoPE)**, which act on query and key vectors via block-diagonal \( \mathrm{SO}(2) \) rotations in the complex plane, alongside normalization layers that constrain residual representations onto high-dimensional **hyperspheres**.

## Canonical Source (PDF)

Browse Jianlin Su, Yu Lu, Shengfeng Pan, Ahmed Murtadha, Bo Wen, and Yunfeng Liu's [*RoFormer: Enhanced Transformer with Rotary Position Embedding*](https://arxiv.org/abs/2104.09864) (`arXiv:2104.09864`), which derived **RoPE** — now the standard positional geometry in Llama, Gemma, Qwen, Mistral, and DeepSeek models. Use the arrows or `←` / `→` keys to navigate:

{{< pdf-slides src="/pdfs/su_2021_roformer_rope.pdf" title="RoFormer: Enhanced Transformer with Rotary Position Embedding (Su et al., 2021)" aspect="17/22" >}}

## Formal Definitions

### 1. Group Equivariance & Permutation Symmetry of Self-Attention

**Definition (Group Equivariance & Invariance).** Let a group \( G \) act on vector spaces \( V \) and \( W \). A map \( f : V \to W \) is *\( G \)-equivariant* if \( f(g \cdot x) = g \cdot f(x) \) for all \( g \in G \), and *\( G \)-invariant* if \( f(g \cdot x) = f(x) \).

Let \( S_n \) be the symmetric group of \( n \times n \) permutation matrices \( \Pi \). For unmasked self-attention \( \mathcal{A}(X) = \mathrm{softmax}(X W_Q W_K^\top X^\top / \sqrt{d_k}) X W_V \):

$$
\mathcal{A}(\Pi X) = \mathrm{softmax}\!\left(\frac{\Pi X W_Q W_K^\top X^\top \Pi^\top}{\sqrt{d_k}}\right) \Pi X W_V = \Pi \,\mathcal{A}(X)
$$

Because \( \mathrm{softmax}(\Pi M \Pi^\top) = \Pi\,\mathrm{softmax}(M)\,\Pi^\top \) and \( \Pi^\top \Pi = I \), unmasked self-attention is **\( S_n \)-equivariant** — permuting input tokens simply permutes the outputs identically, meaning the layer has zero intrinsic notion of token order until positional structure breaks the symmetry.

### 2. Fourier / Sinusoidal Positional Encodings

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

- **Exact relative-position invariance:** Shifting both tokens by \( \Delta \) leaves \( (n + \Delta) - (m + \Delta) = n - m \) unchanged.
- **Norm preservation:** Because \( R_{\Theta, m}^d \in \mathrm{SO}(d) \) is orthogonal, \( \|\tilde{q}_m\|_2 = \|q_m\|_2 \), preserving activation variance and numerical stability.
- **Long-term decay:** By Abel summation across the geometric frequency spectrum \( \theta_j \), the upper bound on the attention inner product naturally decays as relative distance \( |m - n| \) increases, providing a built-in locality prior.

### Visualizing RoPE Multi-Frequency Rotations

High-frequency dimensions (\( \theta_0 = 1 \)) resolve fine-grained local token offsets, while low-frequency dimensions (\( \theta_j \ll 1 \)) track global document-scale relative distance:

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

| Method | Mathematical Mechanism | Relative Distance Property | Long-Context Extrapolation |
| --- | --- | --- | --- |
| **Learned Absolute** | Lookup table \( X + P_{\text{abs}} \) | None (fixed max length) | Fails beyond trained context |
| **Sinusoidal (2017)** | Additive Fourier basis | Approximate via linear shift | Moderate |
| **ALiBi (2022)** | Linear logit bias \( -m_h \lvert i - j \rvert \) | Exact additive penalty | Strong (at cost of strict recency bias) |
| **RoPE (2021)** | Multiplicative \( \mathrm{SO}(2)^{d/2} \) rotation | Exact inner-product invariance | Strong with YaRN / NTK-aware base scaling |

## References & Provenance

| Type | Source | Link |
| --- | --- | --- |
| Canonical Paper (arXiv) | Jianlin Su et al. — *RoFormer: Enhanced Transformer with Rotary Position Embedding* (Neurocomputing 2024, arXiv:2104.09864) | [arXiv PDF](https://arxiv.org/pdf/2104.09864) / [arXiv Abstract](https://arxiv.org/abs/2104.09864) |
| RMSNorm Paper (arXiv) | Biao Zhang & Rico Sennrich — *Root Mean Square Layer Normalization* (NeurIPS 2019, arXiv:1910.07467) | [arXiv PDF](https://arxiv.org/pdf/1910.07467) |
| Wikipedia | Equivariant map, Rotation matrix, Special orthogonal group, Fourier series | [Equivariant map](https://en.wikipedia.org/wiki/Equivariant_map) / [Rotation matrix](https://en.wikipedia.org/wiki/Rotation_matrix) / [SO(n)](https://en.wikipedia.org/wiki/Orthogonal_group) |
| Wolfram MathWorld (Mathematica) | Formal definitions of Rotation Matrix, Special Orthogonal Group, and Hypersphere | [Rotation Matrix](https://mathworld.wolfram.com/RotationMatrix.html) / [Special Orthogonal Group](https://mathworld.wolfram.com/SpecialOrthogonalGroup.html) / [Hypersphere](https://mathworld.wolfram.com/Hypersphere.html) |
| Related Site Articles | Original sinusoidal positional encodings and vector spaces | [Attention Is All You Need](/ai/deep-learning/attention-is-all-you-need/) / [Linear Algebra & Vector Spaces](/ai/foundations/linear-algebra-and-vector-spaces/) |
