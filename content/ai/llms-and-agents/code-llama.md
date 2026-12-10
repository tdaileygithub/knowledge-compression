---
title: "Code Llama: Open Foundation Models for Code"
linkTitle: "(2023) Code Llama"
weight: 2023
date: 2026-12-03
description: "Technical summary of Meta AI's Code Llama family (7B, 13B, 34B, and 70B)—open-weight code foundation models initialized from Llama 2 with 500B–1T code tokens, RoPE base-period scaling to 100K context, Fill-in-the-Middle infilling, and Python/Instruct specializations."
domains:
  - "AI"
tags:
  - "llm"
  - "code-generation"
  - "transformers"
  - "deep-learning"
  - "architectures"
  - "open-weights"
  - "meta"
timeline:
  id: "code-llama-2023"
  timelines:
    - "deep-learning"
  date: "2023-08"
  display_date: "Aug 2023"
  era: "Transformers & Foundation Models"
  milestone: "Code Llama (7B–70B): Open-Weight Llama 2 Code Models with 100K RoPE Context & FIM Infilling"
  builds_on:
    - "transformer-2017"
    - "scaling-laws-gpt3-2020"
    - "instructgpt-rlhf-2022"
    - "starcoder-2023"
training_cost:
  id: "code-llama-suite-2023"
  name: "Code Llama (7B–70B Suite)"
  organization: "Meta AI"
  year: 2023
  date: "2023-08"
  category: "Open-Weight LLM"
  parameters: "7B–70B (12 models)"
  hardware: "NVIDIA A100 80GB"
  gpu_hours: 1400000
  cost_usd: 3150000
  cost_low_usd: 2800000
  cost_high_usd: 3500000
  cost_basis: "1.40M incremental A100 80GB GPU-hrs across all 12 models (400K for 7B/13B/34B + ~1.0M for 70B, initialized from Llama 2) at ~$2.00-$2.50/GPU-hr cloud equivalent"
  estimate_type: "cloud-equivalent"
  tokens: 1000000000000
  dataset: "500B code-heavy tokens (7B/13B/34B) & 1T tokens (70B) + 100B Python + 20B LCFT + 5B Instruct"
  source: "Rozière et al. (Meta AI, Aug 2023 / Jan 2024, arXiv:2308.12950)"
---

Baptiste Rozière, Jonas Gehring, Fabian Gloeckle, Sten Sootla, Itai Gat, Xiaoqing Ellen Tan, Yossi Adi, Jingyu Liu, Romain Sauvestre, Tal Remez, Jérémy Rapin, Artyom Kozhevnikov, Ivan Evtimov, Joanna Bitton, Manish Bhatt, Cristian Canton Ferrer, Aaron Grattafiori, Wenhan Xiong, Alexandre Défossez, Jade Copet, Faisal Azhar, Hugo Touvron, Louis Martin, Nicolas Usunier, Thomas Scialom, and Gabriel Synnaeve at **Meta AI** released **Code Llama** in [*Code Llama: Open Foundation Models for Code*](https://arxiv.org/abs/2308.12950) (August 2023, expanded with the 70B tier in January 2024; [arXiv PDF](https://arxiv.org/pdf/2308.12950)).

Rather than training a code model from scratch, Meta initialized Code Llama from pre-trained **Llama 2** checkpoints and continued training on **500B code-heavy tokens** (for the **7B**, **13B**, and **34B** sizes) and **1T tokens** (for the **70B** tier), followed by dedicated **long-context fine-tuning (16,384-token training sequences extrapolating to 100,000 tokens)** via **RoPE base-period scaling** (\( \theta = 10{,}000 \to 1{,}000{,}000 \)). Released in three specialized flavors—**Code Llama** (foundation), **Code Llama - Python** (+100B Python tokens), and **Code Llama - Instruct** (+5B instruction and safety tokens)—the 12-model suite delivered **Fill-in-the-Middle (FIM)** infilling on 7B/13B/70B and pushed open-weight coding performance to **67.8% pass@1** on **HumanEval** and **65.6%** on **MBPP** (70B-Instruct), setting a new open benchmark for permissively usable code LLMs.

## Original Paper (PDF)

Use the arrows, click the left/right edges of a page, or focus the viewer and press `←` / `→` to read Rozière et al.'s [original paper on arXiv](https://arxiv.org/pdf/2308.12950):

{{< pdf-slides src="https://arxiv.org/pdf/2308.12950" title="Code Llama: Open Foundation Models for Code (Rozière et al., 2023)" aspect="17/22" >}}

## Simplified in Plain English

In mid-2023, developers wanting an AI coding assistant faced a frustrating split: proprietary models like [GPT-4](/ai/llms-and-agents/gpt-4/) led on accuracy, while open code models either stopped at ~15B parameters or struggled to read whole repositories at once. Meanwhile, general-purpose open models like Llama 2 knew English well but lagged on programming benchmarks.

**Code Llama closed that gap with four pragmatic ideas:**

1. **Start from a strong generalist instead of from scratch:** Rather than teaching a neural network language and reasoning from zero, Meta started with pre-trained **Llama 2** weights and fed them an intensive coding curriculum of **500 billion to 1 trillion** additional code tokens. That transfer learning gave Code Llama much stronger natural-language comprehension alongside coding skill.
2. **Stretch memory from 4K to 100K tokens with one rotation tweak:** Llama 2 was limited to 4,096 tokens—barely enough for a single large source file. By raising the base frequency of its **Rotary Position Embeddings (RoPE)** from `10,000` to `1,000,000` and fine-tuning briefly on 16,384-token windows, Code Llama learned to attend reliably across **up to 100,000 tokens** of repository context.
3. **Fill in the middle, not just the end:** Real editing happens inside existing files. During training, Meta randomly split files into *prefix*, *middle*, and *suffix* chunks and rearranged them so the 7B, 13B, and 70B models could predict missing code right at the developer's cursor.
4. **Ship three tailored flavors across four sizes (7B–70B):** Every scale comes as a general-purpose **Base** model, a **Python** specialist (+100B Python tokens), and a chat-ready **Instruct** model trained to follow natural-language coding requests safely—so teams can pick a fast 7B model for local IDE autocomplete or a 70B model for complex synthesis.

## Why Code Llama?

Code Llama bridged the divide between compact single-size open code models like [StarCoder](/ai/llms-and-agents/starcoder/) and large proprietary assistants:

| Model | Release | Params | Context | Attention | Infilling (FIM) | Weights & License |
| --- | --- | --- | --- | --- | --- | --- |
| **Codex (`code-davinci-002`)** | 2022 | Undisclosed | 8,000 | Standard MHA | Yes (edit/insert) | Closed weights & API-only |
| **[StarCoder](/ai/llms-and-agents/starcoder/)** | May 2023 | 15.5B | 8,192 | Multi-Query (MQA) | Yes (FIM 0.5) | OpenRAIL-M + The Stack v1.2 |
| **Llama 2** | Jul 2023 | 7B / 13B / 70B | 4,096 | MHA (7B/13B) · GQA (70B) | No | Llama 2 Community License |
| **Code Llama (Base / Python / Instruct)** | **Aug 2023 / Jan 2024** | **7B / 13B / 34B / 70B** | **16K trained (100K extrap.)** | **MHA (7B/13B) · 8:1 GQA (34B/70B)** | **Yes (7B, 13B, 70B)** | **Llama 2 Community License (commercial use permitted)** |

Even the smallest **Code Llama 7B - Python** (38.4% HumanEval pass@1) outperformed the general-purpose **Llama 2 70B** (29.9%), demonstrating how strongly targeted code continued pre-training improves sample efficiency per parameter.

## Architecture

Code Llama retains the clean **Llama 2 dense decoder-only [Transformer](/ai/deep-learning/attention-is-all-you-need/)** architecture—**Pre-RMSNorm**, **SwiGLU** feed-forward layers without additive biases, **Rotary Position Embeddings (RoPE)**, and untied input/output embeddings—while introducing **Grouped-Query Attention (GQA)** on the 34B and 70B models, **four infilling sentinel tokens** (`<PRE>`, `<MID>`, `<SUF>`, `<EOT>`) on the 7B/13B/70B models, and an extended RoPE base period of **\( \theta = 1{,}000{,}000 \)**.

Switch between **Code Llama 7B**, **13B**, **34B**, and **70B** below, or click any block to inspect its tensor shapes and architectural trade-offs:

```model-diagram
{
  "title": "Code Llama Dense Decoder Architecture (7B / 13B / 34B / 70B)",
  "cols": 6,
  "rows": 2,
  "padTop": 42,
  "padBottom": 26,
  "rowStep": 102,
  "boxHeight": 54,
  "defaultVariant": 3,
  "defaultNode": 3,
  "variants": [
    {
      "id": "7b",
      "label": "Code Llama 7B",
      "summary": "7B · L=32 · d_model=4,096 · d_ff=11,008 · 32 Q / 32 KV (MHA) · FIM supported · 500B code tokens · 16K→100K ctx",
      "groupLabels": {
        "block": "Pre-RMSNorm Decoder Block × 32 (d_model = 4,096 · MHA)"
      },
      "overrides": {
        "tok": {
          "sublabel": "32,016 BPE + FIM",
          "role": "SentencePiece BPE (32,000 + 4 FIM sentinels padded to 32,016) for prefix/suffix infilling"
        },
        "emb": { "sublabel": "4,096-D (Untied)" },
        "attn": { "sublabel": "32 Q / 32 KV (MHA) · θ=1M" },
        "ffn": { "sublabel": "4,096 → 11,008 → 4,096" },
        "head": { "sublabel": "4,096 → 32,016 (500B tok)" }
      }
    },
    {
      "id": "13b",
      "label": "Code Llama 13B",
      "summary": "13B · L=40 · d_model=5,120 · d_ff=13,824 · 40 Q / 40 KV (MHA) · FIM supported · 500B code tokens · 16K→100K ctx",
      "groupLabels": {
        "block": "Pre-RMSNorm Decoder Block × 40 (d_model = 5,120 · MHA)"
      },
      "overrides": {
        "tok": {
          "sublabel": "32,016 BPE + FIM",
          "role": "SentencePiece BPE (32,016 vocab with FIM sentinels) supporting IDE infilling"
        },
        "emb": { "sublabel": "5,120-D (Untied)" },
        "attn": { "sublabel": "40 Q / 40 KV (MHA) · θ=1M" },
        "ffn": { "sublabel": "5,120 → 13,824 → 5,120" },
        "head": { "sublabel": "5,120 → 32,016 (500B tok)" }
      }
    },
    {
      "id": "34b",
      "label": "Code Llama 34B",
      "summary": "34B · L=48 · d_model=8,192 · d_ff=22,016 · 64 Q / 8 KV (8:1 GQA) · Left-to-right only · 500B code tokens",
      "groupLabels": {
        "block": "Pre-RMSNorm Decoder Block × 48 (d_model = 8,192 · 8:1 GQA)"
      },
      "overrides": {
        "tok": {
          "sublabel": "32,000 BPE (No FIM)",
          "role": "Standard 32,000 SentencePiece BPE; 34B trained without infilling for peak L→R coding"
        },
        "emb": { "sublabel": "8,192-D (Untied)" },
        "attn": { "sublabel": "64 Q / 8 KV (GQA) · θ=1M" },
        "ffn": { "sublabel": "8,192 → 22,016 → 8,192" },
        "head": { "sublabel": "8,192 → 32,000 (500B tok)" }
      }
    },
    {
      "id": "70b",
      "label": "Code Llama 70B",
      "summary": "70B · L=80 · d_model=8,192 · d_ff=28,672 · 64 Q / 8 KV (8:1 GQA) · FIM supported · 1T code tokens · 67.8% HumanEval",
      "groupLabels": {
        "block": "Pre-RMSNorm Decoder Block × 80 (d_model = 8,192 · 8:1 GQA)"
      },
      "overrides": {
        "tok": {
          "sublabel": "32,016 BPE + FIM",
          "role": "SentencePiece BPE (32,016 vocab with FIM sentinels) trained on 1T code tokens"
        },
        "emb": { "sublabel": "8,192-D (Untied)" },
        "attn": { "sublabel": "64 Q / 8 KV (GQA) · θ=1M" },
        "ffn": { "sublabel": "8,192 → 28,672 → 8,192" },
        "head": { "sublabel": "8,192 → 32,016 (1T tok)" }
      }
    }
  ],
  "groups": [
    {
      "id": "block",
      "label": "Pre-RMSNorm Decoder Block × 80 (d_model = 8,192 · 8:1 GQA)",
      "colStart": 2,
      "colEnd": 4,
      "rowStart": 0,
      "rowEnd": 1
    }
  ],
  "nodes": [
    {
      "id": "tok",
      "name": "SentencePiece BPE",
      "kind": "input",
      "kindLabel": "Input",
      "sublabel": "32,016 BPE + FIM",
      "role": "Llama 2 SentencePiece tokenizer extended with <PRE>, <MID>, <SUF>, <EOT> sentinels",
      "col": 0,
      "row": 0.5,
      "w": 130,
      "metrics": [
        ["Base Vocabulary", "32,000 SentencePiece BPE (inherited from Llama 2)"],
        ["Infilling Tokens", "+4 sentinels (<PRE>, <MID>, <SUF>, <EOT>) → 32,016 (7B/13B/70B)"],
        ["Training Window", "4,096 (code pre-train) → 16,384 (long-context FT)"],
        ["Extrapolation", "Stable zero-shot inference up to 100,000 tokens"]
      ]
    },
    {
      "id": "emb",
      "name": "Untied Embedding",
      "kind": "embed",
      "kindLabel": "Embed",
      "sublabel": "8,192-D (Untied)",
      "role": "Maps token IDs to d_model; initialized from Llama 2 weights",
      "col": 1,
      "row": 0.5,
      "w": 130,
      "metrics": [
        ["Initialization", "Warm-started from pre-trained Llama 2 checkpoints"],
        ["Weight Tying", "Untied from output LM head"],
        ["Positional Info", "None here — RoPE applied inside Q/K attention"],
        ["Precision", "bfloat16 training"]
      ]
    },
    {
      "id": "rms1",
      "name": "Pre-RMSNorm 1",
      "kind": "norm",
      "kindLabel": "Norm",
      "sublabel": "No mean sub / bias",
      "role": "Root Mean Square normalization prior to causal self-attention",
      "col": 2,
      "row": 0,
      "w": 124,
      "metrics": [
        ["Equation", "x / √(mean(x²) + ε) ⊙ γ"],
        ["Parameters", "Learnable scale γ only (no additive bias)"],
        ["Placement", "Pre-norm before attention projections"],
        ["Stability", "Preserves smooth gradient flow across up to 80 layers"]
      ]
    },
    {
      "id": "attn",
      "name": "Causal Attn + RoPE",
      "kind": "attn",
      "kindLabel": "Attention",
      "sublabel": "64 Q / 8 KV (GQA) · θ=1M",
      "role": "MHA (7B/13B) or 8:1 GQA (34B/70B) with RoPE base period θ = 1,000,000",
      "col": 3,
      "row": 0,
      "w": 144,
      "metrics": [
        ["Head Dimension", "Fixed d_head = 128 across all four scales"],
        ["KV Sharing", "MHA on 7B/13B · 8:1 GQA (8 KV heads) on 34B/70B"],
        ["RoPE Base Period", "Raised from θ = 10,000 → θ = 1,000,000 in LCFT"],
        ["Long-Context Gain", "8× KV-cache savings on 34B/70B for 16K–100K files"]
      ]
    },
    {
      "id": "add1",
      "name": "Residual Add (+)",
      "kind": "state",
      "kindLabel": "Residual",
      "sublabel": "x + Attn(RMS(x))",
      "role": "Adds attention output back into un-normalized residual stream",
      "col": 4,
      "row": 0,
      "w": 124,
      "metrics": [
        ["Operation", "h_mid = x + Attn(RMSNorm(x))"],
        ["Residual Path", "Un-normalized identity highway across L layers"],
        ["Batch Size", "4M tokens (500B/1T stage) · 2M tokens (16K LCFT)"],
        ["Optimizer", "AdamW (β₁=0.9, β₂=0.95, cosine LR schedule)"]
      ]
    },
    {
      "id": "rms2",
      "name": "Pre-RMSNorm 2",
      "kind": "norm",
      "kindLabel": "Norm",
      "sublabel": "Before SwiGLU",
      "role": "RMSNorm prior to bias-free SwiGLU feed-forward block",
      "col": 2,
      "row": 1,
      "w": 124,
      "metrics": [
        ["Placement", "Pre-norm before W_gate / W_up projections"],
        ["Bias Terms", "Zero additive biases across attention and FFN"],
        ["Activation", "SiLU-gated linear unit (SwiGLU)"]
      ]
    },
    {
      "id": "ffn",
      "name": "SwiGLU FFN",
      "kind": "ffn",
      "kindLabel": "FFN",
      "sublabel": "8,192 → 28,672 → 8,192",
      "role": "Gated 3-matrix feed-forward block storing code syntax & library knowledge",
      "col": 3,
      "row": 1,
      "w": 144,
      "metrics": [
        ["Formula", "(SiLU(x W_gate) ⊙ x W_up) W_down"],
        ["7B / 13B Inner Dim", "11,008 (7B) · 13,824 (13B)"],
        ["34B / 70B Inner Dim", "22,016 (34B) · 28,672 (70B)"],
        ["Parameter Share", "Majority of trainable weights (~2/3 of block params)"]
      ]
    },
    {
      "id": "add2",
      "name": "Residual Add (+)",
      "kind": "state",
      "kindLabel": "Residual",
      "sublabel": "h_mid + FFN(RMS(h_mid))",
      "role": "Completes one decoder layer and passes hidden state to next layer",
      "col": 4,
      "row": 1,
      "w": 124,
      "metrics": [
        ["Operation", "h_out = h_mid + SwiGLU(RMSNorm(h_mid))"],
        ["Depth", "L = 32 (7B) · 40 (13B) · 48 (34B) · 80 (70B)"],
        ["Specializations", "All weights updated in Base, Python, LCFT, and Instruct"]
      ]
    },
    {
      "id": "head",
      "name": "Final Norm + LM Head",
      "kind": "output",
      "kindLabel": "LM Output",
      "sublabel": "8,192 → 32,016 (1T tok)",
      "role": "Final RMSNorm + untied linear projection to next-token code logits",
      "col": 5,
      "row": 0.5,
      "w": 140,
      "metrics": [
        ["Objective", "Causal next-token cross-entropy (standard + FIM)"],
        ["Base Training", "500B tokens (7B/13B/34B) · 1T tokens (70B)"],
        ["Python / LCFT / Instruct", "+100B Python · +20B 16K LCFT · +5B Instruct"],
        ["Peak HumanEval", "67.8% pass@1 (Code Llama 70B - Instruct)"]
      ]
    }
  ],
  "edges": [
    { "from": "tok", "to": "emb", "type": "solid" },
    { "from": "emb", "to": "rms1", "type": "solid" },
    { "from": "rms1", "to": "attn", "type": "solid" },
    { "from": "attn", "to": "add1", "type": "solid" },
    { "from": "emb", "to": "add1", "type": "skip", "fromSide": "top", "toSide": "top", "curve": 28, "label": "residual (+)" },
    { "from": "add1", "to": "rms2", "type": "solid" },
    { "from": "rms2", "to": "ffn", "type": "solid" },
    { "from": "ffn", "to": "add2", "type": "solid" },
    { "from": "add1", "to": "add2", "type": "skip", "fromSide": "bottom", "toSide": "bottom", "curve": 24, "label": "residual (+)" },
    { "from": "add2", "to": "head", "type": "solid" }
  ]
}
```

### Model & Training Hyperparameters

| Specification | Code Llama 7B | Code Llama 13B | Code Llama 34B | Code Llama 70B |
| --- | --- | --- | --- | --- |
| **Layers (\( L \))** | 32 | 40 | 48 | 80 |
| **Hidden Size (\( d_{\text{model}} \))** | 4,096 | 5,120 | 8,192 | 8,192 |
| **FFN Inner Size (\( d_{ff} \))** | 11,008 | 13,824 | 22,016 | 28,672 |
| **Query / KV Heads** | 32 Q / 32 KV (MHA) | 40 Q / 40 KV (MHA) | 64 Q / 8 KV (8:1 GQA) | 64 Q / 8 KV (8:1 GQA) |
| **Vocabulary Size** | 32,016 (incl. FIM) | 32,016 (incl. FIM) | 32,000 (no FIM) | 32,016 (incl. FIM) |
| **Infilling (FIM) Support** | Yes | Yes | No | Yes |
| **Base Code Tokens** | 500B | 500B | 500B | **1,000B (1T)** |
| **Context Window** | 16,384 trained (100K extrap.) | 16,384 trained (100K extrap.) | 16,384 trained (100K extrap.) | 16,384 trained (100K extrap.) |
| **RoPE Base Period (\( \theta \))** | 1,000,000 (LCFT) | 1,000,000 (LCFT) | 1,000,000 (LCFT) | 1,000,000 (LCFT) |

### RoPE Base-Period Scaling for 100K Context

In Rotary Position Embeddings (RoPE), each query and key feature pair \( (2i, 2i+1) \) at sequence position \( m \) is rotated by angle \( m \omega_i \), where the inverse angular frequency is defined by the base period \( \theta \):

$$
\omega_i = \theta^{-2i / d_{\text{head}}}, \qquad i \in \left\{0, 1, \dots, \frac{d_{\text{head}}}{2} - 1\right\}
$$

Llama 2 used \( \theta = 10{,}000 \), which causes attention scores to decay rapidly beyond its 4,096-token training window. During **Long-Context Fine-Tuning (LCFT)**, Meta raised the base period by \( 100\times \)—from **\( \theta = 10{,}000 \)** to **\( \theta = 1{,}000{,}000 \)**—and fine-tuned for just **20B tokens** on **16,384-token** sequences. Increasing \( \theta \) lowers the rotation frequencies of the mid- and low-frequency dimensions, reducing long-range attention decay and allowing Code Llama to extrapolate smoothly to **100,000-token** inputs at inference time with minimal degradation on short-context benchmarks.

### Causal Infilling (FIM) Objective

For the **7B**, **13B**, and **70B** models, Meta trained with a multi-task **Fill-in-the-Middle (FIM)** objective (probability \( p_{\text{FIM}} = 0.9 \) on single-file examples during code pre-training). Each file is split into a **prefix** \( P \), **middle** \( M \), and **suffix** \( S \), then serialized with four dedicated sentinel tokens into either **Prefix–Suffix–Middle (PSM)** or **Suffix–Prefix–Middle (SPM)** order (50/50 split):

$$
\text{PSM}(x) = \texttt{<PRE>}\, P \,\texttt{<SUF>}\, S \,\texttt{<MID>}\, M \,\texttt{<EOT>}
$$

$$
\text{SPM}(x) = \texttt{<PRE>}\,\texttt{<SUF>}\, S \,\texttt{<MID>}\, P \, M \,\texttt{<EOT>}
$$

Because standard autoregressive cross-entropy is applied unchanged to the reordered token stream, the models gain bidirectional IDE infilling with only a minor trade-off on left-to-right generation.

## Multi-Stage Training Pipeline & Specializations

Meta structured Code Llama as a branching specialization pipeline starting from **Llama 2** base weights (with the 34B model initialized from an unreleased internal 34B Llama 2 checkpoint):

1. **Code Pre-Training (500B tokens for 7B/13B/34B; 1T tokens for 70B):** Trained on a near-deduplicated corpus composed of **85% publicly available source code**, **8% natural language related to code** (such as Q&A discussions and code documentation), and **7% general natural language** to prevent catastrophic forgetting of English reasoning.
2. **Python Specialization (+100B tokens → `Code Llama - Python`):** Branches off the base code checkpoint and continues training on a Python-heavy mix (**75% Python**, **10% other code**, **10% code-related NL**, **5% general NL**), boosting Python benchmark accuracy substantially before long-context fine-tuning.
3. **Long-Context Fine-Tuning (+20B tokens at 16,384 context):** Raises RoPE \( \theta \) to \( 1{,}000{,}000 \) with a reduced learning rate (`2e-5`), extending effective sequence handling from 4K to 16K training windows and 100K inference contexts.
4. **Instruction & Safety Fine-Tuning (+5B tokens → `Code Llama - Instruct`):** Combines proprietary instruction/safety datasets (inherited from Llama 2 Chat alignment) with **self-instruct** synthetic programming problems generated by Llama 2 70B and verified via automated unit-test execution using Code Llama 7B—teaching the model to follow natural-language specifications, explain code, and refuse unsafe requests.

## Training Infrastructure, Compute & Cost

All Code Llama models were trained on Meta's internal clusters of **NVIDIA A100 80GB GPUs** (400 W TDP per GPU) using `bfloat16` precision and AdamW optimization. Meta reported aggregate GPU-hours and carbon emissions across the released suites rather than per-size breakdowns:

| Release Scope | Models Included | Code Specialization Tokens | Hardware | Cumulative GPU-Hours | Location-Based Emissions | Cloud-Equivalent Cost Est. |
| --- | --- | --- | --- | --- | --- | --- |
| **Initial Release (Aug 2023)** | 9 models (7B, 13B, 34B × Base/Python/Instruct) | 500B (+100B Py / +20B LCFT / +5B Inst) | NVIDIA A100 80GB | 400,000 | 65.3 tCO₂eq | ~$0.8M–$1.0M |
| **70B Expansion (Jan 2024)** | +3 models (70B × Base/Python/Instruct) | 1,000B (1T) (+100B Py / +20B LCFT / +5B Inst) | NVIDIA A100 80GB | ~1,000,000 | ~163.25 tCO₂eq | ~$2.0M–$2.5M |
| **Full Family Total** | **12 models (7B–70B)** | **500B–1T + specialization stages** | **NVIDIA A100 80GB** | **1,400,000** | **228.55 tCO₂eq** | **~$3.15M ($2.8M–$3.5M)** |

*Note: Meta matches 100% of its data center electricity use with renewable energy purchases, resulting in 0 tCO₂eq net market-based emissions.*

- **Incremental vs. From-Scratch Economics:** Because Code Llama warm-started from Llama 2 checkpoints, the **1.40M A100 GPU-hours** (~**$3.15M** cloud equivalent at 2023 A100 rates of ~$2.00–$2.50/GPU-hr) reflect **incremental specialization compute** across all 12 models. For context, pre-training **Llama 2 70B** from scratch on 2.0T tokens alone required **1.72M A100 GPU-hours** (~$3.9M), while training [StarCoder (15.5B)](/ai/llms-and-agents/starcoder/) from scratch on 1.035T tokens took **331,464 A100 GPU-hours** (~$750K).
- **Compute Scale of 70B Specialization:** Under the dense-Transformer approximation \( C \approx 6 N D \), continuing training on \( N = 70\text{B} \) parameters for \( D = 1\text{T} \) tokens requires roughly **\( 4.2 \times 10^{23} \)** FLOPs—about half the compute of the original 2T-token Llama 2 70B pre-training run, which aligns closely with the ~1.0M incremental A100 GPU-hours added by the 70B expansion.
- **Cross-Era Comparison:** See [Cost of Training Deep Learning Models](/ai/llms-and-agents/cost-of-training/) for how Code Llama compares against [GPT-3](/ai/llms-and-agents/gpt-3/), [StarCoder](/ai/llms-and-agents/starcoder/), Llama 2 70B, and [Llama 3 405B](/ai/llms-and-agents/llama-3/).

## Key Benchmark Results

Evaluated on zero-shot **HumanEval** and 3-shot **MBPP** (`pass@1` functional correctness via unit tests), Code Llama established a decisive open-weight lead across every parameter tier (Table 2 of Rozière et al.):

| Model Variant | Size | HumanEval (0-shot pass@1) | MBPP (3-shot pass@1) |
| --- | --- | --- | --- |
| **Llama 2 (General Baseline)** | 70B | 29.9% | 45.0% |
| **[StarCoder](/ai/llms-and-agents/starcoder/) (Open Baseline)** | 15.5B | 33.6% | 52.7% |
| **Code Llama (Base)** | 7B | 33.5% | 41.4% |
| **Code Llama (Base)** | 13B | 36.0% | 47.0% |
| **Code Llama (Base)** | 34B | 48.8% | 56.2% |
| **Code Llama (Base)** | 70B | 53.0% | 56.2% |
| **Code Llama - Python** | 7B | 38.4% | 47.6% |
| **Code Llama - Python** | 13B | 43.3% | 52.2% |
| **Code Llama - Python** | 34B | 53.7% | 56.2% |
| **Code Llama - Python** | 70B | 57.9% | 60.6% |
| **Code Llama - Instruct** | 7B | 34.8% | 44.4% |
| **Code Llama - Instruct** | 13B | 42.7% | 49.4% |
| **Code Llama - Instruct** | 34B | 41.5% | 57.0% |
| **Code Llama - Instruct** | **70B** | **67.8%** | **65.6%** |

- **Multilingual Synthesis (MultiPL-E):** Across Python, C++, Java, PHP, TypeScript, C#, and Bash, Code Llama outperformed all contemporary open code models, with **Code Llama 34B** and **70B** rivaling or surpassing GPT-3.5 (`gpt-3.5-turbo`) on several languages.
- **Long-Context Extrapolation (Up to 100K Tokens):** On synthetic key-retrieval and long-file code completion evaluations, RoPE base-period scaling (`θ = 1,000,000`) maintained low perplexity and high retrieval accuracy well past the 16,384-token fine-tuning window, demonstrating practical repository-level context handling without architectural changes.
- **Self-Instruct Verification:** Generating synthetic coding problems with Llama 2 and filtering answers via automated unit-test execution produced a substantial jump on **Code Llama 70B - Instruct** (67.8% HumanEval pass@1 vs. 53.0% for 70B Base).

## Limitations, Safety & Lasting Impact

- **No Infilling on 34B:** Because Meta prioritized peak left-to-right coding accuracy on the 34B checkpoint, only the **7B**, **13B**, and **70B** tiers support `<PRE>` / `<SUF>` / `<MID>` infilling—a trade-off IDE builders had to work around until the 70B release.
- **Safety & Dual-Use Red Teaming:** Meta ran dedicated red-teaming evaluations covering malware generation, vulnerability exploitation, and truthfulness. While `Code Llama - Instruct` refused malicious prompts significantly more reliably than base checkpoints, static analysis and sandboxed execution remain essential for generated code.
- **Lasting Impact:** Code Llama proved two principles that became standard across modern coding LLMs—including **DeepSeek-Coder**, **Qwen2.5-Coder**, and Meta's own **[Llama 3](/ai/llms-and-agents/llama-3/)**: (1) **continued pre-training from a strong general-purpose base model** beats training from scratch on limited code budgets, and (2) **RoPE base-period scaling** (`θ = 10K → 1M`) is a remarkably simple, effective lever for unlocking 100K+ repository-scale context windows.

## References & Provenance

| Type | Source | Link |
| --- | --- | --- |
| Canonical Paper (arXiv) | Baptiste Rozière et al. (Meta AI) — *Code Llama: Open Foundation Models for Code* (Aug 2023 / Jan 2024) | [arXiv:2308.12950](https://arxiv.org/abs/2308.12950) / [arXiv PDF](https://arxiv.org/pdf/2308.12950) |
| Official Code Release | Meta AI — Code Llama inference scripts, FIM examples, and model cards | [GitHub Repository](https://github.com/facebookresearch/codellama) |
| Official Weights & Model Cards | Meta Llama on Hugging Face — `codellama/CodeLlama-7b`, `13b`, `34b`, `70b` | [Hugging Face Collection](https://huggingface.co/codellama) |
| Related Site Pages | Transformer foundation, prior open code LLM, Llama 3 successor, timeline, and training cost comparison | [Attention Is All You Need](/ai/deep-learning/attention-is-all-you-need/) / [StarCoder](/ai/llms-and-agents/starcoder/) / [Llama 3](/ai/llms-and-agents/llama-3/) / [Deep Learning Timeline](/ai/deep-learning/timeline/) / [Cost of Training](/ai/llms-and-agents/cost-of-training/) |
