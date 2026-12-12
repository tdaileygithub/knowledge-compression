---
title: "Probability & Information Theory: Next-Token Prediction as Compression"
linkTitle: "(1978) Probability & Information Theory"
weight: 1978
date: 2026-11-30
description: "Intuitive guide and formal definitions for autoregressive probability factorization, maximum likelihood estimation, Shannon entropy, cross-entropy, KL divergence, perplexity, and the equivalence between language modeling and lossless compression (MDL)."
domains:
  - "AI"
tags:
  - "foundations"
  - "mathematics"
  - "probability"
  - "information-theory"
  - "compression"
timeline:
  id: "rissanen-mdl-1978"
  timelines:
    - "foundations"
  date: "1978-09"
  display_date: "Sep 1978"
  era: "Statistical Learning, Compression & Expressivity"
  milestone: "Probability, MDL & Next-Token Prediction as Compression"
  builds_on:
    - "shannon-1948"
    - "kullback-leibler-1951"
---

At its core, **probability** is the math of measuring uncertainty—putting percentages on which word might come next—while **information theory** measures how much "surprise" a message contains in **bits**. Put them together, and you uncover one of the deepest ideas in AI: **predicting the next word well is mathematically the exact same problem as compressing text into the smallest possible file.**

Think of how your phone's autocomplete works: after reading *"The sky is..."*, it might assign `70%` to `"blue"`, `20%` to `"gray"`, and `10%` to `"cloudy"`. If you are right almost all the time, you barely need any data to store or transmit the message—just as a `.zip` file shrinks predictable patterns. Training a large language model (LLM) teaches it to assign sharper, better probabilities to every next token across trillions of words.

Mathematically, an autoregressive LLM is a parameterized probability distribution \( Q_\theta \) over discrete token sequences. Training an LLM via next-token cross-entropy minimization is formally identical to **Maximum Likelihood Estimation (MLE)**, **minimizing Kullback–Leibler (KL) divergence** from the true data distribution, and **optimal lossless compression** of the training corpus under Shannon's source coding theorem.

## How to Read the Symbols on This Page

| Symbol | Spoken As | Plain-English Meaning |
| --- | --- | --- |
| \( \mathcal{V} \) | "vocabulary V" | The model's entire dictionary of possible tokens (often 50,000–128,000 items) |
| \( x_{<t} \) | "x before t" | All the words/tokens seen so far up to position \( t - 1 \) |
| \( P(x_t \mid x_{<t}) \) | "probability of x-t given x before t" | The true probability of the next word, knowing the context before it |
| \( Q_\theta \) | "Q sub theta" | The AI model's own predicted probability table (controlled by weights \( \theta \)) |
| \( \tau \) | "tau" (temperature) | A knob that sharpens (\( \tau < 1 \)) or flattens (\( \tau > 1 \)) predicted probabilities |
| \( H(P) \) | "entropy of P" | The average surprise (or minimum bits per token) of the true data |
| \( D_{\mathrm{KL}}(P \,\|\, Q) \) | "K-L divergence from Q to P" | The extra wasted bits caused by using model \( Q \) instead of the truth \( P \) |

## Canonical Source (PDF)

> **Reading tip:** You do not need to read Shannon's original paper first—the sections below introduce every concept in plain English with small numerical examples before presenting the formal equations.

Browse Claude E. Shannon's landmark 1948 paper [*A Mathematical Theory of Communication*](https://people.math.harvard.edu/~ctm/home/text/others/shannon/entropy/entropy.pdf) (*Bell System Technical Journal*, Vol. 27, pp. 379–423, 623–656), which established entropy, channel capacity, and source coding theory—or read our dedicated deep dive on [Shannon's Information Theory](/ai/foundations/shannon-information-theory/). Use the arrows or `←` / `→` keys to navigate:

{{< pdf-slides src="/pdfs/shannon_1948_communication.pdf" title="A Mathematical Theory of Communication (Claude E. Shannon, 1948)" aspect="17/22" >}}

## Core Concepts: From Intuition to Formal Math

### 1. Autoregressive Factorization & Maximum Likelihood

**In plain English:** Rather than trying to guess an entire 100-word paragraph in one giant leap, the **chain rule of probability** lets an LLM predict **one word at a time from left to right**, updating its odds after every word it sees. At each step, the model produces raw, uncalibrated preference scores (**logits**) for every word in its dictionary, and **softmax** converts those raw scores into clean percentages that are all positive and add up to `100%`. **Temperature** (\( \tau \)) turns up or down the contrast: low temperature makes the top choice dominate (`greedy`), while high temperature spreads odds across creative long-shots. **Maximum Likelihood Estimation (MLE)** simply adjusts the model's weights so the word that *actually* appeared in training gets a higher percentage next time.

**Worked 3-word example:** Suppose the next word could only be `"sun"`, `"rain"`, or `"snow"`, and the model outputs raw scores \( z = (2.0, 1.0, 0.0) \) at temperature \( \tau = 1 \):

1. Exponentiate each score: \( e^{2.0} \approx 7.39 \), \( e^{1.0} \approx 2.72 \), \( e^{0.0} = 1.00 \) (sum \( \approx 11.11 \)).
2. Divide by the sum to get percentages: `"sun"` \( \approx 66.5\% \), `"rain"` \( \approx 24.5\% \), `"snow"` \( \approx 9.0\% \).
3. Measure training penalty (negative log-likelihood): if the true word was `"sun"`, the penalty is small: \( -\ln(0.665) \approx 0.41 \) nats. If the true word was `"snow"`, the model is shocked and pays a steep penalty: \( -\ln(0.090) \approx 2.41 \) nats.

**Formal Mathematics:**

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

**In plain English:** Information theory gives us a precise scoreboard for how good a model's guesses are:

- **Surprisal:** Rare outcomes carry more information than obvious ones (`"snow"` at `9%` is far more surprising than `"sun"` at `66.5%`).
- **Shannon Entropy \( H(P) \):** The *average surprise* baked into the real world—even a perfect oracle cannot guess a fair coin flip ahead of time, so a fair coin has `1 bit` of unavoidable entropy per flip.
- **Cross-Entropy \( H(P, Q) \):** The average surprise *your model* experiences when reality unfolds. It is always at least the true entropy \( H(P) \).
- **KL Divergence \( D_{\mathrm{KL}}(P \,\|\, Q) \):** The *gap* between your model and perfection (`Cross-Entropy − True Entropy`). Making cross-entropy as small as possible automatically drives that wasted gap toward zero.
- **Perplexity:** Turns cross-entropy back into an intuitive headcount: if a model has perplexity `12`, it is on average as uncertain at each word as someone rolling a fair `12`-sided die.

**Worked weighted-coin example:** Imagine a biased coin that lands **Heads `75%`** of the time and **Tails `25%`** of the time (\( P \)), while a naive model assumes **`50%` Heads / `50%` Tails** (\( Q \)):

- **True entropy:** \( H_2(P) = -(0.75 \log_2 0.75 + 0.25 \log_2 0.25) \approx 0.81\text{ bits} \) (the theoretical floor).
- **Naive cross-entropy:** \( H_2(P, Q) = -(0.75 \log_2 0.5 + 0.25 \log_2 0.5) = 1.00\text{ bit} \).
- **Wasted KL divergence:** \( D_{\mathrm{KL}}(P \,\|\, Q) = 1.00 - 0.81 = 0.19\text{ extra bits} \) wasted per flip because the model ignored the coin's bias.
- **Best possible perplexity:** \( 2^{0.81} \approx 1.75 \) effective choices per flip (less uncertain than a fair `2`-sided coin).

**Formal Mathematics:**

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

### Visualizing Entropy, Surprisal & Softmax Temperature

*How to read the first plot:* Moving left to right increases the probability \( p \) assigned to an outcome. **Binary entropy** (blue curve) peaks at `1 bit` when a coin is `50/50` (maximum uncertainty) and drops to `0` when the outcome is certain (`p = 0` or `1`). **Surprisal** (red curve) shoots sharply upward near `p = 0`, heavily penalizing a model whenever it says an event was "impossible" right before it happens:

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

*How to read the second plot:* In decoding, temperature \( \tau \) controls how decisive the model is: low temperature (\( \tau = 0.5 \), red) snaps quickly toward `0%` or `100%` (confident/deterministic), while high temperature (\( \tau = 2.0 \), green dashed) flattens the curve closer to `50%`, giving underdog words a chance:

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

**In plain English:** Suppose you and a friend both own identical copies of the same autocomplete model. To send your friend a 1,000-page book, you do not need to transmit every letter—whenever the model already guesses the next word with `99%` certainty, you only need a tiny fraction of a bit to confirm it (`arithmetic coding`). Better prediction literally means a smaller compressed file!

Even better, the **Minimum Description Length (MDL)** principle explains *why* next-word prediction forces an LLM to become intelligent. Because the model's weights are vastly smaller than the entire internet, it cannot memorize every webpage word-for-word. The only way to shrink its compressed output further is to discover compact underlying rules—grammar, logic, world knowledge, and reasoning shortcuts.

**Formal Mathematics:**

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

*Reading the diagram left-to-right:* an LLM reads tokens sequentially and outputs next-token probabilities; its average cross-entropy loss equals the exact bits per token achieved by arithmetic coding, turning language modeling into Minimum Description Length compression (`model size + compressed data`).

- **Minimum Description Length (MDL):** Rissanen's MDL principle states that the optimal hypothesis minimizes total description length \( L(\theta) + L(\mathcal{D} \mid \theta) \) — the bits required to specify the model parameters plus the bits required to encode the data given the model.
- **Knowledge Compression:** To reduce \( -\log_2 Q_\theta(x_t \mid x_{<t}) \) across trillions of tokens of code, mathematics, and prose, a finite-parameter model cannot merely memorize surface strings; it must compress underlying grammar, world facts, and reasoning algorithms into reusable latent representations.
- **Mutual Information & Alignment:** In post-training (RLHF / DPO), KL penalties \( \beta \, D_{\mathrm{KL}}(\pi_\theta \,\|\, \pi_{\text{ref}}) \) constrain policy updates so the model does not drift too far in distribution space from the pretrained reference model.

## Core Information-Theoretic Quantities Compared

| Quantity | Plain-English Meaning | Formula | Range | Role in LLMs |
| --- | --- | --- | --- | --- |
| **Shannon Entropy** \( H(P) \) | Unavoidable average surprise of the real world | \( -\sum_x P(x) \log P(x) \) | \( [0, \log \lvert \mathcal{V} \rvert] \) | Irreducible uncertainty floor of natural language |
| **Cross-Entropy** \( H(P, Q_\theta) \) | Average surprise felt by our model | \( -\sum_x P(x) \log Q_\theta(x) \) | \( [H(P), \infty) \) | Pretraining objective; bits/token under arithmetic coding |
| **KL Divergence** \( D_{\mathrm{KL}}(P \Vert Q_\theta) \) | Extra wasted bits from imperfect predictions | \( \sum_x P(x) \log \frac{P(x)}{Q_\theta(x)} \) | \( [0, \infty) \) | Excess bits over optimal code; RLHF/DPO regularization |
| **Mutual Information** \( I(X; Y) \) | How much knowing \( X \) reduces surprise about \( Y \) | \( D_{\mathrm{KL}}(P_{X,Y} \,\Vert\, P_X \otimes P_Y) \) | \( [0, \min(H(X), H(Y))] \) | Information shared between context \( x_{<t} \) and next token \( x_t \) |
| **Perplexity** \( \mathrm{PPL} \) | Equivalent number of equally likely choices per step | \( \exp(H(P, Q_\theta)) \) | \( [1, \lvert \mathcal{V} \rvert] \) | Effective vocabulary uncertainty per token |

## References & Provenance

| Type | Source | Link |
| --- | --- | --- |
| Canonical Paper (PDF) | Claude E. Shannon — *A Mathematical Theory of Communication* (*Bell System Technical Journal*, 1948) | [Harvard Math PDF](https://people.math.harvard.edu/~ctm/home/text/others/shannon/entropy/entropy.pdf) / [Internet Archive BSTJ](https://archive.org/details/bstj27-3-379) |
| Compression & LLMs (arXiv) | Grégoire Delétang et al. — *Language Modeling Is Compression* (ICLR 2024, arXiv:2309.10668) | [arXiv PDF](https://arxiv.org/pdf/2309.10668) |
| Wikipedia | Chain rule (probability), Maximum likelihood estimation, Softmax function, Entropy (information theory), Cross-entropy, Kullback–Leibler divergence, Perplexity, Mutual information, Minimum description length, Arithmetic coding | [Chain rule](https://en.wikipedia.org/wiki/Chain_rule_(probability)) / [MLE](https://en.wikipedia.org/wiki/Maximum_likelihood_estimation) / [Softmax](https://en.wikipedia.org/wiki/Softmax_function) / [Entropy](https://en.wikipedia.org/wiki/Entropy_(information_theory)) / [Cross-entropy](https://en.wikipedia.org/wiki/Cross-entropy) / [KL Divergence](https://en.wikipedia.org/wiki/Kullback%E2%80%93Leibler_divergence) / [Perplexity](https://en.wikipedia.org/wiki/Perplexity) / [Mutual information](https://en.wikipedia.org/wiki/Mutual_information) / [MDL](https://en.wikipedia.org/wiki/Minimum_description_length) / [Arithmetic coding](https://en.wikipedia.org/wiki/Arithmetic_coding) |
| Wolfram MathWorld | Formal definitions of Entropy, Cross Entropy, Relative Entropy (KL Divergence), and Maximum Likelihood | [Entropy](https://mathworld.wolfram.com/Entropy.html) / [Cross Entropy](https://mathworld.wolfram.com/CrossEntropy.html) / [Relative Entropy](https://mathworld.wolfram.com/RelativeEntropy.html) / [Maximum Likelihood](https://mathworld.wolfram.com/MaximumLikelihood.html) |
| Wolfram Demonstrations | Interactive explorations of Shannon entropy and random-variable messages | [Entropy of a Message Using Random Variables](https://demonstrations.wolfram.com/EntropyOfAMessageUsingRandomVariables/) / [Cellular Automata Entropy](https://demonstrations.wolfram.com/CellularAutomataEntropy/) |
| Related Site Articles | Scaling law irreducible entropy and autoregressive Transformers | [Scaling Laws](/ai/foundations/scaling-laws-and-statistical-mechanics/) / [Attention Is All You Need](/ai/deep-learning/attention-is-all-you-need/) |
