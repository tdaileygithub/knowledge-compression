---
title: "Hartley's Transmission of Information: Logarithmic Information & Bandwidth–Time Limits"
linkTitle: "(1928) Hartley Transmission of Information"
weight: 1928
date: 2026-12-12
description: "Summary and local PDF of Ralph V. L. Hartley's foundational 1928 paper Transmission of Information (BSTJ Vol. 7, No. 3), introducing the logarithmic measure of information H = n log s and the bandwidth–time transmission limit that paved the way for Shannon."
domains:
  - "AI"
tags:
  - "foundations"
  - "mathematics"
  - "information-theory"
  - "hartley"
  - "communication"
timeline:
  id: "hartley-1928"
  timelines:
    - "foundations"
  date: "1928-07"
  display_date: "Jul 1928"
  era: "Classical Mathematical Foundations"
  milestone: "Hartley's Transmission of Information"
  builds_on: []
---

In July 1928, Bell Telephone Laboratories engineer **Ralph V. L. Hartley** published [*Transmission of Information*](https://archive.org/details/bstj7-3-535) in the *Bell System Technical Journal* (Vol. 7, No. 3, pp. 535–563; [Archive.org PDF](https://dn760109.eu.archive.org/0/items/hartley-transmission-of-information-1928b-eng/Hartley_TransmissionOfInformation_1928b_Eng.pdf), [local PDF](/pdfs/hartley_1928_transmission_of_information.pdf)). Twenty years before Claude Shannon's 1948 landmark, Hartley made the decisive conceptual leap that made a mathematical theory of communication possible: **eliminating psychological meaning** so that information could be measured purely as a physical quantity.

Building on Harry Nyquist's earlier telegraph-speed analyses, Hartley established two foundational ideas that directly underpin modern information theory, digital communications, and machine learning:

1. **The Logarithmic Measure of Information (Hartley Entropy):** When a message consists of \( n \) independent selections from an alphabet of \( s \) equally likely symbols, the total number of possible messages is \( s^n \), and the quantitative amount of information is \( H = n \log s = \log s^n \).
2. **The Bandwidth–Time Transmission Limit (Hartley's Law):** Because physical circuits suffer from transients and intersymbol interference, the maximum amount of information a communication system can transmit is directly proportional to the product of its **frequency bandwidth** \( B \) and the **transmission duration** \( T \): \( H \propto B \cdot T \).

## How to Read the Symbols on This Page

| Symbol | Spoken As | Plain-English Meaning |
| --- | --- | --- |
| \( s \) | "alphabet size s" | Number of distinct symbols available at each selection (e.g., \( s = 2 \) for binary, \( s = 26 \) for English letters) |
| \( n \) | "sequence length n" | Number of sequential symbol selections made to form a message |
| \( s^n \) | "s to the n" | Total number of distinct possible message sequences of length \( n \) |
| \( H \) | "Hartley information H" | Quantitative amount of information, \( H = n \log s \), additive across independent selections |
| \( H_0 \) | "Hartley entropy per symbol" | Information per single symbol, \( H_0 = \log_2 s \) bits (equivalent to Shannon entropy under a uniform distribution) |
| \( B \) | "bandwidth B" | Width of the frequency band \( f_2 - f_1 \) (in Hz) available to the communication channel |
| \( T \) | "transmission time T" | Total duration (in seconds) over which the signal is transmitted |
| \( K \) | "proportionality constant K" | System-dependent constant linking \( B \cdot T \) to transmissible information (depends on distinguishable amplitude levels / noise) |

## Original Paper (PDF)

> **Reading tip:** Hartley writes in the language of 1920s telegraphy, telephony, and early television ("picture transmission"). The sections below translate his physical arguments into modern information-theoretic notation and interactive plots before connecting them directly to [Shannon's 1948 theory](/ai/foundations/shannon-information-theory/).

Use the arrows, click the left/right edges of a page, or focus the viewer and press `←` / `→` to browse Ralph V. L. Hartley's original 1928 paper ([local PDF](/pdfs/hartley_1928_transmission_of_information.pdf), [Internet Archive record](https://archive.org/details/bstj7-3-535)):

{{< pdf-slides src="/pdfs/hartley_1928_transmission_of_information.pdf" title="Transmission of Information (Ralph V. L. Hartley, 1928)" aspect="17/22" >}}

To download the scanned paper locally into `static/pdfs/` from the Internet Archive:

```bash
curl -fL "https://dn760109.eu.archive.org/0/items/hartley-transmission-of-information-1928b-eng/Hartley_TransmissionOfInformation_1928b_Eng.pdf" -o static/pdfs/hartley_1928_transmission_of_information.pdf
```

## 1. Eliminating Psychological Factors: Physical vs. Semantic Information

**In plain English:** Two telegrams of the exact same length—one reading `"BUY 100 SHARES"` and another reading `"XJQ 942 ZZZKLM"`—carry vastly different psychological meaning to a human reader. Yet a telegraph wire, radio link, or fiber-optic cable must reproduce both sequences with equal fidelity. Hartley argued that an engineering measure of information must ignore *what a message means* and instead measure *how many alternative messages were eliminated* when one specific sequence was selected.

```mermaid
flowchart LR
    subgraph PSY["Excluded by Hartley (Psychological)"]
        M["Meaning, Context &<br/>Human Interpretation"]
    end

    subgraph PHY["Measured by Hartley (Physical)"]
        POOL["Pool of s^n Possible<br/>Symbol Sequences"] --> SEL["n Successive Selections<br/>from s Symbols"]
        SEL --> INFO["Physical Information<br/>H = n log s"]
    end

    M -.-|"Deliberately decoupled"| SEL
```

*Reading the diagram:* Every time the sender chooses a symbol from a known set of \( s \) possibilities, the receiver eliminates the other \( s - 1 \) alternatives. Information, in Hartley's physical sense, is a measure of **freedom of choice**—not semantic significance.

## 2. The Logarithmic Measure of Information (Hartley Entropy)

**In plain English:** Suppose you want to compare the capacity of a binary telegraph (\( s = 2 \) states: mark/space) against a decimal dial (\( s = 10 \) digits) or a 26-letter alphabet. If you send twice as many symbols (\( 2n \) instead of \( n \)), a sensible physical measure of information should **double**. However, the number of possible messages grows *exponentially* from \( s^n \) to \( s^{2n} = (s^n)^2 \).

**Formal Mathematics:** Hartley sought a function \( H(n, s) \) that satisfies two natural engineering axioms:

1. **Proportionality to sequence length:** For a fixed alphabet size \( s \), information scales linearly with the number of selections \( n \): \( H = K \cdot n \).
2. **Equivalence across different alphabet sizes:** If one system makes \( n_1 \) selections from \( s_1 \) symbols and another makes \( n_2 \) selections from \( s_2 \) symbols such that both can represent the exact same total number of messages (\( s_1^{n_1} = s_2^{n_2} \)), then both systems must carry the **same amount of information** (\( H_1 = H_2 \)).

Setting \( s_1^{n_1} = s_2^{n_2} \) and taking logarithms gives:

$$
n_1 \log s_1 = n_2 \log s_2
$$

Therefore, the proportionality constant for alphabet size \( s \) must be \( K = \log s \), uniquely yielding **Hartley's measure of information**:

$$
H = n \log s = \log\!\left(s^n\right)
$$

### Units of Information & Base Choice

Changing the base of the logarithm simply multiplies \( H \) by a constant scaling factor, corresponding to different units:

| Logarithm Base | Formula | Unit Name | Example (\( s = 10, \; n = 1 \)) |
| --- | --- | --- | --- |
| Base \( 2 \) | \( H = n \log_2 s \) | **Bit** (or *shannon*) | \( \log_2 10 \approx 3.322 \) bits |
| Base \( e \) | \( H = n \ln s \) | **Nat** (natural unit) | \( \ln 10 \approx 2.303 \) nats |
| Base \( 10 \) | \( H = n \log_{10} s \) | **Hartley** (also *ban* or *dit*) | \( \log_{10} 10 = 1.000 \) hartley |

**Worked numerical example:** One decimal digit (\( s = 10 \)) carries \( 1 \) hartley \( \approx 3.322 \) bits. A 3-digit decimal number (\( n = 3, \; s = 10 \)) has \( 10^3 = 1{,}000 \) possible values and carries \( 3 \log_2 10 \approx 9.966 \) bits—nearly identical to a 10-bit binary string (\( 2^{10} = 1{,}024 \) values, \( H = 10 \) bits).

```function-plot
{
  "title": "Hartley Information per Symbol H₀(s) = log₂(s) vs. Alphabet Size s",
  "xLabel": "Alphabet Size s (number of equally likely symbols)",
  "yLabel": "Information per Symbol H₀ (bits)",
  "xSymbol": "s",
  "xRange": [1, 32],
  "yRange": [0, 5.5],
  "xTicks": [1, 2, 4, 8, 16, 26, 32],
  "yTicks": [0, 1, 2, 3, 4, 5],
  "series": [
    {
      "label": "Hartley Entropy H₀(s) = log₂(s) (bits)",
      "shortLabel": "log₂(s)",
      "expr": "ln(x) / ln(2)",
      "color": "#2563eb",
      "width": 2.5
    },
    {
      "label": "Hartley Units H₁₀(s) = log₁₀(s) (hartleys)",
      "shortLabel": "log₁₀(s)",
      "expr": "ln(x) / ln(10)",
      "color": "#059669",
      "dashed": true,
      "width": 2.2
    }
  ],
  "points": [
    { "x": 2, "y": 1, "label": "Binary (s=2): 1 bit", "color": "#2563eb", "align": "start", "dy": 16 },
    { "x": 10, "y": 3.3219, "label": "Decimal (s=10): 3.32 bits", "color": "#2563eb", "align": "start", "dy": -12 },
    { "x": 26, "y": 4.7004, "label": "English (s=26): 4.70 bits", "color": "#2563eb", "align": "end", "dy": -12 },
    { "x": 10, "y": 1, "label": "Decimal: 1 hartley", "color": "#059669", "align": "start", "dy": 16 }
  ]
}
```

*Reading the curve:* Doubling the alphabet size \( s \) always adds exactly **1 bit** per symbol, regardless of whether you move from \( s = 2 \to 4 \) or \( s = 16 \to 32 \).

## 3. Primary vs. Secondary Symbols & Intersymbol Constraints

Hartley carefully distinguished between **primary symbols** (the physical signaling elements sent on the wire, such as dots, dashes, or 5-bit Baudot pulses) and **secondary symbols** (human letters or words built from groups of primary symbols).

He also recognized a crucial limitation of \( H = n \log s \) when applied to natural language:

- In English prose, after the letter `q`, the next letter is almost certainly `u`—the sender does *not* truly have 26 equally free choices at every step.
- Because grammatical and statistical constraints rule out vast numbers of letter combinations, the number of *valid* \( n \)-letter messages is far smaller than \( 26^n \).
- Hartley noted that one could in principle count only the allowable sequences \( M(n) \le s^n \) and compute \( H = \log M(n) \), while deliberately leaving the full probabilistic treatment of non-uniform symbol frequencies and sequential dependencies for future work—the exact gap Claude Shannon closed twenty years later.

## 4. Continuous Signals, Transients & Hartley's Bandwidth–Time Law

How does a discrete symbol-counting formula apply to **continuous waveforms** like speech over a telephone line or brightness levels in a television scan?

**In plain English:** Hartley bridged discrete and continuous communication with a two-step physical approximation:

1. **Time Discretization:** Approximate a continuous waveform over duration \( T \) by a finite sequence of discrete time steps \( \Delta t \), holding the amplitude constant during each step.
2. **Amplitude Discretization:** Even though a continuous voltage can theoretically take infinitely many values, real receivers have finite sensitivity and background interference, so only a finite number \( s \) of distinct amplitude steps can be reliably told apart.

### Why Bandwidth Limits Speed

Every physical circuit has inertia (inductance, capacitance, and filtering): when you switch a voltage abruptly, the circuit responds with a decaying **transient** rather than an instant step. If you send symbols too rapidly, the transient tail of one symbol smears into the next (**intersymbol interference**), shrinking the number of distinguishable steps.

Analyzing both direct-current telegraph pulses and carrier-modulated (radio/telephone) signals via Fourier decomposition, Hartley proved that the maximum rate at which independent amplitude steps can be resolved is proportional to the channel's **frequency bandwidth** \( B = f_2 - f_1 \). Over a transmission interval \( T \), the total transmissible information obeys **Hartley's Law**:

$$
H = K \cdot B \cdot T
$$

where \( K \) depends on the number of distinguishable amplitude levels permitted by the system's noise and precision.

```function-plot
{
  "title": "Hartley's Bandwidth–Time Trade-Off (Constant Information H = K · B · T)",
  "xLabel": "Transmission Time T (seconds)",
  "yLabel": "Required Bandwidth B (kHz)",
  "xSymbol": "T",
  "xRange": [0.2, 10],
  "yRange": [0, 20],
  "xTicks": [1, 2, 4, 6, 8, 10],
  "yTicks": [0, 4, 8, 12, 16, 20],
  "series": [
    {
      "label": "High Information Load (B · T = 16)",
      "shortLabel": "B·T = 16",
      "expr": "16 / x",
      "color": "#dc2626",
      "width": 2.5
    },
    {
      "label": "Moderate Information Load (B · T = 8)",
      "shortLabel": "B·T = 8",
      "expr": "8 / x",
      "color": "#2563eb",
      "width": 2.3
    },
    {
      "label": "Low Information Load (B · T = 4)",
      "shortLabel": "B·T = 4",
      "expr": "4 / x",
      "color": "#059669",
      "dashed": true,
      "width": 2.0
    }
  ],
  "points": [
    { "x": 1, "y": 16, "label": "Fast & wide (T=1, B=16)", "color": "#dc2626", "align": "start", "dy": -10 },
    { "x": 4, "y": 4, "label": "4× slower, 4× narrower (T=4, B=4)", "color": "#dc2626", "align": "start", "dy": -12 },
    { "x": 8, "y": 2, "label": "Slow & narrow (T=8, B=2)", "color": "#dc2626", "align": "end", "dy": -12 }
  ]
}
```

*Reading the curves:* To transmit a fixed quantity of information \( H \) (for example, a high-resolution image or a voice call), bandwidth and time are **inversely interchangeable**: halving the available frequency band \( B \) forces you to double the transmission time \( T \). This explains why live television required vastly wider frequency bands than audio telephony, which in turn required wider bands than slow telegraphy.

## 5. From Hartley (1928) to Shannon (1948) & Modern AI

Hartley's 1928 paper laid the exact mathematical scaffolding that Claude Shannon elevated into modern information theory in 1948:

| Concept | Hartley (1928) | Shannon (1948) Generalization | Modern AI / LLM Connection |
| --- | --- | --- | --- |
| **Information Measure** | \( H_0 = \log_2 s \) (equiprobable symbols; Rényi entropy of order \( \alpha = 0 \)) | \( H(X) = -\sum_{i=1}^{s} p_i \log_2 p_i \) (equals \( \log_2 s \) when \( p_i = 1/s \)) | Uniform vocabulary baseline: an untrained LLM with vocabulary \( \lvert V \rvert = 128{,}000 \) starts at \( H_0 = \log_2(128{,}000) \approx 17.0 \) bits/token |
| **Sequence Constraints** | Noted qualitatively that language rules restrict valid sequences to \( M(n) \le s^n \) | Formalized via Markov sources, entropy rate \( \lim_{n \to \infty} \frac{1}{n} H(X_1, \dots, X_n) \), and source coding | Autoregressive LLMs learn conditional distributions \( P(x_t \mid x_{<t}) \), compressing English from \( \approx 17 \) bits/token down to \( \approx 1\text{–}2 \) bits/token |
| **Continuous Channel Limit** | \( H = K \cdot B \cdot T \) (bandwidth–time proportionality with empirical constant \( K \)) | **Shannon–Hartley Theorem:** \( C = B \log_2\!\left(1 + \frac{S}{N}\right) \) (exact capacity under AWGN) | Quantization & precision limits in neural activations, diffusion SNR schedules, and analog compute |
| **Separation of Meaning** | Decoupled engineering transmission from psychological interpretation | Formalized source–channel separation and bit-level universality | Tokenizers and cross-entropy objectives optimize statistical compressibility directly, without hand-coded semantic rules |

Continue to [Shannon's Information Theory (1948)](/ai/foundations/shannon-information-theory/) to see how Shannon generalized Hartley's logarithmic measure to arbitrary probability distributions, proved the source and noisy-channel coding theorems, and turned Hartley's \( B \cdot T \) relation into the exact Shannon–Hartley capacity formula.

## References & Provenance

| Type | Source | Link |
| --- | --- | --- |
| Primary Paper (Archive Record) | Ralph V. L. Hartley — *Transmission of Information*, *Bell System Technical Journal*, Vol. 7, No. 3, July 1928, pp. 535–563 | [Internet Archive (`bstj7-3-535`)](https://archive.org/details/bstj7-3-535) |
| Primary Paper (PDF) | Ralph V. L. Hartley — *Transmission of Information* (1928 English scan) | [Archive.org PDF](https://dn760109.eu.archive.org/0/items/hartley-transmission-of-information-1928b-eng/Hartley_TransmissionOfInformation_1928b_Eng.pdf) / [Local PDF](/pdfs/hartley_1928_transmission_of_information.pdf) |
| Direct Precursor | Harry Nyquist — *Certain Factors Affecting Telegraph Speed*, *Bell System Technical Journal*, Vol. 3, No. 2, April 1924, pp. 324–346 | [DOI: 10.1002/j.1538-7305.1924.tb01361.x](https://doi.org/10.1002/j.1538-7305.1924.tb01361.x) |
| Direct Successor | Claude E. Shannon — *A Mathematical Theory of Communication*, *Bell System Technical Journal*, Vol. 27, 1948 | [Shannon's Information Theory (Deep Dive)](/ai/foundations/shannon-information-theory/) |
| Concept Reference | Wikipedia — *Hartley function* & *Hartley's law* | [Hartley function](https://en.wikipedia.org/wiki/Hartley_function) |
