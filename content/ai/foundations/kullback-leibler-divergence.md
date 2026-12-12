---
title: "Kullback–Leibler Divergence: Relative Entropy, Asymmetry & Statistical Sufficiency"
linkTitle: "(1951) Kullback–Leibler Divergence"
weight: 1951
date: 2026-12-12
description: "Summary of Solomon Kullback and Richard A. Leibler's 1951 paper On Information and Sufficiency (Annals of Mathematical Statistics), introducing relative entropy (KL divergence), Gibbs' inequality, forward vs. reverse asymmetry, and its role in LLM training and RLHF."
domains:
  - "AI"
tags:
  - "foundations"
  - "mathematics"
  - "information-theory"
  - "probability"
  - "kl-divergence"
timeline:
  id: "kullback-leibler-1951"
  timelines:
    - "foundations"
  date: "1951-03"
  display_date: "Mar 1951"
  era: "Classical Mathematical Foundations"
  milestone: "Kullback–Leibler Divergence"
  builds_on:
    - "shannon-1948"
    - "kolmogorov-probability-1933"
---

In March 1951, cryptanalysts and statisticians **Solomon Kullback** and **Richard A. Leibler** published [*On Information and Sufficiency*](https://doi.org/10.1214/aoms/1177729694) in *The Annals of Mathematical Statistics* (Vol. 22, No. 1, pp. 79–86). Building directly on [Kolmogorov's 1933 measure-theoretic probability](/ai/foundations/kolmogorov-axioms-of-probability/) and [Shannon's 1948 entropy](/ai/foundations/shannon-information-theory/), they generalized information from a single distribution to a **directed comparison between two probability distributions** \( P \) and \( Q \).

Originally termed the *mean information for discrimination between two hypotheses*, **Kullback–Leibler (KL) divergence** \( D_{\mathrm{KL}}(P \,\|\, Q) \) became one of the most ubiquitous quantities in statistics and modern AI:

1. **Exact Compression Overhead:** \( D_{\mathrm{KL}}(P \,\|\, Q) \) measures the exact number of *extra wasted bits per symbol* paid when you build an optimal code for an approximate model \( Q \) instead of the true data distribution \( P \).
2. **Non-Negativity & Identifiability (Gibbs' Inequality):** \( D_{\mathrm{KL}}(P \,\|\, Q) \ge 0 \), with equality if and only if \( P = Q \) almost everywhere—making it an ideal objective function for fitting parametric models.
3. **Directional Asymmetry:** Because \( D_{\mathrm{KL}}(P \,\|\, Q) \neq D_{\mathrm{KL}}(Q \,\|\, P) \), choosing *forward KL* vs. *reverse KL* produces qualitatively different behaviors (**mode-covering** vs. **mode-seeking**) in generative modeling and LLM alignment.

## How to Read the Symbols on This Page

| Symbol | Spoken As | Plain-English Meaning |
| --- | --- | --- |
| \( P, Q \) | "distributions P and Q" | True/reference probability distribution \( P \) and approximate model distribution \( Q \) |
| \( D_{\mathrm{KL}}(P \,\|\, Q) \) | "K-L divergence from Q to P" | Expected extra surprise (in bits or nats) when data come from \( P \) but we model them with \( Q \) |
| \( H(P) \) | "Shannon entropy of P" | Irreducible average bits per symbol needed to encode data from \( P \) |
| \( H(P, Q) \) | "cross-entropy of P and Q" | Total average bits per symbol used when coding \( P \) with a code designed for \( Q \) |
| \( I(X; Y) \) | "mutual information" | KL divergence between the joint distribution \( P_{XY} \) and the independent product \( P_X P_Y \) |
| \( \log \frac{P(x)}{Q(x)} \) | "log-likelihood ratio" | Evidential weight favoring hypothesis \( P \) over hypothesis \( Q \) upon observing \( x \) |

## Original Paper & arXiv Companion (PDF)

> **Reading tip:** Kullback & Leibler's 1951 *Annals of Mathematical Statistics* paper is archived via Project Euclid ([DOI: 10.1214/aoms/1177729694](https://doi.org/10.1214/aoms/1177729694)). For a concise, modern open-access exposition linking KL divergence directly to likelihood and coding theory, browse Jonathon Shlens's [*Notes on Kullback–Leibler Divergence and Likelihood*](https://arxiv.org/abs/1404.2000) (`arXiv:1404.2000`), alongside the [Wikipedia article on Kullback–Leibler divergence](https://en.wikipedia.org/wiki/Kullback%E2%80%93Leibler_divergence).

Use the arrows, click the left/right edges of a page, or focus the viewer and press `←` / `→` to browse Shlens's KL divergence notes ([arXiv PDF](https://arxiv.org/pdf/1404.2000.pdf), [local PDF](/pdfs/shlens_2014_kl_divergence.pdf)):

{{< pdf-slides src="/pdfs/shlens_2014_kl_divergence.pdf" title="Notes on Kullback–Leibler Divergence and Likelihood (Jonathon Shlens, arXiv:1404.2000)" aspect="17/22" >}}

To download the open-access arXiv companion PDF locally into `static/pdfs/`:

```bash
curl -fL "https://arxiv.org/pdf/1404.2000.pdf" -o static/pdfs/shlens_2014_kl_divergence.pdf
```

## 1. Definition, Cross-Entropy Decomposition & Gibbs' Inequality

**In plain English:** Imagine compressing English text using a zip code table built for French. Because common English letters like `t` and `h` occur at different rates than in French, your compressed file comes out bloated. **KL divergence** is the exact average bloat—in bits per symbol—caused by using the wrong probability table \( Q \) when reality follows \( P \).

**Formal Mathematics:**

For discrete probability distributions \( P \) and \( Q \) defined on the same support (with \( Q(x) = 0 \implies P(x) = 0 \)):

$$
D_{\mathrm{KL}}(P \,\|\, Q) = \sum_{x} P(x) \log \frac{P(x)}{Q(x)} = \mathbb{E}_{x \sim P}\!\left[\log \frac{P(x)}{Q(x)}\right]
$$

For continuous distributions with densities \( p(x) \) and \( q(x) \):

$$
D_{\mathrm{KL}}(P \,\|\, Q) = \int_{-\infty}^{\infty} p(x) \log \frac{p(x)}{q(x)}\, dx
$$

Splitting the logarithm immediately reveals the fundamental **cross-entropy identity**:

$$
H(P, Q) = -\sum_x P(x) \log Q(x) = \underbrace{-\sum_x P(x) \log P(x)}_{H(P)} + \underbrace{\sum_x P(x) \log \frac{P(x)}{Q(x)}}_{D_{\mathrm{KL}}(P \,\|\, Q)}
$$

Because \( H(P) \) is a fixed constant of nature (independent of model parameters \( \theta \)), **minimizing cross-entropy loss \( H(P, Q_\theta) \) is mathematically identical to minimizing \( D_{\mathrm{KL}}(P \,\|\, Q_\theta) \)**—and to **Maximum Likelihood Estimation (MLE)**.

**Theorem (Gibbs' Inequality).** Since \( \ln u \le u - 1 \) for all \( u > 0 \) (with equality iff \( u = 1 \)):

$$
-D_{\mathrm{KL}}(P \,\|\, Q) = \sum_x P(x) \ln \frac{Q(x)}{P(x)} \le \sum_x P(x)\!\left(\frac{Q(x)}{P(x)} - 1\right) = \sum_x Q(x) - \sum_x P(x) = 0
$$

Hence \( D_{\mathrm{KL}}(P \,\|\, Q) \ge 0 \), with equality if and only if \( P = Q \).

### Worked Numerical Example

Suppose a biased coin has true distribution \( P = (0.8, 0.2) \), while our model guesses a fair coin \( Q = (0.5, 0.5) \). In bits (base 2):

$$
D_{\mathrm{KL}}(P \,\|\, Q) = 0.8 \log_2 \frac{0.8}{0.5} + 0.2 \log_2 \frac{0.2}{0.5} \approx 0.5425 - 0.2644 = 0.2781 \text{ bits}
$$

Reversing the direction yields a *different* value:

$$
D_{\mathrm{KL}}(Q \,\|\, P) = 0.5 \log_2 \frac{0.5}{0.8} + 0.5 \log_2 \frac{0.5}{0.2} \approx -0.3390 + 0.6610 = 0.3219 \text{ bits}
$$

## 2. Why KL Divergence Is Asymmetric: Forward vs. Reverse KL

KL divergence is **not a true metric**: it violates both symmetry and the triangle inequality. Its asymmetry is not a flaw—it is a crucial design lever in machine learning:

- **Forward KL \( D_{\mathrm{KL}}(P \,\|\, Q_\theta) \) (Mean-Seeking / Mode-Covering):** Whenever \( P(x) > 0 \), forcing \( Q_\theta(x) \to 0 \) incurs an *infinite* penalty. Thus \( Q_\theta \) spreads mass across *all* modes of \( P \) so it never assigns zero probability to real data.
- **Reverse KL \( D_{\mathrm{KL}}(Q_\theta \,\|\, P) \) (Mode-Seeking / Zero-Forcing):** Whenever \( P(x) = 0 \), \( Q_\theta(x) \) must also be `0`. Thus \( Q_\theta \) locks sharply onto a single high-probability mode of \( P \) rather than blurring across low-probability valleys.

```function-plot
{
  "title": "Asymmetry of Binary KL Divergence (Fixed True p = 0.2 vs. Model q)",
  "xLabel": "Model Probability q",
  "yLabel": "KL Divergence (bits)",
  "xSymbol": "q",
  "xRange": [0.02, 0.98],
  "yRange": [0, 2.5],
  "xTicks": [0.1, 0.2, 0.4, 0.6, 0.8, 0.9],
  "yTicks": [0, 0.5, 1.0, 1.5, 2.0, 2.5],
  "series": [
    {
      "label": "Forward KL: D_KL(Bern(0.2) || Bern(q))",
      "shortLabel": "D(P||Q)",
      "expr": "(0.2 * ln(0.2 / x) + 0.8 * ln(0.8 / (1 - x))) / ln(2)",
      "color": "#2563eb",
      "width": 2.5
    },
    {
      "label": "Reverse KL: D_KL(Bern(q) || Bern(0.2))",
      "shortLabel": "D(Q||P)",
      "expr": "(x * ln(x / 0.2) + (1 - x) * ln((1 - x) / 0.8)) / ln(2)",
      "color": "#dc2626",
      "dashed": true,
      "width": 2.3
    }
  ],
  "vLines": [
    { "x": 0.2, "label": "q = p = 0.2 (KL = 0)", "color": "#059669" }
  ],
  "points": [
    { "x": 0.2, "y": 0.0, "label": "Exact match: 0 bits", "color": "#059669", "align": "start", "dy": -14 },
    { "x": 0.8, "y": 1.2, "label": "Forward blows up as q → 1", "color": "#2563eb", "align": "end", "dy": -12 }
  ]
}
```

*Reading the curves:* Both curves touch zero uniquely at \( q = 0.2 \), yet diverge sharply elsewhere—forward KL explodes as \( q \to 0 \) or \( q \to 1 \) because \( P \) has mass on both outcomes, whereas reverse KL stays finite at \( q = 0 \) and \( q = 1 \).

## 3. Sufficiency, Mutual Information & Modern AI Applications

Kullback and Leibler proved the **data-processing / sufficiency theorem**: applying any transformation \( T(X) \) can never increase KL divergence (\( D_{\mathrm{KL}}(P_{T(X)} \,\|\, Q_{T(X)}) \le D_{\mathrm{KL}}(P_X \,\|\, Q_X) \)), with equality if and only if \( T(X) \) is a **sufficient statistic** for distinguishing \( P \) from \( Q \).

| Objective / Algorithm | KL Formulation | Role in Modern AI & LLMs |
| --- | --- | --- |
| **LLM Pretraining (Cross-Entropy)** | \( \min_\theta D_{\mathrm{KL}}(P_{\text{data}} \,\|\, Q_\theta) \) | Forward KL forces the model to cover the entire distribution of natural language |
| **Variational Autoencoders (ELBO)** | \( \mathbb{E}_q[\log p(x \mid z)] - D_{\mathrm{KL}}(q_\phi(z \mid x) \,\|\, p(z)) \) | Regularizes latent posteriors toward a smooth prior \( p(z) \) |
| **RLHF / PPO / GRPO Alignment** | \( \max_\pi \mathbb{E}[r(x, y)] - \beta\, D_{\mathrm{KL}}(\pi_\theta \,\|\, \pi_{\text{ref}}) \) | Reverse KL prevents policy collapse and reward hacking by anchoring \( \pi_\theta \) near the reference model |
| **Knowledge Distillation** | \( D_{\mathrm{KL}}(P_{\text{teacher}} \,\|\, Q_{\text{student}}) \) | Transfers dark-knowledge probability mass from a large teacher to a compact student |

Continue to [Probability & Information Theory: Next-Token Prediction as Compression](/ai/foundations/probability-and-information-theory/) to see how KL divergence unifies cross-entropy, perplexity, and Minimum Description Length (MDL) in modern LLMs.

## References & Provenance

| Type | Source | Link |
| --- | --- | --- |
| Primary Paper | Solomon Kullback & Richard A. Leibler — *On Information and Sufficiency*, *The Annals of Mathematical Statistics*, Vol. 22, No. 1, Mar 1951, pp. 79–86 | [DOI: 10.1214/aoms/1177729694](https://doi.org/10.1214/aoms/1177729694) |
| arXiv Companion (PDF) | Jonathon Shlens — *Notes on Kullback–Leibler Divergence and Likelihood* (2014) | [arXiv:1404.2000 PDF](https://arxiv.org/pdf/1404.2000.pdf) / [Local PDF](/pdfs/shlens_2014_kl_divergence.pdf) |
| Extended arXiv Overview | Daniel Commenges — *Information Theory and Statistics: an overview* (2015) | [arXiv:1511.00860](https://arxiv.org/abs/1511.00860) |
| Concept Reference | Wikipedia — *Kullback–Leibler divergence* | [Wikipedia Article](https://en.wikipedia.org/wiki/Kullback%E2%80%93Leibler_divergence) |
| Predecessors & Successors | Kolmogorov (1933), Shannon (1948), Rissanen MDL (1978) | [Probability & Information Theory](/ai/foundations/probability-and-information-theory/) |
