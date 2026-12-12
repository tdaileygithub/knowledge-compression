---
title: "Multivariable Calculus, Backpropagation & Non-Convex Optimization"
linkTitle: "(2017) Calculus & Optimization"
weight: 2017
date: 2026-11-30
description: "Intuitive guide and formal definitions for gradients, Jacobians, Hessians, reverse-mode automatic differentiation, residual gradient flow, adaptive moment optimizers (Adam/AdamW), and cosine decay schedules for training deep neural networks and LLMs."
domains:
  - "AI"
tags:
  - "foundations"
  - "mathematics"
  - "calculus"
  - "optimization"
  - "backpropagation"
timeline:
  id: "adamw-2017"
  timelines:
    - "foundations"
  date: "2017-11"
  display_date: "Nov 2017"
  era: "Modern Deep Learning & LLM Theory"
  milestone: "Calculus, Backpropagation & AdamW Optimization"
  builds_on:
    - "backprop-1986"
---

Imagine trying to find the lowest point in a vast, foggy mountain range with billions of compass directions—each direction corresponding to one weight inside a neural network. You cannot see the whole landscape at once, but you *can* feel the slope directly under your boots. **Calculus** measures that slope (**gradient**), **backpropagation** efficiently passes error feedback backward through dozens of stacked layers, and **optimizers** (`AdamW`) adjust your stride so you glide smoothly into low valleys without bouncing wildly off steep canyon walls.

Formally, training an LLM minimizes a scalar empirical loss \( \mathcal{L}(\theta) \) over billions of parameters \( \theta \in \mathbb{R}^P \) across a high-dimensional, non-convex loss landscape. Efficient optimization relies on three mathematical pillars: **reverse-mode automatic differentiation** (backpropagation) to compute exact gradients in \( O(1) \) forward-pass multiples, **architectural gradient highways** (residual connections and normalization) to prevent Jacobian collapse, and **preconditioned adaptive optimizers** (AdamW) paired with warmup-decay schedules to navigate ill-conditioned curvature.

## How to Read the Symbols on This Page

| Symbol | Spoken As | Plain-English Meaning |
| --- | --- | --- |
| \( \theta \in \mathbb{R}^P \) | "theta in R-P" | The giant list of all \( P \) trainable weights (knobs) in the model |
| \( \mathcal{L}(\theta) \) | "loss of theta" | A single error score telling us how badly the model guessed |
| \( \nabla f(\theta) \) | "gradient of f" | A list of slopes pointing in the steepest *uphill* direction (negate it to go downhill) |
| \( J_g(x) \) | "Jacobian of g" | A grid tracking how nudging each input of a layer affects each of its outputs |
| \( H(\theta) \) | "Hessian of L" | A grid of second derivatives measuring how sharply the landscape curves |
| \( \kappa \) | "kappa" (condition number) | Ratio of steepest curvature to flattest curvature (how narrow a valley is) |
| \( \eta \) | "eta" (learning rate) | Step size—how big a stride the optimizer takes downhill on each update |

## Canonical Source (PDF)

> **Reading tip:** You do not need to read this paper first—the sections below explain every calculus and optimization idea in plain English with tiny examples before showing the formal equations.

Browse Ilya Loshchilov and Frank Hutter's [*Decoupled Weight Decay Regularization*](https://arxiv.org/abs/1711.05101) (ICLR 2019, `arXiv:1711.05101`), which formally derived **AdamW** — the standard optimizer for modern LLM pretraining. Use the arrows or `←` / `→` keys to navigate:

{{< pdf-slides src="/pdfs/loshchilov_2017_adamw.pdf" title="Decoupled Weight Decay Regularization — AdamW (Loshchilov & Hutter, 2017/2019)" aspect="17/22" >}}

## Core Concepts: From Intuition to Formal Math

### 1. Gradients, Jacobians & Hessians

**In plain English:**

- **Gradient (\( \nabla f \)):** Stand on a hillside; the gradient is an arrow pointing straight *uphill*. Turn around \( 180^\circ \) (\( -\nabla f \)), and you are facing the steepest path *downhill* toward lower error.
- **Jacobian (\( J_g \)):** A single neural network layer turns a list of inputs into a list of outputs. The Jacobian is simply the sensitivity table showing how much each output wiggles when you nudge each input.
- **Hessian (\( H \)) & Condition Number (\( \kappa \)):** First derivatives tell you the slope; second derivatives (the Hessian) tell you the *curvature*—whether you are standing in a round soup bowl (easy to walk to the center) or a narrow, steep-walled canyon (`high condition number`). In a narrow canyon, a naive step size bounces you back and forth between the steep walls while making sluggish progress along the canyon floor.

**Worked 2D valley example:** Consider a narrow bowl \( \mathcal{L}(x, y) = x^2 + 10 y^2 \) whose bottom is at \( (0, 0) \). At point \( (1, 1) \), the gradient is \( (2x, 20y) = (2, 20) \)—the slope is **10× steeper** along `y` than `x`, and the condition number is \( \kappa = 20 / 2 = 10 \). Taking one fixed-size step tries to jump far along `y` (overshooting across the canyon) while creeping slowly along `x`.

**Formal Mathematics:**

**Definition (Gradient & Directional Derivative).** For a differentiable scalar function \( f : \mathbb{R}^P \to \mathbb{R} \), the *gradient* \( \nabla f(\theta) \in \mathbb{R}^P \) is the vector of partial derivatives \( (\frac{\partial f}{\partial \theta_1}, \dots, \frac{\partial f}{\partial \theta_P})^\top \). By Cauchy–Schwarz, \( -\nabla f(\theta) \) is the direction of steepest local descent.

**Definition (Jacobian Matrix).** For a vector-valued layer \( g : \mathbb{R}^m \to \mathbb{R}^n \), the *Jacobian* \( J_g(x) \in \mathbb{R}^{n \times m} \) collects all first-order partial derivatives:

$$
\left(J_g(x)\right)_{i,j} = \frac{\partial g_i(x)}{\partial x_j}
$$

**Definition (Hessian & Condition Number).** For twice-differentiable \( \mathcal{L} : \mathbb{R}^P \to \mathbb{R} \), the *Hessian* \( H(\theta) = \nabla^2 \mathcal{L}(\theta) \in \mathbb{R}^{P \times P} \) is the symmetric matrix of second partials \( H_{i,j} = \frac{\partial^2 \mathcal{L}}{\partial \theta_i \partial \theta_j} \). Around a stationary point (\( \nabla \mathcal{L}(\theta^*) = 0 \)), the local quadratic approximation is:

$$
\mathcal{L}(\theta^* + \Delta\theta) \approx \mathcal{L}(\theta^*) + \frac{1}{2} \Delta\theta^\top H(\theta^*) \Delta\theta
$$

- If all eigenvalues \( \lambda_i(H) > 0 \), \( \theta^* \) is a **strict local minimum**; if eigenvalues have mixed signs, \( \theta^* \) is a **saddle point** (overwhelmingly common in high dimensions).
- The **condition number** \( \kappa = \lambda_{\max} / \lambda_{\min} \) governs how fast plain gradient descent converges: high \( \kappa \) produces narrow "ravines" where SGD oscillates across high-curvature axes while crawling along flat axes.

### 2. Reverse-Mode Automatic Differentiation (Backpropagation)

**In plain English:** Suppose a factory has `1 billion` knobs feeding through `80` sequential machines to produce **one** final quality score (`loss`). If you nudge knob #1 and watch the score change, then nudge knob #2, and so on (`forward-mode`), you have to run the entire factory `1 billion` times! Instead, **backpropagation (`reverse-mode`)** runs the factory once forward, looks at the single final error, and walks **backward** from the end to the beginning—asking each machine in turn, *"How much of this final error was your fault?"* That single backward sweep computes the exact slope for *all billion knobs simultaneously* at only ~2–3× the cost of one forward run.

**Worked chain-rule example:** Suppose \( y = 3x \) and \( z = y^2 \), starting at \( x = 2 \):

- **Forward pass:** \( y = 3(2) = 6 \), then \( z = 6^2 = 36 \).
- **Backward pass:** Start at the output (\( \frac{dz}{dy} = 2y = 12 \)), then multiply by the earlier step's slope (\( \frac{dy}{dx} = 3 \)) to get \( \frac{dz}{dx} = 12 \times 3 = 36 \) in one backward sweep.

**Formal Mathematics:**

For an \( L \)-layer composition \( \mathcal{L} = f_L \circ f_{L-1} \circ \dots \circ f_1(x) \) with scalar output \( \mathcal{L} \in \mathbb{R} \), the **multivariable chain rule** gives the gradient with respect to intermediate activation \( h_k \) as a product of Jacobians:

$$
\frac{\partial \mathcal{L}}{\partial h_k} = \left( \frac{\partial \mathcal{L}}{\partial h_L} \right) J_{f_L}(h_{L-1}) \, J_{f_{L-1}}(h_{L-2}) \cdots J_{f_{k+1}}(h_k)
$$

Evaluating this product **right-to-left** (forward-mode) requires \( P \) passes; evaluating it **left-to-right** (reverse-mode / backpropagation) computes a sequence of **vector-Jacobian products (VJPs)** \( v^\top J_{f_k} \) in a single backward sweep costing at most \( \sim 2\text{--}3\times \) one forward pass, regardless of parameter count \( P \).

### 3. Vanishing/Exploding Gradients & Residual Highways

**In plain English:** Imagine whispering a message down a line of `100` people where each person multiplies the volume by `0.5` (`0.5^100 ≈ 0.000000...` — the message vanishes to silence) or by `2.0` (`2^100` — deafening static). Deep neural networks suffer that exact problem unless you build an express bypass lane. A **residual connection** simply takes each layer's input and adds it directly onto the layer's output (`new = old + change`). During backpropagation, that `+ old` term acts like an unobstructed **express highway** (`1 + ...`) carrying feedback straight from the final loss back to the earliest layers without shrinking away.

**Formal Mathematics:**

In a plain deep stack \( h_{\ell+1} = F_\ell(h_\ell) \), the backpropagated gradient multiplies \( L - k \) layer Jacobians. If the singular values of \( J_{F_\ell} \) systematically lie below \( 1 \) (as with saturated sigmoids) or above \( 1 \), gradient norms decay or explode exponentially in depth \( L \).

Adding a **residual connection** \( h_{\ell+1} = h_\ell + F_\ell(\mathrm{Norm}(h_\ell)) \) (Pre-LayerNorm / RMSNorm Transformer block) shifts the layer Jacobian to \( I + J_{F_\ell} \):

$$
\frac{\partial \mathcal{L}}{\partial h_k} = \frac{\partial \mathcal{L}}{\partial h_L} \prod_{\ell=k}^{L-1} \left( I + J_{F_\ell}(h_\ell) \right) = \frac{\partial \mathcal{L}}{\partial h_L} \left( I + \sum_{\ell=k}^{L-1} J_{F_\ell} + \dots \right)
$$

The identity term \( I \) provides an unobstructed **gradient highway** directly from the loss to every earlier layer:

```mermaid
flowchart LR
    HK["h_k"] -->|"Identity Skip (∂/∂h = I)"| ADD["⊕"]
    HK --> NORM["Pre-Norm<br/>(LayerNorm / RMSNorm)"]
    NORM --> SUB["Sublayer F_k<br/>(Attention or FFN)"]
    SUB --> ADD
    ADD --> HK1["h_{k+1}"]
    HK1 -.->|"Backward VJP flows<br/>unattenuated via I"| HK
```

*Reading the diagram:* the top wire passes `h_k` straight through unchanged (`Identity Skip`), while the bottom branch computes a normalized correction (`F_k`). In reverse (`dashed arrow`), error signals travel unhindered along the skip wire back to earlier layers.

## Adaptive Optimizers & Learning Rate Schedules

### 1. Adam & Decoupled Weight Decay (AdamW)

**In plain English:** Plain Stochastic Gradient Descent (`SGD`) moves every weight using one shared step size—which struggles when some parts of an LLM have huge gradients and others have tiny ones. **Adam** solves this with two running averages for every individual weight:

1. **Momentum (`m_t`):** Like a heavy bowling ball, it averages recent slopes so random mini-batch jitter cancels out and steady downhill trends build speed.
2. **Adaptive step scaling (`v_t`):** Tracks how wildly each weight's slope has been bouncing (`g_t^2`) and divides the step by `√v_t`—shrinking steps along steep, jittery canyon walls while taking larger strides along flat, gentle axes.

**AdamW** adds one crucial fix: **decoupled weight decay** gently nudges every weight slightly closer to zero on every step (`(1 - η λ) θ`) *outside* the `1/√v_t` division, preventing large weights from slipping through unregularized.

**Formal Mathematics:**

Plain SGD (\( \theta_{t+1} = \theta_t - \eta g_t \)) uses a single scalar step size \( \eta \) across all coordinates, performing poorly when Transformer parameter groups (embeddings, attention projections, LayerNorm gains) have vastly different gradient scales.

**Adam** maintains exponential moving averages of the first moment (momentum \( m_t \)) and uncentered second moment (per-parameter diagonal curvature proxy \( v_t \)) with bias correction:

$$
m_t = \beta_1 m_{t-1} + (1 - \beta_1) g_t, \qquad v_t = \beta_2 v_{t-1} + (1 - \beta_2) g_t \odot g_t
$$

$$
\hat{m}_t = \frac{m_t}{1 - \beta_1^t}, \qquad \hat{v}_t = \frac{v_t}{1 - \beta_2^t}
$$

**AdamW** decouples weight decay \( \lambda \) from the adaptive gradient preconditioner so regularization shrinks all weights uniformly rather than being distorted by \( 1/\sqrt{\hat{v}_t} \):

$$
\theta_{t+1} = (1 - \eta_t \lambda)\,\theta_t - \eta_t \frac{\hat{m}_t}{\sqrt{\hat{v}_t} + \varepsilon}
$$

Typical LLM pretraining defaults are \( \beta_1 = 0.9 \), \( \beta_2 = 0.95 \) (faster second-moment adaptation than the original \( 0.999 \)), \( \varepsilon = 10^{-8} \), weight decay \( \lambda = 0.1 \), and global gradient-norm clipping \( \|g\|_2 \le 1.0 \).

### 2. Linear Warmup & Cosine Decay Schedule

**In plain English:** When training begins, the model's weights are completely random and its early gradient measurements are noisy. Taking huge steps right away can destabilize training. So LLMs start with tiny steps that ramp up steadily (**linear warmup**), cruise through the middle of training at peak speed, and then gently taper down along a smooth S-curve (**cosine decay**) so the model can settle carefully into the lowest part of the valley without overshooting.

**Formal Mathematics:**

Early in training, random initialization produces high-variance gradients and uncalibrated second-moment estimates \( v_t \). A **linear warmup** over \( T_w \) steps followed by **cosine annealing** to a floor \( \eta_{\min} \) stabilizes early optimization and enables fine convergence into flat minima:

$$
\eta(t) = \begin{cases}
\eta_{\max} \cdot \dfrac{t}{T_w}, & 0 \le t < T_w \\[6pt]
\eta_{\min} + \dfrac{1}{2}(\eta_{\max} - \eta_{\min})\!\left(1 + \cos\!\left(\pi \dfrac{t - T_w}{T - T_w}\right)\right), & T_w \le t \le T
\end{cases}
$$

*How to read the plot:* Training progress runs from `0` (start) to `1` (finish). The learning rate climbs sharply to `1.0` during the first `10%` (`T_w = 0.1`), then glides smoothly down to a `0.1` floor:

```function-plot
{
  "title": "LLM Learning Rate Schedule: Linear Warmup (10%) + Cosine Decay",
  "xLabel": "Normalized Training Step t / T",
  "yLabel": "Normalized Learning Rate η(t) / η_max",
  "xSymbol": "t",
  "xRange": [0, 1],
  "yRange": [0, 1.1],
  "xTicks": [0, 0.1, 0.25, 0.5, 0.75, 1.0],
  "yTicks": [0, 0.1, 0.25, 0.5, 0.75, 1.0],
  "series": [
    {
      "label": "Warmup (0 → 0.1) + Cosine Decay to 0.1·η_max",
      "shortLabel": "Cosine + Warmup",
      "expr": "min(10 * x, 0.1 + 0.45 * (1 + cos(pi * max(0, x - 0.1) / 0.9)))",
      "color": "#2563eb",
      "width": 2.5
    },
    {
      "label": "Minimum LR floor (0.1·η_max)",
      "shortLabel": "η_min = 0.1",
      "expr": "0.1",
      "color": "#64748b",
      "dashed": true,
      "width": 1.5
    }
  ],
  "vLines": [
    { "x": 0.1, "label": "Warmup end T_w", "color": "#d97706" }
  ],
  "points": [
    { "x": 0.1, "y": 1.0, "label": "Peak η_max", "color": "#2563eb", "align": "start", "dy": 14 }
  ]
}
```

### 3. Smooth Activation Derivatives in Modern LLMs

**In plain English:** Between linear matrix layers, neural networks apply simple bends (**activations**) so the whole model doesn't collapse into one giant straight line. Classic `ReLU` shuts off completely below zero (flattening to `0`, which can permanently silence "dead neurons" because their slope becomes zero), while `tanh` flattens out at both extremes. Modern LLMs use smooth curves like **SiLU / Swish** (\( x \cdot \sigma(x) \)) that bend gently near zero so gradient feedback keeps flowing smoothly.

**Formal Mathematics:**

Classic saturating activations (`sigmoid`, `tanh`) have derivatives that vanish away from zero, while `ReLU` has a zero derivative for all \( x < 0 \) ("dead neurons"). Modern LLM FFNs (e.g., SwiGLU / GeGLU) use smooth non-monotonic gates like **SiLU / Swish** (\( x \cdot \sigma(x) \)) whose derivative remains non-zero and smooth around the origin:

*How to read the plot:* Notice how `ReLU` (gray dashed) is flat at `0` everywhere left of zero with a sharp corner at `0`, while `SiLU` (blue) dips smoothly below zero and bends cleanly without any sharp kink:

```function-plot
{
  "title": "Smooth Gated Activations vs. ReLU: f(x) Comparison",
  "xLabel": "Pre-activation x",
  "yLabel": "Activation f(x)",
  "xSymbol": "x",
  "xRange": [-4, 4],
  "yRange": [-1.2, 4.0],
  "xTicks": [-4, -2, 0, 2, 4],
  "yTicks": [-1, 0, 1, 2, 3, 4],
  "series": [
    {
      "label": "ReLU(x) = max(0, x)",
      "shortLabel": "ReLU",
      "expr": "relu(x)",
      "color": "#64748b",
      "dashed": true,
      "width": 2
    },
    {
      "label": "SiLU / Swish(x) = x · σ(x)",
      "shortLabel": "SiLU",
      "expr": "x * sigmoid(x)",
      "color": "#2563eb",
      "width": 2.5
    },
    {
      "label": "tanh(x)",
      "shortLabel": "tanh",
      "expr": "tanh(x)",
      "color": "#059669",
      "width": 2
    }
  ],
  "vLines": [{ "x": 0, "color": "#94a3b8" }],
  "hLines": [{ "y": 0, "color": "#94a3b8" }]
}
```

## Optimizer Comparison

| Optimizer | Plain-English Behavior | Update Rule (Core) | Memory per Param | Key Strength / Limitation |
| --- | --- | --- | --- | --- |
| **SGD** | Step straight downhill using the current slope only | \( \theta - \eta g_t \) | \( 1\times \) | Simple, strong implicit bias; sensitive to ill-conditioning |
| **SGD + Momentum** | Roll downhill like a heavy ball, smoothing jitter | \( v_t = \mu v_{t-1} + g_t \) | \( 2\times \) | Accelerates along consistent curvature directions |
| **Adam** | Give every weight its own adaptive step size and momentum | \( \theta - \eta \hat{m}_t / (\sqrt{\hat{v}_t} + \varepsilon) \) | \( 3\times \) | Coordinate-wise preconditioning; L2 regularization couples with \( \hat{v}_t \) |
| **AdamW** | Adam plus clean, separate weight shrinkage | \( (1 - \eta\lambda)\theta - \eta \hat{m}_t / (\sqrt{\hat{v}_t} + \varepsilon) \) | \( 3\times \) | Decoupled weight decay; standard for LLM pretraining |

## References & Provenance

| Type | Source | Link |
| --- | --- | --- |
| Canonical Paper (arXiv) | Ilya Loshchilov & Frank Hutter — *Decoupled Weight Decay Regularization* (ICLR 2019, arXiv:1711.05101) | [arXiv PDF](https://arxiv.org/pdf/1711.05101) / [arXiv Abstract](https://arxiv.org/abs/1711.05101) |
| Foundational Optimizer (arXiv) | Diederik P. Kingma & Jimmy Ba — *Adam: A Method for Stochastic Optimization* (ICLR 2015, arXiv:1412.6980) | [arXiv PDF](https://arxiv.org/pdf/1412.6980) |
| Wikipedia | Gradient, Jacobian matrix and determinant, Hessian matrix, Condition number, Backpropagation, Automatic differentiation, Residual neural network, Stochastic gradient descent, Learning rate | [Gradient](https://en.wikipedia.org/wiki/Gradient) / [Jacobian](https://en.wikipedia.org/wiki/Jacobian_matrix_and_determinant) / [Hessian](https://en.wikipedia.org/wiki/Hessian_matrix) / [Condition number](https://en.wikipedia.org/wiki/Condition_number) / [Backpropagation](https://en.wikipedia.org/wiki/Backpropagation) / [Autodiff](https://en.wikipedia.org/wiki/Automatic_differentiation) / [ResNet](https://en.wikipedia.org/wiki/Residual_neural_network) / [SGD](https://en.wikipedia.org/wiki/Stochastic_gradient_descent) / [Learning rate](https://en.wikipedia.org/wiki/Learning_rate) |
| Wolfram MathWorld | Formal definitions of Gradient, Jacobian, Hessian, Chain Rule, Backpropagation, and Method of Steepest Descent | [Gradient](https://mathworld.wolfram.com/Gradient.html) / [Jacobian](https://mathworld.wolfram.com/Jacobian.html) / [Hessian](https://mathworld.wolfram.com/Hessian.html) / [Chain Rule](https://mathworld.wolfram.com/ChainRule.html) / [Backpropagation](https://mathworld.wolfram.com/Backpropagation.html) / [Steepest Descent](https://mathworld.wolfram.com/MethodofSteepestDescent.html) |
| Wolfram Demonstrations | Interactive visualizations of gradients, SGD, and optimization trajectories | [Visualizing the Gradient Vector](https://demonstrations.wolfram.com/VisualizingTheGradientVector/) / [Stochastic Gradient Descent](https://demonstrations.wolfram.com/StochasticGradientDescent/) / [Optimization of the Rosenbrock Banana Function](https://demonstrations.wolfram.com/OptimizationOfTheRosenbrockBananaFunction/) |
| Related Site Articles | Historical gradient descent and vanishing-gradient gating | [Gradient Descent (LeNet-5)](/ai/deep-learning/gradient-descent-mnist/) / [LSTM](/ai/deep-learning/lstm/) |
