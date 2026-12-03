---
title: "StarCoder: May the Source Be with You!"
linkTitle: "(2023) StarCoder"
weight: 2023
date: 2026-12-03
description: "Technical summary of BigCode's 2023 paper introducing StarCoderBase and StarCoder (15.5B parameters)—open-access code language models with an 8K context window, Multi-Query Attention, Fill-in-the-Middle training, and transparent data governance over 1T+ tokens."
domains:
  - "AI"
tags:
  - "llm"
  - "code-generation"
  - "transformers"
  - "deep-learning"
  - "architectures"
  - "open-weights"
  - "bigcode"
timeline:
  id: "starcoder-2023"
  timelines:
    - "deep-learning"
  date: "2023-05"
  display_date: "May 2023"
  era: "Transformers & Foundation Models"
  milestone: "StarCoder (15.5B): Open-Access 8K-Context Code LLM with Multi-Query Attention & FIM"
  builds_on:
    - "transformer-2017"
    - "gpt-1-2018"
    - "scaling-laws-gpt3-2020"
training_cost:
  id: "starcoder-15b-2023"
  name: "StarCoder (15.5B)"
  organization: "BigCode (Hugging Face & ServiceNow)"
  year: 2023
  date: "2023-05"
  category: "Open-Weight LLM"
  parameters: "15.5B"
  gpus: 512
  hardware: "NVIDIA A100 80GB"
  wall_hours: 647
  gpu_hours: 331464
  cost_usd: 750000
  cost_low_usd: 660000
  cost_high_usd: 830000
  cost_basis: "331,464 A100 80GB GPU-hrs (320,256 base + 11,208 Python FT) at ~$2.00-$2.50/GPU-hr cloud equivalent"
  estimate_type: "cloud-equivalent"
  tokens: 1035000000000
  dataset: "The Stack v1.2 (1T tokens across 86 languages + GitHub data) + 35B Python tokens"
  source: "Li et al. (BigCode, May 2023, arXiv:2305.06161)"
---

Raymond Li, Loubna Ben Allal, Yangtian Zi, and collaborators across the **BigCode** open-science project (jointly stewarded by Hugging Face and ServiceNow Research) released **StarCoderBase** and **StarCoder** in [*StarCoder: may the source be with you!*](https://arxiv.org/abs/2305.06161) (May 2023; [arXiv PDF](https://arxiv.org/pdf/2305.06161), [local PDF](/pdfs/starcoder.pdf)).

Built as a transparent, permissively trained alternative to closed code-generation APIs, **StarCoderBase** is a **15.5B-parameter** decoder-only [Transformer](/ai/deep-learning/attention-is-all-you-need/) trained on **1 trillion tokens** drawn from **The Stack v1.2**—spanning 86 programming languages alongside GitHub commits, issues, and Jupyter notebooks—with an **8,192-token context window**, **Multi-Query Attention (MQA)**, and **Fill-in-the-Middle (FIM)** infilling. Continuing training on an additional **35 billion Python tokens** produced **StarCoder**, which reached **33.6% pass@1** on **HumanEval** (**40.8%** with a technical-assistant prompt) and **52.7%** on **MBPP**, outperforming earlier open code models and matching or exceeding closed models such as OpenAI's `code-cushman-001`.

## Original Paper (PDF)

Use the arrows, click the left/right edges of a page, or focus the viewer and press `←` / `→` to read Li et al.'s [original May 2023 paper](/pdfs/starcoder.pdf) ([arXiv PDF](https://arxiv.org/pdf/2305.06161)):

{{< pdf-slides src="/pdfs/starcoder.pdf" title="StarCoder: may the source be with you! (Li et al., 2023)" aspect="17/22" >}}

## Simplified in Plain English

In early 2023, the strongest coding assistants were locked behind proprietary APIs, while open-source alternatives either lagged in accuracy, supported short context windows, or lacked transparent training-data governance.

**StarCoder addressed this with four practical ideas:**

1. **Read code across 86 languages, then specialize in Python:** BigCode first trained **StarCoderBase** on 1 trillion tokens of permissively licensed source code, pull-request discussions, commit diffs, and notebooks. They then gave it a short, focused "finishing school" of 35 billion Python tokens to create **StarCoder**.
2. **Fill in the middle, not just the end:** Real developers rarely write files strictly top-to-bottom—they edit functions in the middle of existing files. Half of StarCoder's training examples rearranged each file into *prefix + suffix → middle*, teaching the model to look both above and below the cursor when suggesting code.
3. **Shrink memory overhead for fast IDE autocomplete (Multi-Query Attention):** Standard Transformers keep separate Key and Value memory caches for every attention head. StarCoder uses **48 Query heads** that all share **1 single Key/Value head**, shrinking the KV cache by **48×** so an 8,192-token file fits comfortably in GPU memory during interactive completion.
4. **Respect developer privacy and licensing:** Before training, BigCode filtered repositories to permissive licenses, built an opt-out tool so authors could remove their code from the dataset, and ran a dedicated neural scrubber (**StarPII**) to redact emails, keys, and passwords.

## Why StarCoder?

Prior code language models faced sharp trade-offs across openness, context length, infilling support, and inference efficiency:

| Model | Release | Params | Context | Attention | Infilling (FIM) | Weights & Data Governance |
| --- | --- | --- | --- | --- | --- | --- |
| **Codex (`code-cushman-001`)** | 2021 | ~12B (est.) | 2,048 | Standard MHA | Separate edit API | Closed weights & undisclosed corpus |
| **InCoder-6.7B** | 2022 | 6.7B | 2,048 | Standard MHA | Yes (causal masking) | Open weights, mixed GitHub + StackOverflow |
| **CodeGen-16B-Mono** | 2022 | 16.1B | 2,048 | Standard MHA | No | Open weights, Python-specialized |
| **SantaCoder** | Jan 2023 | 1.1B | 2,048 | **Multi-Query (MQA)** | Yes (FIM 0.5) | Open weights, The Stack (Python/Java/JS) |
| **StarCoderBase / StarCoder** | **May 2023** | **15.5B** | **8,192** | **Multi-Query (MQA)** | **Yes (FIM 0.5)** | **OpenRAIL-M weights + The Stack v1.2 + StarPII + Opt-Out** |

StarCoder scaled the **SantaCoder** architectural recipe (MQA + FIM) by more than \( 14\times \) in parameters and \( 4\times \) in context length while keeping the entire data curation, PII redaction, and evaluation pipeline open to the research community.

## Architecture

StarCoder uses a **40-layer Pre-LayerNorm decoder-only Transformer** with **\( d_{\text{model}} = 6{,}144 \)**, **learned absolute positional embeddings** up to **8,192 tokens**, **GELU** feed-forward layers, **FlashAttention**, and **Multi-Query Attention** (48 query heads sharing a single key/value head of dimension \( d_{\text{head}} = 128 \)).

Toggle between **StarCoderBase (1T Multi-Lang)** and **StarCoder (+35B Python FT)** below, or click any block to inspect its tensor shapes and design choices:

```model-diagram
{
  "title": "StarCoder Decoder-Only Code Transformer Architecture (15.5B Parameters)",
  "cols": 5,
  "rows": 2,
  "padTop": 42,
  "padBottom": 26,
  "rowStep": 102,
  "boxHeight": 56,
  "crossEdgeLabel": "FIM sentinel routing & autoregressive output",
  "defaultVariant": 0,
  "defaultNode": 2,
  "variants": [
    {
      "id": "base",
      "label": "StarCoderBase (1T Multi-Lang)",
      "summary": "Stage 1 · 15.5B params · L=40 Pre-LN blocks · d_model=6,144 · 48 Q / 1 KV MQA · 8,192 ctx · 1T tokens (86 languages)",
      "groupLabels": {
        "block": "Pre-LN Decoder Block × 40 (MQA + FlashAttention, d_model = 6,144)"
      },
      "overrides": {
        "tok": {
          "sublabel": "8,192 tok · 86 langs + FIM",
          "role": "Byte-level BPE (49,152 vocab) over The Stack v1.2 with 50% FIM sentinel packing"
        },
        "head": {
          "sublabel": "1T tokens · 320,256 GPU-hrs",
          "role": "Weight-tied LM head predicting next code/text token across 86 programming languages"
        }
      }
    },
    {
      "id": "python",
      "label": "StarCoder (+35B Python FT)",
      "summary": "Stage 2 · 15.5B params · Continued training on +35B Python tokens · lr=5×10⁻⁵→5×10⁻⁶ · +11,208 GPU-hrs · 33.6% HumanEval",
      "groupLabels": {
        "block": "Python-Specialized Decoder Block × 40 (All Weights Continued)"
      },
      "overrides": {
        "tok": {
          "sublabel": "8,192 tok · Python + FIM",
          "role": "35B Python-filtered tokens from The Stack v1.2 preserving 8K context & FIM sentinels"
        },
        "head": {
          "sublabel": "+35B Python · 11,208 GPU-hrs",
          "role": "Boosts Python HumanEval pass@1 from 30.4% to 33.6% (40.8% with Tech Assistant prompt)"
        }
      }
    }
  ],
  "groups": [
    {
      "id": "block",
      "label": "Pre-LN Decoder Block × 40 (MQA + FlashAttention, d_model = 6,144)",
      "colStart": 2,
      "colEnd": 3,
      "rowStart": 0,
      "rowEnd": 1
    }
  ],
  "nodes": [
    {
      "id": "tok",
      "name": "Byte-Level BPE + FIM",
      "kind": "input",
      "kindLabel": "Input",
      "sublabel": "8,192 tok · 86 langs + FIM",
      "role": "49,152-token byte-level BPE with digit splitting and FIM/GitHub metadata sentinels",
      "col": 0,
      "row": 0.5,
      "w": 150,
      "metrics": [
        ["Vocabulary", "49,152 byte-level BPE tokens (digits split individually)"],
        ["Context Window", "8,192 tokens (4× longer than Codex / CodeGen)"],
        ["FIM Sentinels", "<fim_prefix>, <fim_middle>, <fim_suffix>, <fim_pad>"],
        ["Metadata Tokens", "Repo/file name, stars, commit, issue & notebook sentinels"]
      ]
    },
    {
      "id": "emb",
      "name": "Token + Pos Emb",
      "kind": "embed",
      "kindLabel": "Embed",
      "sublabel": "h₀ = W_e[x] + W_p (6,144-D)",
      "role": "Sums token embeddings with learned absolute positional embeddings up to 8,192",
      "col": 1,
      "row": 0.5,
      "w": 150,
      "metrics": [
        ["Hidden Dim (d_model)", "6,144"],
        ["Positional Encoding", "Learned absolute embeddings (positions 0..8,191)"],
        ["Embedding Params", "~302M (token) + ~50M (position)"],
        ["Precision", "bfloat16 mixed-precision training"]
      ]
    },
    {
      "id": "attn",
      "name": "Flash Multi-Query Attn",
      "kind": "attn",
      "kindLabel": "MQA",
      "sublabel": "48 Q heads / 1 KV head (128-D)",
      "role": "Pre-LN causal Multi-Query Attention accelerated with FlashAttention kernels",
      "col": 2,
      "row": 0,
      "w": 158,
      "metrics": [
        ["Query Heads (n_q)", "48 heads × 128-D = 6,144-D"],
        ["Key/Value Heads (n_kv)", "1 shared KV head × 128-D (48× KV-cache reduction)"],
        ["Kernel", "IO-aware FlashAttention over 8,192-token sequences"],
        ["Normalization", "Pre-LayerNorm applied before Q/K/V projection"]
      ]
    },
    {
      "id": "add1",
      "name": "Residual Add 1",
      "kind": "norm",
      "kindLabel": "Residual",
      "sublabel": "h' = h + MQA(LN(h))",
      "role": "First Pre-LN residual connection preserving clean gradient highway across 40 layers",
      "col": 3,
      "row": 0,
      "w": 146,
      "metrics": [
        ["Placement", "Pre-LN residual stream (GPT-2 / Megatron-LM style)"],
        ["Attention Dropout", "0.1"],
        ["Parallelism", "Tensor-parallel column/row split across 8 GPUs/node"],
        ["Layer Count", "40 identical decoder blocks"]
      ]
    },
    {
      "id": "ffn",
      "name": "Position-Wise FFN",
      "kind": "ffn",
      "kindLabel": "FFN + GELU",
      "sublabel": "6,144 → 24,576 → 6,144",
      "role": "Pre-LN two-layer MLP with 4× expansion and GELU activation",
      "col": 2,
      "row": 1,
      "w": 158,
      "metrics": [
        ["Inner Dim (d_ff)", "24,576 (4 × d_model)"],
        ["Activation", "GELU"],
        ["Normalization", "Pre-LayerNorm prior to up-projection"],
        ["Dominant Weight Share", "~12.1B params across 40 FFN sub-layers"]
      ]
    },
    {
      "id": "add2",
      "name": "Residual Add 2 + Final LN",
      "kind": "norm",
      "kindLabel": "Residual",
      "sublabel": "h_out = LN_f(h' + FFN(LN(h')))",
      "role": "Completes each block and applies final LayerNorm after layer 40",
      "col": 3,
      "row": 1,
      "w": 146,
      "metrics": [
        ["Output Shape", "8,192 × 6,144 contextual code states"],
        ["Total Parameters", "15.5B trainable parameters"],
        ["Global Batch Size", "512 sequences (~4.19M tokens/step)"],
        ["Optimizer", "AdamW (β₁=0.9, β₂=0.95, weight decay 0.1)"]
      ]
    },
    {
      "id": "head",
      "name": "Autoregressive LM Head",
      "kind": "output",
      "kindLabel": "LM Output",
      "sublabel": "1T tokens · 320,256 GPU-hrs",
      "role": "Linear projection to 49,152 vocabulary logits with cross-entropy loss",
      "col": 4,
      "row": 0.5,
      "w": 150,
      "metrics": [
        ["Projection", "6,144 → 49,152 vocabulary logits"],
        ["Objective", "Causal next-token cross-entropy (50% standard, 50% FIM)"],
        ["Base Training", "250K steps (~1T tokens) on 512 × A100 80GB"],
        ["Python Fine-Tuning", "+35B Python tokens (2 epochs, ~8.5K steps)"]
      ]
    }
  ],
  "edges": [
    { "from": "tok", "to": "emb", "type": "solid" },
    { "from": "emb", "to": "attn", "type": "solid" },
    { "from": "attn", "to": "add1", "type": "solid" },
    { "from": "emb", "to": "add1", "type": "skip", "fromSide": "top", "toSide": "top", "curve": 28, "label": "residual (+)" },
    { "from": "add1", "to": "ffn", "type": "solid" },
    { "from": "ffn", "to": "add2", "type": "solid" },
    { "from": "add1", "to": "add2", "type": "skip", "fromSide": "bottom", "toSide": "bottom", "curve": 24, "label": "residual (+)" },
    { "from": "add2", "to": "head", "type": "solid" }
  ]
}
```

### Model & Training Hyperparameters

| Hyperparameter | StarCoderBase (Stage 1) | StarCoder (Stage 2 Python FT) |
| --- | --- | --- |
| **Layers (\( L \))** | 40 Pre-LN decoder blocks | 40 (continued from Base) |
| **Hidden Size (\( d_{\text{model}} \))** | 6,144 | 6,144 |
| **Feed-Forward Inner Size (\( d_{ff} \))** | 24,576 (\( 4 \times d_{\text{model}} \)) | 24,576 |
| **Attention Mechanism** | Multi-Query Attention (48 Q heads, 1 KV head, \( d_{\text{head}} = 128 \)) | Same |
| **Activation & Positional Encoding** | GELU · Learned absolute embeddings (\( n_{\text{ctx}} = 8{,}192 \)) | Same |
| **Vocabulary** | 49,152 byte-level BPE (digit-splitting + FIM/metadata sentinels) | Same |
| **Total Parameters** | **15.5B** | **15.5B** |
| **Training Tokens** | **1.0T** (The Stack v1.2, 86 languages + GitHub data) | **+35B** Python tokens (2 epochs) |
| **Global Batch Size** | 512 sequences (~4.19M tokens/step) | 512 sequences (~4.19M tokens/step) |
| **Optimizer & LR Schedule** | AdamW · warmup + cosine decay (`lr = 3e-4 → 3e-5`) | AdamW · warmup + cosine decay (`lr = 5e-5 → 5e-6`) |
| **FIM Rate** | 0.5 (PSM / SPM random split) | 0.5 (preserved) |

### Multi-Query Attention (MQA) KV-Cache Efficiency

In standard Multi-Head Attention (MHA) with \( n_q = 48 \) heads, each autoregressive generation step caches \( 2 \cdot L \cdot n_q \cdot d_{\text{head}} \) key and value elements per token. By sharing a single Key and Value projection (\( n_{kv} = 1 \)) across all 48 Query heads, StarCoder reduces per-token KV-cache memory by a factor of \( n_q = 48 \):

$$
\text{KV}_{\text{MHA}}(T) = 2 \cdot L \cdot n_q \cdot d_{\text{head}} \cdot T \cdot b, \qquad \text{KV}_{\text{MQA}}(T) = 2 \cdot L \cdot 1 \cdot d_{\text{head}} \cdot T \cdot b = \frac{\text{KV}_{\text{MHA}}(T)}{48}
$$

For a full **\( T = 8{,}192 \)** context in `bfloat16` (\( b = 2\text{ bytes} \)) across \( L = 40 \) layers with \( d_{\text{head}} = 128 \), MHA would require **~8.05 GB per sequence** for the KV cache alone, whereas StarCoder's MQA reduces that to just **~168 MB per sequence**—enabling high-batch serving and responsive long-context IDE completion.

### Fill-in-the-Middle (FIM) Training Objective

With probability \( p_{\text{FIM}} = 0.5 \), each training document \( x \) is split at random character offsets into a **prefix** \( P \), **middle** \( M \), and **suffix** \( S \), then reordered into either **Prefix–Suffix–Middle (PSM)** or **Suffix–Prefix–Middle (SPM)** form using dedicated sentinel tokens:

$$
\text{PSM}(x) = \texttt{<fim\_prefix>}\, P \, \texttt{<fim\_suffix>}\, S \, \texttt{<fim\_middle>}\, M \, \texttt{<|endoftext|>}
$$

Because standard causal cross-entropy is still computed over the reordered sequence, the model learns bidirectional code infilling with zero changes to the Transformer architecture or left-to-right loss function.

## Dataset, PII Redaction & Data Governance

BigCode treated data provenance and responsible release as first-class engineering requirements:

- **The Stack v1.2 (Filtered):** Constructed from permissively licensed GitHub repositories across **86 programming languages** (~783 GB after near-deduplication and quality filtering), supplemented by **GitHub issues** (~54 GB), **Git commits** (~64 GB), and **Jupyter notebooks** (~33 GB) so the model could learn developer discourse, edits, and data-science workflows alongside raw source files.
- **Developer Opt-Out:** BigCode operated an open *"Am I in The Stack?"* portal allowing developers to check whether their repositories appeared in the dataset and request removal prior to training.
- **StarPII Scrubbing:** To reduce memorization of sensitive credentials, BigCode trained a dedicated encoder-based Named Entity Recognition model (**StarPII**) on human-annotated code to detect and replace names, email addresses, API keys, passwords, and IP addresses with structured placeholders before pre-training.
- **BigCode OpenRAIL-M License:** Model weights were released under a royalty-free, commercially usable Responsible AI License that permits downstream fine-tuning and deployment while prohibiting malicious use cases (such as malware generation or targeted exploitation).

## Training Infrastructure, Compute & Cost

StarCoderBase and StarCoder were trained on a dedicated cluster of **512 × NVIDIA A100 80GB GPUs** (64 nodes × 8 GPUs) using **Megatron-LM** with **3D parallelism** (tensor, pipeline, and data parallelism) combined with **FlashAttention** and `bfloat16` precision:

| Stage | Tokens | Hardware | GPU-Hours | Wall-Clock Time | Cloud-Equivalent Cost Est. |
| --- | --- | --- | --- | --- | --- |
| **StarCoderBase (Pre-Training)** | 1,000B (1.0T) | 512 × NVIDIA A100 80GB | 320,256 | ~625 hrs (~26 days) | ~$640K–$800K |
| **StarCoder (Python Fine-Tuning)** | +35B | 512 × NVIDIA A100 80GB | 11,208 | ~22 hrs (~0.9 days) | ~$22K–$28K |
| **Combined Total** | **1,035B (1.035T)** | **512 × NVIDIA A100 80GB** | **331,464** | **~647 hrs (~27 days)** | **~$750K ($660K–$830K)** |

- **Compute & Over-Training:** Under the standard dense-Transformer estimate \( C \approx 6 N D \), training \( N = 15.5\text{B} \) parameters on \( D = 1.035\text{T} \) tokens requires roughly **\( 9.6 \times 10^{22} \)** FLOPs (~67 tokens per parameter—deliberately trained well beyond the Chinchilla \( 20N \) optimum so a compact 15.5B model could serve fast in production).
- **Carbon Footprint:** BigCode reported total pre-training and fine-tuning electricity usage corresponding to roughly **16.68 metric tons of \(\text{CO}_2\text{eq}\)** under their cluster's grid intensity.
- **Cost Context:** Valuing the **331,464 A100 GPU-hours** at contemporaneous 2023 cloud A100 80GB rates (~$2.00–$2.50/GPU-hr) places the full StarCoder run at **~$750,000** (~$660K–$830K)—roughly \( 5\times \) cheaper than Meta's general-purpose Llama 2 70B (~$3.9M) and two orders of magnitude cheaper than frontier 2024 runs like [Llama 3 405B](/ai/llms-and-agents/llama-3/) (~$62M–$93M). See the [Cost of Training Deep Learning Models](/ai/llms-and-agents/cost-of-training/) page for the full cross-era comparison.

## Key Benchmark Results

Evaluated across Python synthesis, multilingual translation, and data-science completion benchmarks, StarCoder set a new open-access bar at the 15B scale:

| Model | Params | HumanEval (pass@1) | MBPP (pass@1) | Notes |
| --- | --- | --- | --- | --- |
| **CodeGen-16B-Mono** | 16.1B | 29.3% | 35.3% | Earlier open Python-specialized baseline |
| **code-cushman-001** *(Closed)* | ~12B (est.) | 33.5% | 45.9% | Proprietary OpenAI Codex API baseline |
| **StarCoderBase** | 15.5B | 30.4% | 49.0% | 86-language base model (1T tokens) |
| **StarCoder** | 15.5B | **33.6%** | **52.7%** | +35B Python fine-tuning |
| **StarCoder + Tech Assistant Prompt** | 15.5B | **40.8%** | — | Few-shot technical assistant persona prompt |

- **MultiPL-E (Multilingual Code):** Across 19 languages translated from HumanEval and MBPP (including C++, Java, JavaScript, TypeScript, Go, Rust, and PHP), StarCoderBase and StarCoder outperformed all contemporary open code LLMs and matched `code-cushman-001` on the majority of languages.
- **DS-1000 (Data Science):** Leveraging Jupyter notebooks in The Stack v1.2, StarCoderBase achieved **23.8%** overall completion accuracy on DS-1000 (covering NumPy, Pandas, SciPy, PyTorch, TensorFlow, Scikit-learn, and Matplotlib), substantially ahead of prior open models.
- **Tech Assistant Prompt:** Simply prefixing StarCoder with a structured conversational technical-assistant prompt unlocked chat-style coding help without any RLHF or instruction fine-tuning, raising HumanEval pass@1 from **33.6%** to **40.8%**.

## Limitations, Safety & Lasting Impact

- **Attribution & Memorization:** Like all large code models, StarCoder can occasionally reproduce verbatim snippets from popular repositories; BigCode paired the release with a public membership-search tool so users could trace generated code back to The Stack for license attribution.
- **Security & Reasoning Limits:** Base completions can still emit insecure coding patterns (e.g., SQL injection or unsafe deserialization) if not guided by prompts or static analyzers, and the 15.5B parameter count trails much larger general-purpose models on open-ended natural-language reasoning.
- **Lasting Impact:** StarCoder established the blueprint for **open, governance-first code LLMs**—combining permissive data curation, opt-out tooling, PII scrubbing, long-context MQA, and FIM infilling—directly paving the way for **[Code Llama](/ai/llms-and-agents/code-llama/)**, **DeepSeek-Coder**, **Qwen-Coder**, and BigCode's own **StarCoder2**.

## References & Provenance

| Type | Source | Link |
| --- | --- | --- |
| Canonical Paper (arXiv) | Raymond Li et al. (BigCode) — *StarCoder: may the source be with you!* (May 2023) | [arXiv:2305.06161](https://arxiv.org/abs/2305.06161) / [arXiv PDF](https://arxiv.org/pdf/2305.06161) |
| Local Viewer Copy | Local copy of *StarCoder: may the source be with you!* for in-page PDF.js viewing | [Local PDF](/pdfs/starcoder.pdf) |
| Official Weights & Model Card | BigCode on Hugging Face — `bigcode/starcoder` & `bigcode/starcoderbase` | [Hugging Face Model Card](https://huggingface.co/bigcode/starcoder) |
| Official Code Release | BigCode — StarCoder training, evaluation, and inference repository | [GitHub Repository](https://github.com/bigcode-project/starcoder) |
| Related Site Pages | Transformer foundation, autoregressive lineage, timeline, and training cost comparison | [Attention Is All You Need](/ai/deep-learning/attention-is-all-you-need/) / [GPT-1](/ai/llms-and-agents/gpt-1/) / [Code Llama](/ai/llms-and-agents/code-llama/) / [Llama 3](/ai/llms-and-agents/llama-3/) / [Deep Learning Timeline](/ai/deep-learning/timeline/) / [Cost of Training](/ai/llms-and-agents/cost-of-training/) |
