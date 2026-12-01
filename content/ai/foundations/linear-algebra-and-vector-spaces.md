---
title: "Linear Algebra & High-Dimensional Vector Spaces"
linkTitle: "Linear Algebra"
weight: 10
date: 2026-11-30
description: "Formal definitions of inner-product spaces, linear projections, Singular Value Decomposition (SVD), and high-dimensional concentration of measure underpinning token embeddings, multi-head attention, and low-rank adaptation (LoRA)."
domains:
  - "AI"
tags:
  - "foundations"
  - "mathematics"
  - "linear-algebra"
  - "embeddings"
  - "transformers"
---

Every forward pass in a large language model (LLM) is a composition of linear transformations and pointwise nonlinearities acting on high-dimensional real vector spaces \( \mathbb{R}^d \) (typically \( d \in [2048, 16384] \)). Embeddings encode discrete symbols as vectors, multi-head self-attention projects activations into parallel subspaces, and parameter-efficient fine-tuning exploits the low-rank spectral structure of weight updates.

## Canonical Source (PDF)

Browse Deisenroth, Faisal, and Ong's open-access textbook [*Mathematics for Machine Learning*](https://mml-book.com) (Cambridge University Press, 2020 — Chapters 2–4 cover Linear Algebra, Analytic Geometry, and Matrix Decompositions). Use the arrows or `←` / `→` keys to page through the [direct PDF](https://mml-book.github.io/book/mml-book.pdf):

{{< pdf-slides src="/pdfs/mml_book.pdf" title="Mathematics for Machine Learning (Deisenroth, Faisal, & Ong, 2020)" aspect="17/22" >}}

## Formal Definitions

### 1. Inner-Product Spaces, Norms & Cosine Similarity

**Definition (Real Inner-Product Space).** Let \( V \) be a real vector space. An *inner product* on \( V \) is a map \( \langle \cdot, \cdot \rangle : V \times V \to \mathbb{R} \) satisfying for all \( u, v, w \in V \) and \( \alpha, \beta \in \mathbb{R} \):

1. **Symmetry:** \( \langle u, v \rangle = \langle v, u \rangle \).
2. **Bilinearity:** \( \langle \alpha u + \beta v, w \rangle = \alpha \langle u, w \rangle + \beta \langle v, w \rangle \).
3. **Positive-definiteness:** \( \langle v, v \rangle \ge 0 \), with \( \langle v, v \rangle = 0 \iff v = 0 \).

On \( \mathbb{R}^d \), the standard Euclidean inner product \( \langle u, v \rangle = u^\top v = \sum_{i=1}^d u_i v_i \) induces the \( \ell_2 \)-norm \( \|v\|_2 = \sqrt{v^\top v} \) and satisfies the **Cauchy–Schwarz inequality**:

$$
|\langle u, v \rangle| \le \|u\|_2 \, \|v\|_2
$$

The **cosine similarity** between nonzero embedding vectors \( u, v \in \mathbb{R}^d \) measures angular alignment independent of magnitude:

$$
\cos \theta(u, v) = \frac{u^\top v}{\|u\|_2 \, \|v\|_2} \in [-1, 1]
$$

In LLMs, token embeddings \( E \in \mathbb{R}^{|V| \times d} \) map a discrete vocabulary \( V \) into \( \mathbb{R}^d \) so that semantic and syntactic relationships correspond to linear directions and inner-product geometry (e.g., query-key compatibility scores and unembedding logits \( z = h W_U^\top \)).

### 2. Linear Maps, Projections & Multi-Head Subspaces

**Definition (Linear Map & Matrix Representation).** A function \( T : \mathbb{R}^m \to \mathbb{R}^n \) is *linear* if \( T(\alpha u + \beta v) = \alpha T(u) + \beta T(v) \). Relative to the standard bases, every linear map is uniquely represented by a matrix \( W \in \mathbb{R}^{n \times m} \) via \( T(x) = Wx \).

**Definition (Orthogonal Projection).** A matrix \( P \in \mathbb{R}^{d \times d} \) is an *orthogonal projection* onto a subspace \( \mathcal{S} \subseteq \mathbb{R}^d \) if it is idempotent (\( P^2 = P \)) and symmetric (\( P^\top = P \)). If the columns of \( U \in \mathbb{R}^{d \times k} \) form an orthonormal basis for \( \mathcal{S} \) (\( U^\top U = I_k \)), then \( P = U U^\top \).

In [Transformer multi-head self-attention](/ai/deep-learning/attention-is-all-you-need/), an input sequence matrix \( X \in \mathbb{R}^{n \times d} \) is projected into \( h \) parallel query, key, and value subspaces of dimension \( d_k = d / h \):

$$
Q_i = X W_i^Q, \qquad K_i = X W_i^K, \qquad V_i = X W_i^V, \qquad W_i^Q, W_i^K, W_i^V \in \mathbb{R}^{d \times d_k}
$$

Each head computes a bilinear compatibility form \( X (W_i^Q (W_i^K)^\top) X^\top / \sqrt{d_k} \), where the product \( W_i^Q (W_i^K)^\top \in \mathbb{R}^{d \times d} \) is at most rank \( d_k \). Concatenating heads and multiplying by \( W^O \in \mathbb{R}^{d \times d} \) recombines information across subspaces:

```mermaid
flowchart LR
    X["Token Matrix X<br/>(n × d)"] --> Q["W_i^Q<br/>(d × d_k)"]
    X --> K["W_i^K<br/>(d × d_k)"]
    X --> V["W_i^V<br/>(d × d_k)"]
    Q --> ATT["Scaled Dot-Product<br/>softmax(Q Kᵀ / √d_k) V"]
    K --> ATT
    V --> ATT
    ATT --> CAT["Concat h Heads<br/>(n × h·d_k)"]
    CAT --> OUT["Output Projection W^O<br/>(d × d)"]
```

### 3. Singular Value Decomposition (SVD) & Low-Rank Approximation

**Theorem (Singular Value Decomposition).** Every real matrix \( A \in \mathbb{R}^{m \times n} \) of rank \( r \le \min(m, n) \) admits a factorization:

$$
A = U \Sigma V^\top = \sum_{i=1}^{r} \sigma_i u_i v_i^\top
$$

where \( U \in \mathbb{R}^{m \times m} \) and \( V \in \mathbb{R}^{n \times n} \) are orthogonal matrices (\( U^\top U = I_m \), \( V^\top V = I_n \)), and \( \Sigma \in \mathbb{R}^{m \times n} \) is diagonal with singular values \( \sigma_1 \ge \sigma_2 \ge \dots \ge \sigma_r > 0 \).

**Theorem (Eckart–Young–Mirsky).** For any target rank \( k < r \), the truncated SVD \( A_k = \sum_{i=1}^k \sigma_i u_i v_i^\top \) is the unique best rank-\( k \) approximation to \( A \) in both the spectral norm and the Frobenius norm:

$$
\min_{\mathrm{rank}(B) \le k} \|A - B\|_2 = \sigma_{k+1}, \qquad \min_{\mathrm{rank}(B) \le k} \|A - B\|_F = \sqrt{\sum_{i=k+1}^{r} \sigma_i^2}
$$

**LLM Connection — LoRA & Compression:** Empirical studies of fine-tuning updates \( \Delta W \in \mathbb{R}^{d_{\text{out}} \times d_{\text{in}}} \) show rapid singular-value decay (low *intrinsic rank*). **Low-Rank Adaptation (LoRA)** freezes pretrained weights \( W_0 \) and parameterizes the update directly in factored rank-\( r \) form:

$$
W = W_0 + \Delta W = W_0 + \frac{\alpha}{r} B A, \qquad B \in \mathbb{R}^{d_{\text{out}} \times r},\; A \in \mathbb{R}^{r \times d_{\text{in}}},\; r \ll \min(d_{\text{out}}, d_{\text{in}})
$$

This reduces trainable parameters from \( d_{\text{out}} d_{\text{in}} \) to \( r(d_{\text{out}} + d_{\text{in}}) \) while preserving expressivity along the dominant task subspace.

## High-Dimensional Geometry & Concentration of Measure

Low-dimensional intuition breaks down in \( \mathbb{R}^d \) when \( d \gg 1 \):

- **Near-orthogonality of random vectors:** If \( u, v \sim \mathcal{N}(0, I_d) \) are independent isotropic Gaussian vectors, then \( \mathbb{E}[\cos\theta(u, v)] = 0 \) and the standard deviation shrinks as \( \mathrm{Std}[\cos\theta(u, v)] \approx 1/\sqrt{d} \).
- **Exponential capacity for almost-orthogonal features:** By the Kabatjanskii–Levenštein / Johnson–Lindenstrauss bounds, one can pack \( \exp(\Omega(\varepsilon^2 d)) \) unit vectors in \( \mathbb{R}^d \) whose pairwise inner products all satisfy \( |\langle u_i, u_j \rangle| \le \varepsilon \). This geometric fact underpins **feature superposition** in LLMs, allowing a \( d \)-dimensional residual stream to represent far more than \( d \) sparse semantic concepts.
- **Dot-product variance growth:** Conversely, if \( q, k \in \mathbb{R}^{d_k} \) have independent components with mean \( 0 \) and variance \( 1 \), then \( \mathrm{Var}(q^\top k) = d_k \), motivating the \( 1/\sqrt{d_k} \) factor in scaled dot-product attention (detailed further in [Random Matrix Theory & Signal Propagation](/ai/foundations/random-matrix-theory-and-signal-propagation/)).

```function-plot
{
  "title": "High-Dimensional Concentration: Random Cosine Similarity Std (1 / √d)",
  "xLabel": "Embedding Dimension d",
  "yLabel": "Std[cos θ(u, v)] ≈ 1 / √d",
  "xSymbol": "d",
  "xRange": [1, 256],
  "yRange": [0, 1.05],
  "xTicks": [1, 16, 64, 128, 192, 256],
  "yTicks": [0, 0.2, 0.4, 0.6, 0.8, 1.0],
  "series": [
    {
      "label": "Std[cos θ] = 1 / √d (near-orthogonality)",
      "shortLabel": "1 / √d",
      "expr": "1 / sqrt(x)",
      "color": "#2563eb",
      "width": 2.5
    },
    {
      "label": "3σ band = 3 / √d (capped at 1)",
      "shortLabel": "min(1, 3/√d)",
      "expr": "min(1, 3 / sqrt(x))",
      "color": "#d97706",
      "dashed": true,
      "width": 2
    }
  ],
  "points": [
    { "x": 64, "y": 0.125, "label": "d_k = 64 (σ = 0.125)", "color": "#2563eb", "align": "start", "dy": -12 },
    { "x": 256, "y": 0.0625, "label": "d = 256 (σ = 0.063)", "color": "#2563eb", "align": "end", "dy": -12 }
  ]
}
```

## Summary of Matrix Operations in an LLM Layer

| Operation | Algebraic Form | Matrix Dimensions | Geometric Interpretation |
| --- | --- | --- | --- |
| **Token Embedding Lookup** | \( x_t = E^\top e_t \) | \( E \in \mathbb{R}^{\lvert V \rvert \times d} \) | Discrete symbol to continuous vector space |
| **Q/K/V Projections** | \( Q = XW_Q, K = XW_K, V = XW_V \) | \( W \in \mathbb{R}^{d \times d_k} \) | Linear maps into task-specific attention subspaces |
| **Attention Scores** | \( A = \mathrm{softmax}(QK^\top / \sqrt{d_k}) \) | \( A \in \mathbb{R}^{n \times n} \) | Row-stochastic convex combination weights |
| **MLP / FFN Block** | \( \sigma(XW_1)W_2 \) | \( W_1 \in \mathbb{R}^{d \times d_{ff}} \) | Expansion into higher-dimensional feature space & projection back |
| **LoRA Update** | \( (W_0 + \frac{\alpha}{r}BA)x \) | \( B \in \mathbb{R}^{d \times r}, A \in \mathbb{R}^{r \times d} \) | Low-rank perturbation along dominant singular vectors |

## References & Provenance

| Type | Source | Link |
| --- | --- | --- |
| Canonical Textbook (PDF) | Marc Peter Deisenroth, A. Aldo Faisal, Cheng Soon Ong — *Mathematics for Machine Learning* (Cambridge University Press, 2020) | [Direct PDF](https://mml-book.github.io/book/mml-book.pdf) / [Official Site](https://mml-book.com) |
| Canonical Paper (arXiv) | Edward J. Hu et al. — *LoRA: Low-Rank Adaptation of Large Language Models* (ICLR 2022, arXiv:2106.09685) | [arXiv PDF](https://arxiv.org/pdf/2106.09685) |
| Wikipedia | Vector space, Singular value decomposition, Johnson–Lindenstrauss lemma | [Vector space](https://en.wikipedia.org/wiki/Vector_space) / [SVD](https://en.wikipedia.org/wiki/Singular_value_decomposition) / [JL Lemma](https://en.wikipedia.org/wiki/Johnson%E2%80%93Lindenstrauss_lemma) |
| Wolfram MathWorld (Mathematica) | Formal definitions and identities for Inner Product and Singular Value Decomposition | [Inner Product](https://mathworld.wolfram.com/InnerProduct.html) / [Singular Value Decomposition](https://mathworld.wolfram.com/SingularValueDecomposition.html) |
| Related Site Articles | Transformer attention and linear threshold classifiers | [Attention Is All You Need](/ai/deep-learning/attention-is-all-you-need/) / [The Perceptron](/ai/deep-learning/the-perceptron/) |
