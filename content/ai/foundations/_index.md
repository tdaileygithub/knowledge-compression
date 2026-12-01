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

## Curriculum & Concept Map

Each article pairs formal mathematical definitions with direct connections to Transformer architectures, training dynamics, and scaling behavior:

```mermaid
flowchart TB
    subgraph P1["Core Mathematical Pillars"]
        LA["1. Linear Algebra &<br/>Vector Spaces"]
        PI["2. Probability &<br/>Information Theory"]
        CO["3. Calculus, Backprop &<br/>Optimization"]
        SL["4. Statistical Learning &<br/>Generalization"]
    end

    subgraph P2["Advanced LLM Theory"]
        UA["5. Universal Approximation &<br/>Transformer Expressivity"]
        GP["6. Geometry, Symmetries &<br/>Positional Encodings"]
        RM["7. Random Matrix Theory &<br/>Signal Propagation"]
        SC["8. Scaling Laws &<br/>Statistical Mechanics"]
    end

    subgraph DL["Landmark Architectures (ai/deep-learning)"]
        ATT["Attention Is All You Need"]
        GD["Gradient Descent (LeNet-5)"]
        LSTM["LSTM"]
        PERC["The Perceptron"]
    end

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
| 1 | [Linear Algebra & Vector Spaces](/ai/foundations/linear-algebra-and-vector-spaces/) | Inner products, projections, SVD, high-dimensional concentration | Token embeddings, \(Q/K/V\) subspaces, LoRA |
| 2 | [Probability & Information Theory](/ai/foundations/probability-and-information-theory/) | Chain rule, MLE, entropy, KL divergence, MDL | Autoregressive next-token prediction as lossless compression |
| 3 | [Calculus & Optimization](/ai/foundations/calculus-backpropagation-and-optimization/) | Jacobians, VJPs, Hessians, AdamW, cosine schedules | Reverse-mode autodiff, residual gradient highways, stability |
| 4 | [Statistical Learning & Generalization](/ai/foundations/statistical-learning-and-generalization/) | ERM, VC/Rademacher/PAC-Bayes, double descent, implicit bias | Why overparameterized LLMs generalize without overfitting |
| 5 | [Universal Approximation & Expressivity](/ai/foundations/universal-approximation-and-expressivity/) | Density in \(C(K)\), depth separation, kernel operators, \(TC^0\) | Transformer sequence universality and Chain-of-Thought compute |
| 6 | [Geometry & Positional Structures](/ai/foundations/geometry-and-positional-structures/) | Permutation equivariance, Fourier bases, \(SO(2)\) rotations | Sinusoidal encodings, RoPE, LayerNorm hyperspheres |
| 7 | [Random Matrix Theory & Signal Propagation](/ai/foundations/random-matrix-theory-and-signal-propagation/) | Marchenko-Pastur law, variance scaling, NTK, \(\mu P\) | \(1/\sqrt{d_k}\) scaling, initialization, hyperparameter transfer |
| 8 | [Scaling Laws & Statistical Mechanics](/ai/foundations/scaling-laws-and-statistical-mechanics/) | Power laws, constrained optimization, Zipfian manifolds | Compute-optimal training (\(C \approx 6ND\)) and phase transitions |
