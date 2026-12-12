---
title: "Cost of Training Deep Learning Models"
linkTitle: "Cost of Training"
weight: 15
date: 2026-12-01
description: "Compiled dollar cost, GPU count, training hours, and token scale of landmark deep learning models from AlexNet to frontier LLMs, with an interactive multi-axis scatterplot and extensible dataset."
aliases:
  - "/ai/deep-learning/cost-of-training/"
domains:
  - "AI"
tags:
  - "deep-learning"
  - "llm"
  - "scaling"
  - "infrastructure"
  - "economics"
---

Between 2012 and 2024, the estimated dollar cost of training a frontier deep learning model rose by roughly **five orders of magnitude**—from two consumer GPUs costing roughly **$1,000** for [AlexNet](/ai/deep-learning/alexnet/) to tens of thousands of datacenter accelerators costing **$60M–$100M** in cloud-equivalent compute for frontier language models like [Llama 3 405B](/ai/llms-and-agents/llama-3/) and [GPT-4](/ai/llms-and-agents/gpt-4/). At the same time, architectural and systems innovations—such as Mixture-of-Experts (MoE) routing and FP8 mixed-precision training in DeepSeek-V3—have periodically bent the cost curve downward by an order of magnitude for comparable capability.

This living reference compiles estimated training costs in USD alongside **accelerator count**, **wall-clock and cumulative GPU-hours**, **year trained**, and **training tokens**, linking directly to deep-dive architectural notes across the site (see also the [Deep Learning Timeline](/ai/deep-learning/timeline/)).

## Interactive Scatterplot

Use the **X-Axis** and **Y-Axis** selectors to inspect how training cost scales against **year**, **tokens**, **GPU count**, **wall-clock hours**, and **cumulative GPU-hours**. Click category pills in the footer to filter model classes, hover any point for the full compute breakdown, and click any point with an outer ring to jump straight to its deep-dive article.

{{< training-cost-chart title="Deep Learning Model Training Costs (2012–2024)" x="year" y="cost_usd" >}}

## Compiled Model Dataset

Every entry below is generated directly from the site's structured training-cost dataset. Models marked **Deep Dive** link to full technical summaries on this site.

{{< training-cost-table >}}

## First-Principles Training Cost Model

Training cost is governed by the interaction between [neural scaling laws](/ai/foundations/scaling-laws-and-statistical-mechanics/), hardware peak throughput, cluster utilization, and hourly accelerator pricing.

### 1. Compute Requirement

For a dense Transformer with \( N \) non-embedding parameters trained on \( D \) tokens, total pre-training floating-point operations follow the standard approximation:

$$
C \approx 6 N D \quad \text{(FLOPs)}
$$

Here \( 2 N \) FLOPs per token are consumed in the forward pass and roughly \( 4 N \) FLOPs per token in the backward pass (activation gradients plus weight gradients). Under Chinchilla compute-optimal scaling (\( D \approx 20 N \)), models like [GPT-3 175B](/ai/llms-and-agents/gpt-3/) (\( 300\text{B} \) tokens, \( \approx 1.7 \) tokens/param) were heavily under-trained relative to data, whereas modern open-weight models like [Llama 3 405B](/ai/llms-and-agents/llama-3/) (\( 15.6\text{T} \) tokens, \( \approx 38.5 \) tokens/param) deliberately over-train past the Chinchilla optimum to lower downstream inference costs.

### 2. From FLOPs to GPU-Hours and Dollars

Given a cluster of \( G \) accelerators, each with peak mixed-precision throughput \( \mathrm{FLOPS}_{\text{peak}} \) and achieved **Model FLOPs Utilization** \( \mathrm{MFU} \in (0, 1) \) (typically \( 0.35\text{–}0.50 \) on large synchronous runs), cumulative accelerator-hours \( H_{\text{GPU}} \) and wall-clock training hours \( H_{\text{wall}} \) are:

$$
H_{\text{GPU}} = \frac{C}{3600 \cdot \mathrm{FLOPS}_{\text{peak}} \cdot \mathrm{MFU}}, \qquad H_{\text{wall}} = \frac{H_{\text{GPU}}}{G}
$$

Multiplying cumulative accelerator-hours by the prevailing cloud rental rate \( r_{\text{GPU}} \) (for example, $2.00–$3.00 per H100 GPU-hour) gives the **cloud-equivalent final-run cost**:

$$
\text{Cost}_{\text{run}} \approx H_{\text{GPU}} \cdot r_{\text{GPU}}
$$

### 3. Cost Accounting Caveats

When comparing headline dollar figures across papers and eras, four distinct cost layers are frequently conflated:

1. **Final-run cloud-equivalent compute (plotted above):** Values the reported GPU/TPU hours of the final training run at contemporaneous market cloud rental rates. This provides the cleanest apples-to-apples comparison across labs.
2. **Direct electricity cost:** Typically only **2–5%** of cloud-equivalent cost (for example, ~30 GWh or ~$2M–$3M of electricity for Llama 3 405B versus ~$62M–$93M in cloud-equivalent compute).
3. **Cluster CapEx (amortized):** Owning a 16K–24K H100 cluster with high-bandwidth InfiniBand/RoCE networking and petabyte-scale checkpoint storage costs $400M–$750M+ upfront, amortized over 3–5 years across many runs.
4. **R&D, ablations, and post-training:** Scaling-law sweeps, failed runs, data filtering, synthetic data generation, and RLHF/post-training can multiply total program spend by \( 2\times\text{–}5\times \) over the final pre-training run.

## Key Historical Shifts

- **Consumer GPUs unlock deep vision (2012):** [AlexNet](/ai/deep-learning/alexnet/) trained 60M parameters on 1.2M ImageNet images in 5–6 days on two NVIDIA GTX 580 cards (~$1K in retail hardware), proving GPU-native deep learning beat hand-engineered pipelines.
- **Parallelizable sequence models & pre-training (2017–2018):** [Attention Is All You Need](/ai/deep-learning/attention-is-all-you-need/) trained Transformer Base in 12 hours and Transformer Big in 3.5 days on 8 NVIDIA P100 GPUs (~$200–$1.5K cloud equivalent), replacing sequential RNN bottlenecks with matrix-multiplication-friendly self-attention. In 2018, [GPT-1](/ai/llms-and-agents/gpt-1/) (~1 month on 8 GPUs, 0.96 PF-days, ~$10K est.) and [BERT-Large](/ai/deep-learning/bert/) (64 TPU v3 chips for 4 days, ~$7K est.) showed that investing thousands of dollars in unsupervised pre-training unlocked strong transfer across downstream NLP tasks.
- **The million-dollar LLM threshold & sub-$1M generative vision (2020–2022):** [GPT-3 175B](/ai/llms-and-agents/gpt-3/) crossed into multi-million-dollar pre-training (~$4.6M cloud equivalent), followed by compute-optimal Chinchilla 70B (~$2.1M) and PaLM 540B (~$9M). In vision and multimodality, [CLIP (ViT-L/14) and DALL-E (12B)](/ai/deep-learning/dalle-and-clip/) (~$185K and ~$800K est.) and [Stable Diffusion v1.4](/ai/deep-learning/stable-diffusion/) (150,000 A100 GPU-hrs, ~$600K reported) showed that latent-space compression could bring open-weight high-resolution image synthesis well under the $1M compute mark.
- **The $50M–$100M frontier, open specialization, and MoE efficiency (2023–2024):** Domain-specialized open-weight models like [StarCoder (15.5B)](/ai/llms-and-agents/starcoder/) (331K A100 GPU-hrs, 1.035T tokens, ~$750K cloud equivalent) and Meta's [Code Llama (7B–70B Suite)](/ai/llms-and-agents/code-llama/) (1.40M incremental A100 GPU-hrs across 12 models warm-started from Llama 2, ~$3.15M cloud equivalent) showed that strong vertical coding capability could be trained at a fraction of frontier pre-training budgets. At the frontier, dense runs like [Llama 3 405B](/ai/llms-and-agents/llama-3/) (30.84M H100 GPU-hrs, ~$62M–$93M) and [GPT-4](/ai/llms-and-agents/gpt-4/) (~$78M est.) pushed single-run costs near $100M, while sparse Mixture-of-Experts and FP8 training in DeepSeek-V3 (2.788M H800 GPU-hrs, $5.58M reported at $2/GPU-hr) showed that activating only a fraction of parameters per token dramatically lowers cost per token trained.

## Adding More Models to This Page

Both the scatterplot and comparison table are generated automatically at build time. As new models are added to the site, there are two ways to include them:

1. **Add an entry to `data/training_costs.yaml`:** Best for external or historical models that do not yet have a dedicated article. Add a block with `id`, `name`, `organization`, `year`, `category`, `parameters`, `gpus`, `hardware`, `wall_hours`, `gpu_hours`, `cost_usd`, `tokens`, and an optional `article` path.
2. **Declare `training_cost:` in a new article's frontmatter:** When writing a new model deep-dive page, include a `training_cost:` map (or `training_costs:` list) in its YAML frontmatter. Hugo automatically merges it into this chart and table and cross-links directly to the new article.

```yaml
training_cost:
  id: "example-model-2025"
  name: "Example Model 100B"
  organization: "Example Lab"
  year: 2025
  category: "Open-Weight LLM"
  parameters: "100B"
  gpus: 4096
  hardware: "NVIDIA H100 80GB"
  wall_hours: 720
  cost_usd: 7500000
  cost_basis: "2.95M H100 GPU-hrs at ~$2.50/GPU-hr cloud equivalent"
  estimate_type: "cloud-equivalent"
  tokens: 10000000000000
```

## Related Articles & Cross-Links

| Topic | Article | Num GPUs (Type) | Total Time | Estimated Cost | Relevance to Training Cost |
| --- | --- | --- | --- | --- | --- |
| **Chronology** | [Deep Learning Timeline](/ai/deep-learning/timeline/) | — | — | — | Architectural lineage connecting the models plotted above |
| **Hardware** | [NVIDIA GPU Hardware Generations](/ai/llms-and-agents/nvidia-gpu-generations/) | GTX 580 \(\to\) H100 / B200 / Rubin | — | — | CUDA-era consumer & datacenter GPU scaling (cores, clocks, bandwidth, Tensor FLOPS) |
| **Scaling Theory** | [Scaling Laws & Statistical Mechanics](/ai/foundations/scaling-laws-and-statistical-mechanics/) | — | — | — | Derivations of \( C \approx 6ND \) and Chinchilla compute-optimal allocation |
| **2012 CNN** | [AlexNet](/ai/deep-learning/alexnet/) | 2 × NVIDIA GTX 580 3GB | 5–6 days (264 GPU-hrs) | ~$1K (hardware baseline) | 60M params on ImageNet (1.2M images); consumer-GPU baseline |
| **2017 Transformer** | [Attention Is All You Need](/ai/deep-learning/attention-is-all-you-need/) | 8 × NVIDIA P100 | 12 hrs (Base) / 3.5 days (Big) (96 / 672 GPU-hrs) | ~$200 (Base) / ~$1.5K (Big) | 65M (Base) / 213M (Big); parallel self-attention replaces RNN bottlenecks |
| **2018 Pre-trained LM** | [GPT-1](/ai/llms-and-agents/gpt-1/) | 8 × NVIDIA Pascal GPUs | ~1 month (~5,760 GPU-hrs) | ~$10K ($8K–$15K est.) | 0.96 PF-days; unsupervised pre-training on BooksCorpus |
| **2018 Bidirectional LM** | [BERT](/ai/deep-learning/bert/) | 64 × Google TPU v3 chips (Large; 16 for Base) | 4 days (6,144 chip-hrs for Large) | ~$7K (Large; $5K–$10K est.) | 340M params (BERT-Large), ~137B tokens seen; bidirectional pre-training |
| **2020 LLM** | [GPT-3](/ai/llms-and-agents/gpt-3/) | ~10,000 × NVIDIA V100 (est.) | ~14.8 days (~3.55M GPU-hrs est.) | ~$4.6M ($4M–$12M est.) | 175B params, 3,640 PF-days, 300B tokens; first multi-million-dollar LLM |
| **2021 Multimodal** | [DALL-E & CLIP](/ai/deep-learning/dalle-and-clip/) | CLIP: 256 × V100; DALL-E: 1,024 × V100 | CLIP: 12 days (73.7K GPU-hrs); DALL-E: ~13 days (~328K GPU-hrs est.) | CLIP: ~$185K; DALL-E: ~$800K (est.) | CLIP ViT-L/14 (428M) & DALL-E (12B); vision-language & text-to-image |
| **2022 Latent Diffusion** | [Stable Diffusion](/ai/deep-learning/stable-diffusion/) | 256 × NVIDIA A100 40GB (SD v1.4) | ~24.4 days (150,000 GPU-hrs) | ~$600K (reported for SD v1.4) | 1.06B params; latent-space compression brings image synthesis under $1M |
| **2023 Frontier Multimodal LLM** | [GPT-4](/ai/llms-and-agents/gpt-4/) | ~25,000 × NVIDIA A100 (est.) | ~90–100 days (~57M GPU-hrs est.) | ~$78M ($63M–$100M+ est.) | ~1.8T MoE (est.), ~13T tokens; frontier multimodal pre-training |
| **2023 Open Code LLM** | [StarCoder](/ai/llms-and-agents/starcoder/) | 512 × NVIDIA A100 80GB | ~27 days (331,464 GPU-hrs) | ~$750K ($660K–$830K est.) | 15.5B params, 1.035T tokens; sub-$1M open code LLM |
| **2023 Open Code LLM** | [Code Llama](/ai/llms-and-agents/code-llama/) | NVIDIA A100 80GB (cluster size undisclosed) | 1.40M incremental GPU-hrs (wall-clock undisclosed) | ~$3.15M ($2.8M–$3.5M est.) | 12 models (7B–70B), 500B–1T code tokens; warm-started from Llama 2 |
| **2024 Frontier** | [Llama 3](/ai/llms-and-agents/llama-3/) | 16,384 × NVIDIA H100 80GB (405B flagship) | ~78 days (30.84M GPU-hrs) | ~$77.5M ($62M–$93M est.) | 405B flagship, 15.6T tokens; open-weight frontier scaling |
