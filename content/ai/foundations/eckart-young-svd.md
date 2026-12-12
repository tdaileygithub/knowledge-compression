---
title: "Eckart–Young Low-Rank Approximation & Singular Value Decomposition (SVD)"
linkTitle: "(1936) Eckart–Young SVD"
weight: 1936
date: 2026-12-12
description: "Summary of Carl Eckart and Gale Young's landmark 1936 Psychometrika paper proving that truncated Singular Value Decomposition (SVD) gives the globally optimal low-rank matrix approximation under spectral and Frobenius norms, underpinning PCA, embeddings, and LoRA."
domains:
  - "AI"
tags:
  - "foundations"
  - "mathematics"
  - "linear-algebra"
  - "svd"
  - "low-rank"
timeline:
  id: "eckart-young-svd-1936"
  timelines:
    - "foundations"
  date: "1936-09"
  display_date: "Sep 1936"
  era: "Classical Mathematical Foundations"
  milestone: "Eckart–Young Low-Rank Approximation (SVD)"
  builds_on: []
---

In September 1936, physicist **Carl Eckart** and psychometrician **Gale Young** published [*The approximation of one matrix by another of lower rank*](https://doi.org/10.1007/BF02288367) in *Psychometrika* (Vol. 1, No. 3, pp. 211–218). Motivated by factor analysis in psychology, they solved a fundamental question of linear algebra and data compression: **given any rectangular data matrix \( A \), what is the single best rank-\( k \) approximation \( A_k \)?**

Later generalized by Leon Mirsky (1960) to all unitarily invariant norms, the **Eckart–Young–Mirsky Theorem** established two foundational principles that power modern machine learning, recommender systems, and large language model adaptation:

1. **Universal Matrix Factorization (SVD):** Every real \( m \times n \) matrix \( A \) decomposes cleanly into orthogonal input directions \( V \), orthogonal output directions \( U \), and non-negative scaling factors (singular values) \( \sigma_1 \ge \sigma_2 \ge \dots \ge \sigma_r > 0 \).
2. **Global Optimality of Truncation:** Keeping only the top \( k \) singular triplets produces the exact global minimizer \( A_k \) of the reconstruction error \( \|A - B\| \) over *all* matrices \( B \) of rank at most \( k \)—under both the **Frobenius norm** and the **spectral (operator) norm**.

## How to Read the Symbols on This Page

| Symbol | Spoken As | Plain-English Meaning |
| --- | --- | --- |
| \( A \in \mathbb{R}^{m \times n} \) | "matrix A, m-by-n" | Any rectangular table of numbers with \( m \) rows and \( n \) columns |
| \( r = \mathrm{rank}(A) \) | "rank of A" | Number of independent directions (non-zero singular values) in \( A \) |
| \( U, V \) | "left and right singular vectors" | Orthonormal matrices (\( U^\top U = I \), \( V^\top V = I \)) representing pure rotations/reflections |
| \( \sigma_1 \ge \dots \ge \sigma_r \) | "singular values sigma-i" | Non-negative stretching factors sorted from most important to least important |
| \( A_k \) | "rank-k truncated SVD" | Compressed matrix keeping only the top \( k \) singular components of \( A \) |
| \( \|A\|_F \) | "Frobenius norm of A" | Root-sum-of-squares of all entries: \( \sqrt{\sum_{i,j} A_{ij}^2} = \sqrt{\sum_i \sigma_i^2} \) |
| \( \|A\|_2 \) | "spectral norm of A" | Maximum stretching factor of \( A \) on unit vectors, equal to \( \sigma_1 \) |

## Original Paper & arXiv Companion (PDF)

> **Reading tip:** Eckart & Young's 1936 *Psychometrika* paper is archived under DOI [`10.1007/BF02288367`](https://doi.org/10.1007/BF02288367). For a crystal-clear, open-access mathematical tutorial connecting SVD, covariance eigen-decomposition, and low-rank projection, browse Jonathon Shlens's [*A Tutorial on Principal Component Analysis*](https://arxiv.org/abs/1404.1100) (`arXiv:1404.1100`), alongside the [Wikipedia article on Low-rank approximation](https://en.wikipedia.org/wiki/Low-rank_approximation).

Use the arrows, click the left/right edges of a page, or focus the viewer and press `←` / `→` to browse Shlens's SVD & PCA tutorial ([arXiv PDF](https://arxiv.org/pdf/1404.1100.pdf), [local PDF](/pdfs/shlens_2014_pca_svd_tutorial.pdf)):

{{< pdf-slides src="/pdfs/shlens_2014_pca_svd_tutorial.pdf" title="A Tutorial on Principal Component Analysis & SVD (Jonathon Shlens, arXiv:1404.1100)" aspect="17/22" >}}

To download the open-access arXiv companion PDF locally into `static/pdfs/`:

```bash
curl -fL "https://arxiv.org/pdf/1404.1100.pdf" -o static/pdfs/shlens_2014_pca_svd_tutorial.pdf
```

## 1. Geometry of Singular Value Decomposition (SVD)

**In plain English:** Any linear transformation \( A \)—no matter how skewed, rectangular, or high-dimensional—can be broken down into three simple geometric steps: (1) **rotate** the input space with \( V^\top \), (2) **stretch or squash** each coordinate axis independently by \( \sigma_i \), and (3) **rotate** into the output space with \( U \). Equivalently, \( A \) is a weighted sum of rank-1 "layers" \( u_i v_i^\top \), ordered from strongest signal \( \sigma_1 \) to faintest detail \( \sigma_r \).

```mermaid
flowchart LR
    X["Input Vector x ∈ ℝⁿ"] --> VT["1. Rotate Input Basis<br/>Vᵀ x (orthonormal)"]
    VT --> SIG["2. Scale Axes Independently<br/>Σ = diag(σ₁ ≥ σ₂ ≥ … ≥ σᵣ)"]
    SIG --> U["3. Rotate Output Basis<br/>U (orthonormal)"]
    U --> Y["Output Vector Ax ∈ ℝᵐ"]
```

*Reading the diagram:* Because \( U \) and \( V \) are orthonormal, they preserve lengths and angles. All magnitude, rank, and energy information lives inside the diagonal singular values \( \sigma_i \).

**Formal Mathematics:**

For any real matrix \( A \in \mathbb{R}^{m \times n} \) of rank \( r \le \min(m, n) \), the **Singular Value Decomposition** is:

$$
A = U \Sigma V^\top = \sum_{i=1}^{r} \sigma_i \, u_i v_i^\top
$$

where \( U = [u_1, \dots, u_r] \in \mathbb{R}^{m \times r} \) satisfies \( U^\top U = I_r \), \( V = [v_1, \dots, v_r] \in \mathbb{R}^{n \times r} \) satisfies \( V^\top V = I_r \), and \( \Sigma = \mathrm{diag}(\sigma_1, \dots, \sigma_r) \) with \( \sigma_1 \ge \sigma_2 \ge \dots \ge \sigma_r > 0 \).

## 2. The Eckart–Young–Mirsky Theorem

**In plain English:** Suppose you have a `4096 × 4096` neural weight matrix (over `16.7 million` numbers), and you want to compress it into a rank-\( k \) matrix using only \( k(m + n) \) numbers. Even though the set of rank-\( k \) matrices is **non-convex**, Eckart and Young proved that you never get stuck in a bad local minimum: simply compute the SVD and chop off every singular value after \( \sigma_k \). No other rank-\( k \) matrix can get closer to \( A \).

**Formal Mathematics:**

**Theorem (Eckart–Young–Mirsky, 1936 / 1960).** Let \( A = \sum_{i=1}^{r} \sigma_i u_i v_i^\top \) and define the rank-\( k \) truncation \( A_k = \sum_{i=1}^{k} \sigma_i u_i v_i^\top \) for \( 1 \le k < r \). Then for **every** matrix \( B \in \mathbb{R}^{m \times n} \) with \( \mathrm{rank}(B) \le k \):

1. **Spectral (Operator) Norm Optimality:**
   $$
   \min_{\mathrm{rank}(B) \le k} \|A - B\|_2 = \|A - A_k\|_2 = \sigma_{k+1}
   $$
2. **Frobenius Norm Optimality:**
   $$
   \min_{\mathrm{rank}(B) \le k} \|A - B\|_F = \|A - A_k\|_F = \sqrt{\sum_{j=k+1}^{r} \sigma_j^2}
   $$

### Worked Numerical Example

Consider a diagonalizable \( 2 \times 2 \) matrix whose singular values are \( \sigma_1 = 5 \) and \( \sigma_2 = 1 \):

$$
A = \begin{pmatrix} 5 & 0 \\ 0 & 1 \end{pmatrix}, \qquad A_1 = \begin{pmatrix} 5 & 0 \\ 0 & 0 \end{pmatrix}
$$

- Total squared Frobenius energy: \( \|A\|_F^2 = 5^2 + 1^2 = 26 \).
- Rank-1 truncation error: \( \|A - A_1\|_2 = \sigma_2 = 1 \) and \( \|A - A_1\|_F = \sqrt{1^2} = 1 \).
- Energy retained by rank-1 approximation: \( \frac{5^2}{26} = \frac{25}{26} \approx 96.15\% \) of total variance captured using half the rank!

## 3. Spectral Decay & Compression Energy

Real-world data matrices (images, word-context co-occurrence matrices, attention maps, and fine-tuning weight updates \( \Delta W \)) almost always exhibit rapid **singular value decay**, meaning a small rank \( k \ll \min(m, n) \) captures nearly `100%` of the Frobenius energy:

$$
\text{Explained Energy}(k) = \frac{\|A_k\|_F^2}{\|A\|_F^2} = \frac{\sum_{i=1}^{k} \sigma_i^2}{\sum_{i=1}^{r} \sigma_i^2}
$$

```function-plot
{
  "title": "Singular Value Decay vs. Approximation Tail Error (Power-Law Spectrum σₖ = k⁻¹·²)",
  "xLabel": "Rank Index k",
  "yLabel": "Singular Value σₖ / Spectral Error",
  "xSymbol": "k",
  "xRange": [1, 20],
  "yRange": [0, 1.08],
  "xTicks": [1, 2, 4, 8, 12, 16, 20],
  "yTicks": [0, 0.25, 0.5, 0.75, 1.0],
  "series": [
    {
      "label": "Power-Law Singular Values σₖ = k⁻¹·² (natural data / LLM ΔW)",
      "shortLabel": "σₖ = k⁻¹·²",
      "expr": "exp(-1.2 * ln(x))",
      "color": "#2563eb",
      "width": 2.5
    },
    {
      "label": "Fast Exponential Decay σₖ = exp(-0.35(k-1))",
      "shortLabel": "exp decay",
      "expr": "exp(-0.35 * (x - 1))",
      "color": "#059669",
      "dashed": true,
      "width": 2.2
    }
  ],
  "points": [
    { "x": 1, "y": 1.0, "label": "Top singular value σ₁ = 1.0", "color": "#2563eb", "align": "start", "dy": 16 },
    { "x": 4, "y": 0.1895, "label": "k=4: σ₄ ≈ 0.19", "color": "#2563eb", "align": "start", "dy": -12 },
    { "x": 8, "y": 0.0825, "label": "k=8: spectral error < 0.09", "color": "#2563eb", "align": "start", "dy": -12 }
  ]
}
```

*Reading the curves:* Under Eckart–Young, the worst-case operator error of truncating at rank \( k \) is simply the height of the very next singular value \( \sigma_{k+1} \). When singular values decay rapidly, low-rank approximations achieve massive compression with negligible accuracy loss.

## 4. From Eckart–Young (1936) to Modern LLMs & Deep Learning

| Classical Concept | Eckart–Young (1936) Formulation | Modern AI / LLM Application |
| --- | --- | --- |
| **Truncated SVD \( A_k \)** | \( \sum_{i=1}^{k} \sigma_i u_i v_i^\top \) minimizes \( \|A - B\|_F \) | **PCA & Latent Semantic Analysis (LSA):** Dimensionality reduction and dense document embeddings |
| **Low-Rank Factor Storage** | \( k(m + n) \ll mn \) parameters | **LoRA (Low-Rank Adaptation):** Fine-tuning LLMs via \( \Delta W = B A \) with \( r \in [8, 64] \) instead of full \( d \times d \) updates |
| **Spectral Tail \( \sigma_{k+1} \)** | Exact operator-norm error bound | **KV-Cache & Weight Compression:** SVD-based compression (e.g., DeepSeek MLA, SVD-LLM) |
| **Random Matrix Null Baseline** | Singular values of structured signal vs. noise | Direct precursor to [Marchenko–Pastur Law (1967)](/ai/foundations/marchenko-pastur-law/) and [Linear Algebra & Vector Spaces](/ai/foundations/linear-algebra-and-vector-spaces/) |

Continue to [Linear Algebra & High-Dimensional Vector Spaces](/ai/foundations/linear-algebra-and-vector-spaces/) to see how SVD interacts with high-dimensional concentration, multi-head attention subspaces, and LoRA, or to [Marchenko–Pastur Random Matrix Law (1967)](/ai/foundations/marchenko-pastur-law/) to see the singular-value spectrum of pure random matrices.

## References & Provenance

| Type | Source | Link |
| --- | --- | --- |
| Primary Paper | Carl Eckart & Gale Young — *The approximation of one matrix by another of lower rank*, *Psychometrika*, Vol. 1, No. 3, Sep 1936, pp. 211–218 | [DOI: 10.1007/BF02288367](https://doi.org/10.1007/BF02288367) |
| arXiv Companion (PDF) | Jonathon Shlens — *A Tutorial on Principal Component Analysis* (2014) | [arXiv:1404.1100 PDF](https://arxiv.org/pdf/1404.1100.pdf) / [Local PDF](/pdfs/shlens_2014_pca_svd_tutorial.pdf) |
| Geometric arXiv Survey | Emilia Mezzetti & Michela Zompatori — *A Geometric Perspective on the Singular Value Decomposition* (2015) | [arXiv:1503.07054](https://arxiv.org/abs/1503.07054) |
| Concept Reference | Wikipedia — *Low-rank approximation* & *Singular value decomposition* | [Low-rank approximation](https://en.wikipedia.org/wiki/Low-rank_approximation) / [Singular value decomposition](https://en.wikipedia.org/wiki/Singular_value_decomposition) |
| Direct Successors | Marchenko–Pastur (1967), Cybenko UAT (1989), Linear Algebra & Vector Spaces | [Marchenko–Pastur Law](/ai/foundations/marchenko-pastur-law/) |
