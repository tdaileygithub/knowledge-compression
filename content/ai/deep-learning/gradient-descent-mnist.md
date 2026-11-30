---
title: "Gradient Descent + MNIST: LeNet-5 and Gradient-Based Learning"
linkTitle: "(1998) Gradient Descent"
weight: 1998
date: 2026-11-29
description: "Summary of LeCun, Bottou, Bengio, and Haffner's landmark 1998 paper introducing end-to-end gradient-based learning, the LeNet-5 CNN architecture, the MNIST benchmark, and Graph Transformer Networks."
domains:
  - "AI"
tags:
  - "deep-learning"
  - "computer-vision"
  - "cnn"
  - "mnist"
  - "gradient-descent"
  - "architectures"
timeline:
  id: "lenet-5-1998"
  timelines:
    - "deep-learning"
  date: "1998-11"
  display_date: "Nov 1998"
  era: "Foundations"
  milestone: "LeNet-5 & End-to-End Gradient-Based Learning (MNIST)"
  builds_on:
    - "backprop-1986"
---

Yann LeCun, Léon Bottou, Yoshua Bengio, and Patrick Haffner published [*Gradient-Based Learning Applied to Document Recognition*](https://doi.org/10.1109/5.726791) (*Proceedings of the IEEE*, Vol. 86, No. 11, November 1998, pp. 2278–2324; [local PDF](/pdfs/lecun-98.pdf), [Wayne State PDF mirror](https://neuron.eng.wayne.edu/auth/ece512/lecun-98.pdf), [Gwern PDF mirror](https://gwern.net/doc/ai/nn/cnn/1998-lecun.pdf)).

The paper unified three foundational ideas that shaped modern deep learning: **end-to-end gradient-based learning** over multi-module systems, **Convolutional Neural Networks (LeNet-5)** operating directly on raw pixels, and a rigorous comparative benchmark on the **MNIST handwritten digit dataset**—achieving **0.95% test error** natively (**0.8%** with affine distortions and **0.7%** with Boosted LeNet-4) and powering commercial bank-check readers processing millions of checks per day.

## Original Paper (PDF)

Use the arrows, click the left/right edges of a page, or focus the viewer and press `←` / `→` to read LeCun et al.'s [original 1998 IEEE paper](/pdfs/lecun-98.pdf) ([Wayne State mirror](https://neuron.eng.wayne.edu/auth/ece512/lecun-98.pdf), [Gwern mirror](https://gwern.net/doc/ai/nn/cnn/1998-lecun.pdf)):

{{< pdf-slides src="/pdfs/lecun-98.pdf" title="Gradient-Based Learning Applied to Document Recognition (LeCun et al., 1998)" aspect="17/22" >}}

## Why Gradient-Based Learning?

Traditional pattern recognition systems split the problem into two disconnected stages: a **hand-crafted feature extractor** (tuned by domain experts) followed by a **trainable classifier** (often linear or shallow). LeCun et al. argued that replacing hand-engineered pipelines with differentiable, globally trained modules is both more accurate and more scalable:

- **End-to-end optimization:** Any composition of differentiable modules—feature extractors, classifiers, segmenters, and sequence scorers—can be trained jointly by minimizing a single global loss `E(W)` via **backpropagation** and **stochastic gradient descent (SGD)**.
- **Learning beats hand-engineering:** Hand-designed features discard task-relevant information and must be reinvented for every new domain, whereas gradient-based feature learning adapts automatically from labeled examples.
- **Online SGD scales to large datasets:** Updating weights after each example (or small subset) converges far faster than full-batch gradient descent on redundant real-world datasets because redundant samples yield useful gradient estimates without sweeping the entire corpus.

## The MNIST Benchmark

To evaluate classifiers fairly, the authors constructed [**MNIST**](https://github.com/cvdfoundation/mnist) (*Modified NIST*) from two NIST datasets: **Special Database 3 (SD-3)** (written by Census Bureau employees, relatively clean) and **Special Database 1 (SD-1)** (written by high-school students, significantly harder).

- **Distribution fix:** Original NIST splits put SD-3 in training and SD-1 in testing, causing a severe train/test mismatch. MNIST remixed both sources into **60,000 training images** and **10,000 test images** with **disjoint writers** across splits.
- **Normalization:** Binary NIST characters were size-normalized to fit inside a `20 × 20` box while preserving aspect ratio, anti-aliased into grayscale levels, and centered by center of mass inside a `28 × 28` image.
- **LeNet-5 input padding:** For LeNet-5, the `28 × 28` images were zero-padded to `32 × 32` so distinctive stroke endpoints and corners could fall in the center of the highest-level convolutional receptive fields. Pixel intensities were scaled to `-0.1` (white background) and `+1.175` (black foreground) so the input had roughly zero mean and unit variance.

## Inductive Bias of Convolutional Networks

Fully connected MLPs on raw images suffer from three flaws: too many parameters (poor generalization and high memory cost), no built-in invariance to shifts or small local distortions, and complete disregard for 2D spatial topology. CNNs solve all three via three architectural principles:

1. **Local receptive fields:** Each neuron inspects a small spatial neighborhood (e.g., `5 × 5`) of the previous layer, extracting elementary visual features (oriented edges, endpoints, corners) that deeper layers compose into higher-order shapes.
2. **Weight sharing (shared kernels):** Replicating the same filter weights across every spatial location produces a **feature map**, drastically reducing free parameters and providing built-in **shift equivariance**.
3. **Spatial subsampling (pooling):** Averaging and downsampling `2 × 2` neighborhoods cuts spatial resolution in half, making deeper representations progressively invariant to small translations and local geometric distortions.

## LeNet-5 Architecture

LeNet-5 contains **7 layers** (excluding the input)—alternating convolutions (`C1`, `C3`, `C5`), trainable subsampling (`S2`, `S4`), a fully connected hidden layer (`F6`), and a 10-unit Euclidean Radial Basis Function (`Output`) layer—totalling **60,000 trainable parameters**:

```mermaid
flowchart LR
    IN["Input<br/>32x32x1"] --> C1["C1: Conv 5x5<br/>6 maps, 28x28<br/>156 params"]
    C1 --> S2["S2: Subsample 2x2<br/>6 maps, 14x14<br/>12 params"]
    S2 -->|"sparse Table I"| C3["C3: Conv 5x5<br/>16 maps, 10x10<br/>1,516 params"]
    C3 --> S4["S4: Subsample 2x2<br/>16 maps, 5x5<br/>32 params"]
    S4 --> C5["C5: Conv 5x5<br/>120 maps, 1x1<br/>48,120 params"]
    C5 --> F6["F6: Fully Connected<br/>84 units<br/>10,164 params"]
    F6 --> OUT["Output: 10 RBF Units<br/>7x12 ASCII prototypes<br/>Euclidean distance"]
```

### Layer-by-Layer Specification

| Layer | Type | Output Shape | Kernel / Window | Trainable Parameters | Connections | Notes |
| --- | --- | --- | --- | --- | --- | --- |
| **Input** | Grayscale image | `32 × 32 × 1` | — | 0 | 0 | Normalized to `[-0.1, 1.175]` |
| **C1** | Convolution | `28 × 28 × 6` | `5 × 5`, stride 1 | 156 | 122,304 | `(5 × 5 + 1) × 6` |
| **S2** | Subsampling | `14 × 14 × 6` | `2 × 2`, stride 2 | 12 | 5,880 | Sum `2 × 2` inputs, multiply by trainable weight, add bias, apply squashing |
| **C3** | Convolution | `10 × 10 × 16` | `5 × 5`, stride 1 | 1,516 | 151,600 | Sparse connectivity to `S2` (Table I) |
| **S4** | Subsampling | `5 × 5 × 16` | `2 × 2`, stride 2 | 32 | 2,000 | `(1 weight + 1 bias) × 16` |
| **C5** | Convolution | `1 × 1 × 120` | `5 × 5`, stride 1 | 48,120 | 48,120 | Fully connected to all 16 `S4` maps (`(5 × 5 × 16 + 1) × 120`) |
| **F6** | Fully connected | `84` | Dense | 10,164 | 10,164 | `(120 + 1) × 84`; matches `7 × 12` prototype grid |
| **Output** | Euclidean RBF | `10` | `84 → 10` | 0 *(fixed)* | 840 | Squared L2 distance to hand-designed `±1` ASCII bitmaps |
| **Total** | — | — | — | **60,000** | **340,908** | 340,068 trainable + 840 fixed RBF connections |

### Sparse `C3` Connectivity (Table I)

Rather than connecting all 16 `C3` feature maps to all 6 `S2` maps, LeNet-5 used a **sparse connection table**:

- **Maps 0–5:** Each connects to a contiguous subset of **3** `S2` feature maps.
- **Maps 6–11:** Each connects to a contiguous subset of **4** `S2` feature maps.
- **Maps 12–14:** Each connects to a discontinuous subset of **4** `S2` feature maps.
- **Map 15:** Connects to **all 6** `S2` feature maps.

This reduced connections and parameters while **breaking symmetry**, forcing different feature maps to specialize in complementary combinations of lower-level strokes.

## Activations, Loss Function, and Second-Order SGD

### Scaled `tanh` Activation

All trainable layers (`C1`–`F6`) use a symmetric hyperbolic tangent squashing function:

$$
f(a) = A \tanh(S a), \qquad A = 1.7159, \quad S = \frac{2}{3}
$$

```function-plot
{
  "title": "LeNet-5 Scaled tanh vs. Standard tanh and Sigmoid",
  "xLabel": "Pre-activation input (a)",
  "yLabel": "Output f(a)",
  "xSymbol": "a",
  "xRange": [-4.5, 4.5],
  "yRange": [-2, 2],
  "xTicks": [-4, -3, -2, -1, 0, 1, 2, 3, 4],
  "yTicks": [-2, -1.5, -1, -0.5, 0, 0.5, 1, 1.5, 2],
  "series": [
    {
      "label": "Scaled tanh: 1.7159 · tanh(2a / 3)",
      "shortLabel": "Scaled tanh",
      "expr": "1.7159 * tanh((2 / 3) * a)",
      "color": "#2563eb",
      "width": 2.75
    },
    {
      "label": "Standard tanh(a)",
      "shortLabel": "tanh",
      "expr": "tanh(a)",
      "color": "#64748b",
      "dashed": true,
      "width": 2
    },
    {
      "label": "Logistic sigmoid σ(a)",
      "shortLabel": "sigmoid",
      "expr": "sigmoid(a)",
      "color": "#d97706",
      "dashed": true,
      "width": 2
    }
  ],
  "hLines": [
    { "y": 1.7159, "label": "+A = +1.7159 asymptote", "color": "#2563eb" },
    { "y": -1.7159, "label": "-A = -1.7159 asymptote", "color": "#2563eb" }
  ],
  "points": [
    { "x": -1, "y": -1, "label": "(-1, -1) target", "color": "#2563eb", "align": "end", "dy": -8 },
    { "x": 1, "y": 1, "label": "(+1, +1) target", "color": "#2563eb", "align": "start", "dy": 15 }
  ]
}
```

This maps \(a = \pm 1\) to \(f(\pm 1) = \pm 1\), places maximum second derivative (curvature) at \(\pm 1\), and keeps \(f'(0) \approx 1.14\), avoiding saturation and speeding convergence compared to standard logistic sigmoids.

### RBF Output & Discriminative MAP Loss

Each output unit \(i\) computes the squared Euclidean distance between the 84-dimensional `F6` vector \(x\) and the stylized \(7 \times 12\) bitmap prototype \(w_i\) for class \(i\):

$$
y_i = \sum_{j=1}^{84} \left(x_j - w_{ij}\right)^2
$$

Training minimizes a discriminative Maximum A Posteriori (MAP) criterion over \(P\) training patterns:

$$
E(W) = \frac{1}{P} \sum_{p=1}^{P} \left[ y_{D^p}\!\left(Z^p, W\right) + \log\!\left( e^{-j} + \sum_{i} e^{-y_i(Z^p, W)} \right) \right]
$$

The first term pulls down the energy (distance) of the correct class \(D^p\), while the second competitive term pushes up the energies of incorrect classes (preventing representation collapse when RBF centers are adapted), with the positive constant \(j\) capping penalties for already-distant classes.

### Stochastic Diagonal Levenberg-Marquardt (SDLM)

Instead of a single scalar step size, LeCun et al. estimated the diagonal of the Hessian \(h_{kk}\) before each pass using 500 training samples and updated each weight \(w_k\) with its own curvature-scaled learning rate:

$$
\varepsilon_k = \frac{\eta}{\mu + h_{kk}}
$$

The global learning rate \(\eta\) decayed over **20 epochs**: `0.0005` (2 passes), `0.0002` (3 passes), `0.0001` (3 passes), `0.00005` (4 passes), and `0.00001` (8 passes).

## MNIST Benchmark Results (1998)

LeCun et al. compared LeNet-5 against linear classifiers, K-nearest neighbors, fully connected MLPs, radial basis networks, and Support Vector Machines on the 10,000-image MNIST test set:

| Classifier | Preprocessing / Augmentation | Test Error (%) |
| --- | --- | --- |
| Linear classifier (1-layer NN) | Raw pixels | 12.0 |
| Pairwise linear classifier | Deskewed | 7.6 |
| K-NN (Euclidean L2) | Raw pixels | 5.0 |
| 2-layer MLP (`300` hidden units, MSE) | Raw pixels | 4.7 |
| 2-layer MLP (`300` hidden units) | Affine distortions | 3.6 |
| 2-layer MLP (`800` hidden units, cross-entropy) | Affine distortions | 1.6 |
| LeNet-1 | `16 × 16` subsampled | 1.7 |
| Polynomial SVM (degree 4) | Raw pixels | 1.4 |
| Reduced-Set / Virtual SVM | Raw / virtual support vectors | 1.0 / 0.8 |
| K-NN (Tangent Distance) | `16 × 16` subsampled | 1.1 |
| LeNet-4 | Raw pixels | 1.1 |
| **LeNet-5** | **Raw pixels (32 × 32 padded)** | **0.95** |
| **LeNet-5 (distortions)** | **Random affine distortions (shift, scale, squeeze, shear)** | **0.8** |
| **Boosted LeNet-4** | **3-network boosted ensemble + distortions** | **0.7** |

Beyond accuracy, LeNet-5 offered a decisive **speed and memory advantage** over K-NN and SVMs: inference required only ~340K multiply-adds and 60K weights, whereas K-NN and SVMs had to store and compare against thousands of training images or support vectors at test time.

## Beyond Isolated Digits: Graph Transformer Networks (GTNs)

The second half of the paper addressed **multi-object document recognition** (reading entire handwritten strings and bank checks) without brittle, hand-tuned heuristic segmentation:

- **Heuristic Over-Segmentation vs. SDNN:** A **Space Displacement Neural Network (SDNN)** sweeps a CNN across an entire input word image in one convolutional pass—eliminating explicit segmentation entirely—producing a sequence of class scores across horizontal positions.
- **Graph Transformer Networks (GTNs):** Modules communicate via **directed acyclic graphs (DAGs)** whose arcs carry labels and penalty scores (representing segmentation hypotheses, character scores, and grammatical/lexicon constraints). A **Viterbi** or **Forward** path scorer computes a global sequence loss, and gradients backpropagate *through the graph paths* all the way back into the CNN's pixel-level weights.
- **Real-world deployment:** A GTN-based check-reading system (combining CNN character recognition, segmentation graphs, and a numerical grammar transducer) was deployed commercially by **NCR** in ATM and back-office check readers, reading an estimated **10%–20% of all checks written in the United States** by the late 1990s.

## Lasting Impact

- **Blueprint for modern CNNs:** Local receptive fields, shared convolutional kernels, spatial pooling, and end-to-end backpropagation established the exact architectural template later scaled up with ReLUs, GPUs, and ImageNet in [AlexNet](/ai/deep-learning/alexnet/) (2012).
- **Standardizing empirical ML benchmarks:** MNIST became the canonical "Hello World" benchmark for machine learning and deep learning for over two decades, demonstrating the value of clean train/test splits and head-to-head model tables.
- **Structured differentiable programming:** Graph Transformer Networks anticipated modern differentiable pipelines and sequence-level losses (such as Connectionist Temporal Classification / CTC and differentiable structured prediction) by showing that gradients can flow through discrete search graphs.

## References & Provenance

| Type | Source | Link |
| --- | --- | --- |
| Canonical Paper (IEEE) | Yann LeCun, Léon Bottou, Yoshua Bengio, Patrick Haffner — *Gradient-Based Learning Applied to Document Recognition*, *Proceedings of the IEEE*, Vol. 86, No. 11, pp. 2278–2324 (Nov. 1998) | [DOI: 10.1109/5.726791](https://doi.org/10.1109/5.726791) |
| Local Viewer Copy | Local copy of *Gradient-Based Learning Applied to Document Recognition* (`lecun-98.pdf`) for in-page PDF.js viewing | [Local PDF](/pdfs/lecun-98.pdf) |
| Paper PDF Mirror (Wayne State) | ECE 512 course archive copy of *lecun-98.pdf* | [neuron.eng.wayne.edu PDF](https://neuron.eng.wayne.edu/auth/ece512/lecun-98.pdf) |
| Paper PDF Mirror (Gwern) | Archival copy of *1998-lecun.pdf* | [gwern.net PDF](https://gwern.net/doc/ai/nn/cnn/1998-lecun.pdf) |
| Dataset Repository | CVDF — *MNIST Database of Handwritten Digits* (official mirror & metadata) | [github.com/cvdfoundation/mnist](https://github.com/cvdfoundation/mnist) |
| Related Page | Krizhevsky, Sutskever, Hinton (2012) — *AlexNet: Deep Convolutional Neural Networks for ImageNet* | [AlexNet](/ai/deep-learning/alexnet/) |
