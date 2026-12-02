---
title: "The Llama 3 Herd of Models: Open-Weight Frontier Scaling"
linkTitle: "(2024) Llama 3"
weight: 2024
date: 2026-12-01
description: "Summary of Meta's 2024 paper introducing the Llama 3 herd of models (8B, 70B, and 405B), detailing its dense Transformer architecture, 15.6T-token pre-training, 16K H100 GPU cluster, training hours, estimated costs, and post-training alignment."
domains:
  - "AI"
tags:
  - "llm"
  - "transformers"
  - "deep-learning"
  - "architectures"
  - "scaling"
  - "infrastructure"
  - "open-weights"
timeline:
  id: "llama-3-2024"
  timelines:
    - "deep-learning"
  date: "2024-07"
  display_date: "Jul 2024"
  era: "Transformers & Foundation Models"
  milestone: "The Llama 3 Herd of Models (405B)"
  builds_on:
    - "transformer-2017"
    - "scaling-laws-gpt3-2020"
    - "instructgpt-rlhf-2022"
---

Meta AI introduced the **Llama 3** family of foundation models in [*The Llama 3 Herd of Models*](https://ai.meta.com/research/publications/the-llama-3-herd-of-models/) (July 2024; [arXiv:2407.21783 PDF](https://arxiv.org/pdf/2407.21783), [local PDF](/pdfs/llama_3_herd_of_models.pdf)). Spanning **8B**, **70B**, and a flagship **405B** dense parameter scale, Llama 3 natively supports multilinguality, coding, reasoning, tool use, and a **128K-token** context window.

Trained on approximately **15.6 trillion tokens** with \( 3.8 \times 10^{25} \) FLOPs of pre-training compute—nearly \( 50\times \) more compute than Llama 2—Llama 3 405B was the first openly available weight release to rival leading proprietary frontier models across general knowledge, mathematics, and code generation, while also demonstrating compositional multimodal extensions for image, video, and speech understanding.

## Original Paper (PDF)

Use the arrows, click the left/right edges of a page, or focus the viewer and press `←` / `→` to read Meta's [original July 2024 technical report](/pdfs/llama_3_herd_of_models.pdf) ([arXiv mirror](https://arxiv.org/pdf/2407.21783)):

{{< pdf-slides src="/pdfs/llama_3_herd_of_models.pdf" title="The Llama 3 Herd of Models (Meta, 2024)" aspect="17/22" >}}

## GPU Cluster, Training Hours & Cost Breakdown

A defining contribution of the Llama 3 report is its unusually candid engineering account of training a 405B dense model at production scale—covering cluster hardware, interconnect topology, storage bandwidth, hardware failure rates, cumulative GPU hours, and energy footprint.

### Cluster Size, Networking & Storage

Meta built two custom-engineered **24,576-GPU NVIDIA H100** training clusters and dedicated up to **16,384 NVIDIA H100 80GB SXM5 GPUs** (700 W TDP per GPU) to the flagship 405B pre-training run:

- **Compute nodes (Grand Teton):** Custom Open Compute Project (OCP) **Grand Teton** servers, each integrating **8 H100 GPUs** and **2 CPUs** connected intra-node via high-bandwidth NVLink and NVSwitch fabrics.
- **Inter-node networking (400 Gbps):** The 405B cluster ran over an **RDMA over Converged Ethernet (RoCE)** fabric built with Arista 7800 spine switches and Minipack2 OCP rack switches delivering **400 Gbps** per GPU; smaller Llama 3 models trained on a parallel **400 Gbps NVIDIA Quantum-2 InfiniBand** cluster.
- **Orchestration & storage:** Jobs were scheduled globally via **MAST** and backed by Meta's **Tectonic** distributed file system—**240 PB** of flash capacity across **7,500 SSD servers**, sustaining **2 TB/s** and peaking at **7 TB/s** to absorb bursty checkpoint writes (1 MB to 4 GB per GPU).
- **4D parallelism & utilization:** Training combined **Tensor Parallelism (TP)**, **Context Parallelism (CP)**, **Pipeline Parallelism (PP)**, and **Data Parallelism (DP / FSDP)** to sustain **~38–43% Model FLOPs Utilization (MFU)**, or roughly **400 TFLOPS per H100 GPU**.

```mermaid
flowchart TB
    SCHED["MAST Global Scheduler"] --> CLUSTER

    subgraph CLUSTER["Production Training Cluster (16,384 × NVIDIA H100 80GB)"]
        direction TB
        NODE["Grand Teton Server Node (8 × H100 via NVLink)"]
        FABRIC["400 Gbps RoCE / InfiniBand RDMA Fabric"]
        PARA["4D Parallelism: TP × CP × PP × DP (FSDP) (~400 TFLOPS/GPU)"]
        NODE --> FABRIC --> PARA
    end

    CLUSTER <-->|"2 TB/s sustained / 7 TB/s peak checkpoints"| STORAGE["Tectonic Distributed Storage (240 PB across 7,500 SSD servers)"]
```

### Training Hours, Compute & Carbon Footprint

Meta's official model card and paper report **39.3 million cumulative H100 GPU hours** across the core Llama 3 / 3.1 text model suite:

| Model Variant | Training Hardware | Cumulative GPU Hours | Pre-Training Compute (FLOPs) | Location-Based Emissions | Market-Based Emissions |
| --- | --- | --- | --- | --- | --- |
| **Llama 3 8B** | H100-80GB (700 W TDP) | 1.46M | ~\( 7.5 \times 10^{23} \) | ~420 tCO₂eq | 0 tCO₂eq |
| **Llama 3 70B** | H100-80GB (700 W TDP) | 7.00M | ~\( 6.6 \times 10^{24} \) | ~2,040 tCO₂eq | 0 tCO₂eq |
| **Llama 3 405B** | H100-80GB (700 W TDP) | **30.84M** | **\( 3.8 \times 10^{25} \)** | **~8,930 tCO₂eq** | **0 tCO₂eq** |
| **Total (Suite)** | **16K–24K H100 Clusters** | **39.30M** | — | **11,390 tCO₂eq** | **0 tCO₂eq** |

*Note: Meta matches 100% of its data center electricity consumption with renewable energy purchases, resulting in 0 tCO₂eq market-based emissions.*

### Wall-Clock Duration & Operational Reliability

At 16,384 GPUs, 30.84M GPU hours corresponds to roughly **78 days of continuous full-cluster compute** (spread over several months of multi-stage pre-training, annealing, and long-context extension). In a representative **54-day snapshot** of 405B pre-training, Meta logged:

- **466 total job interruptions:** 47 planned maintenance stops (firmware/kernel updates, dataset updates) and **419 unexpected interruptions**—averaging roughly **one unexpected failure every 3 hours**.
- **Failure root causes:** Approximately **78%** of unexpected interruptions were caused by hardware faults, with **faulty GPUs and HBM3 memory errors** alone accounting for nearly **59%** of all unplanned stops.
- **>90% effective training time:** Automated fault detection, host-level health checks, rapid isolation of bad nodes, and fast checkpoint restoration kept synchronous training utilization above **90%** despite frequent component failures.

### Estimated Training & Infrastructure Costs

Meta does not publish internal dollar accounting for Llama 3. However, combining the reported **39.3M H100 GPU hours** (30.84M for 405B), **700 W GPU TDP**, and **16K–24K H100 cluster scale** yields transparent order-of-magnitude cost estimates:

| Cost Dimension | Basis / Assumptions | Estimated Range (405B Only) | Estimated Range (Full 8B/70B/405B Suite) |
| --- | --- | --- | --- |
| **Cloud Compute Equivalent** | Market H100 rental at $2.00–$3.00 / GPU-hr | $62M – $93M | $79M – $118M |
| **Direct Electricity (GPU + Overhead)** | 700 W/GPU × ~1.3–1.5× host/network/PUE factor at $0.06–$0.10/kWh | $1.7M – $3.2M (~28–32 GWh) | $2.1M – $4.1M (~35–41 GWh) |
| **Cluster CapEx (16K–24K H100s)** | Hardware, Grand Teton servers, 400G RoCE/IB switches, 240 PB storage | — | $400M – $750M+ (shared multi-year asset) |

Two important caveats apply to frontier training economics (see [Cost of Training Deep Learning Models](/ai/deep-learning/cost-of-training/) for how Llama 3 compares across eras):

1. **Cluster CapEx is amortized, not single-run:** A $400M–$750M+ H100 cluster operates over a 3–5 year lifecycle across many research programs, post-training runs, and internal workloads—not solely a single Llama 3 run.
2. **R&D and ablation multiplier:** The 39.3M GPU-hour figure reflects the final training runs for the released models. Scaling-law sweeps, data-filtering classifiers, synthetic data generation, architecture ablations, and iterative post-training add substantial compute overhead beyond the headline final-run cost.

## Architecture & Scaling Laws

Rather than adopting a Mixture-of-Experts (MoE) architecture, Meta deliberately chose a **standard dense decoder-only Transformer** to maximize training stability at 405B scale. Key architectural refinements over Llama 2 include:

- **Grouped-Query Attention (GQA):** All three sizes use **8 key-value heads** shared across 32, 64, or 128 query heads, reducing KV-cache memory bandwidth and accelerating long-context decoding.
- **SwiGLU Feed-Forward Networks:** Gated linear units with SiLU activation and widened inner dimensions.
- **Extended RoPE & 128K context:** Rotary Position Embeddings with base frequency raised to \( \theta = 500{,}000 \) to support 128K-token sequences cleanly.
- **128K tiktoken vocabulary:** Expanded from 32K (Llama 2) to **128,256 tokens** (100K tiktoken base + 28K extra multilingual tokens), improving compression rates from ~3.17 to ~3.94 characters per token on English text.

### Model Configurations (Table 3)

| Specification | Llama 3 (8B) | Llama 3 (70B) | Llama 3 (405B) |
| --- | --- | --- | --- |
| **Layers (\( L \))** | 32 | 80 | 126 |
| **Model dimension (\( d_{\text{model}} \))** | 4,096 | 8,192 | 16,384 |
| **FFN inner dimension (\( d_{ff} \))** | 14,336 | 28,672 | 53,248 |
| **Query attention heads** | 32 | 64 | 128 |
| **Key-Value heads (GQA)** | 8 | 8 | 8 |
| **Vocabulary size** | 128,256 | 128,256 | 128,256 |
| **Context window** | 128K | 128K | 128K |
| **RoPE base frequency (\( \theta \))** | 500,000 | 500,000 | 500,000 |

### IsoFLOPs Scaling Laws

To size the flagship model before committing tens of millions of GPU hours, Meta fit **IsoFLOPs scaling curves** across compute budgets from \( 6 \times 10^{18} \) to \( 10^{22} \) FLOPs, modeling compute-optimal token count \( N^*(C) = A C^{\alpha} \) with \( \alpha \approx 0.53 \). Extrapolating to the flagship budget of \( C = 3.8 \times 10^{25} \) FLOPs predicted a compute-optimal configuration of **~402B parameters** trained on **~16.55T tokens**, directly motivating the 405B model trained on ~15.6T tokens. Meanwhile, the 8B and 70B models were intentionally **over-trained far past Chinchilla compute-optimality** to maximize inference-time quality per parameter.

## Model Layers & Notable Design Choices

End-to-end, a Llama 3 model consists of an **input token embedding**, a stack of \( L \) identical **pre-norm decoder blocks** (32, 80, or 126 layers), a **final RMSNorm**, and an **untied linear LM head** projecting back to the 128,256-token vocabulary.

```mermaid
flowchart TB
    TOK["Input Token IDs (128,256 vocab)"] --> EMB["Token Embedding (d_model)"]

    subgraph BLOCK["Decoder Layer × L (32 / 80 / 126)"]
        direction TB
        N1["Pre-RMSNorm"] --> GQA["Causal Grouped-Query Attention (8 KV heads, RoPE θ = 500,000, doc-boundary mask)"]
        GQA --> ADD1["Residual Add (+)"]
        ADD1 --> N2["Pre-RMSNorm"]
        N2 --> FFN["SwiGLU Feed-Forward Network (W_gate, W_up, W_down — bias-free)"]
        FFN --> ADD2["Residual Add (+)"]
    end

    EMB --> N1
    ADD2 --> FN["Final RMSNorm"]
    FN --> HEAD["Untied LM Head (d_model → 128,256)"]
    HEAD --> SM["Softmax → Next-Token Probabilities"]
```

### Anatomy of Each Layer

1. **Input Token Embedding (Untied):** Maps each token ID in the 128,256-token tiktoken vocabulary to a dense vector of size \( d_{\text{model}} \) (4,096 / 8,192 / 16,384). Unlike smaller models that tie input and output embedding matrices, Llama 3 keeps them **untied** across all three sizes—adding ~2.1B parameters per matrix at 405B scale.
2. **Pre-RMSNorm:** Before both attention and FFN sublayers, activations are normalized using Root Mean Square Layer Normalization (no mean subtraction, no bias, learnable gain \( \gamma \)):

$$
\mathrm{RMSNorm}(x) = \frac{x}{\sqrt{\frac{1}{d_{\text{model}}}\sum_{i=1}^{d_{\text{model}}} x_i^2 + \varepsilon}} \odot \gamma
$$

3. **Causal Grouped-Query Self-Attention (GQA) with RoPE:** Bias-free projections (`W_q`, `W_k`, `W_v`, `W_o`) split the hidden state into heads of fixed dimension \( d_h = 128 \) across all model sizes. Rotary Position Embeddings (RoPE, \( \theta = 500{,}000 \)) rotate \( Q \) and \( K \) vectors before scaled dot-product attention, and the output is added back to the residual stream.
4. **SwiGLU Feed-Forward Network (FFN):** Each layer ends with a gated three-matrix MLP (`W_gate`, `W_up`, `W_down`, all bias-free) with SiLU activation:

$$
\mathrm{SwiGLU}(x) = \left(\mathrm{SiLU}(x W_{\text{gate}}) \odot (x W_{\text{up}})\right) W_{\text{down}}
$$

   The inner dimension \( d_{ff} \) uses a widened 1.3× multiplier over the standard \( \frac{8}{3} d_{\text{model}} \) SwiGLU rule, rounded to multiples of 1,024 for tensor-core alignment (14,336 for 8B; 28,672 for 70B; 53,248 for 405B).

5. **Final RMSNorm & LM Head:** After the last decoder layer, a final RMSNorm feeds the untied linear projection that produces next-token logits.

### What Is Unique About Llama 3's Architecture?

While Llama 3 intentionally stays close to the standard decoder-only Transformer, several subtle layer-level and systems co-design choices distinguish it from both Llama 2 and competing frontier models:

- **Why 126 layers instead of 128 (pipeline-parallelism co-design):** The 405B model's unusual depth of **126 layers** is a direct hardware/parallelism optimization for 16-stage Pipeline Parallelism (\( \text{PP} = 16 \)). Meta removed one Transformer layer from the first pipeline stage (which carries the large 128K-vocab input embedding) and one from the last stage (which carries the untied LM head and cross-entropy loss), yielding \( 16 \times 8 - 2 = 126 \) layers so memory and compute stay balanced across all 16 stages.
- **Deliberate dense stability over Mixture-of-Experts (MoE):** Rather than introducing sparse routing layers, auxiliary load-balancing losses, and all-to-all token-dispatch bottlenecks, Meta kept every layer dense—trading inference sparsity for predictable scaling and stability across 16,384 GPUs.
- **Constant 8 KV heads & \( d_h = 128 \) across a \( 50\times \) parameter span:** Holding KV heads fixed at 8 while scaling query heads from 32 → 64 → 128 pushes the GQA sharing ratio from **4:1** (8B) to **8:1** (70B) to **16:1** (405B). At 405B scale and 128K context, this cuts KV-cache memory by **\( 16\times \)** compared to standard multi-head attention.
- **Document-boundary attention masking:** During pre-training, multiple documents are packed into a single sequence for GPU utilization, and the causal attention mask explicitly **blocks tokens from attending across document boundaries**. This prevents spurious cross-document dependencies and proved particularly helpful during long-context (128K) extension.
- **Compositional cross-attention layers for multimodality:** Rather than modifying core text layers for vision and speech, Meta freezes the Llama 3 text backbone and inserts **gated cross-attention layers** every fourth self-attention layer for image inputs (and additional video cross-attention layers before every fourth image cross-attention layer), preserving text-only benchmark performance with zero degradation.
- **Bias-free, FP8-quantization-friendly layout:** Every linear projection omits additive biases and dropout. For 405B inference, Meta showed that most inner FFN and attention GEMMs quantize cleanly to **FP8** with minimal accuracy loss, provided the most sensitive layers—specifically the **first and last Transformer layers**, plus the embedding and LM head—remain in higher BF16 precision.

## Pre-Training & Post-Training Pipeline

### Data Curation & Three-Stage Pre-Training

Meta assembled a **15.6T-token** multilingual corpus using heuristic filtering, deduplication, and model-based quality classifiers (including Llama 2-powered classifiers). The final pre-training mix comprised roughly **50% general knowledge**, **25% mathematical and reasoning tokens**, **17% code**, and **8% multilingual tokens**, executed across three stages:

1. **Initial pre-training (8K context):** Bulk next-token prediction with a cosine learning-rate schedule and document-boundary attention masking (preventing cross-document attention within packed sequences).
2. **Long-context pre-training (up to 128K):** Six progressive stages increasing context length from 8K to 128K over **~800B tokens** while monitoring both short-context retention and needle-in-a-haystack retrieval.
3. **Annealing:** Linear learning-rate decay to zero over the final **~40M tokens** upsampled heavily toward high-quality mathematical, coding, and reasoning data, yielding measurable gains on downstream benchmarks.

### Post-Training Alignment & Multimodal Exploration

Post-training followed **six iterative rounds** combining:

- **Reward Modeling (RM):** Trained on human preference annotations comparing edited and ranked model responses.
- **Supervised Fine-Tuning (SFT) & Rejection Sampling (RS):** Sampling multiple candidates per prompt from the latest checkpoint and filtering with the reward model and execution-based verifiers (for code and math).
- **Direct Preference Optimization (DPO):** Preferred over PPO for stability and lower compute overhead at 405B scale, using the latest preference data collected from each prior round.

The paper also demonstrates a **compositional multimodal approach**—attaching separately trained image, video, and speech encoders to the frozen Llama 3 text backbone via cross-attention or projection adapters—preserving text capabilities while enabling visual and audio reasoning.

## Key Benchmark Results

On standard post-trained evaluations, **Llama 3.1 405B Instruct** matched or narrowed the gap to leading closed-weight models of its generation (GPT-4, GPT-4o, Claude 3.5 Sonnet):

| Benchmark | Evaluation Setting | Llama 3.1 405B Instruct |
| --- | --- | --- |
| **MMLU** | 0-shot, CoT | **88.6** |
| **MATH** | 0-shot, CoT | **73.8** |
| **GSM8K** | 8-shot, CoT | **96.8** |
| **HumanEval** | 0-shot, pass@1 | **89.0** |

Beyond raw benchmark scores, the release established **synthetic data distillation from 405B** into smaller 8B and 70B models as a standard open-weight recipe, shifting the open-source LLM ecosystem toward frontier-class reasoning, long-context retrieval, and agentic tool use.

## References & Provenance

| Type | Source | Link |
| --- | --- | --- |
| Canonical Paper (arXiv) | Llama Team, AI @ Meta — *The Llama 3 Herd of Models* (July 2024, arXiv:2407.21783) | [arXiv PDF](https://arxiv.org/pdf/2407.21783) / [arXiv Abstract](https://arxiv.org/abs/2407.21783) |
| Local Viewer Copy | Local copy of *The Llama 3 Herd of Models* (`arXiv:2407.21783`) for in-page PDF.js viewing | [Local PDF](/pdfs/llama_3_herd_of_models.pdf) |
| Publisher Page | Meta AI Research — *The Llama 3 Herd of Models* publication record | [Meta AI Research](https://ai.meta.com/research/publications/the-llama-3-herd-of-models/) |
| Model Card & Weights | Meta Llama 3.1 official repository and model card (GPU hours & emissions disclosures) | [GitHub (meta-llama/llama-models)](https://github.com/meta-llama/llama-models) |
