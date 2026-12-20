---
title: "2018 ACM A.M. Turing Award: Yoshua Bengio, Geoffrey E. Hinton & Yann LeCun — Deep Learning"
linkTitle: "(2018) Bengio, Hinton & LeCun — Deep Learning"
weight: 2018
date: 2026-12-20
description: "How Yoshua Bengio, Geoffrey E. Hinton, and Yann LeCun established the conceptual and engineering breakthroughs that made deep neural networks the core engine of modern AI."
domains: ["Computer Science"]
tags: ["turing-award", "deep-learning", "neural-networks", "backpropagation", "ai"]
timeline:
  id: "turing-2018"
  timelines: ["turing"]
  date: "2018"
  display_date: "2018"
  era: "Deep Learning, Quantum, Hardware & Modern Computing (2016–2025)"
  milestone: "Bengio, Hinton & LeCun: Deep Neural Networks"
  builds_on: ["turing-1969", "turing-1975", "turing-2010", "turing-2011"]
---

## Executive Summary

During the "AI winters" of the 1990s and early 2000s, mainstream machine learning largely abandoned multi-layer neural networks in favor of hand-engineered features paired with convex methods such as support vector machines. **Yoshua Bengio**, **Geoffrey E. Hinton**, and **Yann LeCun** persisted in the conviction that intelligence requires learning **hierarchical distributed representations** directly from raw sensory data—pixels, waveforms, and text—rather than relying on human-crafted features.

Each laureate contributed an indispensable pillar to the modern deep learning stack:

- **Geoffrey E. Hinton** co-popularized **backpropagation** (1986) for training multi-layer networks, invented **Boltzmann machines** and **deep belief networks** (2006) that broke the myth that deep nets could not be trained, and led the 2012 **AlexNet** breakthrough on ImageNet using GPUs, ReLU activations, and dropout.
- **Yann LeCun** invented **Convolutional Neural Networks (CNNs)** and **LeNet** (1989–1998), introducing weight sharing, local receptive fields, and spatial pooling to achieve translation-invariant visual recognition—deploying systems that read millions of handwritten bank checks.
- **Yoshua Bengio** pioneered **neural probabilistic language models** (2003) that learned continuous word embeddings to overcome the curse of dimensionality, analyzed the vanishing/exploding gradient problem in recurrent networks, and co-invented the **attention mechanism** (Bahdanau, Cho & Bengio, 2014) that catalyzed the Transformer era.

Together, their work transformed computer vision, speech recognition, natural language processing, scientific discovery, and generative AI, earning them the **2018 ACM A.M. Turing Award**.

## Conceptual Architecture

```mermaid
flowchart LR
    X["Raw Input (Pixels, Audio, Tokens)"] --> L1["Low-Level Features (Edges, Phonemes, Embeddings)"]
    L1 --> L2["Mid-Level Compositional Representations"]
    L2 --> L3["High-Level Semantic Concepts"]
    L3 --> Y["Task Prediction / Generation"]
    Y -->|"Loss L(y, ŷ)"| BP["Backpropagation (Reverse-Mode AutoDiff)"]
    BP -->|"Gradient Descent Updates ∇θ L"| L1
    BP -->|"Gradient Descent Updates ∇θ L"| L2
    BP -->|"Gradient Descent Updates ∇θ L"| L3
```

## Original Paper (PDF)

Use the arrows, click the left/right edges of a page, or focus the viewer and press `←` / `→` to browse the original paper ([local PDF](/pdfs/turing_2018_bengio_hinton_lecun.pdf), [canonical PDF](https://hal.science/hal-04206682/file/Lecun2015.pdf)):

{{< pdf-slides src="/pdfs/turing_2018_bengio_hinton_lecun.pdf" title="Deep Learning (LeCun, Bengio & Hinton, 2015)" aspect="17/22" >}}

## Turing Lecture Slides (PDF)

Use the arrows, click the left/right edges of a slide, or focus the viewer and press `←` / `→` to browse Geoffrey Hinton's 2019 Turing Lecture presentation slides ([local slides PDF](/pdfs/turing_2018_bengio_hinton_lecun_slides.pdf), [canonical slides PDF](https://rse.org.uk/wp-content/uploads/2021/08/Hintons-Presentation_20190718.pdf)):

{{< pdf-slides src="/pdfs/turing_2018_bengio_hinton_lecun_slides.pdf" title="The Deep Learning Revolution (Geoffrey Hinton, 2019 Turing Lecture Slides)" aspect="16/9" >}}

## Core Technical & Mathematical Contributions

### 1. Backpropagation and Reverse-Mode Automatic Differentiation

For a deep neural network composing \(L\) parameterized layers \(\mathbf{h}^{(l)} = \sigma(\mathbf{W}^{(l)} \mathbf{h}^{(l-1)} + \mathbf{b}^{(l)})\) with scalar loss \(\mathcal{L}\), backpropagation (Rumelhart, Hinton & Williams, 1986) applies the multivariate chain rule recursively from output to input to compute exact parameter gradients in \(O(1)\) times the cost of a forward pass:

$$
\boldsymbol{\delta}^{(l)} = \frac{\partial \mathcal{L}}{\partial \mathbf{z}^{(l)}} = \left( (\mathbf{W}^{(l+1)})^\top \boldsymbol{\delta}^{(l+1)} \right) \odot \sigma'(\mathbf{z}^{(l)}), \qquad \frac{\partial \mathcal{L}}{\partial \mathbf{W}^{(l)}} = \boldsymbol{\delta}^{(l)} (\mathbf{h}^{(l-1)})^\top
$$

Combined with stochastic gradient descent (SGD) on mini-batches, this allows networks with millions or trillions of parameters to automatically discover task-optimal internal features without manual feature engineering.

### 2. Convolutional Neural Networks (CNNs) and Equivariance

LeCun's CNN architecture exploits the compositional and translation-invariant structure of natural signals by replacing dense matrix multiplications with discrete 2D convolutions using shared local kernels \(\mathbf{K}\):

$$
(\mathbf{I} * \mathbf{K})[i, j] = \sum_{u} \sum_{v} \mathbf{I}[i + u, j + v]\,\mathbf{K}[u, v]
$$

Weight sharing reduces parameter count by orders of magnitude compared to fully connected layers and provides built-in **translation equivariance**; interleaved pooling layers add local translation invariance, enabling deep visual hierarchies from edges to object parts to whole scenes.

### 3. Distributed Representations and Neural Language Models

In *A Neural Probabilistic Language Model* (2003), Bengio and colleagues showed how to escape the combinatorial explosion of discrete \(n\)-gram models by mapping each discrete word \(w_t \in \mathcal{V}\) to a dense continuous vector \(\mathbf{e}(w_t) \in \mathbb{R}^d\) and estimating conditional next-token probabilities via a neural network:

$$
P(w_t \mid w_{t-n+1}, \dots, w_{t-1}) = \operatorname{softmax}\!\left( \mathbf{U} \tanh\!\left( \mathbf{H} \left[ \mathbf{e}(w_{t-n+1}); \dots; \mathbf{e}(w_{t-1}) \right] + \mathbf{d} \right) + \mathbf{b} \right)
$$

Because semantically similar words occupy nearby regions in \(\mathbb{R}^d\), probability mass generalizes smoothly across unseen word combinations—the exact principle underpinning modern large language models.

### 4. Attention Mechanisms and Sequence Modeling

To overcome the fixed-width bottleneck of recurrent encoder-decoder models, Bahdanau, Cho, and Bengio (2014) introduced **additive neural attention**, allowing a decoder state \(\mathbf{s}_i\) to dynamically weight all encoder hidden states \(\mathbf{h}_j\):

$$
\alpha_{ij} = \frac{\exp(e_{ij})}{\sum_{k=1}^{T_x} \exp(e_{ik})}, \qquad \mathbf{c}_i = \sum_{j=1}^{T_x} \alpha_{ij} \mathbf{h}_j
$$

This content-addressable soft-lookup mechanism directly inspired the self-attention Transformer architecture (2017).

## Lasting Impact

- **End-to-End Representation Learning:** Replaced brittle, domain-specific feature pipelines across vision, speech, translation, robotics, and bioinformatics (such as AlphaFold).
- **Hardware-Software Co-Evolution:** The matrix-multiply regularity of deep networks catalyzed GPU computing, Tensor Cores, and dedicated AI accelerators.
- **Foundation Models & Generative AI:** Distributed embeddings, deep residual/convolutional backbones, and attention mechanisms form the direct substrate of modern multimodal foundation models.

## Primary References

- Yann LeCun, Yoshua Bengio, and Geoffrey Hinton, [*Deep Learning*](https://hal.science/hal-04206682), *Nature*, Vol. 521, No. 7553, pp. 436–444, May 2015.
- Yoshua Bengio, Yann LeCun, and Geoffrey Hinton, [*Deep Learning for AI*](https://dl.acm.org/doi/10.1145/3448250), *Communications of the ACM* (Turing Lecture), Vol. 64, No. 7, pp. 58–65, July 2021.
- David E. Rumelhart, Geoffrey E. Hinton, and Ronald J. Williams, [*Learning Representations by Back-Propagating Errors*](https://www.nature.com/articles/323533a0), *Nature*, Vol. 323, pp. 533–536, 1986.
- ACM A.M. Turing Award Citation: [Yoshua Bengio, Geoffrey E. Hinton, and Yann LeCun (2018)](https://amturing.acm.org/award_winners/hinton_4791679.cfm).
