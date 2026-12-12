---
title: "Linear Algebra & High-Dimensional Vector Spaces"
linkTitle: "(2020) Linear Algebra & Vector Spaces"
weight: 2020
date: 2026-11-30
description: "Intuitive guide and formal definitions for inner-product spaces, linear projections, Singular Value Decomposition (SVD), and high-dimensional concentration of measure underpinning token embeddings, multi-head attention, and low-rank adaptation (LoRA)."
domains:
  - "AI"
tags:
  - "foundations"
  - "mathematics"
  - "linear-algebra"
  - "embeddings"
  - "transformers"
timeline:
  id: "mml-linear-algebra-2020"
  timelines:
    - "foundations"
  date: "2020-04"
  display_date: "Apr 2020"
  era: "Modern Deep Learning & LLM Theory"
  milestone: "Linear Algebra & High-Dimensional Vector Spaces"
  builds_on:
    - "eckart-young-svd-1936"
---

At its core, **linear algebra** is the mathematics of lists of numbers—how to measure whether two lists point in a similar direction, how to rotate or filter them cleanly, and how to compress massive tables of numbers down to their essential patterns.

If you want to teach a computer what words mean, you cannot feed it dictionary definitions directly. Instead, a large language model (LLM) turns every word or word-piece (**token**) into a list of numbers—a **vector**—such as `[0.82, -0.14, 0.45, ...]`. You can picture each number as a slider measuring some subtle trait (how alive something is, how formal the tone is, whether it refers to a past event). A **vector space** is simply the multi-dimensional map formed by all possible slider settings, where concepts with similar meanings live in neighboring regions.

Every forward pass in an LLM is a sequence of linear transformations (stretching, rotating, and combining these lists of numbers) interleaved with simple nonlinear filters acting on high-dimensional real vector spaces \( \mathbb{R}^d \), typically with \( d \in [2048, 16384] \) numbers per token. Embeddings encode discrete symbols as vectors, multi-head self-attention projects activations into parallel subspaces, and parameter-efficient fine-tuning exploits the low-rank spectral structure of weight updates.

## How to Read the Symbols on This Page

If mathematical notation feels unfamiliar, use this quick translation table as you read:

| Symbol | Spoken As | Plain-English Meaning |
| --- | --- | --- |
| \( \mathbb{R}^d \) | "R to the d" | The space of all lists containing \( d \) ordinary real numbers (a \( d \)-dimensional map) |
| \( u^\top v \) or \( \langle u, v \rangle \) | "u transpose v" / "inner product" | Multiply matching positions in two lists \( u \) and \( v \) and add the results together |
| \( \|v\|_2 \) | "L-2 norm of v" | The straight-line length (magnitude or intensity) of arrow \( v \) |
| \( W \in \mathbb{R}^{n \times m} \) | "W in R n-by-m" | A grid (matrix) of numbers with \( n \) rows and \( m \) columns |
| \( \mathrm{rank}(A) \) | "rank of A" | The true number of independent patterns or themes hiding inside matrix \( A \) |
| \( \mathcal{N}(0, I_d) \) | "standard normal in d dimensions" | Picking a random vector by drawing each coordinate independently from a bell curve centered at 0 |

## Canonical Source (PDF)

> **Reading tip:** You do not need to read this textbook first—the sections below build every idea from everyday intuition and small examples before showing the formal definitions.

Browse Deisenroth, Faisal, and Ong's open-access textbook [*Mathematics for Machine Learning*](https://mml-book.com) (Cambridge University Press, 2020 — Chapters 2–4 cover Linear Algebra, Analytic Geometry, and Matrix Decompositions). Use the arrows or `←` / `→` keys to page through the [direct PDF](https://mml-book.github.io/book/mml-book.pdf):

{{< pdf-slides src="/pdfs/mml_book.pdf" title="Mathematics for Machine Learning (Deisenroth, Faisal, & Ong, 2020)" aspect="17/22" >}}

## Core Concepts: From Intuition to Formal Math

### 1. Inner-Product Spaces, Norms & Cosine Similarity

**In plain English:** Picture a vector as an arrow starting at `(0, 0)` on a map. That arrow carries two pieces of information: **how long** it is (its intensity or strength) and **which way it points** (its topic or meaning). An **inner product** (dot product) is a fast arithmetic test that tells you whether two arrows point in roughly the same direction, point opposite ways, or sit at right angles (unrelated). Because a long arrow can inflate a raw dot product just by being louder, **cosine similarity** divides out the lengths of both arrows so you compare *only* their angles.

**Worked 2D example (a literal walking map):** Imagine standing at `(0, 0)` on a city grid with coordinates `[blocks East, blocks North]` (where negative numbers mean West or South):

- **Walk A** \( u = (4, 3) \) — 4 blocks East, 3 blocks North. By the Pythagorean theorem, the straight-line distance is \( \|u\|_2 = \sqrt{4^2 + 3^2} = \sqrt{25} = 5 \) blocks.
- **Walk B** \( w = (8, 6) \) — 8 blocks East, 6 blocks North (the exact same compass heading, just twice as far). Its distance is \( \|w\|_2 = \sqrt{8^2 + 6^2} = \sqrt{100} = 10 \) blocks.
- **Walk C** \( v = (3, -4) \) — 3 blocks East, 4 blocks South (a \( 90^\circ \) right-angle turn from Walk A). Its distance is \( \|v\|_2 = \sqrt{3^2 + (-4)^2} = \sqrt{25} = 5 \) blocks.

Now compare their directions using dot products and cosine similarity:

1. **Walk A vs. Walk B:** dot product \( u^\top w = (4 \cdot 8) + (3 \cdot 6) = 32 + 18 = 50 \). Dividing by the product of their distances gives \( \cos\theta(u, w) = \frac{50}{5 \cdot 10} = 1.0 \) — identical compass direction, even though Walk B is twice as long.
2. **Walk A vs. Walk C:** dot product \( u^\top v = (4 \cdot 3) + (3 \cdot -4) = 12 - 12 = 0 \). Cosine similarity is \( \frac{0}{5 \cdot 5} = 0 \) — the two paths sit at \( 90^\circ \) to each other (perpendicular).

```function-plot
{
  "title": "2D Walking Map: Comparing Distance & Direction ([blocks East, blocks North])",
  "xLabel": "Blocks East (+E / −W)",
  "yLabel": "Blocks North (+N / −S)",
  "xSymbol": "East",
  "ySymbol": "North",
  "equalAspect": true,
  "xRange": [-1, 10],
  "yRange": [-5, 7],
  "rightAngles": [
    { "ox": 0, "oy": 0, "ax": 4, "ay": 3, "bx": 3, "by": -4, "size": 0.9, "label": "90°", "color": "#64748b" }
  ],
  "vectors": [
    { "x2": 8, "y2": 6, "label": "Walk B w = (8, 6) — same heading (cos θ = 1.0)", "tipLabel": "Walk B (8, 6)", "color": "#d97706", "dashed": true, "width": 3, "align": "start", "dx": 8, "dy": 4 },
    { "x2": 4, "y2": 3, "label": "Walk A u = (4, 3) — length 5", "tipLabel": "Walk A (4, 3)", "color": "#2563eb", "width": 2.75, "align": "end", "dx": -10, "dy": -10 },
    { "x2": 3, "y2": -4, "label": "Walk C v = (3, -4) — 90° turn (cos θ = 0)", "tipLabel": "Walk C (3, -4)", "color": "#059669", "width": 2.75, "align": "start", "dx": 8, "dy": 4 }
  ]
}
```

**Formal Mathematics:**

**Definition (Real Inner-Product Space).** Let \( V \) be a real vector space. An *inner product* on \( V \) is a map \( \langle \cdot, \cdot \rangle : V \times V \to \mathbb{R} \) satisfying for all \( u, v, w \in V \) and \( \alpha, \beta \in \mathbb{R} \):

1. **Symmetry:** \( \langle u, v \rangle = \langle v, u \rangle \) *(comparing \( u \) with \( v \) gives the same score as comparing \( v \) with \( u \))*.
2. **Bilinearity:** \( \langle \alpha u + \beta v, w \rangle = \alpha \langle u, w \rangle + \beta \langle v, w \rangle \) *(scaling or adding vectors scales or adds their scores predictably)*.
3. **Positive-definiteness:** \( \langle v, v \rangle \ge 0 \), with \( \langle v, v \rangle = 0 \iff v = 0 \) *(a vector's alignment with itself is never negative, and is zero only for the zero vector)*.

On \( \mathbb{R}^d \), the standard Euclidean inner product \( \langle u, v \rangle = u^\top v = \sum_{i=1}^d u_i v_i \) induces the \( \ell_2 \)-norm \( \|v\|_2 = \sqrt{v^\top v} \) and satisfies the **Cauchy–Schwarz inequality** (meaning a dot product can never exceed the product of the two arrow lengths):

$$
|\langle u, v \rangle| \le \|u\|_2 \, \|v\|_2
$$

The **cosine similarity** between nonzero embedding vectors \( u, v \in \mathbb{R}^d \) measures angular alignment independent of magnitude:

$$
\cos \theta(u, v) = \frac{u^\top v}{\|u\|_2 \, \|v\|_2} \in [-1, 1]
$$

**How LLMs use this:** An LLM stores a giant lookup table of token embeddings \( E \in \mathbb{R}^{|V| \times d} \), mapping every token in its vocabulary \( V \) to a vector in \( \mathbb{R}^d \). Semantic and syntactic relationships behave like directions on this map. Later, inside attention, the model uses dot products to score how relevant one token (a *query*) is to another (a *key*), and at the very end it computes dot products between its final hidden vector \( h \) and every word in the output table \( W_U \) to produce next-token scores (logits) \( z = h W_U^\top \).

### 2. Linear Maps, Projections & Multi-Head Subspaces

**In plain English:** A **linear map** is a clean, predictable transformation of space—such as rotating, stretching, or squishing a grid—that keeps straight lines straight and leaves the origin `(0, 0)` anchored in place. Every such transformation can be written down as multiplying by a matrix \( W \).

An **orthogonal projection** is a special kind of linear map that acts like **casting a flat shadow onto a wall or floor**: it keeps only the part of a vector that falls along a chosen subspace (say, "grammar information") and flattens away everything perpendicular to it. Once a shadow is on the floor, casting its shadow onto the same floor a second time changes nothing—which is why projections satisfy \( P^2 = P \).

**Worked 3D-to-2D shadow example:** Take a 3D point \( x = (3, 4, 5)^\top \) and drop its height (`z = 5`) to project it onto the 2D floor:

$$
P = \begin{pmatrix} 1 & 0 & 0 \\ 0 & 1 & 0 \\ 0 & 0 & 0 \end{pmatrix}, \qquad P x = \begin{pmatrix} 3 \\ 4 \\ 0 \end{pmatrix}
$$

Notice that \( P^\top = P \) (symmetric) and applying \( P \) again gives \( P(Px) = (3, 4, 0)^\top = Px \) (idempotent: \( P^2 = P \)).

**Formal Mathematics:**

**Definition (Linear Map & Matrix Representation).** A function \( T : \mathbb{R}^m \to \mathbb{R}^n \) is *linear* if \( T(\alpha u + \beta v) = \alpha T(u) + \beta T(v) \). Relative to the standard bases, every linear map is uniquely represented by a matrix \( W \in \mathbb{R}^{n \times m} \) via \( T(x) = Wx \).

**Definition (Orthogonal Projection).** A matrix \( P \in \mathbb{R}^{d \times d} \) is an *orthogonal projection* onto a subspace \( \mathcal{S} \subseteq \mathbb{R}^d \) if it is idempotent (\( P^2 = P \)) and symmetric (\( P^\top = P \)). If the columns of \( U \in \mathbb{R}^{d \times k} \) form an orthonormal basis for \( \mathcal{S} \) (\( U^\top U = I_k \)), then \( P = U U^\top \).

**How LLMs use this (Multi-Head Attention):** Imagine reading the sentence *"The trophy didn't fit in the suitcase because it was too big."* To understand `"it"`, you want one mental spotlight tracking *physical size* and another tracking *grammar*. Rather than forcing one giant comparison to juggle everything at once, [Transformer multi-head self-attention](/ai/deep-learning/attention-is-all-you-need/) takes the input sequence matrix \( X \in \mathbb{R}^{n \times d} \) (\( n \) tokens, \( d \) numbers each) and projects it into \( h \) parallel, smaller query, key, and value subspaces of dimension \( d_k = d / h \):

$$
Q_i = X W_i^Q, \qquad K_i = X W_i^K, \qquad V_i = X W_i^V, \qquad W_i^Q, W_i^K, W_i^V \in \mathbb{R}^{d \times d_k}
$$

Each head computes a bilinear compatibility form \( X (W_i^Q (W_i^K)^\top) X^\top / \sqrt{d_k} \), where the product \( W_i^Q (W_i^K)^\top \in \mathbb{R}^{d \times d} \) is at most rank \( d_k \) (meaning each head can focus on at most a \( d_k \)-dimensional slice of features). Concatenating the \( h \) specialist views and multiplying by \( W^O \in \mathbb{R}^{d \times d} \) recombines information across subspaces:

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

*Reading the diagram left-to-right:* each token vector in `X` is projected into smaller Query (`Q`), Key (`K`), and Value (`V`) subspaces for each head; `Attention` compares queries against keys to blend values; `Concat` glues the heads side-by-side; and `W^O` mixes their insights back into the model's shared `d`-dimensional stream.

### 3. Singular Value Decomposition (SVD) & Low-Rank Approximation

**In plain English:** Suppose a movie streaming service has a massive table of `10,000` users by `10,000` movies (`100 million` ratings). Most of those ratings are not random—they reflect a handful of underlying tastes (such as "loves sci-fi", "prefers comedies", "likes slow dramas"). If just `10` hidden themes explain almost every rating, the table is effectively **low-rank** and can be compressed into two skinny tables multiplied together: `(10,000 users × 10 themes)` times `(10 themes × 10,000 movies)`.

**Singular Value Decomposition (SVD)** is the mathematical tool that finds those hidden themes automatically and sorts them from strongest to weakest. Geometrically, SVD says that *any* matrix transformation \( A \)—no matter how tangled—can be broken into three simple steps:

1. **Rotate** the input space to line up with the data's natural axes (\( V^\top \)).
2. **Stretch or shrink** along each axis by a nonnegative importance weight called a **singular value** \( \sigma_i \) (\( \Sigma \)), ordered from loudest signal \( \sigma_1 \) down to quietest \( \sigma_r \).
3. **Rotate** into the output space (\( U \)).

Keeping only the top \( k \) singular values throws away fine-grained noise while preserving as much of the original matrix as mathematically possible.

**Formal Mathematics:**

**Theorem (Singular Value Decomposition).** Every real matrix \( A \in \mathbb{R}^{m \times n} \) of rank \( r \le \min(m, n) \) admits a factorization:

$$
A = U \Sigma V^\top = \sum_{i=1}^{r} \sigma_i u_i v_i^\top
$$

where \( U \in \mathbb{R}^{m \times m} \) and \( V \in \mathbb{R}^{n \times n} \) are orthogonal matrices (\( U^\top U = I_m \), \( V^\top V = I_n \)), and \( \Sigma \in \mathbb{R}^{m \times n} \) is diagonal with singular values \( \sigma_1 \ge \sigma_2 \ge \dots \ge \sigma_r > 0 \).

**Theorem (Eckart–Young–Mirsky).** For any target rank \( k < r \), the truncated SVD \( A_k = \sum_{i=1}^k \sigma_i u_i v_i^\top \) is the unique best rank-\( k \) approximation to \( A \) in both the spectral norm (worst-case single-direction error) and the Frobenius norm (total root-mean-square error across all entries):

$$
\min_{\mathrm{rank}(B) \le k} \|A - B\|_2 = \sigma_{k+1}, \qquad \min_{\mathrm{rank}(B) \le k} \|A - B\|_F = \sqrt{\sum_{i=k+1}^{r} \sigma_i^2}
$$

**How LLMs use this (LoRA & Compression):** When you fine-tune a giant LLM on a specialized task (such as medical Q&A or coding), empirical studies of weight updates \( \Delta W \in \mathbb{R}^{d_{\text{out}} \times d_{\text{in}}} \) show rapid singular-value decay—meaning the change has a **low intrinsic rank**, concentrated in just a few dominant directions. **Low-Rank Adaptation (LoRA)** freezes the pretrained weights \( W_0 \) and parameterizes the update directly as the product of two skinny matrices of rank \( r \):

$$
W = W_0 + \Delta W = W_0 + \frac{\alpha}{r} B A, \qquad B \in \mathbb{R}^{d_{\text{out}} \times r},\; A \in \mathbb{R}^{r \times d_{\text{in}}},\; r \ll \min(d_{\text{out}}, d_{\text{in}})
$$

**Concrete savings example:** For a single \( 4096 \times 4096 \) weight matrix, updating every entry directly requires \( 4096 \times 4096 = 16{,}777{,}216 \) trainable numbers. With rank \( r = 8 \) LoRA, \( B \) (`4096 × 8`) and \( A \) (`8 × 4096`) contain only \( r(d_{\text{out}} + d_{\text{in}}) = 8 \times (4096 + 4096) = 65{,}536 \) trainable numbers—**256× fewer parameters** while preserving expressivity along the dominant task subspace.

The plot below illustrates why low-rank compression works: when singular values decay rapidly (blue curve), keeping just the first \( r = 8 \) components captures the bulk of the matrix's signal, whereas random full-rank noise (amber dashed curve) spreads energy broadly across all dimensions:

```function-plot
{
  "title": "Singular-Value Decay: Low-Rank Structure vs. Full-Rank Noise",
  "xLabel": "Singular Value Index i (Ordered Strongest to Weakest)",
  "yLabel": "Normalized Magnitude σᵢ / σ₁",
  "xSymbol": "i",
  "xRange": [1, 64],
  "yRange": [0, 1.05],
  "xTicks": [1, 8, 16, 32, 48, 64],
  "yTicks": [0, 0.2, 0.4, 0.6, 0.8, 1.0],
  "series": [
    {
      "label": "Steep decay (1 / i): low intrinsic rank (LoRA-friendly)",
      "shortLabel": "1 / i",
      "expr": "1 / x",
      "color": "#2563eb",
      "width": 2.5
    },
    {
      "label": "Slow decay: energy spread across all dimensions",
      "shortLabel": "full-rank",
      "expr": "max(0.05, 1 - 0.11 * sqrt(x - 1))",
      "color": "#d97706",
      "dashed": true,
      "width": 2
    }
  ],
  "vLines": [
    { "x": 8, "color": "#059669" }
  ],
  "points": [
    { "x": 8, "y": 0.125, "label": "r = 8 (tail already at 12.5% of σ₁)", "color": "#2563eb", "align": "start", "dy": -12 }
  ]
}
```

## High-Dimensional Geometry & Concentration of Measure

**In plain English:** Our everyday spatial intuition comes from 2D paper and 3D rooms—and in thousands of dimensions, that intuition breaks down in surprising ways that LLMs actively exploit:

- **Almost every pair of random arrows is nearly perpendicular (`90°`):** On a 2D sheet of paper, you can fit at most `2` arrows at right angles to each other (North and East). In a 3D room, you can fit `3` (North, East, Up). In `1,000` dimensions, there is *so much elbow room* that if you pick two random directions blindfolded, they almost certainly sit at roughly `90°` to each other.
- **Packing exponentially more concepts than dimensions (feature superposition):** If you only have \( d \) axes, you can fit at most \( d \) *perfectly* perpendicular concepts. However, if concepts are allowed to be *almost* perpendicular, high-dimensional space offers vastly more room—allowing an LLM to store far more than \( d \) sparse concepts inside \( d \) numbers with minimal interference.
- **Why attention divides by \( \sqrt{d_k} \) (dot-product variance growth):** When you add \( d_k \) random positive-or-negative terms together—like taking \( d_k \) coin-flip steps forward or backward—your typical distance from zero grows proportionally to \( \sqrt{d_k} \), and the variance grows linearly as \( d_k \). Without rescaling, larger head dimensions \( d_k \) produce huge attention scores that saturate `softmax` and stall learning; dividing by \( \sqrt{d_k} \) restores a gentle, predictable range.

**Formal Mathematics:**

- **Near-orthogonality of random vectors:** If \( u, v \sim \mathcal{N}(0, I_d) \) are independent isotropic Gaussian vectors, then \( \mathbb{E}[\cos\theta(u, v)] = 0 \) and the standard deviation shrinks as \( \mathrm{Std}[\cos\theta(u, v)] \approx 1/\sqrt{d} \).
- **Exponential capacity for almost-orthogonal features:** By the Kabatjanskii–Levenštein / Johnson–Lindenstrauss bounds, one can pack \( \exp(\Omega(\varepsilon^2 d)) \) unit vectors in \( \mathbb{R}^d \) whose pairwise inner products all satisfy \( |\langle u_i, u_j \rangle| \le \varepsilon \), explaining **feature superposition** in residual streams.
- **Dot-product variance growth:** If \( q, k \in \mathbb{R}^{d_k} \) have independent components with mean \( 0 \) and variance \( 1 \), then \( \mathrm{Var}(q^\top k) = d_k \), motivating the \( 1/\sqrt{d_k} \) factor in scaled dot-product attention (detailed further in [Random Matrix Theory & Signal Propagation](/ai/foundations/random-matrix-theory-and-signal-propagation/)).

*How to read the plot below:* Moving left to right increases the number of dimensions \( d \). At low dimensions (`d = 1` to `16`), two random arrows frequently point in noticeably aligned directions; by `d = 64` (a typical attention head size) and `d = 256`, the spread around zero cosine similarity collapses tightly toward `0` (perpendicular). Hover over the chart to inspect exact values:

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

| Operation | Plain-English Purpose | Algebraic Form | Matrix Dimensions | Geometric Interpretation |
| --- | --- | --- | --- | --- |
| **Token Embedding Lookup** | Turn a word ID into a list of feature numbers | \( x_t = E^\top e_t \) | \( E \in \mathbb{R}^{\lvert V \rvert \times d} \) | Discrete symbol to continuous vector space |
| **Q/K/V Projections** | Shine specialist spotlights on different traits | \( Q = XW_Q, K = XW_K, V = XW_V \) | \( W \in \mathbb{R}^{d \times d_k} \) | Linear maps into task-specific attention subspaces |
| **Attention Scores** | Decide which words should pay attention to which | \( A = \mathrm{softmax}(QK^\top / \sqrt{d_k}) \) | \( A \in \mathbb{R}^{n \times n} \) | Row-stochastic convex combination weights |
| **MLP / FFN Block** | Think in a wider workspace, then summarize back | \( \sigma(XW_1)W_2 \) | \( W_1 \in \mathbb{R}^{d \times d_{ff}} \) | Expansion into higher-dimensional feature space & projection back |
| **LoRA Update** | Fine-tune using only a few dominant theme knobs | \( (W_0 + \frac{\alpha}{r}BA)x \) | \( B \in \mathbb{R}^{d \times r}, A \in \mathbb{R}^{r \times d} \) | Low-rank perturbation along dominant singular vectors |

## References & Provenance

| Type | Source | Link |
| --- | --- | --- |
| Canonical Textbook (PDF) | Marc Peter Deisenroth, A. Aldo Faisal, Cheng Soon Ong — *Mathematics for Machine Learning* (Cambridge University Press, 2020) | [Direct PDF](https://mml-book.github.io/book/mml-book.pdf) / [Official Site](https://mml-book.com) |
| Canonical Paper (arXiv) | Edward J. Hu et al. — *LoRA: Low-Rank Adaptation of Large Language Models* (ICLR 2022, arXiv:2106.09685) | [arXiv PDF](https://arxiv.org/pdf/2106.09685) |
| Wikipedia | Vector space, Inner product space, Cosine similarity, Projection (linear algebra), Singular value decomposition, Low-rank approximation, Johnson–Lindenstrauss lemma, Concentration of measure | [Vector space](https://en.wikipedia.org/wiki/Vector_space) / [Inner product space](https://en.wikipedia.org/wiki/Inner_product_space) / [Cosine similarity](https://en.wikipedia.org/wiki/Cosine_similarity) / [Projection](https://en.wikipedia.org/wiki/Projection_(linear_algebra)) / [SVD](https://en.wikipedia.org/wiki/Singular_value_decomposition) / [Low-rank approximation](https://en.wikipedia.org/wiki/Low-rank_approximation) / [JL Lemma](https://en.wikipedia.org/wiki/Johnson%E2%80%93Lindenstrauss_lemma) / [Concentration of measure](https://en.wikipedia.org/wiki/Concentration_of_measure) |
| Wolfram MathWorld | Formal definitions and identities for Inner Product, Normed Space, Cosine Similarity, Orthogonal Projection, Cauchy–Schwarz, and SVD | [Inner Product](https://mathworld.wolfram.com/InnerProduct.html) / [Normed Space](https://mathworld.wolfram.com/NormedSpace.html) / [Cosine Similarity](https://mathworld.wolfram.com/CosineSimilarity.html) / [Orthogonal Projection](https://mathworld.wolfram.com/OrthogonalProjection.html) / [Cauchy–Schwarz](https://mathworld.wolfram.com/Cauchy-SchwarzInequality.html) / [Singular Value Decomposition](https://mathworld.wolfram.com/SingularValueDecomposition.html) |
| Wolfram Demonstrations | Interactive visualizations of SVD, vector projections, and vector spaces | [Singular Value Decomposition](https://demonstrations.wolfram.com/SingularValueDecomposition/) / [Vector Projection](https://demonstrations.wolfram.com/VectorProjection/) / [Three Vector Spaces](https://demonstrations.wolfram.com/ThreeVectorSpaces/) |
| Related Site Articles | Transformer attention and linear threshold classifiers | [Attention Is All You Need](/ai/deep-learning/attention-is-all-you-need/) / [The Perceptron](/ai/deep-learning/the-perceptron/) |
