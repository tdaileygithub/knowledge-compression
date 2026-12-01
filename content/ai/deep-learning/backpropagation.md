---
title: "Learning Representations by Back-Propagating Errors"
linkTitle: "(1986) Backpropagation"
weight: 1986
date: 2026-12-01
description: "Summary of Rumelhart, Hinton, and Williams' landmark 1986 Nature paper popularizing backpropagation for learning internal representations in multi-layer neural networks via reverse-mode gradient descent."
domains:
  - "AI"
tags:
  - "foundations"
  - "deep-learning"
  - "backpropagation"
  - "gradient-descent"
  - "representation-learning"
timeline:
  id: "backprop-1986"
  timelines:
    - "deep-learning"
  date: "1986-10"
  display_date: "Oct 1986"
  era: "Foundations"
  milestone: "Backpropagation"
  builds_on:
    - "perceptron-1958"
---

David E. Rumelhart, Geoffrey E. Hinton, and Ronald J. Williams published [*Learning representations by back-propagating errors*](https://doi.org/10.1038/323533a0) (*Nature*, Vol. 323, October 9, 1986, pp. 533–536; [local PDF](/pdfs/rumelhart86.pdf), [University of Toronto CSC321 PDF mirror](https://www.cs.utoronto.ca/~bonner/courses/2016s/csc321/readings/Learning%20representations%20by%20back-propagating%20errors.pdf)).

In four concise pages, the authors demonstrated a general, differentiable learning procedure—**backpropagation**—that repeatedly adjusts connection weights in multi-layer neural networks to minimize the discrepancy between actual and desired output vectors. Crucially, by propagating error derivatives backward from outputs to **hidden units**, the algorithm enables networks to discover their own **internal feature representations** of a task domain—resolving the structural limitation of single-layer perceptrons and establishing the optimization engine behind modern deep learning.

## Original Paper (PDF)

Use the arrows, click the left/right edges of a page, or focus the viewer and press `←` / `→` to read Rumelhart, Hinton, and Williams' [original 1986 *Nature* paper](/pdfs/rumelhart86.pdf) ([UofT CSC321 mirror](https://www.cs.utoronto.ca/~bonner/courses/2016s/csc321/readings/Learning%20representations%20by%20back-propagating%20errors.pdf)):

{{< pdf-slides src="/pdfs/rumelhart86.pdf" title="Learning representations by back-propagating errors (Rumelhart, Hinton, & Williams, 1986)" aspect="17/22" >}}

## Why Backpropagation? The Credit-Assignment Problem

Following Rosenblatt's [perceptron](/ai/deep-learning/the-perceptron/) (1958) and Minsky and Papert's *Perceptrons* (1969), neural network research stalled on a central obstacle: **multi-layer networks with hidden units** could theoretically represent arbitrary non-linear functions (such as XOR, parity, or mirror symmetry), but no practical algorithm existed to assign credit or blame to hidden-layer weights that had no explicit target outputs.

- **Single-layer perceptrons:** Directly adjust input-to-output weights using output errors, but their hard step threshold has zero derivative almost everywhere and can only separate **linearly separable** classes.
- **Multi-layer networks with backpropagation:** Replace hard thresholds with smooth, differentiable nonlinearities (logistic sigmoids) and apply the **chain rule** recursively from output units back through intermediate layers, turning hidden units into learned, task-specific feature detectors.

| Property | Single-Layer Perceptron (1958) | Multi-Layer Backpropagation Network (1986) |
| --- | --- | --- |
| **Hidden representations** | None (fixed random projections) | Learned end-to-end by hidden layers |
| **Activation function** | Non-differentiable hard threshold (`sign`) | Smooth, differentiable logistic sigmoid |
| **Expressivity** | Linearly separable functions only | Non-linear mappings (symmetry, relational structure) |
| **Credit assignment** | Output layer only | Recursive reverse-mode chain rule across all layers |
| **Optimization geometry** | Convex (finite convergence if separable) | Non-convex (gradient descent with momentum) |

## The Backpropagation Algorithm

In a layered feedforward network, activations flow forward from the input layer through one or more hidden layers to the output layer, while error derivatives flow backward along the exact same weights:

```mermaid
flowchart LR
    X["Input Layer<br/>y_i"] -->|"forward: w_ji"| H["Hidden Layer(s)<br/>x_j = sum(y_i * w_ji)<br/>y_j = sigmoid(x_j)"]
    H -->|"forward: w_kj"| O["Output Layer<br/>y_k vs. target d_k"]
    O -.->|"backward: dE/dx_k * w_kj"| H
    H -.->|"backward: dE/dx_j * y_i<br/>updates w_ji"| X
```

### Forward Pass

Each unit \(j\) computes its total net input \(x_j\) as a weighted linear combination of the outputs \(y_i\) from units connected into it (with unit biases implemented via an extra input fixed at `1`):

$$
x_j = \sum_i y_i w_{ji}
$$

Unit \(j\) then transforms its total input through a smooth, non-linear **logistic sigmoid** activation function:

$$
y_j = \frac{1}{1 + e^{-x_j}}
$$

### Objective Function

Across all training input-output cases \(c\) and output units \(j\), network performance is measured by the total squared discrepancy between actual outputs \(y_{j,c}\) and desired targets \(d_{j,c}\):

$$
E = \frac{1}{2} \sum_c \sum_j \left(y_{j,c} - d_{j,c}\right)^2
$$

### Backward Pass (Reverse-Mode Chain Rule)

To minimize \(E\) by gradient descent, the algorithm computes \(\partial E / \partial w_{ji}\) for every weight in two phases. For a single training case (dropping index \(c\)):

**1. Output-layer error derivative.** Differentiating \(E\) directly with respect to each output unit's state \(y_j\):

$$
\frac{\partial E}{\partial y_j} = y_j - d_j
$$

**2. Local pre-activation gradient.** Applying the chain rule through the logistic sigmoid, whose derivative satisfies \(\frac{dy_j}{dx_j} = y_j(1 - y_j)\):

$$
\frac{\partial E}{\partial x_j} = \frac{\partial E}{\partial y_j} \cdot \frac{dy_j}{dx_j} = \frac{\partial E}{\partial y_j}\, y_j (1 - y_j)
$$

**3. Weight gradient.** Since \(x_j = \sum_i y_i w_{ji}\), the partial derivative with respect to each incoming weight \(w_{ji}\) is local to the pre-synaptic activity \(y_i\) and post-synaptic error \(\partial E / \partial x_j\):

$$
\frac{\partial E}{\partial w_{ji}} = \frac{\partial E}{\partial x_j} \cdot \frac{\partial x_j}{\partial w_{ji}} = \frac{\partial E}{\partial x_j}\, y_i
$$

**4. Error propagation to earlier layers.** For any hidden unit \(i\) that feeds into downstream units \(j\), its total error derivative is the weighted sum of the error signals flowing back from all outgoing connections:

$$
\frac{\partial E}{\partial y_i} = \sum_j \frac{\partial E}{\partial x_j}\, w_{ji}
$$

Repeating steps `2`–`4` layer by layer from outputs back to inputs computes exact gradients for every weight in the network in a single backward sweep.

### Logistic Sigmoid and Its Derivative

The plot below shows the logistic sigmoid \(\sigma(x) = (1 + e^{-x})^{-1}\) used in the 1986 paper alongside its derivative \(\sigma'(x) = \sigma(x)(1 - \sigma(x))\). Smoothness near \(x = 0\) enables gradient propagation, while the flat saturation tails (\(\sigma'(x) \to 0\) for \(|x| \gg 0\)) explain why deep un-normalized sigmoid networks later struggled with vanishing gradients:

```function-plot
{
  "title": "Logistic Sigmoid σ(x) and Its Derivative σ'(x) = σ(x)(1 - σ(x))",
  "xLabel": "Total unit input (x)",
  "yLabel": "Value",
  "xSymbol": "x",
  "xRange": [-6, 6],
  "yRange": [-0.1, 1.15],
  "xTicks": [-6, -4, -2, 0, 2, 4, 6],
  "yTicks": [0, 0.25, 0.5, 0.75, 1],
  "series": [
    {
      "label": "Logistic sigmoid: σ(x)",
      "shortLabel": "σ(x)",
      "expr": "sigmoid(x)",
      "color": "#2563eb",
      "width": 2.75
    },
    {
      "label": "Derivative: σ'(x) = σ(x)(1 - σ(x))",
      "shortLabel": "σ'(x)",
      "expr": "sigmoid(x) * (1 - sigmoid(x))",
      "color": "#dc2626",
      "width": 2.5
    }
  ],
  "hLines": [
    { "y": 1, "label": "saturation (y = 1)", "color": "#64748b" },
    { "y": 0.25, "label": "max σ'(0) = 0.25", "color": "#dc2626" }
  ],
  "vLines": [
    { "x": 0, "color": "#94a3b8" }
  ],
  "points": [
    { "x": 0, "y": 0.5, "label": "(0, 0.5)", "color": "#2563eb", "align": "start", "dy": -10 },
    { "x": 0, "y": 0.25, "label": "(0, 0.25) peak gradient", "color": "#dc2626", "align": "start", "dy": 16 }
  ]
}
```

### Weight Updates, Momentum & Symmetry Breaking

Rumelhart, Hinton, and Williams noted three practical ingredients essential for reliable convergence:

- **Small random weight initialization:** If all weights start equal, hidden units receive identical gradients and remain permanently symmetric. Small random initial weights break symmetry so hidden units specialize into distinct feature detectors.
- **Gradient descent with momentum:** Plain steepest descent oscillates across steep, narrow ravines in the error surface. Adding an exponential moving average of previous updates dampens oscillations and accelerates progress along low-curvature directions:

$$
\Delta w(t) = -\epsilon \frac{\partial E}{\partial w}(t) + \alpha\, \Delta w(t - 1)
$$

where \(\epsilon > 0\) is the learning rate and \(\alpha \in [0, 1)\) is the momentum coefficient (often set near `0.9` once learning is underway).

- **Batch vs. online updates:** Exact gradient descent accumulates \(\partial E / \partial w\) across all training cases before updating weights, though the authors observed that updating after every case (stochastic/online gradient descent) works well when \(\epsilon\) is sufficiently small.

## Key Experiments & Emergent Internal Representations

To prove that backpropagation constructs meaningful, non-obvious internal representations rather than merely memorizing lookup tables, the paper presented three illuminating demonstrations:

| Experiment | Network Structure | Task | Emergent Internal Representation |
| --- | --- | --- | --- |
| **1. Mirror Symmetry** | `6` input → `2` hidden → `1` output | Classify whether a 6-bit binary vector is symmetric about its center (`64` total patterns) | Hidden units discovered mirrored weights of **opposite sign** and exponentially scaled magnitudes (`1 : 2 : 4`) so symmetric patterns cancel to `0` while any asymmetric pair triggers activation. |
| **2. Family Trees** | `24 + 12` input → `6 + 6` encoding → `12` central hidden → `6` output encoding → `24` output | Predict `(person2)` given `(person1, relationship)` across two isomorphic 12-person English & Italian family trees (`104` triples: `100` train, `4` held-out test) | Without ever being given semantic labels, the `6`-unit person-encoding layer spontaneously organized itself into interpretable axes for **nationality** (English vs. Italian), **generation** (age), and **family branch**. |
| **3. Recurrent Networks (Unfolded in Time)** | Cyclic network unrolled across \(T\) discrete steps with shared weights | Iterative sequence processing (e.g., binary addition with carry propagation and shift registers) | Demonstrated that any recurrent network can be converted into an equivalent weight-tied feedforward network—laying the foundation for **Backpropagation Through Time (BPTT)**. |

### Why the Family Trees Result Mattered

The family-tree experiment was an early milestone in **distributed representation learning**. Each person and relationship entered the network as a completely arbitrary localist ("one-hot") unit with zero built-in similarity between *Christopher* and *Roberto* or between *English* and *Italian* relatives. Forced through a narrow 6-unit bottleneck to predict all `104` relational facts, backpropagation discovered the latent relational geometry of the two trees—generalizing accurately to held-out triples (`4` test facts) it had never seen during training.

## Limitations, Prior Art & Historical Context

- **Prior independent derivations:** Reverse-mode automatic differentiation and gradient-based multi-layer credit assignment had earlier roots in optimal control (Kelley, 1960; Bryson & Ho, 1969), Seppo Linnainmaa's 1970 master's thesis on reverse-mode accumulation, Paul Werbos's 1974 PhD thesis applying it to neural networks, and independent mid-1980s formulations by David Parker (1985) and Yann LeCun (1985). Rumelhart, Hinton, and Williams' 1986 *Nature* paper (and companion *PDP* Vol. 1, Chapter 8) was the catalyst that demonstrated compelling learned internal representations and brought backpropagation into mainstream AI and cognitive science.
- **Non-convexity & local minima:** Unlike the single-layer perceptron, multi-layer error surfaces are non-convex. While the authors found that extra hidden units and momentum usually avoided poor local minima on their benchmarks, formal convergence guarantees were lost.
- **Vanishing gradients in deep & recurrent nets:** Because \(\sigma'(x) \le 0.25\), multiplying derivatives across many layers or time steps causes gradients to decay exponentially—a bottleneck later diagnosed by Hochreiter (1991) and addressed by [LSTM](/ai/deep-learning/lstm/) (1997), ReLU activations in [AlexNet](/ai/deep-learning/alexnet/) (2012), and residual skip connections (ResNet, 2015).
- **Biological plausibility:** Backpropagation requires symmetric forward and backward weights (\(w_{ji}\) used in both passes—the "weight transport" problem) and distinct forward/backward phases, which the authors themselves acknowledged as biologically unrealistic for cortical synapses.

## Lasting Impact

- **The engine of modern deep learning:** Backpropagation (generalized as **reverse-mode automatic differentiation** in PyTorch, JAX, and TensorFlow) computes exact parameter gradients in \(O(1)\) forward-pass multiples regardless of parameter count—enabling training from [LeNet-5](/ai/deep-learning/gradient-descent-mnist/) (1998) and [AlexNet](/ai/deep-learning/alexnet/) (2012) to billion-parameter [Transformers](/ai/deep-learning/attention-is-all-you-need/) (2017).
- **Distributed embeddings & representation learning:** The family-tree bottleneck directly anticipated **Word2Vec** (2013), neural language model embeddings, and modern representation learning, where semantic structure emerges geometrically from prediction objectives.
- **Unfolding recurrence in time:** Showing that recurrent networks can be trained by weight-tied unfolding established **BPTT**, directly motivating gated sequence architectures like [LSTM](/ai/deep-learning/lstm/).

## References & Provenance

| Type | Source | Link |
| --- | --- | --- |
| Canonical Paper (*Nature*) | David E. Rumelhart, Geoffrey E. Hinton, & Ronald J. Williams — *Learning representations by back-propagating errors*, *Nature*, Vol. 323, pp. 533–536 (Oct. 9, 1986) | [DOI: 10.1038/323533a0](https://doi.org/10.1038/323533a0) |
| Local Viewer Copy | Local copy of *Learning representations by back-propagating errors* (`rumelhart86.pdf`) for in-page PDF.js viewing | [Local PDF](/pdfs/rumelhart86.pdf) |
| Paper PDF Mirror (UofT) | University of Toronto CSC321 course reading copy of the 1986 *Nature* paper | [cs.utoronto.ca PDF](https://www.cs.utoronto.ca/~bonner/courses/2016s/csc321/readings/Learning%20representations%20by%20back-propagating%20errors.pdf) |
| Related Page | Chronological lineage of neural network breakthroughs | [Deep Learning Timeline](/ai/deep-learning/timeline/) |
| Related Page | Frank Rosenblatt (1958) — *The Perceptron* | [The Perceptron](/ai/deep-learning/the-perceptron/) |
| Related Page | Hochreiter & Schmidhuber (1997) — *Long Short-Term Memory* | [LSTM](/ai/deep-learning/lstm/) |
| Related Page | LeCun, Bottou, Bengio, Haffner (1998) — *LeNet-5 and Gradient-Based Learning* | [Gradient Descent + MNIST](/ai/deep-learning/gradient-descent-mnist/) |
| Related Page | Modern reverse-mode autodiff, Jacobians, and AdamW optimization | [Calculus & Optimization](/ai/foundations/calculus-backpropagation-and-optimization/) |
