---
title: "NVIDIA GPU Hardware Generations (CUDA Era)"
linkTitle: "NVIDIA GPU Generations"
weight: 20
date: 2026-12-12
description: "Architectural evolution of NVIDIA consumer (GeForce) and datacenter (Tesla, Volta, Ampere, Hopper, Blackwell, Rubin) GPUs from the launch of CUDA in 2006 to 2026, with an interactive multi-metric scaling chart, sortable spec tables, and hardware timeline."
domains:
  - "AI"
tags:
  - "llm"
  - "deep-learning"
  - "infrastructure"
  - "hardware"
  - "cuda"
  - "nvidia"
  - "scaling"
---

Modern large language models are co-designed with the silicon that trains and serves them. Since NVIDIA introduced the **Tesla (G80)** microarchitecture and **CUDA 1.0** in November 2006—replacing separate fixed-function vertex and pixel shaders with unified, C-programmable parallel processors—flagship GPU capabilities have scaled by orders of magnitude:

- **CUDA cores:** ~\(170\times\) increase, from **128** stream processors (GeForce 8800 GTX, 2006) to **21,760** CUDA cores (GeForce RTX 5090, 2025).
- **Memory bandwidth:** ~\(255\times\) increase, from **86.4 GB/s** (GDDR3 on G80) to **8.0 TB/s** (HBM3e on B200/B300) and **22.0 TB/s** (HBM4 on Rubin R200, 2026).
- **Low-precision AI throughput:** >\(100,000\times\) increase over 2006 FP32, driven by dedicated **Tensor Cores** and shrinking numeric formats (`FP32` \(\to\) `FP16` \(\to\) `TF32`/`BF16` \(\to\) `FP8` \(\to\) `NVFP4`).

This reference traces NVIDIA's hardware generations across both **consumer (GeForce)** and **datacenter (Tesla / Data Center)** lines, connecting silicon milestones directly to the models and training clusters documented across this site (see also [Cost of Training Deep Learning Models](/ai/llms-and-agents/cost-of-training/)).

## Why GPU Specs Govern LLM Training & Inference

Every LLM workload sits on a hardware **roofline** determined by the ratio of peak compute throughput \(P_{\text{peak}}\) (FLOPs/s) to off-chip memory bandwidth \(B_{\text{mem}}\) (bytes/s). The chip's **ridge-point arithmetic intensity** \(I^*\) is:

$$
I^* = \frac{P_{\text{peak}}}{B_{\text{mem}}} \quad \left(\frac{\text{FLOPs}}{\text{byte}}\right)
$$

For an operation performing \(F\) floating-point operations while moving \(M\) bytes from HBM or GDDR into on-chip SRAM, achieved throughput is bounded by:

$$
P_{\text{achieved}} \le \min\!\left(P_{\text{peak}},\; B_{\text{mem}} \cdot \frac{F}{M}\right)
$$

- **Pre-training & prompt prefill (compute-bound):** Large batch sizes and sequence lengths reuse every loaded weight matrix across thousands of tokens (\(F/M \gg I^*\)). Throughput scales with **Tensor Core TFLOPS**, low-precision formats (`BF16`, `FP8`), and **NVLink/InfiniBand** collective bandwidth.
- **Autoregressive token decoding (memory-bandwidth-bound):** Generating one token at a time at small batch sizes streams the entire model's weights plus the KV cache from VRAM for roughly \(2\) FLOPs per parameter byte (\(F/M \ll I^*\)). Decode latency therefore scales almost linearly with **memory bandwidth** (GB/s or TB/s) and **VRAM capacity** (which limits batch size and context length).

## Interactive Hardware Scaling Chart

Use the **X-Axis** and **Y-Axis** selectors to inspect how **memory bandwidth**, **CUDA cores**, **clock speed**, **FP32 compute**, **peak AI Tensor throughput**, **VRAM capacity**, and **TDP** have scaled from 2006 to 2026. Toggle the **Consumer (GeForce)** and **Datacenter (Tesla / AI)** pills to compare their divergence, hover any point for full specifications, and click a point to jump straight to its row in the tables below.

{{< nvidia-gpu-chart title="NVIDIA GPU Scaling Across CUDA Generations (2006–2026)" x="year" y="memory_bandwidth_gbs" >}}

## Hardware Generation Timeline

The timeline below tracks all twelve CUDA-era microarchitectures across three eras—from unified shaders and early GPGPU computing through HBM/Tensor Cores to the Transformer Engine and rack-scale AI fabrics.

{{< timeline name="nvidia-gpus" >}}

## Consumer GPUs (GeForce GTX & RTX Series)

Consumer GeForce GPUs prioritize high single-card rasterization, ray tracing, and cost-effective desktop compute using commodity **GDDR** memory over PCIe. Despite lacking HBM and multi-node NVSwitch fabrics, consumer flagships catalyzed early deep learning—most famously when two **GeForce GTX 580 (3 GB)** cards trained [AlexNet](/ai/deep-learning/alexnet/) in 2012—and remain the primary platform for local quantized LLM inference, LoRA fine-tuning, and research prototyping.

### Consumer Architectural Progression

- **Tesla (2006–2009, G80 / GT200 — GeForce 8800 GTX):** Replaced separate vertex and pixel pipelines with 128 unified scalar processors running at a 2× shader clock (1,350 MHz) and launched [CUDA](https://developer.nvidia.com/cuda-zone).
- **Fermi (2010–2011, GF100 / GF110 — GTX 480 / GTX 580):** First ground-up CUDA architecture with configurable L1/shared memory, unified L2 cache, and IEEE 754-2008 fused multiply-add (FMA). Dual GTX 580s trained [AlexNet](/ai/deep-learning/alexnet/).
- **Kepler (2012–2013, GK104 / GK110 — GTX 680 / GTX 780 Ti):** Dropped the 2× shader clock in favor of wide 192-core SMX blocks and dynamic **GPU Boost**, tripling core counts per watt on TSMC 28nm.
- **Maxwell (2014–2015, GM107 / GM200 — GTX 980 Ti):** Partitioned each SM into four 32-core warp schedulers (SMM) and expanded L2 cache to 3 MB, roughly doubling efficiency on the same 28nm node.
- **Pascal (2016–2017, GP102 — GTX 1080 Ti):** TSMC 16nm FinFET pushed boost clocks past 1.5 GHz with 11 GB of GDDR5X (484 GB/s), making the [GeForce 10 series](https://www.nvidia.com/en-us/geforce/10-series/) a multi-year staple of university ML labs.
- **Turing (2018, TU102 — RTX 2080 Ti):** Introduced dedicated **RT Cores** for ray tracing and **2nd-gen Tensor Cores** (107.6 dense FP16 TFLOPS) on consumer silicon alongside GDDR6 ([Turing Architecture In-Depth](https://developer.nvidia.com/blog/nvidia-turing-architecture-in-depth/)).
- **Ampere (2020, GA102 — RTX 3090):** Doubled FP32 datapaths per SM (10,496 CUDA cores), added 3rd-gen Tensor Cores (`BF16`/`TF32` + 2:4 sparsity), and paired **24 GB of GDDR6X** (936 GB/s)—becoming the workhorse of open-source local LLM fine-tuning ([GeForce RTX 30 Series](https://www.nvidia.com/en-us/geforce/graphics-cards/30-series/)).
- **Ada Lovelace (2022, AD102 — RTX 4090):** Custom TSMC 4N silicon pushed 16,384 CUDA cores to 2.52 GHz with a massive 72 MB L2 cache and 4th-gen **FP8 Tensor Cores** (660.6 dense FP8 TFLOPS) ([Ada Lovelace Architecture](https://www.nvidia.com/en-us/geforce/ada-lovelace-architecture/)).
- **Blackwell (2025, GB202 — RTX 5090):** Moves to a 512-bit **GDDR7** memory bus delivering **1.79 TB/s** across **32 GB VRAM**, 21,760 CUDA cores, PCIe 5.0, and 5th-gen Tensor Cores with native **FP4** support—enabling single-card 70B 4-bit quantized inference at >40 tokens/s ([GeForce RTX 5090](https://www.nvidia.com/en-us/geforce/graphics-cards/50-series/rtx-5090/)).

### Consumer GPU Specifications Table

{{< nvidia-gpu-table segment="consumer" >}}

## Datacenter GPUs (Tesla, Volta, Ampere, Hopper, Blackwell & Rubin)

Beginning with **Pascal (P100)** in 2016 and **Volta (V100)** in 2017, NVIDIA's datacenter silicon diverged sharply from consumer graphics cards. Datacenter accelerators trade display engines and rasterization hardware for **CoWoS-packaged High Bandwidth Memory (HBM)**, **high-radix NVLink/NVSwitch interconnects**, **ECC memory**, **Multi-Instance GPU (MIG)** partitioning, and increasingly specialized **Tensor Core & Transformer Engine** pipelines built for trillion-parameter clusters.

### Datacenter Architectural Progression

- **Tesla & Fermi (2007–2011 — C870, C1060, M2090):** Established headless PCIe compute boards; GT200 (C1060) added native FP64 double precision, and Fermi (M2090) introduced **ECC RAM** and 1:2 FP64 throughput for scientific supercomputing.
- **Kepler & Maxwell (2013–2015 — K40, K80, M40):** Kepler introduced **Dynamic Parallelism** and **Hyper-Q**; dual-GPU **Tesla K80** (24 GB GDDR5) powered the first generation of cloud deep learning (AWS `p2`, early Google Colab), while **Tesla M40** was the first Tesla card tailored specifically for FP32 deep learning training.
- **Pascal (2016 — [Tesla P100](https://www.nvidia.com/en-us/data-center/tesla-p100/)):** Debuted **CoWoS HBM2** (732 GB/s), **NVLink 1.0** (160 GB/s), and native 2× FP16 vector throughput. Eight P100s trained the original Transformer in [Attention Is All You Need](/ai/deep-learning/attention-is-all-you-need/) (2017), and Pascal GPUs trained [GPT-1](/ai/llms-and-agents/gpt-1/) (2018).
- **Volta (2017 — [Tesla V100](https://www.nvidia.com/en-us/data-center/v100/)):** A watershed moment for deep learning. **640 1st-gen Tensor Cores** delivered 125 TFLOPS of mixed-precision FP16 matrix multiply-accumulate—an ~8× leap over FP32—paired with 32 GB HBM2 (900 GB/s) and NVLink 2.0 (300 GB/s). V100 clusters trained [GPT-3 175B](/ai/llms-and-agents/gpt-3/) (~10,000 V100s) and [DALL-E & CLIP](/ai/deep-learning/dalle-and-clip/).
- **Ampere (2020 — [NVIDIA A100](https://www.nvidia.com/en-us/data-center/a100/)):** TSMC 7nm, up to **80 GB HBM2e** (2.04 TB/s), NVLink 3.0 (600 GB/s), **3rd-gen Tensor Cores** adding `TF32`, `BF16`, and **2:4 structured sparsity**, plus hardware **MIG** virtualization. A100 clusters trained [Stable Diffusion](/ai/deep-learning/stable-diffusion/), [StarCoder](/ai/llms-and-agents/starcoder/), [Code Llama](/ai/llms-and-agents/code-llama/), and [GPT-4](/ai/llms-and-agents/gpt-4/) (~25,000 A100s est.).
- **Hopper (2022–2024 — [NVIDIA H100](https://www.nvidia.com/en-us/data-center/h100/) & [H200](https://www.nvidia.com/en-us/data-center/h200/)):** Purpose-built for Transformers on TSMC 4N with the **FP8 Transformer Engine** (1,979 dense / 3,958 sparse FP8 TFLOPS), **Tensor Memory Accelerator (TMA)**, **Thread Block Clusters**, and **NVLink 4.0** (900 GB/s). A 16,384-GPU H100 cluster trained [Llama 3 405B](/ai/llms-and-agents/llama-3/). The **H200** upgraded memory to **141 GB HBM3e at 4.8 TB/s**, nearly doubling memory-bound LLM decode throughput on the same GH100 compute die.
- **Blackwell & Blackwell Ultra (2024–2025 — [B200](https://www.nvidia.com/en-us/technologies/blackwell-architecture/) & [B300 / GB300 NVL72](https://www.nvidia.com/en-us/data-center/gb300-nvl72/)):** Joins two reticle-limit TSMC 4NP dies (208B transistors total) over a coherent **10 TB/s NV-HBI** link so software sees a single unified GPU. Introduces 5th-gen Tensor Cores with **native NVFP4/FP6**, **192 GB–288 GB HBM3e at 8.0 TB/s**, a hardware Decompression Engine, and **NVLink 5.0** (1.8 TB/s per GPU) scaling to 72-GPU liquid-cooled NVL72 rack domains.
- **Rubin (2026 — [Vera Rubin / R200](https://www.nvidia.com/en-us/data-center/technologies/rubin/)):** Moves to a **336B-transistor TSMC 3nm** multi-chip module paired with **288 GB of HBM4** delivering **22 TB/s** of memory bandwidth (2.75× Blackwell), a 3rd-gen Transformer Engine rated up to **50 PFLOPS NVFP4**, and **NVLink 6.0** (3.6 TB/s per GPU) for rack-scale agentic reasoning workloads.

### Datacenter GPU Specifications Table

{{< nvidia-gpu-table segment="datacenter" >}}

## Consumer vs. Datacenter Architectural Divergence

| Dimension | Consumer (GeForce RTX 5090) | Datacenter (B200 / B300 / Rubin) | Why It Matters for LLMs |
| :--- | :--- | :--- | :--- |
| **Memory Subsystem** | 32 GB GDDR7 on 512-bit bus (**1.79 TB/s**) | 192–288 GB HBM3e/HBM4 on 4096–8192-bit interposer (**8–22 TB/s**) | HBM delivers 4×–12× bandwidth and 6×–9× capacity per GPU for large weights and KV caches |
| **Scale-Up Interconnect** | PCIe 5.0 x16 (~128 GB/s bidirectional; no NVLink) | NVLink 5.0 / 6.0 (**1.8–3.6 TB/s** per GPU across 72-GPU domains) | Enables tensor & expert parallelism across dozens of GPUs with minimal all-reduce stalls |
| **Precision & Sparsity** | FP32, FP16/BF16, FP8, FP4 (throttled FP64) | Full-rate FP64, TF32, BF16, FP8, NVFP4 + 2nd/3rd-gen Transformer Engine | Dynamic micro-scaling (`MXFP4`/`NVFP4`) preserves accuracy during frontier training & inference |
| **Reliability & Multi-Tenancy** | No full ECC, no hardware MIG | Full HBM/SRAM ECC, RAS telemetry engine, hardware MIG, Confidential Computing | Essential for 16K–100K GPU training runs where silent data corruption stalls checkpoints |
| **Power & Cooling** | 350–575 W air-cooled desktop PCIe card | 700–1,400 W+ SXM modules & direct-to-chip liquid-cooled NVL72 racks | Rack-scale liquid cooling sustains maximum TDP density across 72+ GPUs per rack |

## References & Official NVIDIA Resources

| Category | Resource | Scope |
| :--- | :--- | :--- |
| **Comprehensive Index** | [Wikipedia: List of Nvidia graphics processing units](https://en.wikipedia.org/wiki/List_of_Nvidia_graphics_processing_units) | Exhaustive SKU tables across all GeForce, Quadro/RTX, and Tesla/Data Center generations |
| **CUDA Platform** | [NVIDIA CUDA Zone](https://developer.nvidia.com/cuda-zone) | CUDA programming model, toolkit, and compute capability history since 2006 |
| **Consumer Flagships** | [NVIDIA GeForce RTX 5090](https://www.nvidia.com/en-us/geforce/graphics-cards/50-series/rtx-5090/) · [Ada Lovelace Architecture](https://www.nvidia.com/en-us/geforce/ada-lovelace-architecture/) · [GeForce RTX 30 Series](https://www.nvidia.com/en-us/geforce/graphics-cards/30-series/) | Official consumer specifications, GDDR6X/GDDR7 subsystems, and RT/Tensor features |
| **Turing & Volta Whitepapers** | [NVIDIA Turing Architecture In-Depth](https://developer.nvidia.com/blog/nvidia-turing-architecture-in-depth/) · [Tesla V100 Architecture Whitepaper (PDF)](https://images.nvidia.com/content/volta-architecture/pdf/volta-architecture-whitepaper.pdf) | Debut of Tensor Cores (Volta) and consumer RT/Tensor Cores (Turing) |
| **Pascal & Ampere Datacenter** | [NVIDIA Tesla P100](https://www.nvidia.com/en-us/data-center/tesla-p100/) · [NVIDIA A100](https://www.nvidia.com/en-us/data-center/a100/) · [Ampere Architecture](https://www.nvidia.com/en-us/data-center/ampere-architecture/) | HBM2/HBM2e, NVLink 1–3, TF32/BF16, 2:4 sparsity, and MIG |
| **Hopper Datacenter** | [NVIDIA Hopper Architecture](https://www.nvidia.com/en-us/technologies/hopper-architecture/) · [NVIDIA H100](https://www.nvidia.com/en-us/data-center/h100/) · [NVIDIA H200](https://www.nvidia.com/en-us/data-center/h200/) | FP8 Transformer Engine, TMA, HBM3/HBM3e, and NVLink 4.0 |
| **Blackwell & Rubin** | [NVIDIA Blackwell Architecture](https://www.nvidia.com/en-us/technologies/blackwell-architecture/) · [GB300 NVL72](https://www.nvidia.com/en-us/data-center/gb300-nvl72/) · [NVIDIA Vera Rubin Platform](https://www.nvidia.com/en-us/data-center/technologies/rubin/) | Dual-die Blackwell, NVFP4, 288 GB HBM3e/HBM4, NVLink 5.0 & 6.0 |
| **Site Cross-Links** | [Cost of Training Deep Learning Models](/ai/llms-and-agents/cost-of-training/) · [Deep Learning Timeline](/ai/deep-learning/timeline/) | Connects GPU generations to real training cluster sizes, GPU-hours, and model economics |
