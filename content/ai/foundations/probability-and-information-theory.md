---
title: "Probability & Information Theory: Next-Token Prediction as Compression"
linkTitle: "Probability & Information Theory"
weight: 20
date: 2026-11-30
description: "Formal definitions of autoregressive probability factorization, maximum likelihood estimation, Shannon entropy, cross-entropy, KL divergence, perplexity, and the equivalence between language modeling and lossless compression (MDL)."
domains:
  - "AI"
tags:
  - "foundations"
  - "mathematics"
  - "probability"
  - "information-theory"
  - "compression"
---

Mathematically, an autoregressive large language model is a parameterized probability distribution \( Q_\theta \) over discrete token sequences. Training an LLM via next-token cross-entropy minimization is formally identical to **Maximum Likelihood Estimation (MLE)**, **minimizing Kullback–Leibler (KL) divergence** from the true data distribution, and **optimal lossless compression** of the training corpus under Shannon's source coding theorem.

## Canonical Source (PDF)

Browse Claude E. Shannon's landmark 1948 paper [*A Mathematical Theory of Communication*](https://people.math.harvard.edu/~ctm/home/text/others/shannon/entropy/entropy.pdf) (*Bell System Technical Journal*, Vol. 27, pp. 379–423, 623–656), which established entropy, channel capacity, and source coding theory. Use the arrows or `←` / `→` keys to navigate:

{{< pdf-slides src="/pdfs/shannon_1948_communication.pdf" title="A Mathematical Theory of Communication (Claude E. Shannon, 1948)" aspect="17/22" >}}

## Formal Definitions

### 1. Autoregressive Factorization & Maximum Likelihood

Let \( \mathcal{V} \) be a finite vocabulary of tokens and \( x = (x_1, x_2, \dots, x_T) \in \mathcal{V}^T \) be a sequence. By the **chain rule of probability**, any joint distribution \( P(x_1, \dots, x_T) \) factorizes exactly without loss of generality into a product of conditional next-token distributions:

$$
P(x_1, x_2, \dots, x_T) = \prod_{t=1}^{T} P(x_t \mid x_{<t})
$$

where \( x_{<t} = (x_1, \dots, x_{t-1}) \). A neural language model with parameters \( \theta \) outputs a vector of unnormalized log-scores (logits) \( z_t \in \mathbb{R}^{|\mathcal{V}|} \) at step \( t \) and maps them onto the probability simplex \( \Delta^{|\mathcal{V}|-1} \) via the **softmax (Boltzmann–Gibbs) distribution** with temperature \( \tau > 0 \):

$$
Q_\theta(x_t = i \mid x_{<t}) = \mathrm{softmax}\!\left(\frac{z_t}{\tau}\right)_i = \frac{\exp(z_{t,i} / \tau)}{\sum_{j=1}^{|\mathcal{V}|} \exp(z_{t,j} / \tau)}
$$

Given a dataset \( \mathcal{D} \) drawn i.i.d. from \( P \), **Maximum Likelihood Estimation (MLE)** selects \( \theta \) to maximize log-likelihood, equivalently minimizing the **negative log-likelihood (NLL)**:

$$
\mathcal{L}(\theta) = -\frac{1}{T} \sum_{t=1}^{T} \log Q_\theta(x_t \mid x_{<t})
$$

### 2. Shannon Entropy, Cross-Entropy & KL Divergence

**Definition (Shannon Entropy).** For a discrete random variable \( X \) with probability mass function \( P \) over \( \mathcal{V} \), the *Shannon entropy* measures the expected self-information ("surprisal" \( -\log P(x) \)) of an outcome:

$$
H(P) = -\sum_{x \in \mathcal{V}} P(x) \log P(x) = \mathbb{E}_{x \sim P}[-\log P(x)]
$$

With base-2 logarithms, \( H(P) \) is measured in **bits**; with natural logarithms, in **nats** (\( 1\text{ nat} = 1/\ln 2 \approx 1.4427\text{ bits} \)).

**Definition (Cross-Entropy).** The *cross-entropy* between true distribution \( P \) and model distribution \( Q \) is the expected code length when encoding samples from \( P \) using a code optimized for \( Q \):

$$
H(P, Q) = -\sum_{x \in \mathcal{V}} P(x) \log Q(x)
$$

**Definition (Kullback–Leibler Divergence).** The *KL divergence* (relative entropy) measures the excess code length (information loss) incurred by approximating \( P \) with \( Q \):

$$
D_{\mathrm{KL}}(P \,\|\, Q) = \sum_{x \in \mathcal{V}} P(x) \log \frac{P(x)}{Q(x)} = H(P, Q) - H(P)
$$

**Theorem (Gibbs' Inequality).** For all discrete distributions \( P, Q \), \( D_{\mathrm{KL}}(P \,\|\, Q) \ge 0 \), with equality if and only if \( P = Q \) almost everywhere. Because \( H(P) \) is a constant independent of \( \theta \):

$$
\arg\min_\theta H(P, Q_\theta) = \arg\min_\theta D_{\mathrm{KL}}(P \,\|\, Q_\theta)
$$

**Definition (Perplexity).** Perplexity exponentiates the per-token cross-entropy, yielding the *effective branching factor* (equivalent uniform vocabulary size) at each prediction step:

$$
\mathrm{PPL}(Q_\theta) = \exp\!\left(H(P, Q_\theta)\right) = \exp\!\left(-\frac{1}{T} \sum_{t=1}^{T} \ln Q_\theta(x_t \mid x_{<t})\right)
$$

## Visualizing Entropy, Surprisal & Softmax Temperature

The first plot below shows the concave **binary Shannon entropy** \( H_2(p) = -p\log_2 p - (1-p)\log_2(1-p) \) (peaking at 1 bit when \( p = 0.5 \)) alongside the **surprisal** \( -\ln(p) \), which diverges to \( +\infty \) as a model assigns vanishing probability to an observed token:

```function-plot
{
  "title": "Binary Shannon Entropy H₂(p) vs. Token Surprisal -ln(p)",
  "xLabel": "Assigned Probability p",
  "yLabel": "Information (bits / nats)",
  "xSymbol": "p",
  "xRange": [0.02, 0.98],
  "yRange": [0, 4.0],
  "xTicks": [0.1, 0.25, 0.5, 0.75, 0.9],
  "yTicks": [0, 1, 2, 3, 4],
  "series": [
    {
      "label": "Binary Entropy H₂(p) (bits)",
      "shortLabel": "H₂(p)",
      "expr": "-(x * ln(x) + (1 - x) * ln(1 - x)) / ln(2)",
      "color": "#2563eb",
      "width": 2.5
    },
    {
      "label": "Surprisal / NLL = -ln(p) (nats)",
      "shortLabel": "-ln(p)",
      "expr": "-ln(x)",
      "color": "#dc2626",
      "width": 2
    }
  ],
  "hLines": [
    { "y": 1, "label": "Max binary entropy (1 bit)", "color": "#64748b" }
  ],
  "points": [
    { "x": 0.5, "y": 1.0, "label": "(0.5, 1.0 bit)", "color": "#2563eb", "align": "start", "dy": -12 }
  ]
}
```

In decoding, temperature \( \tau \) controls the entropy of the next-token distribution: \( \tau \to 0^+ \) collapses softmax onto greedy \( \arg\max \) decoding (zero entropy), while \( \tau \to \infty \) flattens it toward the uniform distribution \( \log |\mathcal{V}| \):

```function-plot
{
  "title": "Binary Softmax P(y=1 | Δz) Across Decoding Temperatures τ",
  "xLabel": "Logit Margin Δz = z₁ - z₀",
  "yLabel": "Probability σ(Δz / τ)",
  "xSymbol": "Δz",
  "xRange": [-6, 6],
  "yRange": [-0.05, 1.05],
  "xTicks": [-6, -4, -2, 0, 2, 4, 6],
  "yTicks": [0, 0.25, 0.5, 0.75, 1.0],
  "series": [
    {
      "label": "Sharp (τ = 0.5)",
      "shortLabel": "τ = 0.5",
      "expr": "sigmoid(x / 0.5)",
      "color": "#dc2626",
      "width": 2.5
    },
    {
      "label": "Standard (τ = 1.0)",
      "shortLabel": "τ = 1.0",
      "expr": "sigmoid(x)",
      "color": "#2563eb",
      "width": 2.5
    },
    {
      "label": "Flat / High-Entropy (τ = 2.0)",
      "shortLabel": "τ = 2.0",
      "expr": "sigmoid(x / 2.0)",
      "color": "#059669",
      "dashed": true,
      "width": 2
    }
  ],
  "vLines": [{ "x": 0, "color": "#64748b" }],
  "hLines": [{ "y": 0.5, "label": "p = 0.5", "color": "#64748b" }]
}
```

## Next-Token Prediction as Lossless Compression (MDL)

**Theorem (Shannon's Source Coding Theorem).** Any uniquely decodable lossless code for a source \( P \) has expected length \( \mathbb{E}[L(x)] \ge H_2(P) \) bits per symbol. Conversely, arithmetic coding paired with a predictive model \( Q_\theta \) encodes a sequence \( x_{1:T} \) using:

$$
L_{\text{code}}(x_{1:T}) \le \sum_{t=1}^{T} -\log_2 Q_\theta(x_t \mid x_{<t}) + 2 \text{ bits}
$$

This establishes an exact duality between **prediction** and **compression**:

```mermaid
flowchart LR
    TXT["Token Sequence<br/>x₁, x₂, …, x_T"] --> LLM["Autoregressive LLM<br/>Q_θ(x_t | x_<t)"]
    LLM --> CE["Cross-Entropy Loss<br/>H₂(P, Q_θ) bits/token"]
    CE <-->|"Arithmetic Coding<br/>(≤ 2 bits overhead)"| COMP["Lossless Bitstream<br/>Length ≈ T · H₂(P, Q_θ)"]
    COMP --> MDL["Minimum Description Length<br/>L(θ) + L(Data | θ)"]
```

- **Minimum Description Length (MDL):** Rissanen's MDL principle states that the optimal hypothesis minimizes total description length \( L(\theta) + L(\mathcal{D} \mid \theta) \) — the bits required to specify the model parameters plus the bits required to encode the data given the model.
- **Knowledge Compression:** To reduce \( -\log_2 Q_\theta(x_t \mid x_{<t}) \) across trillions of tokens of code, mathematics, and prose, a finite-parameter model cannot merely memorize surface strings; it must compress underlying grammar, world facts, and reasoning algorithms into reusable latent representations.
- **Mutual Information & Alignment:** In post-training (RLHF / DPO), KL penalties \( \beta \, D_{\mathrm{KL}}(\pi_\theta \,\|\, \pi_{\text{ref}}) \) constrain policy updates so the model does not drift too far in distribution space from the pretrained reference model.

## Core Information-Theoretic Quantities Compared

| Quantity | Formula | Range | Role in LLMs |
| --- | --- | --- | --- |
| **Shannon Entropy** \( H(P) \) | \( -\sum_x P(x) \log P(x) \) | \( [0, \log \lvert \mathcal{V} \rvert] \) | Irreducible uncertainty floor of natural language |
| **Cross-Entropy** \( H(P, Q_\theta) \) | \( -\sum_x P(x) \log Q_\theta(x) \) | \( [H(P), \infty) \) | Pretraining objective; bits/token under arithmetic coding |
| **KL Divergence** \( D_{\mathrm{KL}}(P \Vert Q_\theta) \) | \( \sum_x P(x) \log \frac{P(x)}{Q_\theta(x)} \) | \( [0, \infty) \) | Excess bits over optimal code; RLHF/DPO regularization |
| **Mutual Information** \( I(X; Y) \) | \( D_{\mathrm{KL}}(P_{X,Y} \,\Vert\, P_X \otimes P_Y) \) | \( [0, \min(H(X), H(Y))] \) | Information shared between context \( x_{<t} \) and next token \( x_t \) |
| **Perplexity** \( \mathrm{PPL} \) | \( \exp(H(P, Q_\theta)) \) | \( [1, \lvert \mathcal{V} \rvert] \) | Effective vocabulary uncertainty per token |

## References & Provenance

| Type | Source | Link |
| --- | --- | --- |
| Canonical Paper (PDF) | Claude E. Shannon — *A Mathematical Theory of Communication* (*Bell System Technical Journal*, 1948) | [Harvard Math PDF](https://people.math.harvard.edu/~ctm/home/text/others/shannon/entropy/entropy.pdf) / [Internet Archive BSTJ](https://archive.org/details/bstj27-3-379) |
| Compression & LLMs (arXiv) | Grégoire Delétang et al. — *Language Modeling Is Compression* (ICLR 2024, arXiv:2309.10668) | [arXiv PDF](https://arxiv.org/pdf/2309.10668) |
| Wikipedia | Entropy (information theory), Cross-entropy, Kullback–Leibler divergence, Minimum description length | [Entropy](https://en.wikipedia.org/wiki/Entropy_(information_theory)) / [Cross-entropy](https://en.wikipedia.org/wiki/Cross-entropy) / [KL Divergence](https://en.wikipedia.org/wiki/Kullback%E2%80%93Leibler_divergence) / [MDL](https://en.wikipedia.org/wiki/Minimum_description_length) |
| Wolfram MathWorld (Mathematica) | Formal definitions of Entropy, Relative Entropy, and Maximum Likelihood | [Entropy](https://mathworld.wolfram.com/Entropy.html) / [Relative Entropy](https://mathworld.wolfram.com/RelativeEntropy.html) / [Maximum Likelihood](https://mathworld.wolfram.com/MaximumLikelihood.html) |
| Related Site Articles | Scaling law irreducible entropy and autoregressive Transformers | [Scaling Laws](/ai/foundations/scaling-laws-and-statistical-mechanics/) / [Attention Is All You Need](/ai/deep-learning/attention-is-all-you-need/) |
