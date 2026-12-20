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
    subgraph P1["Classical Mathematical Foundations (1928–1989)"]
        HA["1. Hartley's Transmission of<br/>Information (1928)"]
        KO["2. Kolmogorov's Axioms of<br/>Probability (1933)"]
        EY["3. Eckart–Young SVD<br/>(1936)"]
        SH["4. Shannon's Information<br/>Theory (1948)"]
        KL["5. Kullback–Leibler<br/>Divergence (1951)"]
        MP["6. Marchenko–Pastur<br/>Random Matrix Law (1967)"]
        VC["7. Vapnik–Chervonenkis<br/>Theory (1971)"]
        BP["8. Reverse-Mode Autodiff &<br/>Backpropagation (1986)"]
        CY["9. Universal Approximation<br/>Theorem (1989)"]
    end

    subgraph P2["Modern Deep Learning & LLM Theory"]
        PI["10. Probability &<br/>Information Theory (MDL)"]
        CO["11. Calculus, Backprop &<br/>Optimization (AdamW)"]
        RM["12. Random Matrix Theory &<br/>Signal Propagation (NTK/μP)"]
        SL["13. Statistical Learning &<br/>Generalization"]
        UA["14. Universal Approximation &<br/>Transformer Expressivity"]
        LA["15. Linear Algebra &<br/>Vector Spaces"]
        GP["16. Geometry, Symmetries &<br/>Positional Encodings (RoPE)"]
        SC["17. Scaling Laws &<br/>Statistical Mechanics"]
        JP["18. Pearl's Seven Tools of<br/>Causal Inference (2019)"]
    end

    subgraph DL["Landmark Architectures (ai/deep-learning)"]
        ATT["Attention Is All You Need"]
        GD["Gradient Descent (LeNet-5)"]
        LSTM["LSTM"]
        PERC["The Perceptron"]
    end

    HA --> SH
    KO --> SH
    KO --> KL
    KO --> MP
    KO --> VC
    EY --> MP
    EY --> CY
    EY --> LA
    SH --> KL
    SH --> PI
    SH --> SC
    KL --> PI
    MP --> RM
    VC --> SL
    BP --> CO
    CY --> UA
    LA --> GP
    PI --> SL
    PI --> SC
    CO --> RM
    SL --> SC
    KO --> JP
    VC --> JP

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
| 2 | [Kolmogorov's Axioms of Probability](/ai/foundations/kolmogorov-axioms-of-probability/) | Probability space \((\Omega, \mathcal{F}, P)\), \(\sigma\)-algebras, Lebesgue expectation, chain rule | Measure-theoretic foundation for autoregressive next-token factorization \(P(x_{1:T})\) |
| 3 | [Eckart–Young Low-Rank Approximation (SVD)](/ai/foundations/eckart-young-svd/) | Singular Value Decomposition \(A = U \Sigma V^\top\), spectral & Frobenius optimality of \(A_k\) | PCA, dense embeddings, LoRA low-rank adaptation, and KV-cache compression |
| 4 | [Shannon's Information Theory](/ai/foundations/shannon-information-theory/) | Shannon entropy, source coding, noisy-channel capacity, Shannon–Hartley, rate–distortion | Theoretical compression floor, representation capacity, and quantization |
| 5 | [Kullback–Leibler Divergence](/ai/foundations/kullback-leibler-divergence/) | Relative entropy \(D_{\mathrm{KL}}(P \,\|\, Q)\), Gibbs' inequality, forward vs. reverse KL asymmetry | Cross-entropy pretraining, VAE ELBO, distillation, and RLHF/PPO KL penalties |
| 6 | [Marchenko–Pastur Random Matrix Law](/ai/foundations/marchenko-pastur-law/) | Limiting sample-covariance eigenvalue density \(\rho_{\mathrm{MP}}(\lambda)\), bulk edges \([\lambda_-, \lambda_+]\) | Spectral noise baseline separating learned LLM weight spikes from random initialization |
| 7 | [Vapnik–Chervonenkis (VC) Theory](/ai/foundations/vapnik-chervonenkis-theory/) | Growth function \(\Pi_{\mathcal{H}}(n)\), shattering, VC dimension \(d_{\mathrm{VC}}\), uniform convergence | Classical generalization bounds and structural risk minimization baseline |
| 8 | [Reverse-Mode Autodiff & Backpropagation](/ai/foundations/reverse-mode-autodiff-backpropagation/) | Computational graphs, adjoints \(\delta^{(\ell)}\), vector–Jacobian products (VJPs), \(O(1)\) gradient cost | Core training engine (`autograd`) and activation checkpointing in deep Transformers |
| 9 | [Universal Approximation Theorem (Cybenko & Hornik)](/ai/foundations/universal-approximation-theorem-cybenko-hornik/) | Density of single-hidden-layer networks in \(C(I_n)\), Hahn–Banach & non-polynomial activations | Theoretical expressivity guarantee motivating deep architectures and depth separation |
| 10 | [Probability & Information Theory](/ai/foundations/probability-and-information-theory/) | Chain rule, MLE, entropy, KL divergence, MDL | Autoregressive next-token prediction as lossless compression |
| 11 | [Calculus & Optimization](/ai/foundations/calculus-backpropagation-and-optimization/) | Jacobians, VJPs, Hessians, AdamW, cosine schedules | Reverse-mode autodiff, residual gradient highways, stability |
| 12 | [Random Matrix Theory & Signal Propagation](/ai/foundations/random-matrix-theory-and-signal-propagation/) | Marchenko-Pastur law, variance scaling, NTK, \(\mu P\) | \(1/\sqrt{d_k}\) scaling, initialization, hyperparameter transfer |
| 13 | [Statistical Learning & Generalization](/ai/foundations/statistical-learning-and-generalization/) | ERM, VC/Rademacher/PAC-Bayes, double descent, implicit bias | Why overparameterized LLMs generalize without overfitting |
| 14 | [Universal Approximation & Expressivity](/ai/foundations/universal-approximation-and-expressivity/) | Density in \(C(K)\), depth separation, kernel operators, \(TC^0\) | Transformer sequence universality and Chain-of-Thought compute |
| 15 | [Linear Algebra & Vector Spaces](/ai/foundations/linear-algebra-and-vector-spaces/) | Inner products, projections, SVD, high-dimensional concentration | Token embeddings, \(Q/K/V\) subspaces, LoRA |
| 16 | [Geometry & Positional Structures](/ai/foundations/geometry-and-positional-structures/) | Permutation equivariance, Fourier bases, \(SO(2)\) rotations | Sinusoidal encodings, RoPE, LayerNorm hyperspheres |
| 17 | [Scaling Laws & Statistical Mechanics](/ai/foundations/scaling-laws-and-statistical-mechanics/) | Power laws, constrained optimization, Zipfian manifolds | Compute-optimal training (\(C \approx 6ND\)) and phase transitions |
| 18 | [Pearl's Seven Tools of Causal Inference](/ai/foundations/pearl-seven-tools-of-causal-inference/) | Ladder of Causation, SCMs \(M = \langle U, V, F \rangle\), do-calculus, counterfactuals | Limits of Rung 1 curve fitting, OOD robustness, mediation, and causal world models |
