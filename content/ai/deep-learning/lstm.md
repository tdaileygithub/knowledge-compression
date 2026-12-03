---
title: "Long Short-Term Memory (LSTM): Constant Error Flow and Gated Memory Cells"
linkTitle: "(1997) LSTM"
weight: 1997
date: 2026-11-30
description: "Summary of Hochreiter and Schmidhuber's landmark 1997 paper introducing Long Short-Term Memory (LSTM), the Constant Error Carousel, and multiplicative gating to solve vanishing gradients in recurrent neural networks."
domains:
  - "AI"
tags:
  - "foundations"
  - "deep-learning"
  - "architectures"
  - "rnn"
  - "lstm"
timeline:
  id: "lstm-1997"
  timelines:
    - "deep-learning"
  date: "1997-11"
  display_date: "Nov 1997"
  era: "Foundations"
  milestone: "LSTM (Long Short-Term Memory)"
  builds_on:
    - "backprop-1986"
---

Sepp Hochreiter and Jürgen Schmidhuber published [*Long Short-Term Memory*](https://doi.org/10.1162/neco.1997.9.8.1735) (*Neural Computation*, Vol. 9, No. 8, November 15, 1997, pp. 1735–1780; [local PDF](/pdfs/lstm97.pdf), [CMU course PDF mirror](https://deeplearning.cs.cmu.edu/S23/document/readings/LSTM.pdf)).

Building on Hochreiter's 1991 analysis of decaying error backflow in recurrent neural networks (RNNs), the paper introduced a novel recurrent architecture—**LSTM**—centered on a linear self-recurrent **Constant Error Carousel (CEC)** protected by **multiplicative input and output gates**. By preserving constant error flow inside dedicated memory cells while keeping weight updates local in space and time (\(O(W)\) per step), LSTM bridged minimal time lags exceeding **1,000 discrete steps** on noisy, continuous, and symbolic sequence benchmarks where standard BPTT and RTRL failed beyond ~10 steps.

## Original Paper (PDF)

Use the arrows, click the left/right edges of a page, or focus the viewer and press `←` / `→` to read Hochreiter and Schmidhuber's [original 1997 *Neural Computation* paper](/pdfs/lstm97.pdf) ([CMU mirror](https://deeplearning.cs.cmu.edu/S23/document/readings/LSTM.pdf)):

{{< pdf-slides src="/pdfs/lstm97.pdf" title="Long Short-Term Memory (Hochreiter & Schmidhuber, 1997)" aspect="17/22" >}}

## Why Standard RNNs Fail on Long Dependencies

In a conventional recurrent neural network trained with Backpropagation Through Time (BPTT) or Real-Time Recurrent Learning (RTRL), error signals flowing backward from unit \(v\) at time \(t\) to unit \(u\) at time \(t - q\) are multiplied at every step by recurrent weights and activation derivatives:

$$
\frac{\partial \vartheta_u(t - q)}{\partial \vartheta_v(t)} = \sum_{l_1=1}^{n} \cdots \sum_{l_{q-1}=1}^{n} \prod_{m=1}^{q} f'_{l_m}\!\left(\text{net}_{l_m}(t - m)\right) w_{l_m l_{m-1}}
$$

This repeated product produces two opposing failure modes as lag \(q\) grows:

- **Vanishing gradients:** If the effective step factor \(\left|f'(\text{net}) \cdot w\right| < 1\), backpropagated error decays **exponentially** in \(q\). For a standard logistic sigmoid \(\sigma(x) = (1 + e^{-x})^{-1}\), the maximum derivative is \(\sigma'(0) = 0.25\), so unless weights are large, gradients vanish within `5`–`10` steps.
- **Exploding gradients:** If \(\left|f'(\text{net}) \cdot w\right| > 1\), gradients grow exponentially and cause oscillating or diverging weights.
- **Weight conflicts:** Even if a self-recurrent unit is tuned to store information across many steps, a single fixed weight faces conflicting demands—needing to be large enough to write or read relevant signals while staying small enough to ignore irrelevant noise at intervening steps.

| Property | Standard RNN (BPTT / RTRL) | 1997 LSTM |
| --- | --- | --- |
| **State recurrence** | Nonlinear squashing applied every step | Linear self-loop (CEC) with fixed weight `1.0` |
| **Gradient flow over lag \(q\)** | Exponential decay or explosion | Constant (`1.0`) error flow inside memory cell |
| **Noise protection** | None (single shared recurrent pathway) | Learned multiplicative input and output gates |
| **Bridgeable minimal time lag** | Typically `< 10`–`50` steps | `1,000+` steps (even with dense noise) |
| **Update complexity per step** | \(O(W)\) (truncated BPTT) to \(O(W \cdot n)\) (RTRL) | \(O(W)\) — local in both space and time |

## The 1997 LSTM Memory Cell Architecture

To enforce constant error flow without sacrificing selective reading and writing, Hochreiter and Schmidhuber replaced standard recurrent hidden units with **memory cell blocks**. Each cell \(c_j\) pairs an internal linear self-loop (the **Constant Error Carousel**) with two learned multiplicative gates. Hover, click, or use `←` / `→` to inspect every gate and equation, or toggle **All Blocks**:

```model-diagram
{
  "title": "1997 LSTM Memory Cell Architecture",
  "subtitle": "Linear Constant Error Carousel (self-weight 1.0) protected by multiplicative input & output gates",
  "cols": 5,
  "rows": 3,
  "padTop": 44,
  "padBottom": 24,
  "rowStep": 88,
  "boxHeight": 52,
  "crossEdgeLabel": "Fixed 1.0 self-loop (CEC)",
  "defaultNode": 4,
  "groups": [
    { "id": "cell", "label": "Memory Cell Block c_j (shared input & output gates across S cells)", "colStart": 1, "colEnd": 4, "rowStart": 0, "rowEnd": 2 }
  ],
  "nodes": [
    {
      "id": "x",
      "name": "Inputs & Recurrent",
      "kind": "input",
      "kindLabel": "Input",
      "sublabel": "[x(t), y(t-1)]",
      "role": "External inputs and previous step outputs entering at time t",
      "col": 0,
      "row": 1,
      "w": 146,
      "metrics": [
        ["Signals", "External input x(t) + previous hidden/cell outputs"],
        ["Targets", "Drives net_c, net_in, and net_out in parallel"],
        ["Update Rule", "Truncated BPTT/RTRL outside cell boundaries"],
        ["Complexity", "O(W) operations per time step"]
      ]
    },
    {
      "id": "g",
      "name": "Input Squashing g",
      "kind": "ffn",
      "kindLabel": "Transform",
      "sublabel": "g(net_c) ∈ [-2, 2]",
      "role": "Centered logistic sigmoid candidate value for cell state",
      "col": 1,
      "row": 0,
      "w": 152,
      "metrics": [
        ["1997 Equation", "g(x) = 4σ(x) - 2 ∈ (-2, 2)"],
        ["Role", "Transforms weighted inputs into candidate memory content"],
        ["Error Flow", "Error exiting g is truncated at cell boundary"],
        ["Modern Equivalent", "tanh candidate activation in modern LSTM"]
      ]
    },
    {
      "id": "gin",
      "name": "Input Gate (y^in)",
      "kind": "gate",
      "kindLabel": "Gate",
      "sublabel": "σ(net_in) ∈ (0, 1)",
      "role": "Learns when to open and write inputs into cell state",
      "col": 1,
      "row": 1,
      "w": 152,
      "metrics": [
        ["1997 Equation", "y^in_j(t) = σ(net_in_j(t))"],
        ["Protection", "Shields memory from input weight conflicts & noise"],
        ["Bias Init", "Negative bias (-1 to -3) keeps gate closed early"],
        ["Sharing", "Shared across all S cells in a Memory Cell Block"]
      ]
    },
    {
      "id": "gout",
      "name": "Output Gate (y^out)",
      "kind": "gate",
      "kindLabel": "Gate",
      "sublabel": "σ(net_out) ∈ (0, 1)",
      "role": "Learns when to expose internal state to downstream units",
      "col": 1,
      "row": 2,
      "w": 152,
      "metrics": [
        ["1997 Equation", "y^out_j(t) = σ(net_out_j(t))"],
        ["Protection", "Shields downstream layers from output weight conflicts"],
        ["Error Flow", "Modulates error entering cell from downstream network"],
        ["Sharing", "Shared across all S cells in a Memory Cell Block"]
      ]
    },
    {
      "id": "cec",
      "name": "CEC Cell State s_c(t)",
      "kind": "state",
      "kindLabel": "CEC Core",
      "sublabel": "s_c(t-1)·1.0 + y^in·g",
      "role": "Linear self-loop preserving constant error flow (Jacobian = 1)",
      "col": 2,
      "row": 0.5,
      "w": 158,
      "metrics": [
        ["1997 Equation", "s_c(t) = s_c(t-1) + y^in(t) · g(net_c(t))"],
        ["Self-Weight", "Fixed 1.0 (linear identity activation f'(x) = 1)"],
        ["Gradient Flow", "∂s_c(t)/∂s_c(t-1) = 1 (zero decay over 1,000+ steps)"],
        ["1997 Caveat", "No forget gate yet (added later by Gers et al., 2000)"]
      ]
    },
    {
      "id": "h",
      "name": "Output Squashing h",
      "kind": "ffn",
      "kindLabel": "Transform",
      "sublabel": "h(s_c) ∈ [-1, 1]",
      "role": "Squashes unbounded cell state before output gating",
      "col": 3,
      "row": 1,
      "w": 152,
      "metrics": [
        ["1997 Equation", "h(x) = 2σ(x) - 1 ∈ (-1, 1)"],
        ["Role", "Bounds read amplitude without touching linear CEC loop"],
        ["Modern Equivalent", "tanh(c_t) in modern LSTM"],
        ["Connection", "Reads directly from s_c(t) into output multiplier"]
      ]
    },
    {
      "id": "y",
      "name": "Cell Output y^c(t)",
      "kind": "output",
      "kindLabel": "Output",
      "sublabel": "y^out(t) · h(s_c(t))",
      "role": "Gated cell output emitted to downstream network and next step",
      "col": 4,
      "row": 1.5,
      "w": 150,
      "metrics": [
        ["1997 Equation", "y^c_j(t) = y^out_j(t) · h(s_c_j(t))"],
        ["Multiplication", "Product of Output Gate y^out and squashed state h(s_c)"],
        ["Bridgeable Lag", "Solved 1,000+ step noisy sequence tasks"],
        ["Cell Block", "S cells share gates to emit S-dimensional vectors"]
      ]
    }
  ],
  "edges": [
    { "from": "x", "to": "g", "type": "solid", "label": "net_c" },
    { "from": "x", "to": "gin", "type": "solid", "label": "net_in" },
    { "from": "x", "to": "gout", "type": "solid", "label": "net_out" },
    { "from": "g", "to": "cec", "type": "solid", "label": "× y^in" },
    { "from": "gin", "to": "cec", "type": "solid", "label": "gate write" },
    { "from": "cec", "to": "cec", "type": "self", "curve": -34, "label": "× 1.0 (CEC)" },
    { "from": "cec", "to": "h", "type": "solid" },
    { "from": "h", "to": "y", "type": "solid", "label": "× y^out" },
    { "from": "gout", "to": "y", "type": "solid", "label": "gate read" }
  ]
}
```

### Forward Pass Equations (Original 1997 Formulation)

At discrete time step \(t\), the input gate, output gate, and cell input compute weighted sums over external inputs and recurrent activations from the previous step:

$$
y^{\text{in}_j}(t) = f_{\text{in}_j}\!\left(\text{net}_{\text{in}_j}(t)\right), \qquad y^{\text{out}_j}(t) = f_{\text{out}_j}\!\left(\text{net}_{\text{out}_j}(t)\right)
$$

The internal cell state \(s_{c_j}(t)\) accumulates the gated, squashed input onto the previous state via the fixed `1.0` self-connection (initialized at \(s_{c_j}(0) = 0\)):

$$
s_{c_j}(t) = s_{c_j}(t - 1) + y^{\text{in}_j}(t)\, g\!\left(\text{net}_{c_j}(t)\right)
$$

Finally, the cell output \(y^{c_j}(t)\) squashes the internal state through \(h\) and modulates it with the output gate:

$$
y^{c_j}(t) = y^{\text{out}_j}(t)\, h\!\left(s_{c_j}(t)\right)
$$

In the 1997 paper, the gate activations \(f_{\text{in}_j}\) and \(f_{\text{out}_j}\) are standard logistic sigmoids \(\sigma(x) \in (0, 1)\), while \(g(x) = 4\sigma(x) - 2 \in (-2, 2)\) and \(h(x) = 2\sigma(x) - 1 \in (-1, 1)\) are centered logistic sigmoids.

### Activation Functions and the Sigmoid Derivative Ceiling

The plot below compares the 1997 LSTM squashing functions against the logistic sigmoid derivative \(\sigma'(x) = \sigma(x)(1 - \sigma(x))\), whose peak value of `0.25` at \(x = 0\) explains why un-gated sigmoid RNNs suffer rapid gradient decay:

```function-plot
{
  "title": "1997 LSTM Squashing Functions vs. Sigmoid Derivative Ceiling",
  "xLabel": "Net input (x)",
  "yLabel": "Output value",
  "xSymbol": "x",
  "xRange": [-6, 6],
  "yRange": [-2.2, 2.2],
  "xTicks": [-6, -4, -2, 0, 2, 4, 6],
  "yTicks": [-2, -1.5, -1, -0.5, 0, 0.5, 1, 1.5, 2],
  "series": [
    {
      "label": "Cell input squashing g(x) = 4σ(x) - 2",
      "shortLabel": "g(x)",
      "expr": "4 * sigmoid(x) - 2",
      "color": "#2563eb",
      "width": 2.5
    },
    {
      "label": "Cell output squashing h(x) = 2σ(x) - 1",
      "shortLabel": "h(x)",
      "expr": "2 * sigmoid(x) - 1",
      "color": "#059669",
      "width": 2.5
    },
    {
      "label": "Gate activation σ(x)",
      "shortLabel": "σ(x)",
      "expr": "sigmoid(x)",
      "color": "#d97706",
      "dashed": true,
      "width": 2
    },
    {
      "label": "Sigmoid derivative σ'(x) = σ(x)(1 - σ(x))",
      "shortLabel": "σ'(x)",
      "expr": "sigmoid(x) * (1 - sigmoid(x))",
      "color": "#dc2626",
      "dashed": true,
      "width": 2
    }
  ],
  "hLines": [
    { "y": 0.25, "label": "max σ'(0) = 0.25", "color": "#dc2626" }
  ],
  "points": [
    { "x": 0, "y": 0.25, "label": "(0, 0.25) vanishing bottleneck", "color": "#dc2626", "align": "start", "dy": -10 }
  ]
}
```

## Truncated Gradient Learning Algorithm

To combine constant error backflow with efficient online training, Hochreiter and Schmidhuber formulated a hybrid of **RTRL** (for memory cell states) and **truncated BPTT** (everywhere else). Because the CEC self-connection weight is `1.0` and \(f'_{c_j} = 1\), the cell state preserves an exact unit Jacobian across time:

$$
\frac{\partial s_{c_j}(t)}{\partial s_{c_j}(t - 1)} = 1
$$

This enables four key training properties:

- **Exact error propagation inside the CEC:** Local error \(\vartheta_{s_{c_j}}(t)\) flows backward through the cell state indefinitely without exponential decay or explosion.
- **Truncation at gate and cell boundaries:** Once an error signal exits a memory cell through an input gate, output gate, or cell input \(g\), it is **truncated**—it updates the incoming weights at that step but does not propagate further backward through arbitrary recurrent paths outside the CEC.
- **Space- and time-local updates:** Each cell maintains simple forward-propagated partial derivatives with respect to its input weights and input-gate weights (updated incrementally at each step). As a result, LSTM requires only **\(O(W)\) operations per time step**—independent of sequence length—while still solving long-lag credit assignment.
- **Negative input-gate bias initialization:** Initializing input gate biases to negative values (e.g., `-1`, `-2`, or `-3`) keeps gates mostly closed early in training, preventing untrained cells from saturating with noise before learning which signals matter.

## Key Benchmark Experiments (1997)

Hochreiter and Schmidhuber evaluated LSTM across six progressively harder synthetic sequence benchmarks against BPTT, RTRL, Recurrent Cascade-Correlation, Elman networks, and Neural Sequence Chunking:

| Experiment | Task Description | Tested Lag / Complexity | Outcome |
| --- | --- | --- | --- |
| **1. Embedded Reber Grammar** | Predict valid next symbols in a finite-state grammar nested inside a long-range outer symbol dependency | Medium-to-long symbolic dependencies | LSTM achieved **100% success** across trials with far fewer weight updates than RTRL and Recurrent Cascade-Correlation. |
| **2. Noise-Free & Noisy Long Lags (2a–2c)** | Recall an initial class symbol after \(p\) steps of fixed or random distractor symbols | Minimal lags up to **1,000+ steps** | LSTM solved every tested lag (including `1,000` steps) with **0% test error**; BPTT and RTRL failed beyond `10`–`50` steps. |
| **3. Noisy Sequences Without Local Regularities** | Store a real-valued input signal across long intervals filled with high-variance, unpredictable noise | Lags up to `100`+ steps with dense noise | LSTM learned clean real-valued storage and retrieval despite zero local sequence structure. |
| **4. Adding Problem** | Output the sum of two marked real numbers in `[-1, 1]` placed at random positions in a long sequence | Sequence lengths \(T = 100\) to \(T = 1{,}000\) | LSTM reached **100% success** across all tested lengths (even at \(T = 1{,}000\)), proving precise analog accumulation. |
| **5. Multiplication Problem** | Output the product of two marked real numbers in `[0, 1]` separated by long distractor intervals | Sequence lengths \(T = 100\) | LSTM learned accurate continuous multiplication across long lags where prior RNNs failed. |
| **6. Temporal Order (6a & 6b)** | Classify sequences based on the relative order of `2` or `3` widely separated relevant symbols (`X`/`Y`) | Sequence lengths `100`–`110` steps | LSTM solved both 2-symbol (`4`-class) and 3-symbol (`8`-class) temporal order tasks reliably (`100%` test accuracy). |

## Evolution Beyond the 1997 Paper

A notable historical detail is that **the original 1997 LSTM did not include a forget gate**. Because the CEC self-weight was fixed at `1.0`, internal cell states \(s_{c_j}(t)\) could grow unboundedly on continual, non-episodic streams unless externally reset between sequences. Subsequent work addressed this and shaped the modern LSTM formulation:

- **Forget Gate (Gers, Schmidhuber, & Cummins, 1999/2000):** Replaced the fixed `1.0` recurrence with a learned forget gate \(f_t = \sigma(\mathbf{W}_f [\mathbf{h}_{t-1}, \mathbf{x}_t] + \mathbf{b}_f)\), yielding the familiar modern cell update \(\mathbf{c}_t = \mathbf{f}_t \odot \mathbf{c}_{t-1} + \mathbf{i}_t \odot \tilde{\mathbf{c}}_t\) so cells can dynamically clear stale state on continuous streams.
- **Peephole Connections (Gers & Schmidhuber, 2000):** Allowed the input, forget, and output gates to inspect the cell state \(\mathbf{c}_{t-1}\) directly, improving precise timing and rhythmic interval learning.
- **Bidirectional & Deep Stacked LSTMs (Graves & Schmidhuber, 2005; Sutskever et al., 2014):** Combined forward and backward passes and multi-layer stacks, achieving breakthroughs in speech recognition, handwriting recognition (with CTC), and neural machine translation.
- **Gated Recurrent Units (Cho et al., 2014):** Simplified LSTM gating into reset and update gates without a separate cell state vector.

## Lasting Impact

- **Unlocking deep sequence modeling:** For nearly two decades, LSTM (with forget gates) was the default backbone for speech recognition, machine translation, language modeling, time-series forecasting, and robotics—powering production systems at scale across industry.
- **Additive highway for gradients:** The Constant Error Carousel's core insight—preserving an **additive, near-identity gradient path** across depth or time—directly anticipated **Highway Networks** (Srivastava et al., 2015) and **Residual Connections** (ResNet, 2015).
- **Bridge to Attention and Transformers:** Pairing LSTM encoder-decoders with learned soft alignment in **Seq2Seq + Attention** (2014) exposed the remaining sequential bottleneck of recurrence, setting the stage directly for [Attention Is All You Need](/ai/deep-learning/attention-is-all-you-need/) (2017).

## References & Provenance

| Type | Source | Link |
| --- | --- | --- |
| Canonical Paper (MIT Press) | Sepp Hochreiter & Jürgen Schmidhuber — *Long Short-Term Memory*, *Neural Computation*, Vol. 9, No. 8, pp. 1735–1780 (Nov. 1997) | [DOI: 10.1162/neco.1997.9.8.1735](https://doi.org/10.1162/neco.1997.9.8.1735) |
| Local Viewer Copy | Local copy of *Long Short-Term Memory* (`lstm97.pdf`) for in-page PDF.js viewing | [Local PDF](/pdfs/lstm97.pdf) |
| Paper PDF Mirror (CMU) | Carnegie Mellon University Deep Learning (S23) course reading copy of *LSTM.pdf* | [deeplearning.cs.cmu.edu PDF](https://deeplearning.cs.cmu.edu/S23/document/readings/LSTM.pdf) |
| Follow-up (Forget Gate) | Felix A. Gers, Jürgen Schmidhuber, & Fred Cummins — *Learning to Forget: Continual Prediction with LSTM*, *Neural Computation* 12(10), pp. 2451–2471 (2000) | [DOI: 10.1162/089976600300015015](https://doi.org/10.1162/089976600300015015) |
| Related Page | Chronological lineage of neural network breakthroughs | [Deep Learning Timeline](/ai/deep-learning/timeline/) |
| Related Page | LeCun, Bottou, Bengio, Haffner (1998) — *LeNet-5 and Gradient-Based Learning* | [Gradient Descent + MNIST](/ai/deep-learning/gradient-descent-mnist/) |
| Related Page | Vaswani et al. (2017) — *Attention Is All You Need* | [Attention Is All You Need](/ai/deep-learning/attention-is-all-you-need/) |
