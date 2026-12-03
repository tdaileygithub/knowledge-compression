---
title: "Attention Is All You Need: The Transformer Architecture"
linkTitle: "(2017) Attention Is All You Need"
weight: 2017
date: 2026-11-29
description: "Summary of Vaswani et al.'s landmark 2017 paper introducing the Transformer architecture, dispensing with recurrence and convolutions entirely in favor of scaled dot-product and multi-head self-attention."
domains:
  - "AI"
tags:
  - "foundations"
  - "transformers"
  - "attention"
  - "deep-learning"
  - "architectures"
  - "nlp"
timeline:
  id: "transformer-2017"
  timelines:
    - "deep-learning"
  date: "2017-06"
  display_date: "Jun 2017"
  era: "Transformers & Foundation Models"
  milestone: "Attention Is All You Need (The Transformer)"
  builds_on:
    - "seq2seq-attention-2014"
    - "resnet-2015"
---

Ashish Vaswani, Noam Shazeer, Niki Parmar, Jakob Uszkoreit, Llion Jones, Aidan N. Gomez, Łukasz Kaiser, and Illia Polosukhin introduced the **Transformer** in [*Attention Is All You Need*](https://research.google/pubs/attention-is-all-you-need/) (NeurIPS 2017; [arXiv:1706.03762 PDF](https://arxiv.org/pdf/1706.03762), [local PDF](/pdfs/attention_is_all_you_need.pdf)).

Replacing recurrent and convolutional sequence-to-sequence models with an architecture built solely on **attention mechanisms**, the Transformer dramatically improved training parallelization while setting new state-of-the-art machine translation benchmarks—**28.4 BLEU** on WMT 2014 English-to-German and **41.8 BLEU** on WMT 2014 English-to-French—at a fraction of the training compute required by prior architectures.

## Original Paper (PDF)

Use the arrows, click the left/right edges of a page, or focus the viewer and press `←` / `→` to read Vaswani et al.'s [original NeurIPS 2017 paper](/pdfs/attention_is_all_you_need.pdf) ([arXiv mirror](https://arxiv.org/pdf/1706.03762)):

{{< pdf-slides src="/pdfs/attention_is_all_you_need.pdf" title="Attention Is All You Need (Vaswani et al., 2017)" aspect="17/22" >}}

## Why Dispense with Recurrence and Convolutions?

Prior sequence transduction models relied on recurrent neural networks ([LSTMs](/ai/deep-learning/lstm/), GRUs) or deep convolutional networks (ByteNet, ConvS2S) arranged in an encoder-decoder setup. Both had structural bottlenecks:

- **Sequential bottleneck in RNNs:** Computing hidden state \( h_t \) depends on \( h_{t-1} \), preventing parallelization across token positions within a sequence and constraining batching on long sequences.
- **Long-range path length:** In recurrent layers, connecting two tokens \( n \) positions apart requires \( O(n) \) sequential steps; in convolutional layers with kernel width \( k \), it requires \( O(n/k) \) (or \( O(\log_k(n)) \) with dilated convolutions), making long-range dependencies harder to learn.
- **Self-attention advantage:** Self-attention connects every pair of positions in \( O(1) \) sequential operations and \( O(1) \) maximum path length, trading a quadratic \( O(n^2 \cdot d) \) per-layer cost that is faster than recurrence whenever sequence length \( n \) is smaller than representation dimension \( d \).

### Per-Layer Complexity Comparison (Table 1)

Where \( n \) is sequence length, \( d \) is representation dimension, \( k \) is convolution kernel size, and \( r \) is the neighborhood size in restricted self-attention:

| Layer Type | Complexity per Layer | Sequential Operations | Maximum Path Length |
| --- | --- | --- | --- |
| **Self-Attention** | \( O(n^2 \cdot d) \) | \( O(1) \) | \( O(1) \) |
| **Recurrent** | \( O(n \cdot d^2) \) | \( O(n) \) | \( O(n) \) |
| **Convolutional** | \( O(k \cdot n \cdot d^2) \) | \( O(1) \) | \( O(\log_k(n)) \) |
| **Self-Attention (restricted)** | \( O(r \cdot n \cdot d) \) | \( O(1) \) | \( O(n / r) \) |

## Transformer Architecture

The original Transformer is an **encoder-decoder** network composed of \( N = 6 \) identical encoder layers and \( N = 6 \) identical decoder layers, each wrapped in residual connections and layer normalization, \( \mathrm{LayerNorm}(x + \mathrm{Sublayer}(x)) \). Switch between **Base (65M)** and **Big (213M)** below, or click any block to inspect its dimensions and equations:

```model-diagram
{
  "title": "The Transformer Encoder–Decoder Architecture (Vaswani et al., 2017)",
  "cols": 6,
  "rows": 2,
  "padTop": 42,
  "padBottom": 26,
  "rowStep": 106,
  "boxHeight": 54,
  "crossEdgeLabel": "Encoder → Decoder (K, V)",
  "defaultVariant": 0,
  "defaultNode": 2,
  "variants": [
    {
      "id": "base",
      "label": "Base (65M)",
      "summary": "Transformer Base · N=6 layers · d_model=512 · d_ff=2,048 · 8 heads (d_k=64) · ~65M params · 12h on 8×P100",
      "groupLabels": {
        "enc": "Encoder Stack (N = 6 · d_model = 512)",
        "dec": "Decoder Stack (N = 6 · d_model = 512)"
      },
      "overrides": {
        "enc_emb": { "sublabel": "512-D × √512 + PE" },
        "enc_attn": { "sublabel": "8 heads (d_k=64)" },
        "enc_ffn": { "sublabel": "512 → 2,048 → 512" },
        "dec_emb": { "sublabel": "512-D × √512 + PE" },
        "dec_attn": { "sublabel": "8 heads (causal)" },
        "dec_xattn": { "sublabel": "8 heads (K,V←Enc)" },
        "dec_ffn": { "sublabel": "512 → 2,048 → 512" }
      }
    },
    {
      "id": "big",
      "label": "Big (213M)",
      "summary": "Transformer Big · N=6 layers · d_model=1,024 · d_ff=4,096 · 16 heads (d_k=64) · ~213M params · 3.5d on 8×P100",
      "groupLabels": {
        "enc": "Encoder Stack (N = 6 · d_model = 1,024)",
        "dec": "Decoder Stack (N = 6 · d_model = 1,024)"
      },
      "overrides": {
        "enc_emb": { "sublabel": "1024-D × √1024 + PE" },
        "enc_attn": { "sublabel": "16 heads (d_k=64)" },
        "enc_ffn": { "sublabel": "1024 → 4,096 → 1024" },
        "dec_emb": { "sublabel": "1024-D × √1024 + PE" },
        "dec_attn": { "sublabel": "16 heads (causal)" },
        "dec_xattn": { "sublabel": "16 heads (K,V←Enc)" },
        "dec_ffn": { "sublabel": "1024 → 4,096 → 1024" }
      }
    }
  ],
  "groups": [
    { "id": "enc", "label": "Encoder Stack (N = 6)", "colStart": 2, "colEnd": 4, "rowStart": 0, "rowEnd": 0 },
    { "id": "dec", "label": "Decoder Stack (N = 6)", "colStart": 2, "colEnd": 4, "rowStart": 1, "rowEnd": 1 }
  ],
  "nodes": [
    {
      "id": "enc_in",
      "name": "Source Tokens",
      "kind": "input",
      "kindLabel": "Input",
      "sublabel": "BPE / WordPiece IDs",
      "role": "Source sequence fed to the bidirectional encoder",
      "col": 0,
      "row": 0,
      "w": 128,
      "metrics": [
        ["Tokenization", "~37K shared BPE (EN-DE) / 32K WordPiece (EN-FR)"],
        ["Batching", "~25,000 source tokens per batch"],
        ["Path Length", "O(1) between any two tokens once encoded"],
        ["Role", "Encodes full source sentence in parallel"]
      ]
    },
    {
      "id": "enc_emb",
      "name": "Embed + PosEnc",
      "kind": "embed",
      "kindLabel": "Embed",
      "sublabel": "d_model × √d + PE",
      "role": "Tied token embedding scaled by √d_model plus fixed sinusoids",
      "col": 1,
      "row": 0,
      "w": 134,
      "metrics": [
        ["Weight Sharing", "Tied with decoder embedding & pre-softmax head"],
        ["Scaling Factor", "Multiplied by √d_model before adding PE"],
        ["Positional Encoding", "Fixed sin/cos waves (2π to 10,000·2π)"],
        ["Dropout", "P_drop applied to embedding + PE sum"]
      ]
    },
    {
      "id": "enc_attn",
      "name": "Self-Attention",
      "kind": "attn",
      "kindLabel": "Encoder",
      "sublabel": "Multi-Head + Add&Norm",
      "role": "Unmasked bidirectional self-attention across all source tokens",
      "col": 2,
      "row": 0,
      "w": 134,
      "metrics": [
        ["Mechanism", "Scaled Dot-Product: softmax(QKᵀ / √d_k) V"],
        ["Attention Scope", "Every source token attends to all source tokens"],
        ["Residual & Norm", "LayerNorm(x + Dropout(MHA(x)))"],
        ["Complexity", "O(n² · d) per layer, O(1) sequential ops"]
      ]
    },
    {
      "id": "enc_ffn",
      "name": "Encoder FFN",
      "kind": "ffn",
      "kindLabel": "Encoder",
      "sublabel": "ReLU MLP + Add&Norm",
      "role": "Position-wise two-layer ReLU feed-forward network",
      "col": 3,
      "row": 0,
      "w": 134,
      "metrics": [
        ["Equation", "FFN(x) = max(0, xW_1 + b_1)W_2 + b_2"],
        ["Expansion Ratio", "4× inner expansion (d_ff = 4 · d_model)"],
        ["Residual & Norm", "LayerNorm(x + Dropout(FFN(x)))"],
        ["Depth", "Repeated across N = 6 identical encoder layers"]
      ]
    },
    {
      "id": "enc_out",
      "name": "Encoded Memory",
      "kind": "state",
      "kindLabel": "Memory",
      "sublabel": "Keys (K) & Values (V)",
      "role": "Final encoder representations supplied to every decoder layer",
      "col": 4,
      "row": 0,
      "w": 134,
      "metrics": [
        ["Outputs", "Contextualized source sequence of length n"],
        ["Consumer", "Every decoder layer's Cross-Attention sublayer"],
        ["Projections", "Provides K and V while decoder provides Q"],
        ["Advantage", "Computed once in parallel per source sentence"]
      ]
    },
    {
      "id": "dec_in",
      "name": "Shifted Outputs",
      "kind": "input",
      "kindLabel": "Target",
      "sublabel": "Right-shifted tokens",
      "role": "Autoregressive target prefix shifted right by one position",
      "col": 0,
      "row": 1,
      "w": 128,
      "metrics": [
        ["Shifting", "Offset by 1 so position t predicts token t+1"],
        ["Batching", "~25,000 target tokens per batch"],
        ["Training Mode", "Teacher-forced parallel forward pass"],
        ["Decoding", "Beam search (width 4, length penalty α = 0.6)"]
      ]
    },
    {
      "id": "dec_emb",
      "name": "Embed + PosEnc",
      "kind": "embed",
      "kindLabel": "Embed",
      "sublabel": "d_model × √d + PE",
      "role": "Target token embedding (tied weights) plus sinusoidal PE",
      "col": 1,
      "row": 1,
      "w": 134,
      "metrics": [
        ["Weight Sharing", "Shares weight matrix with encoder & LM head"],
        ["Scaling Factor", "Multiplied by √d_model"],
        ["Positional Encoding", "Sinusoidal PE enables length extrapolation"],
        ["Dropout", "0.1 (Base & Big EN-FR) / 0.3 (Big EN-DE)"]
      ]
    },
    {
      "id": "dec_attn",
      "name": "Masked Self-Attn",
      "kind": "attn",
      "kindLabel": "Decoder",
      "sublabel": "Causal + Add&Norm",
      "role": "Causally masked self-attention preserving autoregression",
      "col": 2,
      "row": 1,
      "w": 134,
      "metrics": [
        ["Masking", "Sets future logits (j > i) to -∞ before softmax"],
        ["Attention Scope", "Position i attends only to positions ≤ i"],
        ["Residual & Norm", "LayerNorm(x + Dropout(MaskedMHA(x)))"],
        ["Role", "Models target-side syntax and partial generation"]
      ]
    },
    {
      "id": "dec_xattn",
      "name": "Cross-Attention",
      "kind": "attn",
      "kindLabel": "Decoder",
      "sublabel": "Q←Dec, K/V←Enc",
      "role": "Attends over full encoded source sequence via encoder K, V",
      "col": 3,
      "row": 1,
      "w": 134,
      "metrics": [
        ["Queries (Q)", "Come from previous decoder sublayer"],
        ["Keys & Values", "Come from final encoder stack output"],
        ["Residual & Norm", "LayerNorm(x + Dropout(CrossMHA(x)))"],
        ["Role", "Aligns generated target tokens with source context"]
      ]
    },
    {
      "id": "dec_ffn",
      "name": "Decoder FFN",
      "kind": "ffn",
      "kindLabel": "Decoder",
      "sublabel": "ReLU MLP + Add&Norm",
      "role": "Position-wise ReLU FFN repeated across N = 6 decoder layers",
      "col": 4,
      "row": 1,
      "w": 134,
      "metrics": [
        ["Equation", "FFN(x) = max(0, xW_1 + b_1)W_2 + b_2"],
        ["Expansion Ratio", "4× inner expansion (d_ff = 4 · d_model)"],
        ["Residual & Norm", "LayerNorm(x + Dropout(FFN(x)))"],
        ["Depth", "N = 6 decoder layers"]
      ]
    },
    {
      "id": "out",
      "name": "Linear + Softmax",
      "kind": "output",
      "kindLabel": "Output",
      "sublabel": "Next-token probs",
      "role": "Tied linear projection + softmax with label smoothing",
      "col": 5,
      "row": 1,
      "w": 130,
      "metrics": [
        ["Weight Tying", "Shares embedding matrix transpose"],
        ["Loss Objective", "Cross-entropy with label smoothing ε_ls = 0.1"],
        ["Optimizer", "Adam (β1=0.9, β2=0.98), 4K-step linear warmup"],
        ["Benchmarks", "28.4 BLEU (EN-DE) · 41.8 BLEU (EN-FR) on Big"]
      ]
    }
  ],
  "edges": [
    { "from": "enc_in", "to": "enc_emb", "type": "solid" },
    { "from": "enc_emb", "to": "enc_attn", "type": "solid" },
    { "from": "enc_attn", "to": "enc_ffn", "type": "solid" },
    { "from": "enc_ffn", "to": "enc_out", "type": "solid" },
    { "from": "dec_in", "to": "dec_emb", "type": "solid" },
    { "from": "dec_emb", "to": "dec_attn", "type": "solid" },
    { "from": "dec_attn", "to": "dec_xattn", "type": "solid" },
    { "from": "dec_xattn", "to": "dec_ffn", "type": "solid" },
    { "from": "dec_ffn", "to": "out", "type": "solid" },
    { "from": "enc_out", "to": "dec_xattn", "type": "cross", "fromSide": "bottom", "toSide": "top", "label": "K, V" },
    { "from": "enc_emb", "to": "enc_ffn", "type": "skip", "fromSide": "top", "toSide": "top", "curve": 28, "label": "residual (+)" },
    { "from": "dec_emb", "to": "dec_xattn", "type": "skip", "fromSide": "bottom", "toSide": "bottom", "curve": 26, "label": "residual (+)" }
  ]
}
```

## Core Mechanisms

### 1. Scaled Dot-Product Attention

Given matrices of queries \( Q \), keys \( K \) (dimension \( d_k \)), and values \( V \) (dimension \( d_v \)), attention computes weighted sums of values based on query-key compatibility:

$$
\mathrm{Attention}(Q, K, V) = \mathrm{softmax}\!\left(\frac{QK^\top}{\sqrt{d_k}}\right)V
$$

- **Why scale by \( \frac{1}{\sqrt{d_k}} \)?** For large \( d_k \), dot products grow in magnitude (variance scales linearly with \( d_k \)), pushing softmax into regions with vanishingly small gradients. Dividing by \( \sqrt{d_k} \) keeps dot-product variance near 1, matching additive attention's stability while remaining far faster via dense matrix multiplication.

### 2. Multi-Head Attention

Instead of a single \( d_{\text{model}} \)-dimensional attention function, the model linearly projects \( Q \), \( K \), and \( V \) into \( h \) separate subspaces (\( h = 8 \) in Base, \( d_k = d_v = d_{\text{model}} / h = 64 \)), runs scaled dot-product attention in parallel on each head, concatenates the outputs, and projects back to \( d_{\text{model}} \):

$$
\mathrm{MultiHead}(Q, K, V) = \mathrm{Concat}(\mathrm{head}_1, \dots, \mathrm{head}_h)W^O
$$

$$
\text{where}\quad \mathrm{head}_i = \mathrm{Attention}(Q W_i^Q,\, K W_i^K,\, V W_i^V)
$$

Multiple heads allow the model to attend jointly to information from different representation subspaces and positions (for example, syntactic dependencies in one head and coreference in another) at roughly the same compute cost as single-head full-dimensional attention.

### 3. Three Uses of Attention in the Transformer

1. **Encoder self-attention:** \( Q \), \( K \), and \( V \) all come from the previous encoder layer; every position attends to all positions in the input sequence.
2. **Masked decoder self-attention:** Each decoder position attends only to itself and earlier positions; illegal future connections are masked out by setting logits to \( -\infty \) before softmax, preserving the autoregressive property.
3. **Encoder-decoder cross-attention:** Queries come from the previous decoder layer while keys and values come from the final encoder output, letting every decoder position attend over the entire encoded input.

### 4. Position-Wise Feed-Forward Networks

Each encoder and decoder layer ends with the same two-layer MLP applied independently and identically to each token position:

$$
\mathrm{FFN}(x) = \max(0,\, x W_1 + b_1) W_2 + b_2
$$

The inner dimension expands by \( 4\times \) (\( d_{\text{model}} = 512 \rightarrow d_{ff} = 2048 \) in Base; \( 1024 \rightarrow 4096 \) in Big), equivalent to two \( 1 \times 1 \) convolutions with a ReLU activation in between.

### 5. Embeddings & Sinusoidal Positional Encoding

- **Weight tying & scaling:** The input embedding, output embedding, and pre-softmax linear projection share the same weight matrix, with embedding weights multiplied by \( \sqrt{d_{\text{model}}} \).
- **Sinusoidal positional encoding:** Because self-attention is permutation-equivariant and has no built-in recurrence or convolution, fixed sine and cosine waves of geometrically spaced wavelengths (from \( 2\pi \) to \( 10000 \cdot 2\pi \)) are added to the token embeddings:

$$
\mathrm{PE}_{(pos,\, 2i)} = \sin\!\left(\frac{pos}{10000^{2i / d_{\text{model}}}}\right)
$$

$$
\mathrm{PE}_{(pos,\, 2i+1)} = \cos\!\left(\frac{pos}{10000^{2i / d_{\text{model}}}}\right)
$$

This choice allows any fixed offset \( \mathrm{PE}_{pos + k} \) to be expressed as a linear function of \( \mathrm{PE}_{pos} \) and enables extrapolation to sequences longer than those seen during training (matching learned positional embeddings in ablations).

## Model Configurations & Training Details

| Parameter | Transformer (Base) | Transformer (Big) |
| --- | --- | --- |
| **Layers (\( N \))** | 6 encoder / 6 decoder | 6 encoder / 6 decoder |
| **Model dimension (\( d_{\text{model}} \))** | 512 | 1,024 |
| **FFN inner dimension (\( d_{ff} \))** | 2,048 | 4,096 |
| **Attention heads (\( h \))** | 8 (\( d_k = d_v = 64 \)) | 16 (\( d_k = d_v = 64 \)) |
| **Dropout (\( P_{\text{drop}} \))** | 0.1 | 0.3 (EN-DE) / 0.1 (EN-FR) |
| **Parameters** | ~65M | ~213M |
| **Training steps** | 100,000 (~12 hours) | 300,000 (~3.5 days) |
| **Hardware** | 8 × NVIDIA P100 GPUs | 8 × NVIDIA P100 GPUs |

*For how these P100 training runs compare in GPU-hours and dollar cost to later foundation models, see [Cost of Training Deep Learning Models](/ai/llms-and-agents/cost-of-training/).*

- **Data & tokenization:** WMT 2014 English-German (~4.5M sentence pairs, shared ~37K BPE vocabulary) and WMT 2014 English-French (~36M sentence pairs, 32K WordPiece vocabulary), batched by approximate sequence length (~25,000 source tokens and ~25,000 target tokens per batch).
- **Optimizer & schedule:** Adam with \( \beta_1 = 0.9 \), \( \beta_2 = 0.98 \), and \( \varepsilon = 10^{-9} \), using a learning rate that ramps up linearly for \( \mathrm{warmup\_steps} = 4{,}000 \) and then decays proportionally to \( \mathrm{step\_num}^{-0.5} \):

$$
\mathrm{lrate} = d_{\text{model}}^{-0.5} \cdot \min\!\left(\mathrm{step\_num}^{-0.5},\; \mathrm{step\_num} \cdot \mathrm{warmup\_steps}^{-1.5}\right)
$$

- **Regularization:** Residual dropout applied to each sub-layer output before residual addition/normalization and to the sum of embeddings and positional encodings, plus **label smoothing** (\( \varepsilon_{ls} = 0.1 \)), which hurts perplexity slightly but improves accuracy and BLEU.
- **Decoding:** Beam search (beam size 4, length penalty \( \alpha = 0.6 \)), averaging the last 5 checkpoints (Base) or last 20 checkpoints (Big).

## Key Results

### WMT 2014 Machine Translation (Table 2)

| Model | EN-DE BLEU | EN-FR BLEU | EN-DE Training FLOPs | EN-FR Training FLOPs |
| --- | --- | --- | --- | --- |
| ByteNet | 23.75 | — | — | — |
| GNMT + RL | 24.6 | 39.92 | \( 2.3 \times 10^{19} \) | \( 1.4 \times 10^{20} \) |
| ConvS2S | 25.16 | 40.46 | \( 9.6 \times 10^{18} \) | \( 1.5 \times 10^{20} \) |
| MoE | 26.03 | 40.56 | \( 2.0 \times 10^{19} \) | \( 1.2 \times 10^{20} \) |
| GNMT + RL Ensemble | 26.30 | 41.16 | \( 1.8 \times 10^{20} \) | \( 1.1 \times 10^{21} \) |
| ConvS2S Ensemble | 26.36 | 41.29 | \( 7.7 \times 10^{19} \) | \( 1.2 \times 10^{21} \) |
| **Transformer (Base)** | **27.3** | **38.1** | **\( 3.3 \times 10^{18} \)** | **\( 3.3 \times 10^{18} \)** |
| **Transformer (Big)** | **28.4** | **41.8** | **\( 2.3 \times 10^{19} \)** | **\( 2.3 \times 10^{19} \)** |

### Generalization & Ablation Highlights

- **English constituency parsing (WSJ):** Without task-specific tuning, a 4-layer Transformer (\( d_{\text{model}} = 1024 \)) achieved **91.3 F1** trained only on the 40K-sentence WSJ training set and **92.7 F1** in the semi-supervised setting (~17M sentences), outperforming almost all prior non-RNNG models.
- **Head count trade-off (Table 3):** Single-head attention was **0.9 BLEU** worse than the 8-head Base model, while too many heads (32 heads, \( d_k = 16 \)) also degraded quality as per-head capacity became too small.
- **Key dimension & scaling:** Reducing \( d_k \) hurt quality, suggesting compatibility scoring benefits from richer projections; larger \( d_{\text{model}} \) and \( d_{ff} \) consistently improved BLEU, and dropout was critical to prevent overfitting.

## Lasting Impact

The Transformer became the unifying backbone of modern AI, branching into three dominant families:

- **Encoder-only models** (e.g., [BERT](/ai/deep-learning/bert/), RoBERTa) for bidirectional representation learning, classification, and dense retrieval embeddings.
- **Decoder-only autoregressive models** (e.g., [GPT-1](/ai/llms-and-agents/gpt-1/), [GPT-3](/ai/llms-and-agents/gpt-3/), [Llama 3](/ai/llms-and-agents/llama-3/), Gemini, Claude) using causal masked self-attention as the foundation of modern large language models (LLMs).
- **Encoder-decoder & multimodal models** (e.g., T5, Whisper, Vision Transformers / ViT) extending self-attention beyond text to images, audio, video, code, and scientific domains.

## References & Provenance

| Type | Source | Link |
| --- | --- | --- |
| Canonical Paper (arXiv) | Ashish Vaswani, Noam Shazeer, Niki Parmar, Jakob Uszkoreit, Llion Jones, Aidan N. Gomez, Łukasz Kaiser, Illia Polosukhin — *Attention Is All You Need* (NeurIPS 2017, arXiv:1706.03762) | [arXiv PDF](https://arxiv.org/pdf/1706.03762) / [arXiv Abstract](https://arxiv.org/abs/1706.03762) |
| Local Viewer Copy | Local copy of *Attention Is All You Need* (`arXiv:1706.03762`) for in-page PDF.js viewing | [Local PDF](/pdfs/attention_is_all_you_need.pdf) |
| Publisher Page | Google Research — *Attention Is All You Need* publication record | [Google Research](https://research.google/pubs/attention-is-all-you-need/) |
