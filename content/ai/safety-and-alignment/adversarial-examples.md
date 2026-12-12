---
title: "Adversarial Examples in Neural Networks (Szegedy 2013 & FGSM 2014)"
linkTitle: "(2013) Adversarial Examples & FGSM"
weight: 2013
date: 2026-12-12
description: "Deep dive into Szegedy et al. (2013) and Goodfellow et al. (2014, FGSM)—the foundational papers showing that imperceptible input perturbations reliably fool deep neural networks and transfer across architectures."
domains:
  - "AI"
  - "Software Security"
tags:
  - "ai-security"
  - "adversarial-ml"
  - "robustness"
  - "ai-safety"
timeline:
  id: "adversarial-examples-2013"
  timelines:
    - "safety-and-alignment"
  date: "2013-12"
  display_date: "Dec 2013"
  era: "Foundations of AI Safety & Adversarial ML"
  milestone: "Adversarial Examples in Neural Networks"
  builds_on: []
---

In December 2013, Christian Szegedy, Wojciech Zaremba, Ilya Sutskever, Joan Bruna, Dumitru Erhan, Ian Goodfellow, and Rob Fergus published [*Intriguing properties of neural networks*](https://arxiv.org/abs/1312.6199) ([arXiv PDF](https://arxiv.org/pdf/1312.6199), [local PDF](/pdfs/szegedy_2013_intriguing_properties_neural_networks.pdf)), demonstrating that deep neural networks can be reliably fooled by tiny, human-imperceptible input perturbations called **adversarial examples**. A year later, Ian Goodfellow, Jonathon Shlens, and Christian Szegedy followed up with [*Explaining and Harnessing Adversarial Examples*](https://arxiv.org/abs/1412.6572) ([arXiv PDF](https://arxiv.org/pdf/1412.6572), [local PDF](/pdfs/goodfellow_2014_adversarial_examples.pdf)), explaining this fragility through high-dimensional linearity and introducing the **Fast Gradient Sign Method (FGSM)** and **adversarial training**.

Together, these two papers launched modern **adversarial machine learning** and established a core security reality: high accuracy on i.i.d. test benchmarks does not imply robustness against worst-case or adversarially crafted inputs.

## Original Papers (PDF)

### Szegedy et al. (2013) — Intriguing Properties of Neural Networks

Use the arrows, click the left/right edges of a page, or focus the viewer and press `←` / `→` to read the [local copy of Szegedy et al. (2013)](/pdfs/szegedy_2013_intriguing_properties_neural_networks.pdf) ([arXiv PDF](https://arxiv.org/pdf/1312.6199)):

{{< pdf-slides src="/pdfs/szegedy_2013_intriguing_properties_neural_networks.pdf" title="Intriguing properties of neural networks (Szegedy et al., 2013)" aspect="17/22" >}}

### Goodfellow et al. (2014) — Explaining and Harnessing Adversarial Examples (FGSM)

Use the arrows, click the left/right edges of a page, or focus the viewer and press `←` / `→` to read the [local copy of Goodfellow et al. (2014)](/pdfs/goodfellow_2014_adversarial_examples.pdf) ([arXiv PDF](https://arxiv.org/pdf/1412.6572)):

{{< pdf-slides src="/pdfs/goodfellow_2014_adversarial_examples.pdf" title="Explaining and Harnessing Adversarial Examples (Goodfellow et al., 2014)" aspect="17/22" >}}

## Simplified in Plain English

A vision model trained to distinguish pandas, school buses, and ostriches might achieve superhuman accuracy on normal photographs—yet adding a faint, carefully computed layer of pixel noise invisible to human eyes can make it classify a panda as a gibbon with 99.3% confidence.

- **Not just overfitting:** Early intuition blamed extreme nonlinearity or insufficient regularization. Goodfellow et al. showed the opposite: modern networks (ReLUs, LSTMs, linear layers) behave **too linearly** in high-dimensional spaces.
- **Small per-pixel nudges accumulate:** If an image has tens of thousands of pixels, nudging every pixel by a tiny amount \(\epsilon\) in the sign direction of the weight vector multiplies out to a massive shift in the dot product \(w^\top \tilde{x}\).
- **Attacks transfer across models:** An adversarial image crafted against one neural network frequently fools a completely different architecture trained on a different subset of data—enabling black-box attacks without access to target weights.

## Core Formulations

### 1. Box-Constrained L-BFGS Attack (Szegedy et al., 2013)

Given an input \(x \in [0, 1]^m\), classifier \(f\), and target wrong label \(l \neq f(x)\), Szegedy et al. framed finding the smallest adversarial perturbation \(r\) as a constrained optimization problem, relaxed using a penalty constant \(c > 0\):

$$
\min_{r} \; c \cdot \|r\|_2 + \operatorname{loss}_f(x + r, l) \quad \text{subject to} \quad x + r \in [0, 1]^m
$$

Using box-constrained L-BFGS with line search over \(c\), they found minimal perturbations that flipped predictions across AlexNet, QuocNet, and MNIST classifiers—and observed that **cross-model** and **cross-training-set** transfer rates were surprisingly high.

### 2. The Linear Hypothesis & FGSM (Goodfellow et al., 2014)

Consider a linear dot product \(w^\top \tilde{x} = w^\top x + w^\top \eta\) where \(\tilde{x} = x + \eta\) and \(\|\eta\|_\infty \le \epsilon\). Choosing \(\eta = \epsilon \cdot \operatorname{sign}(w)\) maximizes the activation change under the \(\ell_\infty\) constraint:

$$
w^\top \eta = \epsilon \cdot \|w\|_1 = \epsilon m \bar{w}
$$

When the input dimension \(m\) is large (e.g., \(224 \times 224 \times 3 = 150{,}528\)), even an imperceptible \(\epsilon\) smaller than one 8-bit pixel quantization step can overwhelm the clean signal.

Linearizing the loss \(J(\theta, x, y)\) around the current input \(x\) yields the single-step **Fast Gradient Sign Method (FGSM)**:

$$
x_{\text{adv}} = x + \epsilon \cdot \operatorname{sign}\!\left(\nabla_x J(\theta, x, y)\right)
$$

```mermaid
flowchart LR
    X["Clean Input x (e.g. Panda)"] --> F["Model Forward Pass & Loss J(theta, x, y)"]
    F --> G["Compute Input Gradient grad_x J"]
    G --> S["Take Sign & Scale: eta = eps * sign(grad_x J)"]
    X --> ADD["Adversarial Input x_adv = x + eta"]
    S --> ADD
    ADD --> M["Target Model (or Black-Box Model) -> High-Confidence Misclassification"]
```

### 3. Adversarial Training Objective

Goodfellow et al. also showed that injecting FGSM examples into training acts as a regularizer and directly improves robustness by minimizing a blended objective:

$$
\tilde{J}(\theta, x, y) = \alpha J(\theta, x, y) + (1 - \alpha) J\!\left(\theta, x + \epsilon \cdot \operatorname{sign}\!\left(\nabla_x J(\theta, x, y)\right), y\right)
$$

## Key Findings & Comparison

| Dimension | Szegedy et al. (2013) | Goodfellow et al. (2014, FGSM) |
| --- | --- | --- |
| **Optimization Method** | Iterative box-constrained L-BFGS | Single-step gradient sign (`O(1)` backward pass) |
| **Perturbation Norm** | \(\ell_2\) distance minimization | \(\ell_\infty\) bounded perturbation (\(\lVert \eta \rVert_\infty \le \epsilon\)) |
| **Theoretical Explanation** | Low-probability "blind spots" dense in input space | High-dimensional local linearity of modern architectures |
| **Transferability Finding** | Adversarial examples transfer across models and training splits | Models trained on similar tasks learn aligned linear directions |
| **Defense Contribution** | Identified that feeding adversarial examples back improves generalization | Formalized scalable **adversarial training** as a practical defense |

## Practical Takeaways

- **Benchmark accuracy is not security:** Standard validation error measures average-case i.i.d. behavior, whereas attackers optimize for worst-case inputs.
- **Transferability breaks security-by-obscurity:** Hiding model weights does not prevent evasion attacks because adversaries can optimize perturbations on surrogate open models—the exact mechanism later exploited in [Universal & Transferable LLM Jailbreaks (GCG)](/ai/safety-and-alignment/universal-jailbreaks-gcg/).
- **Foundation of AI threat modeling:** Evasion attacks introduced here became core tactics in [MITRE ATLAS](/ai/safety-and-alignment/mitre-atlas/) and motivated supply-chain poisoning research such as [BadNets & Neural Network Backdoors](/ai/safety-and-alignment/badnets-neural-network-backdoors/).

## References & Provenance

| Type | Source | Link |
| --- | --- | --- |
| Primary Paper (2013) | Szegedy et al. — *Intriguing properties of neural networks* (`arXiv:1312.6199`) | [arXiv Abstract](https://arxiv.org/abs/1312.6199) / [arXiv PDF](https://arxiv.org/pdf/1312.6199) |
| Local PDF Copy (2013) | Repository-hosted PDF embedded via `pdf-slides` viewer | [Local PDF](/pdfs/szegedy_2013_intriguing_properties_neural_networks.pdf) |
| Companion Paper (2014) | Goodfellow, Shlens, Szegedy — *Explaining and Harnessing Adversarial Examples* (`arXiv:1412.6572`) | [arXiv Abstract](https://arxiv.org/abs/1412.6572) / [arXiv PDF](https://arxiv.org/pdf/1412.6572) |
| Local PDF Copy (2014) | Repository-hosted PDF embedded via `pdf-slides` viewer | [Local PDF](/pdfs/goodfellow_2014_adversarial_examples.pdf) |
| Downstream Lineage | Discrete adversarial suffixes against aligned LLMs | [Universal Jailbreaks (GCG)](/ai/safety-and-alignment/universal-jailbreaks-gcg/) |
