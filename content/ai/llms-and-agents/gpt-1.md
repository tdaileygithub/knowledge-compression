---
title: "GPT-1: Improving Language Understanding by Generative Pre-Training"
linkTitle: "(2018) GPT-1"
weight: 2018
date: 2026-12-03
description: "Summary of Radford et al.'s landmark 2018 paper introducing GPT-1 (117M parameters)—demonstrating that unsupervised generative pre-training of a decoder-only Transformer followed by discriminative fine-tuning achieves state-of-the-art results across NLU benchmarks."
domains:
  - "AI"
tags:
  - "llm"
  - "transformers"
  - "deep-learning"
  - "architectures"
  - "nlp"
  - "pre-training"
timeline:
  id: "gpt-1-2018"
  timelines:
    - "deep-learning"
  date: "2018-06"
  display_date: "Jun 2018"
  era: "Transformers & Foundation Models"
  milestone: "GPT-1: Generative Pre-Training of a Decoder-Only Transformer"
  builds_on:
    - "transformer-2017"
training_cost:
  id: "gpt-1-117m-2018"
  name: "GPT-1 (117M)"
  organization: "OpenAI"
  year: 2018
  date: "2018-06"
  category: "Sequence / NLP"
  parameters: "117M"
  gpus: 8
  hardware: "NVIDIA Pascal GPUs (8 × P600/P6000-class)"
  wall_hours: 720
  gpu_hours: 5760
  cost_usd: 10000
  cost_low_usd: 8000
  cost_high_usd: 15000
  cost_basis: "~1 month on 8 GPUs (0.96 PF-days, ~5,760 GPU-hrs) at ~$1.50-$2.50/GPU-hr cloud equivalent"
  estimate_type: "cloud-equivalent"
  tokens: 100000000000
  dataset: "BooksCorpus (~7,000 books, 100 epochs, ~100B tokens seen)"
  source: "Radford et al. (OpenAI, June 2018); OpenAI blog (0.96 PF-days)"
---

Alec Radford, Karthik Narasimhan, Tim Salimans, and Ilya Sutskever introduced **GPT-1** (*Generative Pre-trained Transformer*) in [*Improving Language Understanding by Generative Pre-Training*](https://www.cs.ubc.ca/~amuham01/LING530/papers/radford2018improving.pdf) (OpenAI technical report, June 2018; [UBC PDF mirror](https://www.cs.ubc.ca/~amuham01/LING530/papers/radford2018improving.pdf), [OpenAI announcement](https://openai.com/index/language-unsupervised/), [local PDF](/pdfs/gpt1_improving_language_understanding.pdf)).

Rather than designing a bespoke neural architecture for each natural language understanding (NLU) task, GPT-1 demonstrated a unified **two-stage semi-supervised paradigm**: first, **generatively pre-train** a 12-layer, **117M-parameter** decoder-only [Transformer](/ai/deep-learning/attention-is-all-you-need/) via left-to-right language modeling on unlabeled long-form text (**BooksCorpus**); second, **discriminatively fine-tune** the exact same model on downstream tasks using task-aware input formatting and a single linear output layer. Evaluated across 12 diverse NLU benchmarks, GPT-1 surpassed prior state-of-the-art models on **9 of 12 tasks**, boosting **Story Cloze** by **+8.9%** (to **86.5%**), **RACE** reading comprehension by **+5.7%** (to **59.0%**), and the overall **GLUE** benchmark by **+5.5%** (to **72.8**).

## Original Paper (PDF)

Use the arrows, click the left/right edges of a page, or focus the viewer and press `←` / `→` to read Radford et al.'s [original June 2018 paper](/pdfs/gpt1_improving_language_understanding.pdf) ([UBC mirror](https://www.cs.ubc.ca/~amuham01/LING530/papers/radford2018improving.pdf)):

{{< pdf-slides src="/pdfs/gpt1_improving_language_understanding.pdf" title="Improving Language Understanding by Generative Pre-Training (Radford et al., 2018)" aspect="17/22" >}}

## Simplified in Plain English

Before 2018, building an AI system for a new language task—such as answering reading-comprehension questions, checking whether two sentences contradict each other, or scoring movie reviews—meant designing a custom neural network from scratch and feeding it tens of thousands of manually labeled examples.

**GPT-1 flipped that workflow into a two-step recipe:**

1. **Read thousands of books first (Generative Pre-Training):** Give a single decoder-only Transformer over 7,000 unpublished novels and play a simple game: *read the story so far and predict the next word*. No human labels are needed. To get good at next-word prediction across long chapters, the model must implicitly learn grammar, coreference, world facts, and narrative cause-and-effect.
2. **Adapt with minimal changes (Discriminative Fine-Tuning):** Once pre-trained, keep the entire Transformer intact, reformat each downstream task into a single flat sequence of tokens (separated by special delimiter tokens), attach one tiny linear prediction layer on top, and fine-tune for just **3 epochs**.

This simple idea—*pre-train one general autoregressive Transformer on raw text, then specialize it cheaply*—launched the entire **GPT lineage** ([GPT-3](/ai/llms-and-agents/gpt-3/) and modern LLMs) and directly catalyzed the broader pre-train-then-fine-tune revolution alongside [BERT](/ai/deep-learning/bert/).

## Why Generative Pre-Training?

Prior transfer-learning methods in NLP struggled with two core bottlenecks:

- **Word-level static embeddings (Word2Vec, GloVe):** Transferred only shallow lexical features into the first layer of a task-specific RNN or CNN, leaving higher-level syntax and semantics to be relearned from scarce labeled data.
- **Task-specific architectures with auxiliary objectives:** Even contextual encoders like **ELMo** required plugging frozen representations into heavily engineered, task-specific downstream models (such as BiLSTMs with custom cross-attention).

| Paradigm | Representative Model | Pre-Training Objective | Downstream Adaptation | Architectural Changes per Task |
| --- | --- | --- | --- | --- |
| **Static Word Vectors** | Word2Vec / GloVe | Local co-occurrence / skip-gram | Initialize embedding table | Full custom model per task |
| **Feature-Based Contextual** | ELMo | Bidirectional LSTM language model | Frozen features into task model | Custom BiLSTM / attention head |
| **Generative Pre-Training + Fine-Tuning** | **GPT-1 (2018)** | **Causal Transformer LM on BooksCorpus** | **Fine-tune all weights + aux LM loss** | **Minimal: single linear head \( W_y \)** |
| **Bidirectional Masked Pre-Training** | [BERT (2018)](/ai/deep-learning/bert/) | Masked LM + Next Sentence Prediction | Fine-tune all weights | Minimal: single output layer |

## Architecture

GPT-1 adapts the decoder stack from [Vaswani et al. (2017)](/ai/deep-learning/attention-is-all-you-need/) into a standalone **12-layer causal (masked) Transformer decoder**—dropping the encoder and encoder-decoder cross-attention sub-layers. Unlike later GPT-2 and [GPT-3](/ai/llms-and-agents/gpt-3/) models that moved LayerNorm to the input of each sub-layer (*Pre-LN*), GPT-1 retained the original **Post-LayerNorm** residual layout while introducing two choices that became standard across modern Transformers: **learned absolute positional embeddings** (up to 512 tokens) and **GELU** feed-forward activations.

Toggle between **Pre-Training (LM)** and **Fine-Tuning (Task + Aux LM)** below, or click any block to inspect its dimensions and hyperparameters:

```model-diagram
{
  "title": "GPT-1 Decoder-Only Transformer Architecture (117M Parameters)",
  "cols": 5,
  "rows": 2,
  "padTop": 42,
  "padBottom": 26,
  "rowStep": 102,
  "boxHeight": 56,
  "crossEdgeLabel": "Pre-training vs. fine-tuning output branch",
  "defaultVariant": 0,
  "defaultNode": 2,
  "variants": [
    {
      "id": "pretrain",
      "label": "Pre-Training (LM)",
      "summary": "Stage 1 · 117M params · L=12 Post-LN blocks · d_model=768 · 12 heads (d_head=64) · 40K BPE · BooksCorpus (100 epochs)",
      "groupLabels": {
        "block": "Post-LN Causal Decoder Block × 12 (d_model = 768)"
      },
      "overrides": {
        "tok": {
          "sublabel": "512-tok contiguous span",
          "role": "Randomly sampled 512-token contiguous spans from BooksCorpus via 40,000-merge BPE"
        },
        "head_lm": {
          "sublabel": "Weight-tied W_e^T (L₁)",
          "role": "Next-token softmax over 40K BPE vocab optimizing autoregressive log-likelihood L₁"
        },
        "head_ft": {
          "sublabel": "Inactive during Stage 1",
          "role": "Task-specific linear head W_y is added only during Stage 2 supervised fine-tuning"
        }
      }
    },
    {
      "id": "finetune",
      "label": "Fine-Tuning (Task + Aux LM)",
      "summary": "Stage 2 · Structured traversal ([Start]/[Delim]/[Extract]) · Linear head W_y · L₃ = L₂ + 0.5·L₁ · 3 epochs · lr=6.25×10⁻⁵",
      "groupLabels": {
        "block": "Shared Pre-Trained Decoder × 12 (All Weights Fine-Tuned)"
      },
      "overrides": {
        "tok": {
          "sublabel": "[Start] x [Delim] y [Extract]",
          "role": "Task-aware linear traversal converting pairs/choices into a single token sequence"
        },
        "head_lm": {
          "sublabel": "Aux LM Regularizer (λ·L₁)",
          "role": "Auxiliary next-token loss weighted by λ = 0.5 improves generalization and convergence"
        },
        "head_ft": {
          "sublabel": "Linear W_y on [Extract] (L₂)",
          "role": "Projects final block activation h_l^m to class logits with task cross-entropy loss L₂"
        }
      }
    }
  ],
  "groups": [
    {
      "id": "block",
      "label": "Post-LN Causal Decoder Block × 12 (d_model = 768)",
      "colStart": 2,
      "colEnd": 3,
      "rowStart": 0,
      "rowEnd": 1
    }
  ],
  "nodes": [
    {
      "id": "tok",
      "name": "BPE Token Sequence",
      "kind": "input",
      "kindLabel": "Input",
      "sublabel": "512-tok contiguous span",
      "role": "40,000-merge Byte-Pair Encoding (ftfy + spaCy) up to n_ctx = 512",
      "col": 0,
      "row": 0.5,
      "w": 146,
      "metrics": [
        ["Tokenizer", "BPE with 40,000 merges (spaCy + ftfy preprocessing)"],
        ["Context Window", "n_ctx = 512 tokens"],
        ["Special Tokens", "[Start], [Delim], [Extract] added for Stage 2 fine-tuning"],
        ["Pre-Training Corpus", "BooksCorpus (~7,000 unpublished books)"]
      ]
    },
    {
      "id": "emb",
      "name": "Token + Pos Emb",
      "kind": "embed",
      "kindLabel": "Embed",
      "sublabel": "h₀ = U W_e + W_p (768-D)",
      "role": "Sums token embedding lookup with learned absolute positional embedding",
      "col": 1,
      "row": 0.5,
      "w": 146,
      "metrics": [
        ["Hidden Dim (d_model)", "768"],
        ["Positional Encoding", "Learned absolute embeddings (positions 0..511)"],
        ["Weight Tying", "W_e shared between input embedding and output LM head"],
        ["Embedding Dropout", "0.1"]
      ]
    },
    {
      "id": "attn",
      "name": "Masked Multi-Head Attn",
      "kind": "attn",
      "kindLabel": "Attention",
      "sublabel": "12 heads × 64-D (Causal)",
      "role": "Causal self-attention restricting each token to attend only to earlier positions",
      "col": 2,
      "row": 0,
      "w": 152,
      "metrics": [
        ["Heads", "12 heads × 64-D = 768-D"],
        ["Masking", "Lower-triangular causal mask (left-to-right only)"],
        ["Attention Dropout", "0.1"],
        ["Sub-Layer Norm", "Post-LayerNorm after residual addition"]
      ]
    },
    {
      "id": "ln1",
      "name": "Add & LayerNorm 1",
      "kind": "norm",
      "kindLabel": "Post-LN",
      "sublabel": "LN(x + Drop(Attn(x)))",
      "role": "Residual connection followed by LayerNorm (Vaswani 2017 convention)",
      "col": 3,
      "row": 0,
      "w": 146,
      "metrics": [
        ["Placement", "Post-LN (after residual addition)"],
        ["Residual Dropout", "0.1"],
        ["Init", "N(0, 0.02) weight initialization"],
        ["Regularization", "Modified L2 weight decay w = 0.01 on non-bias/gain weights"]
      ]
    },
    {
      "id": "ffn",
      "name": "Position-Wise FFN",
      "kind": "ffn",
      "kindLabel": "FFN + GELU",
      "sublabel": "768 → 3,072 → 768",
      "role": "Two-layer MLP with 4× expansion and smooth GELU non-linearity",
      "col": 2,
      "row": 1,
      "w": 152,
      "metrics": [
        ["Inner Dim (d_ff)", "3,072 (4 × d_model)"],
        ["Activation", "Gaussian Error Linear Unit (GELU)"],
        ["Role", "Per-position non-linear feature transformation"],
        ["Layer Stack", "Repeated across 12 identical decoder blocks"]
      ]
    },
    {
      "id": "ln2",
      "name": "Add & LayerNorm 2",
      "kind": "norm",
      "kindLabel": "Post-LN",
      "sublabel": "LN(h + Drop(FFN(h)))",
      "role": "Second residual connection and LayerNorm completing one decoder block",
      "col": 3,
      "row": 1,
      "w": 146,
      "metrics": [
        ["Output Shape", "512 × 768 final contextual representations h_12"],
        ["Transfer Depth", "Ablations show monotonic gains up to all 12 layers"],
        ["Optimizer", "Adam (max lr = 2.5×10⁻⁴, 2K warmup, cosine decay)"],
        ["Total Parameters", "~117M trainable parameters"]
      ]
    },
    {
      "id": "head_lm",
      "name": "Language Model Head",
      "kind": "output",
      "kindLabel": "LM Output",
      "sublabel": "Weight-tied W_e^T (L₁)",
      "role": "Next-token softmax over 40K BPE vocabulary optimizing L₁",
      "col": 4,
      "row": 0,
      "w": 146,
      "metrics": [
        ["Projection", "softmax(h_12 W_e^T) — tied to input token embeddings"],
        ["Pre-Training Loss", "L₁ autoregressive cross-entropy (18.4 token perplexity)"],
        ["Fine-Tuning Role", "Auxiliary regularizer weighted by λ = 0.5"],
        ["Zero-Shot Signal", "Direct log-prob scoring improves steadily during pre-training"]
      ]
    },
    {
      "id": "head_ft",
      "name": "Task Linear Head",
      "kind": "output",
      "kindLabel": "Fine-Tune",
      "sublabel": "Linear W_y on [Extract]",
      "role": "Task-specific linear classifier applied to the final [Extract] token state",
      "col": 4,
      "row": 1,
      "w": 146,
      "metrics": [
        ["Projection", "softmax(h_l^m W_y) on final [Extract] position"],
        ["Classifier Dropout", "0.1"],
        ["Fine-Tuning Schedule", "3 epochs, batch size 32, lr = 6.25×10⁻⁵, 0.2% linear warmup"],
        ["Combined Loss", "L₃(C) = L₂(C) + λ · L₁(C) with λ = 0.5"]
      ]
    }
  ],
  "edges": [
    { "from": "tok", "to": "emb", "type": "solid" },
    { "from": "emb", "to": "attn", "type": "solid" },
    { "from": "attn", "to": "ln1", "type": "solid" },
    { "from": "emb", "to": "ln1", "type": "skip", "fromSide": "top", "toSide": "top", "curve": 28, "label": "residual (+)" },
    { "from": "ln1", "to": "ffn", "type": "solid" },
    { "from": "ffn", "to": "ln2", "type": "solid" },
    { "from": "ln1", "to": "ln2", "type": "skip", "fromSide": "bottom", "toSide": "bottom", "curve": 24, "label": "residual (+)" },
    { "from": "ln2", "to": "head_lm", "type": "cross", "label": "LM (L₁)" },
    { "from": "ln2", "to": "head_ft", "type": "cross", "label": "Task (L₂)" }
  ]
}
```

### Model & Training Hyperparameters

| Hyperparameter | Pre-Training (Stage 1) | Fine-Tuning (Stage 2) |
| --- | --- | --- |
| **Layers (\( L \))** | 12 decoder-only blocks | 12 (all weights fine-tuned) |
| **Hidden Size (\( d_{\text{model}} \))** | 768 | 768 |
| **Attention Heads (\( A \))** | 12 (\( d_{\text{head}} = 64 \)) | 12 |
| **Feed-Forward Inner Size (\( d_{ff} \))** | 3,072 (\( 4 \times d_{\text{model}} \)) | 3,072 |
| **Activation Function** | GELU | GELU |
| **Vocabulary & Context** | 40,000 BPE merges · \( n_{\text{ctx}} = 512 \) | + `[Start]`, `[Delim]`, `[Extract]` |
| **Total Parameters** | **~117M** | **~117M** + linear head \( W_y \) |
| **Batch Size & Duration** | 64 sequences (32,768 tokens) · 100 epochs | 32 examples · 3 epochs (most tasks) |
| **Optimizer & Schedule** | Adam · max `lr = 2.5e-4` · 2,000-step linear warmup + cosine decay | Adam · `lr = 6.25e-5` · 0.2% linear warmup + linear decay |
| **Regularization** | Dropout `0.1` (resid, emb, attn) · L2 `w = 0.01` | Dropout `0.1` (+ classifier) · Aux LM weight \( \lambda = 0.5 \) |

## Two-Stage Training Framework

### Stage 1: Unsupervised Generative Pre-Training

Given an unsupervised corpus of tokens \( \mathcal{U} = \{u_1, \dots, u_n\} \), GPT-1 maximizes the standard left-to-right autoregressive language modeling likelihood over a context window of size \( k = 512 \):

$$
L_1(\mathcal{U}) = \sum_{i} \log P(u_i \mid u_{i-k}, \dots, u_{i-1}; \Theta)
$$

The multi-layer Transformer decoder maps a context vector of tokens \( U = (u_{-k}, \dots, u_{-1}) \) through learned token embeddings \( W_e \) and learned positional embeddings \( W_p \), passes the representations through \( n = 12 \) masked Transformer blocks, and projects back to vocabulary logits via the transposed token embedding matrix:

$$
\begin{aligned}
h_0 &= U W_e + W_p \\
h_l &= \mathrm{transformer\_block}(h_{l-1}) \quad \forall l \in [1, n] \\
P(u) &= \mathrm{softmax}(h_n W_e^\top)
\end{aligned}
$$

### Stage 2: Supervised Discriminative Fine-Tuning

For a labeled dataset \( \mathcal{C} \) consisting of input token sequences \( x^1, \dots, x^m \) and target label \( y \), the inputs pass through the pre-trained model to obtain the final Transformer block's activation \( h_l^m \) at the terminal `[Extract]` token, which is fed into a newly initialized linear output layer \( W_y \):

$$
P(y \mid x^1, \dots, x^m) = \mathrm{softmax}\!\left(h_l^m W_y\right)
$$

Maximizing the supervised log-likelihood gives:

$$
L_2(\mathcal{C}) = \sum_{(x, y) \in \mathcal{C}} \log P(y \mid x^1, \dots, x^m)
$$

Crucially, Radford et al. found that retaining the **unsupervised language modeling objective as an auxiliary loss** during fine-tuning improves generalization on large datasets and accelerates convergence:

$$
L_3(\mathcal{C}) = L_2(\mathcal{C}) + \lambda \, L_1(\mathcal{C}) \qquad (\lambda = 0.5)
$$

### Task-Specific Input Transformations

Because the pre-trained model expects contiguous text sequences, structured inputs (sentence pairs, premise-hypothesis tuples, or multi-choice questions) are converted into ordered sequences using special delimiter tokens—avoiding any task-specific neural encoders:

| Task Family | Examples | Linearized Input Traversal | Output Pooling |
| --- | --- | --- | --- |
| **Classification** | SST-2, CoLA | `[Start]` Text `[Extract]` | Single linear projection \( W_y \) |
| **Textual Entailment (NLI)** | SNLI, MNLI, QNLI, RTE, SciTail | `[Start]` Premise `[Delim]` Hypothesis `[Extract]` | 3-way or 2-way softmax via \( W_y \) |
| **Semantic Similarity** | QQP, MRPC, STS-B | Both orders: `Text A [Delim] Text B` and `Text B [Delim] Text A` | Process both independently, sum \( h_l^m \) before \( W_y \) |
| **Multiple Choice & QA** | RACE, Story Cloze | For each answer \( a_k \): `[Start]` Context + Question `[Delim]` \( a_k \) `[Extract]` | Independent passes scored by shared \( W_y \), softmax over choices |

## Pre-Training Corpus, Compute & Cost

- **BooksCorpus:** Pre-trained on the **BooksCorpus** dataset (~7,000 unique unpublished books across Adventure, Fantasy, Romance, and other genres, totaling ~800M words / ~1B BPE tokens). Long contiguous book chapters allowed the 512-token context window to capture extended discourse structure far better than sentence-shuffled corpora such as the 1B Word Benchmark.
- **Language Modeling Quality:** Achieved a token-level perplexity of **18.4** on BooksCorpus after 100 epochs (~100B total tokens seen).
- **Hardware & Training Cost:** OpenAI reported pre-training GPT-1 for approximately **1 month on 8 GPUs** (`0.96` petaflop-days of compute, or roughly **5,760 GPU-hours** on Pascal-class GPUs). At contemporaneous 2018 cloud GPU rental rates (~$1.50–$2.50/GPU-hr), this corresponds to an estimated **$8,000–$15,000** (~$10K midpoint) cloud-equivalent run—roughly an order of magnitude more compute than [Transformer Big](/ai/deep-learning/attention-is-all-you-need/) (~$1.5K), roughly comparable to [BERT-Large](/ai/deep-learning/bert/) (~$7K), and nearly three orders of magnitude cheaper than [GPT-3 175B](/ai/llms-and-agents/gpt-3/) (~$4.6M). See the [Cost of Training](/ai/llms-and-agents/cost-of-training/) page for the full historical trajectory.

## Key Benchmark Results & Ablations

Across 12 standard NLU benchmarks spanning natural language inference, question answering, semantic similarity, and classification, GPT-1 set new state-of-the-art marks on **9 of 12 datasets** using the same pre-trained backbone:

### Natural Language Inference, QA & Commonsense (Tables 2 & 3)

| Benchmark | Task Type | Metric | Prior SOTA | GPT-1 (Fine-Tuned) | Gain |
| --- | --- | --- | --- | --- | --- |
| **MNLI-m / MNLI-mm** | Multi-genre NLI | Accuracy (%) | 80.6 / 80.1 | **82.1 / 81.4** | +1.5 / +1.3 |
| **SNLI** | Natural language inference | Accuracy (%) | 89.3 | **89.9** | +0.6 |
| **SciTail** | Science entailment | Accuracy (%) | 83.3 | **88.3** | +5.0 |
| **QNLI** | Question NLI | Accuracy (%) | 82.3 | **88.1** | +5.8 |
| **RTE** | Recognizing textual entailment | Accuracy (%) | **56.8** | 56.0 | −0.8 |
| **Story Cloze** | Commonsense story ending | Accuracy (%) | 77.6 | **86.5** | **+8.9** |
| **RACE (Overall)** | Reading comprehension (Middle/High) | Accuracy (%) | 53.3 | **59.0** | **+5.7** |

### Classification, Similarity & GLUE Suite (Table 4)

| Benchmark | Metric | Prior SOTA | GPT-1 (Fine-Tuned) |
| --- | --- | --- | --- |
| **CoLA** (linguistic acceptability) | Matthews corr. | 35.0 | **45.4** |
| **SST-2** (sentiment) | Accuracy (%) | **93.2** | 91.3 |
| **MRPC** (paraphrase) | F1 | **86.0** | 82.3 |
| **STS-B** (semantic similarity) | Pearson-Spearman corr. | 81.0 | **82.0** |
| **QQP** (Quora question pairs) | F1 | 66.1 | **70.3** |
| **GLUE Overall Score** | Composite average | 68.9 *(67.3 excl. WNLI)* | **72.8** |

### Key Ablations & Zero-Shot Insights (Section 5)

1. **Impact of Layer Transfer Depth:** Transferring more layers from the pre-trained model produced monotonic accuracy improvements on both MultiNLI and RACE, with each additional layer up to all **12 layers** contributing meaningful gains—showing that every layer learns useful hierarchical representations.
2. **Emergent Zero-Shot Behaviors:** Using simple heuristic prompts (without any fine-tuning), the authors measured zero-shot performance on CoLA, SST-2, RACE, and Story Cloze across pre-training updates. Zero-shot accuracy improved steadily as generative pre-training progressed—an early empirical hint of the **in-context learning** that would later dominate at 175B scale in [GPT-3](/ai/llms-and-agents/gpt-3/).
3. **Pre-Training, Auxiliary Loss & Transformer vs. LSTM (Table 5):**
   - **Removing pre-training** dropped average performance across evaluated tasks by **14.8%** (from `74.7` to `59.9`), proving unsupervised pre-training was the primary driver of gains.
   - **Replacing the Transformer with a 2048-unit LSTM** degraded average score by **5.6 points** (`74.7` → `69.1`), confirming the Transformer's superior inductive bias for long-range transfer.
   - **Removing the auxiliary LM loss** (`λ = 0`) hurt larger datasets (NLI and QQP) while slightly helping smaller datasets, confirming its role as a regularizer when fine-tuning data is abundant.

## Limitations & Lasting Impact

- **Unidirectional context constraint:** Because causal masking prevents tokens from attending to future tokens, GPT-1 was soon outperformed on discriminative NLU and extractive QA benchmarks by [BERT](/ai/deep-learning/bert/) (October 2018), which used a deep bidirectional Transformer encoder with Masked Language Modeling.
- **Modest data & parameter scale:** At 117M parameters and a single-genre corpus (BooksCorpus), GPT-1 still required supervised fine-tuning for strong task accuracy; OpenAI's subsequent **GPT-2** (1.5B, WebText) and [GPT-3](/ai/llms-and-agents/gpt-3/) (175B, 300B tokens) showed that scaling this exact decoder-only generative pre-training recipe eliminates the need for task-specific fine-tuning altogether.
- **Blueprint for modern LLMs:** GPT-1 established the core architectural and conceptual template—a **decoder-only causal Transformer** with **BPE tokenization**, **GELU** activations, and **autoregressive next-token pre-training**—that underpins virtually all frontier large language models today, including [GPT-3](/ai/llms-and-agents/gpt-3/) and [Llama 3](/ai/llms-and-agents/llama-3/).

## References & Provenance

| Type | Source | Link |
| --- | --- | --- |
| Canonical Paper (PDF) | Alec Radford, Karthik Narasimhan, Tim Salimans, & Ilya Sutskever (OpenAI) — *Improving Language Understanding by Generative Pre-Training* (June 2018) | [UBC PDF Mirror](https://www.cs.ubc.ca/~amuham01/LING530/papers/radford2018improving.pdf) |
| Local Viewer Copy | Local copy of *Improving Language Understanding by Generative Pre-Training* for in-page PDF.js viewing | [Local PDF](/pdfs/gpt1_improving_language_understanding.pdf) |
| Official Announcement | OpenAI — *Improving Language Understanding with Unsupervised Learning* (June 11, 2018; reports 0.96 PF-days / 1 month on 8 GPUs) | [OpenAI Blog](https://openai.com/index/language-unsupervised/) |
| Official Code Release | OpenAI — `finetune-transformer-lm` reference implementation | [GitHub Repository](https://github.com/openai/finetune-transformer-lm) |
| Related Site Pages | Predecessor architecture, bidirectional counterpart, scaled successor, timeline, and training cost comparison | [Attention Is All You Need](/ai/deep-learning/attention-is-all-you-need/) / [BERT](/ai/deep-learning/bert/) / [GPT-3](/ai/llms-and-agents/gpt-3/) / [Deep Learning Timeline](/ai/deep-learning/timeline/) / [Cost of Training](/ai/llms-and-agents/cost-of-training/) |
