---
title: "Foundations"
linkTitle: "Foundations"
weight: 10
description: "Foundational mathematical theories underpinning LLM-based deep learning: linear algebra, probability, information theory, optimization, statistical learning, expressivity, geometry, random matrix theory, and scaling laws."
domains:
  - "AI"
tags:
  - "foundations"
  - "machine-learning"
  - "mathematics"
---

Modern large language models (LLMs) sit at the intersection of classical applied mathematics and high-dimensional statistical theory. This section develops the formal definitions, theorems, interactive visualizations, and canonical primary literature behind every layer of the modern deep learning stack.

For a chronological view of how these mathematical pillars evolved and connect, explore the [Foundations Timeline](/ai/foundations/timeline/).

## Curriculum & Concept Map

Each article pairs formal mathematical definitions with direct connections to Transformer architectures, training dynamics, and scaling behavior:

```mermaid
flowchart TB
    subgraph P1["Core Mathematical Pillars"]
        HA["1. Hartley's Transmission of<br/>Information (1928)"]
        SH["2. Shannon's Information<br/>Theory (1948)"]
        LA["3. Linear Algebra &<br/>Vector Spaces"]
        PI["4. Probability &<br/>Information Theory"]
        CO["5. Calculus, Backprop &<br/>Optimization"]
        SL["6. Statistical Learning &<br/>Generalization"]
    end

    subgraph P2["Advanced LLM Theory"]
        UA["7. Universal Approximation &<br/>Transformer Expressivity"]
        GP["8. Geometry, Symmetries &<br/>Positional Encodings"]
        RM["9. Random Matrix Theory &<br/>Signal Propagation"]
        SC["10. Scaling Laws &<br/>Statistical Mechanics"]
    end

    subgraph DL["Landmark Architectures (ai/deep-learning)"]
        ATT["Attention Is All You Need"]
        GD["Gradient Descent (LeNet-5)"]
        LSTM["LSTM"]
        PERC["The Perceptron"]
    end

    HA --> SH
    SH --> PI
    SH --> SC
    LA --> GP
    LA --> RM
    LA --> UA
    PI --> SC
    PI --> SL
    CO --> RM
    CO --> SL
    SL --> SC

    LA -.-> ATT
    CO -.-> GD
    CO -.-> LSTM
    SL -.-> PERC
    GP -.-> ATT
```

## Reading Order

| # | Article | Core Mathematical Objects | Primary LLM Connection |
| --- | --- | --- | --- |
| 1 | [Hartley's Transmission of Information](/ai/foundations/hartley-transmission-of-information/) | Logarithmic information \(H = n \log s\), Hartley entropy, bandwidth–time law \(H \propto B \cdot T\) | Uniform vocabulary capacity (\(\log_2 \lvert V \rvert\)) and physical precursor to Shannon entropy |
| 2 | [Shannon's Information Theory](/ai/foundations/shannon-information-theory/) | Shannon entropy, source coding, noisy-channel capacity, Shannon–Hartley, rate–distortion | Theoretical compression floor, representation capacity, and quantization |
| 3 | [Linear Algebra & Vector Spaces](/ai/foundations/linear-algebra-and-vector-spaces/) | Inner products, projections, SVD, high-dimensional concentration | Token embeddings, \(Q/K/V\) subspaces, LoRA |
| 4 | [Probability & Information Theory](/ai/foundations/probability-and-information-theory/) | Chain rule, MLE, entropy, KL divergence, MDL | Autoregressive next-token prediction as lossless compression |
| 5 | [Calculus & Optimization](/ai/foundations/calculus-backpropagation-and-optimization/) | Jacobians, VJPs, Hessians, AdamW, cosine schedules | Reverse-mode autodiff, residual gradient highways, stability |
| 6 | [Statistical Learning & Generalization](/ai/foundations/statistical-learning-and-generalization/) | ERM, VC/Rademacher/PAC-Bayes, double descent, implicit bias | Why overparameterized LLMs generalize without overfitting |
| 7 | [Universal Approximation & Expressivity](/ai/foundations/universal-approximation-and-expressivity/) | Density in \(C(K)\), depth separation, kernel operators, \(TC^0\) | Transformer sequence universality and Chain-of-Thought compute |
| 8 | [Geometry & Positional Structures](/ai/foundations/geometry-and-positional-structures/) | Permutation equivariance, Fourier bases, \(SO(2)\) rotations | Sinusoidal encodings, RoPE, LayerNorm hyperspheres |
| 9 | [Random Matrix Theory & Signal Propagation](/ai/foundations/random-matrix-theory-and-signal-propagation/) | Marchenko-Pastur law, variance scaling, NTK, \(\mu P\) | \(1/\sqrt{d_k}\) scaling, initialization, hyperparameter transfer |
| 10 | [Scaling Laws & Statistical Mechanics](/ai/foundations/scaling-laws-and-statistical-mechanics/) | Power laws, constrained optimization, Zipfian manifolds | Compute-optimal training (\(C \approx 6ND\)) and phase transitions |
