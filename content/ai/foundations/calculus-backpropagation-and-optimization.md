---
title: "Multivariable Calculus, Backpropagation & Non-Convex Optimization"
linkTitle: "Calculus & Optimization"
weight: 30
date: 2026-11-30
description: "Formal definitions of gradients, Jacobians, Hessians, reverse-mode automatic differentiation, residual gradient flow, adaptive moment optimizers (Adam/AdamW), and cosine decay schedules for training deep neural networks and LLMs."
domains:
  - "AI"
tags:
  - "foundations"
  - "mathematics"
  - "calculus"
  - "optimization"
  - "backpropagation"
---

Training an LLM minimizes a scalar empirical loss \( \mathcal{L}(\theta) \) over billions of parameters \( \theta \in \mathbb{R}^P \) across a high-dimensional, non-convex loss landscape. Efficient optimization relies on three mathematical pillars: **reverse-mode automatic differentiation** (backpropagation) to compute exact gradients in \( O(1) \) forward-pass multiples, **architectural gradient highways** (residual connections and normalization) to prevent Jacobian collapse, and **preconditioned adaptive optimizers** (AdamW) paired with warmup-decay schedules to navigate ill-conditioned curvature.

## Canonical Source (PDF)

Browse Ilya Loshchilov and Frank Hutter's [*Decoupled Weight Decay Regularization*](https://arxiv.org/abs/1711.05101) (ICLR 2019, `arXiv:1711.05101`), which formally derived **AdamW** — the standard optimizer for modern LLM pretraining. Use the arrows or `←` / `→` keys to navigate:

{{< pdf-slides src="/pdfs/loshchilov_2017_adamw.pdf" title="Decoupled Weight Decay Regularization — AdamW (Loshchilov & Hutter, 2017/2019)" aspect="17/22" >}}

## Formal Definitions

### 1. Gradients, Jacobians & Hessians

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

For an \( L \)-layer composition \( \mathcal{L} = f_L \circ f_{L-1} \circ \dots \circ f_1(x) \) with scalar output \( \mathcal{L} \in \mathbb{R} \), the **multivariable chain rule** gives the gradient with respect to intermediate activation \( h_k \) as a product of Jacobians:

$$
\frac{\partial \mathcal{L}}{\partial h_k} = \left( \frac{\partial \mathcal{L}}{\partial h_L} \right) J_{f_L}(h_{L-1}) \, J_{f_{L-1}}(h_{L-2}) \cdots J_{f_{k+1}}(h_k)
$$

Evaluating this product **right-to-left** (forward-mode) requires \( P \) passes; evaluating it **left-to-right** (reverse-mode / backpropagation) computes a sequence of **vector-Jacobian products (VJPs)** \( v^\top J_{f_k} \) in a single backward sweep costing at most \( \sim 2\text{--}3\times \) one forward pass, regardless of parameter count \( P \).

### 3. Vanishing/Exploding Gradients & Residual Highways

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

## Adaptive Optimizers & Learning Rate Schedules

### 1. Adam & Decoupled Weight Decay (AdamW)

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

Early in training, random initialization produces high-variance gradients and uncalibrated second-moment estimates \( v_t \). A **linear warmup** over \( T_w \) steps followed by **cosine annealing** to a floor \( \eta_{\min} \) stabilizes early optimization and enables fine convergence into flat minima:

$$
\eta(t) = \begin{cases}
\eta_{\max} \cdot \dfrac{t}{T_w}, & 0 \le t < T_w \\[6pt]
\eta_{\min} + \dfrac{1}{2}(\eta_{\max} - \eta_{\min})\!\left(1 + \cos\!\left(\pi \dfrac{t - T_w}{T - T_w}\right)\right), & T_w \le t \le T
\end{cases}
$$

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

Classic saturating activations (`sigmoid`, `tanh`) have derivatives that vanish away from zero, while `ReLU` has a zero derivative for all \( x < 0 \) ("dead neurons"). Modern LLM FFNs (e.g., SwiGLU / GeGLU) use smooth non-monotonic gates like **SiLU / Swish** (\( x \cdot \sigma(x) \)) whose derivative remains non-zero and smooth around the origin:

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

| Optimizer | Update Rule (Core) | Memory per Param | Key Strength / Limitation |
| --- | --- | --- | --- |
| **SGD** | \( \theta - \eta g_t \) | \( 1\times \) | Simple, strong implicit bias; sensitive to ill-conditioning |
| **SGD + Momentum** | \( v_t = \mu v_{t-1} + g_t \) | \( 2\times \) | Accelerates along consistent curvature directions |
| **Adam** | \( \theta - \eta \hat{m}_t / (\sqrt{\hat{v}_t} + \varepsilon) \) | \( 3\times \) | Coordinate-wise preconditioning; L2 regularization couples with \( \hat{v}_t \) |
| **AdamW** | \( (1 - \eta\lambda)\theta - \eta \hat{m}_t / (\sqrt{\hat{v}_t} + \varepsilon) \) | \( 3\times \) | Decoupled weight decay; standard for LLM pretraining |

## References & Provenance

| Type | Source | Link |
| --- | --- | --- |
| Canonical Paper (arXiv) | Ilya Loshchilov & Frank Hutter — *Decoupled Weight Decay Regularization* (ICLR 2019, arXiv:1711.05101) | [arXiv PDF](https://arxiv.org/pdf/1711.05101) / [arXiv Abstract](https://arxiv.org/abs/1711.05101) |
| Foundational Optimizer (arXiv) | Diederik P. Kingma & Jimmy Ba — *Adam: A Method for Stochastic Optimization* (ICLR 2015, arXiv:1412.6980) | [arXiv PDF](https://arxiv.org/pdf/1412.6980) |
| Wikipedia | Backpropagation, Stochastic gradient descent, Automatic differentiation, Hessian matrix | [Backpropagation](https://en.wikipedia.org/wiki/Backpropagation) / [SGD](https://en.wikipedia.org/wiki/Stochastic_gradient_descent) / [Autodiff](https://en.wikipedia.org/wiki/Automatic_differentiation) / [Hessian](https://en.wikipedia.org/wiki/Hessian_matrix) |
| Wolfram MathWorld (Mathematica) | Formal definitions of Jacobian, Hessian, and Method of Steepest Descent | [Jacobian](https://mathworld.wolfram.com/Jacobian.html) / [Hessian](https://mathworld.wolfram.com/Hessian.html) / [Steepest Descent](https://mathworld.wolfram.com/MethodofSteepestDescent.html) |
| Related Site Articles | Historical gradient descent and vanishing-gradient gating | [Gradient Descent (LeNet-5)](/ai/deep-learning/gradient-descent-mnist/) / [LSTM](/ai/deep-learning/lstm/) |
