---
title: "BERT: Pre-training of Deep Bidirectional Transformers for Language Understanding"
linkTitle: "(2018) BERT"
weight: 2018
date: 2026-12-01
description: "Summary of Devlin et al.'s landmark 2018 paper introducing BERT—deep bidirectional Transformer encoder pre-training via Masked Language Modeling (MLM) and Next Sentence Prediction (NSP) for unified fine-tuning across NLP."
domains:
  - "AI"
tags:
  - "foundations"
  - "transformers"
  - "bert"
  - "nlp"
  - "deep-learning"
  - "architectures"
  - "pre-training"
timeline:
  id: "bert-2018"
  timelines:
    - "deep-learning"
  date: "2018-10"
  display_date: "Oct 2018"
  era: "Transformers & Foundation Models"
  milestone: "BERT: Bidirectional Transformer Pre-training"
  builds_on:
    - "transformer-2017"
---

Jacob Devlin, Ming-Wei Chang, Kenton Lee, and Kristina Toutanova introduced **BERT** (*Bidirectional Encoder Representations from Transformers*) in [*BERT: Pre-training of Deep Bidirectional Transformers for Language Understanding*](https://arxiv.org/abs/1810.04805) (arXiv `1810.04805`, October 2018; published at NAACL-HLT 2019; [arXiv PDF](https://arxiv.org/pdf/1810.04805), [ACL Anthology](https://aclanthology.org/N19-1423/), [local PDF](/pdfs/bert.pdf)).

Unlike earlier language models constrained to reading text strictly left-to-right or concatenating separate unidirectional passes, BERT pre-trains a **deep bidirectional Transformer encoder** by jointly conditioning on both left and right context across every layer. Using two unsupervised objectives—**Masked Language Modeling (MLM)** and **Next Sentence Prediction (NSP)**—a single pre-trained BERT backbone can be fine-tuned with just one additional output layer to achieve state-of-the-art performance across eleven NLP benchmarks, pushing the **GLUE** score to **80.5%** (**82.1** overall test average on BERT-Large across the eight evaluated tasks), **SQuAD v1.1** to **93.2 F1**, **SQuAD v2.0** to **83.1 F1**, and **SWAG** to **86.3%** accuracy.

## Original Paper (PDF)

Use the arrows, click the left/right edges of a page, or focus the viewer and press `←` / `→` to read Devlin et al.'s [original paper](/pdfs/bert.pdf) ([arXiv mirror](https://arxiv.org/pdf/1810.04805), [ACL Anthology](https://aclanthology.org/N19-1423/)):

{{< pdf-slides src="/pdfs/bert.pdf" title="BERT: Pre-training of Deep Bidirectional Transformers for Language Understanding (Devlin et al., 2018)" aspect="17/22" >}}

## Simplified in Plain English

Imagine trying to understand a word with half of the sentence covered up. If you only read from left to right—*"I walked down to the \_\_\_"*—you have no idea whether the blank is `"park"`, `"store"`, or `"bank"`. Even more importantly, if the sentence says *"I walked down to the bank..."*, you still do not know whether `"bank"` means a **financial institution** or a **riverbank** until you read the words *after* it (`"...to deposit a check"` vs. `"...to cast a fishing line"`).

Before BERT, neural language models faced an awkward compromise:

- **One-way readers (like [GPT-1](/ai/llms-and-agents/gpt-1/))** only looked at words to the *left* when encoding each token, because peeking ahead would let the model cheat at next-word prediction.
- **Two-way stitchers (like ELMo)** trained one left-to-right reader and one separate right-to-left reader, then glued their final outputs together—meaning the two directions never deeply interacted inside the middle layers.

**BERT solved this with a fill-in-the-blank game:**

1. **Hide random words and look both ways (`Masked Language Modeling`):** BERT takes billions of sentences from books and Wikipedia, covers up **15%** of the words at random with a `[MASK]` blank, and uses a Transformer encoder to see the *entire* sentence—both left and right—to guess what goes in the blanks. Because the target word itself is hidden, BERT cannot cheat, freeing every layer to fuse left and right context together.
2. **Practice connecting two sentences (`Next Sentence Prediction`):** BERT is also shown pairs of sentences (`A` and `B`) and asked a simple yes/no question: *Did Sentence B actually follow Sentence A in the original document, or was it picked randomly?* This teaches the model how sentences relate to each other—essential for question answering and logical inference.
3. **One general reader, many lightweight specializations (`Fine-tuning`):** Once BERT finishes this massive self-supervised reading phase, you do not have to build a new custom neural network for every NLP task. Instead, you take the exact same pre-trained BERT brain, bolt on a tiny task-specific output layer (a spam classifier, a sentiment scorer, or a start/end highlighter for reading comprehension), and gently adjust all weights on your labeled examples.

## Why Deep Bidirectional Pre-training?

Prior to BERT, applying pre-trained language representations to downstream tasks fell into two camps, each with structural limitations:

- **Feature-based approaches (e.g., ELMo):** Extract contextual embeddings from a task-agnostic pre-trained model and feed them as frozen inputs into a task-specific architecture (such as a BiLSTM with attention). ELMo achieved bidirectional context only *shallowly* by concatenating independent left-to-right and right-to-left recurrent models.
- **Unidirectional fine-tuning approaches (e.g., [OpenAI GPT-1](/ai/llms-and-agents/gpt-1/)):** Pre-train a Transformer decoder on standard left-to-right next-token prediction and fine-tune all parameters downstream. Because self-attention is causally masked, every token can only attend to earlier tokens—a major handicap for token-level tasks such as extractive question answering or named entity recognition, where incorporating context from *both* sides is decisive.

| Approach | Example | Context Conditioning | Pre-train / Fine-tune Architecture | Downstream Adaptation |
| --- | --- | --- | --- | --- |
| **Feature-based (shallow bidirectional)** | ELMo | Concatenated independent L-to-R and R-to-L LSTMs | Separate task-specific neural model | Frozen features fed into BiLSTM / MLP |
| **Fine-tuning (unidirectional)** | [OpenAI GPT-1](/ai/llms-and-agents/gpt-1/) | Left-to-right causal self-attention only | Transformer decoder | Fine-tune all weights + linear head |
| **Fine-tuning (deep bidirectional)** | **BERT** | **Joint left & right context in every layer** | **Multi-layer Transformer encoder** | **Unified architecture + single output layer** |

Standard language models cannot simply turn off causal masking, because in a multi-layer bidirectional network each word would trivially "see itself" through self-attention and predict its own identity with zero effort. BERT breaks this deadlock by **masking** a subset of input tokens before feeding the sequence into a deep bidirectional [Transformer](/ai/deep-learning/attention-is-all-you-need/) encoder.

## BERT Architecture & Input Representation

BERT uses a multi-layer **bidirectional Transformer encoder** based on the original [Vaswani et al. (2017)](/ai/deep-learning/attention-is-all-you-need/) encoder block (without the causal decoder or cross-attention), paired with a unified input encoding that represents either a **single sentence** or a **packed sentence pair** in one token sequence. Toggle between **BERT-Base (110M)** and **BERT-Large (340M)** below, or click any block to inspect its dimensions and heads:

```model-diagram
{
  "title": "BERT Bidirectional Transformer Encoder & Dual-Phase Heads",
  "cols": 5,
  "rows": 2,
  "padTop": 42,
  "padBottom": 26,
  "rowStep": 102,
  "boxHeight": 56,
  "crossEdgeLabel": "Pre-training vs. fine-tuning branches",
  "defaultVariant": 0,
  "defaultNode": 2,
  "variants": [
    {
      "id": "base",
      "label": "BERT-Base (110M)",
      "summary": "BERT-Base · L=12 layers · H=768 · 4H=3,072 · A=12 heads · 110M params · 4 Cloud TPUs (4 days)",
      "groupLabels": {
        "enc": "Deep Bidirectional Encoder (L = 12, H = 768)"
      },
      "overrides": {
        "emb": { "sublabel": "H = 768 (≤ 512 tok)" },
        "attn": { "sublabel": "A = 12 heads (d_k=64)" },
        "ffn": { "sublabel": "768 → 3,072 → 768" }
      }
    },
    {
      "id": "large",
      "label": "BERT-Large (340M)",
      "summary": "BERT-Large · L=24 layers · H=1,024 · 4H=4,096 · A=16 heads · 340M params · 16 Cloud TPUs (4 days)",
      "groupLabels": {
        "enc": "Deep Bidirectional Encoder (L = 24, H = 1,024)"
      },
      "overrides": {
        "emb": { "sublabel": "H = 1,024 (≤ 512 tok)" },
        "attn": { "sublabel": "A = 16 heads (d_k=64)" },
        "ffn": { "sublabel": "1024 → 4,096 → 1024" }
      }
    }
  ],
  "groups": [
    { "id": "enc", "label": "Deep Bidirectional Encoder (× L)", "colStart": 2, "colEnd": 3, "rowStart": 0, "rowEnd": 1 }
  ],
  "nodes": [
    {
      "id": "in",
      "name": "Packed Input",
      "kind": "input",
      "kindLabel": "Input",
      "sublabel": "[CLS] A [SEP] B [SEP]",
      "role": "Single sequence or packed sentence pair up to 512 WordPiece tokens",
      "col": 0,
      "row": 0.5,
      "w": 152,
      "metrics": [
        ["Tokenizer", "30,000-token WordPiece vocabulary"],
        ["Special Tokens", "[CLS] aggregate prefix & [SEP] segment delimiter"],
        ["Max Length", "512 tokens (90% pre-trained at 128, 10% at 512)"],
        ["Pre-train Mask", "15% tokens corrupted (80% [MASK], 10% random, 10% kept)"]
      ]
    },
    {
      "id": "emb",
      "name": "3-Way Embedding",
      "kind": "embed",
      "kindLabel": "Embed",
      "sublabel": "Token + Seg + Pos",
      "role": "Element-wise sum of Token, Segment (E_A/E_B), and Learned Position vectors",
      "col": 1,
      "row": 0.5,
      "w": 154,
      "metrics": [
        ["Equation", "e_i = E_token(x_i) + E_segment(s_i) + E_pos(i)"],
        ["Segment IDs", "Learned E_A (Sentence A) vs. E_B (Sentence B)"],
        ["Positional Emb", "Learned embeddings up to 512 positions"],
        ["Regularization", "LayerNorm + Dropout (0.1)"]
      ]
    },
    {
      "id": "attn",
      "name": "Bi-Self-Attention",
      "kind": "attn",
      "kindLabel": "Encoder",
      "sublabel": "All-to-all (unmasked)",
      "role": "Every token attends jointly to full left and right context",
      "col": 2,
      "row": 0.5,
      "w": 154,
      "metrics": [
        ["Context Scope", "Unmasked bidirectional attention across all tokens"],
        ["Why It Works", "Input masking prevents tokens from seeing themselves"],
        ["Residual & Norm", "Post-LayerNorm: LayerNorm(x + Attn(x))"],
        ["Advantage", "Deep cross-attention between Sentence A & B"]
      ]
    },
    {
      "id": "ffn",
      "name": "GELU FFN + Norm",
      "kind": "ffn",
      "kindLabel": "Encoder",
      "sublabel": "4× expansion + GELU",
      "role": "Position-wise MLP with smooth GELU activation",
      "col": 3,
      "row": 0.5,
      "w": 154,
      "metrics": [
        ["Activation", "GELU(x) = x·Φ(x) replacing ReLU"],
        ["Expansion", "4H inner dimension (3,072 Base / 4,096 Large)"],
        ["Residual & Norm", "LayerNorm(x + FFN(x))"],
        ["Corpus", "BooksCorpus (800M) + English Wikipedia (2.5B words)"]
      ]
    },
    {
      "id": "pt",
      "name": "Pre-training Heads",
      "kind": "output",
      "kindLabel": "Pre-train",
      "sublabel": "NSP ([CLS]) + 15% MLM",
      "role": "Unsupervised Masked LM (30K softmax) + Next Sentence Prediction",
      "col": 4,
      "row": 0,
      "w": 154,
      "metrics": [
        ["MLM Head", "Tied WordPiece softmax over 15% masked positions"],
        ["NSP Head", "Binary classifier on [CLS] vector C (IsNext / NotNext)"],
        ["Schedule", "1M steps, batch 256×512 (128K tok), Adam lr=1e-4"],
        ["Training Time", "4 days on 4 TPUs (Base) or 16 TPUs (Large)"]
      ]
    },
    {
      "id": "ft",
      "name": "Fine-tuning Heads",
      "kind": "state",
      "kindLabel": "Fine-tune",
      "sublabel": "Class / SQuAD Span / NER",
      "role": "Single task-specific output layer fine-tuned end-to-end",
      "col": 4,
      "row": 1,
      "w": 154,
      "metrics": [
        ["Sentence / Pair", "Classify from final [CLS] vector C (MNLI, SST-2)"],
        ["Extractive QA", "Learned Start S & End E dot products (SQuAD 93.2 F1)"],
        ["Token Tagging", "First-WordPiece token classifier (CoNLL NER 92.8 F1)"],
        ["Adaptation Cost", "< 1 hr on 1 Cloud TPU (or a few GPU hours)"]
      ]
    }
  ],
  "edges": [
    { "from": "in", "to": "emb", "type": "solid" },
    { "from": "emb", "to": "attn", "type": "solid" },
    { "from": "attn", "to": "ffn", "type": "solid" },
    { "from": "ffn", "to": "pt", "type": "cross", "label": "Pre-train" },
    { "from": "ffn", "to": "ft", "type": "cross", "label": "Fine-tune" },
    { "from": "emb", "to": "ffn", "type": "skip", "fromSide": "top", "toSide": "top", "curve": 30, "label": "residual (+)" }
  ]
}
```

### Model Configurations

Devlin et al. evaluated two primary model sizes—matching `BERT-Base` in parameter count to [OpenAI GPT-1](/ai/llms-and-agents/gpt-1/) for an apples-to-apples comparison, and scaling up to `BERT-Large`:

| Parameter | BERT-Base | BERT-Large |
| --- | --- | --- |
| **Transformer Encoder Layers (\( L \))** | 12 | 24 |
| **Hidden Size (\( H \))** | 768 | 1,024 |
| **Feed-Forward Inner Size (\( 4H \))** | 3,072 | 4,096 |
| **Self-Attention Heads (\( A \))** | 12 | 16 |
| **Total Parameters** | **110M** | **340M** |

### Input & Output Representation

To handle diverse single-text and text-pair tasks without changing the network architecture, BERT formats every input as a single sequence of up to `512` tokens:

- **WordPiece tokenization:** Text is split using a **30,000-token** WordPiece vocabulary, allowing rare words to decompose into frequent subword units (e.g., `"playing"` → `"play"`, `"##ing"`).
- **Special tokens:**
  - **`[CLS]`:** Always the first token of every sequence. Its final hidden state \( C \in \mathbb{R}^H \) serves as the aggregate sequence representation for classification tasks.
  - **`[SEP]`:** Separates Segment A from Segment B in sentence-pair inputs (and terminates single-segment inputs).
- **Three-way additive embeddings:** For each token position \( i \), the input vector is the element-wise sum of three learned embeddings:

$$
\mathbf{e}_i = \mathbf{E}_{\text{token}}(x_i) + \mathbf{E}_{\text{segment}}(s_i) + \mathbf{E}_{\text{position}}(i)
$$

where \( \mathbf{E}_{\text{segment}} \in \{E_A, E_B\} \) distinguishes Sentence A from Sentence B, and \( \mathbf{E}_{\text{position}} \) is a learned positional embedding up to length `512` (rather than fixed sinusoids).

## Core Pre-training & Fine-tuning Mechanisms

### 1. Pre-training Task 1: Masked Language Model (MLM)

To train deep bidirectional representations, BERT uniformly selects **15%** of the WordPiece tokens in each sequence at random for prediction. However, naively replacing all 15% with `[MASK]` creates a **pre-train/fine-tune mismatch**, because the `[MASK]` token never appears during downstream fine-tuning.

Devlin et al. mitigated this with the **80 / 10 / 10 corruption strategy** on each selected token position \( i \):

- **80% of the time:** Replace the token with `[MASK]` (`"the man went to the store"` → `"the man went to the [MASK]"`).
- **10% of the time:** Replace the token with a **random vocabulary token** (`"the man went to the store"` → `"the man went to the apple"`).
- **10% of the time:** Leave the token **unchanged** (`"the man went to the store"` → `"the man went to the store"`), forcing the encoder to maintain a distributional contextual representation of *every* input token rather than trusting observed tokens blindly.

The final hidden vector \( T_i \in \mathbb{R}^H \) at each selected position is fed into a linear output softmax over the 30,000-token vocabulary (tying weights with the input token embedding matrix), and cross-entropy loss is computed **only** over the 15% selected positions:

$$
\mathcal{L}_{\mathrm{MLM}}(\theta) = -\sum_{i \in \mathcal{M}} \log P_\theta\!\left(x_i \mid \tilde{\mathbf{x}}\right)
$$

where \( \mathcal{M} \) is the set of masked indices and \( \tilde{\mathbf{x}} \) is the corrupted sequence. Because only 15% of tokens are predicted per batch, MLM converges slightly more slowly per step than left-to-right language modeling, but yields far richer contextual representations.

### 2. Pre-training Task 2: Next Sentence Prediction (NSP)

Many core NLP tasks—such as Question Answering (QA) and Natural Language Inference (NLI)—depend on reasoning about the relationship *between* two spans of text, which single-token language modeling does not directly capture.

During pre-training, BERT constructs paired inputs `(A, B)` from the corpus:

- **50% of the time (`IsNext`):** `B` is the actual sentence that follows `A` in the source document.
- **50% of the time (`NotNext`):** `B` is a random sentence sampled from elsewhere in the corpus.

The final hidden vector \( C \in \mathbb{R}^H \) of the leading `[CLS]` token is projected through a binary classification layer to predict `IsNext` vs. `NotNext`. Pre-training minimizes the sum of the mean MLM likelihood and mean NSP likelihood.

### 3. Unified Fine-Tuning Across Task Families

Because self-attention over concatenated `[CLS] A [SEP] B [SEP]` inputs naturally models bidirectional cross-attention between `A` and `B`, fine-tuning requires swapping only the input formatting and a single lightweight output layer—taking less than 1 hour on a single Cloud TPU (or a few hours on a GPU) per dataset:

1. **Sentence-pair classification** *(MNLI, QQP, QNLI, STS-B, MRPC, RTE)*: Feed the final `[CLS]` vector \( C \) into a classification (or regression) layer \( \mathrm{softmax}(C W^\top) \).

2. **Single-sentence classification** *(SST-2, CoLA)*: Use `[CLS] Sentence [SEP]` with empty Segment B and classify from \( C \).

3. **Extractive Question Answering** *(SQuAD v1.1 & v2.0)*: Pack `[CLS] Question [SEP] Passage [SEP]`, introduce just two learned vectors—a **start vector** \( S \in \mathbb{R}^H \) and an **end vector** \( E \in \mathbb{R}^H \)—and compute the probability that passage token \( i \) starts or ends the answer span via softmax over dot products:

   $$
   P_{\text{start}}(i) = \frac{\exp(S \cdot T_i)}{\sum_j \exp(S \cdot T_j)}, \qquad P_{\text{end}}(i) = \frac{\exp(E \cdot T_i)}{\sum_j \exp(E \cdot T_j)}
   $$

   For **SQuAD v2.0** (which includes unanswerable questions), a null answer span is scored at the `[CLS]` token (`s_null = S · C + E · C`), and a non-null span \((i, j)\) with \(j \ge i\) is predicted only if its score exceeds `s_null + τ`.

4. **Token-level tagging** *(CoNLL-2003 NER)*: Feed each word's first WordPiece hidden vector \( T_i \) directly into a token-level entity classifier (without CRF).

## Training Details & GELU Activation

### Pre-training Corpus & Optimization Schedule

- **Pre-training corpus (~3.3B words):** Concatenation of **BooksCorpus** (`800M` words) and **English Wikipedia** (`2,500M` words, text passages only—excluding lists, tables, and headers). Using document-level corpora rather than shuffled sentence corpora was essential for sampling contiguous two-sentence pairs for NSP.
- **Batching & steps:** Batch size of **256 sequences** (`256 × 512 = 128,000` tokens/batch) for **1,000,000 steps** (~40 epochs over the 3.3B-word corpus). To speed up attention during early training, **90% of steps** used a maximum sequence length of `128`, followed by the final **10% of steps** at `512` to learn full-length positional embeddings.
- **Optimizer & regularization:** **Adam** with learning rate `1e-4`, \( \beta_1 = 0.9 \), \( \beta_2 = 0.999 \), L2 weight decay `0.01`, linear learning-rate warmup over the first `10,000` steps followed by linear decay, and dropout `0.1` on all layers.
- **Hardware & wall-clock time:** `BERT-Base` trained on **4 Cloud TPUs** (16 TPU chips) and `BERT-Large` on **16 Cloud TPUs** (64 TPU chips), each completing pre-training in **4 days**.

### GELU Activation Function

Following Hendrycks and Gimpel (2016) and [OpenAI GPT-1](/ai/llms-and-agents/gpt-1/), BERT replaced the original Transformer's ReLU activation in its feed-forward sub-layers with the **Gaussian Error Linear Unit (GELU)**, which weights inputs by their cumulative probability under a standard Gaussian rather than gating rigidly at zero:

$$
\mathrm{GELU}(x) = x \, \Phi(x) \approx 0.5\, x \left(1 + \tanh\!\left(\sqrt{\frac{2}{\pi}}\left(x + 0.044715\, x^3\right)\right)\right)
$$

Hover over the interactive chart below to compare BERT's smooth **GELU** curve against standard **ReLU**:

```function-plot
{
  "title": "BERT Feed-Forward Activation: Smooth GELU(x) vs. ReLU(x)",
  "xLabel": "Pre-activation input (x)",
  "yLabel": "Output f(x)",
  "xSymbol": "x",
  "xRange": [-4, 4],
  "yRange": [-0.5, 4],
  "xTicks": [-4, -3, -2, -1, 0, 1, 2, 3, 4],
  "yTicks": [-0.5, 0, 1, 2, 3, 4],
  "series": [
    {
      "label": "GELU(x) ≈ 0.5x (1 + tanh(√(2/π)(x + 0.044715x³)))",
      "shortLabel": "GELU(x)",
      "expr": "0.5 * x * (1 + tanh(sqrt(2 / pi) * (x + 0.044715 * x^3)))",
      "color": "#2563eb",
      "width": 2.75
    },
    {
      "label": "ReLU(x) = max(0, x)",
      "shortLabel": "ReLU(x)",
      "expr": "relu(x)",
      "color": "#d97706",
      "dashed": true,
      "width": 2.25
    }
  ],
  "vLines": [
    { "x": 0, "color": "#94a3b8" }
  ],
  "points": [
    { "x": 0, "y": 0, "label": "(0, 0) smooth transition", "color": "#2563eb", "align": "start", "dy": 16 }
  ]
}
```

## Key Results & Ablations

### GLUE Benchmark Test Results (Table 1)

On the **General Language Understanding Evaluation (GLUE)** test server, both `BERT-Base` and `BERT-Large` outperformed every prior system across all eight evaluated tasks (excluding WNLI in the overall average per standard GLUE protocol at the time):

| System | MNLI-(m/mm) | QQP | QNLI | SST-2 | CoLA | STS-B | MRPC | RTE | Average |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| **BiLSTM+ELMo+Attn** | 76.4 / 76.1 | 64.8 | 79.8 | 90.4 | 36.0 | 73.3 | 84.9 | 56.8 | 70.0 |
| **[OpenAI GPT-1](/ai/llms-and-agents/gpt-1/)** | 82.1 / 81.4 | 70.3 | 87.4 | 91.3 | 45.4 | 80.0 | 82.3 | 56.0 | 75.1 |
| **BERT-Base** | 84.6 / 83.4 | 71.2 | 90.5 | 93.5 | 52.1 | 85.8 | 88.9 | 66.4 | 79.6 |
| **BERT-Large** | **86.7 / 85.9** | **72.1** | **92.7** | **94.9** | **60.5** | **86.5** | **89.3** | **70.1** | **82.1** |

*(Note: The paper's abstract highlights the **80.5%** GLUE score, representing a **+7.7%** absolute improvement over the prior state of the art, while `BERT-Large` reached **82.1** across the test suite.)*

### Question Answering & Commonsense Inference (Tables 2–4)

| Benchmark | Metric | Prior SOTA / Baseline | BERT-Base | BERT-Large (Single) | BERT-Large (Ensemble / +TriviaQA) |
| --- | --- | --- | --- | --- | --- |
| **SQuAD v1.1 (Test)** | EM / F1 | 82.3 / 88.5 *(R.M. Reader Ens.)* | — | — / 90.9 | **87.4 / 93.2** *(Ens.+TriviaQA; Human: 82.3 / 91.2)* |
| **SQuAD v2.0 (Test)** | EM / F1 | 71.4 / 74.9 *(unet Ens.)* | — | **80.0 / 83.1** | — |
| **SWAG (Test)** | Accuracy (%) | 78.0 *([OpenAI GPT-1](/ai/llms-and-agents/gpt-1/))*; 59.2 *(ESIM+ELMo)* | 81.6 *(Dev)* | **86.3** | — |

### Key Ablations (Tables 5–7)

1. **Bidirectionality vs. Left-to-Right & NSP (Table 5, `BERT-Base` Dev):**
   - Removing Next Sentence Prediction (`No NSP`) degraded **QNLI** accuracy from `88.4` to `84.9` (`-3.5` points), confirming NSP's value for sentence-pair reasoning.
   - Replacing MLM with a left-to-right unidirectional objective (`LTR & No NSP`) caused sharp drops across the board—especially on **MRPC** (`86.5` → `77.5`) and **SQuAD v1.1** (`87.9` → `77.8` F1)—even when adding a downstream BiLSTM (`84.9` F1 on SQuAD, still well below `88.5`).
2. **Scaling Model Size (Table 6, Dev):** Scaling from `L=3, H=768, A=12` (`77.9` MNLI-m, `79.8` MRPC) up to `BERT-Base` (`84.4` MNLI-m, `86.7` MRPC) and `BERT-Large` (`86.6` MNLI-m, `87.8` MRPC) produced monotonic gains across **all** datasets—proving that larger pre-trained representations help even on small downstream datasets like MRPC (~3,600 training examples).
3. **Feature-Based vs. Fine-Tuning (Table 7, CoNLL-2003 NER):** Using `BERT-Base` strictly as a **frozen feature extractor** by concatenating the top four hidden layers into a 2-layer BiLSTM reached **96.1 Dev F1**, nearly matching full end-to-end fine-tuning (**96.4 Dev F1**; **92.4 Test F1** for `BERT-Base` and **92.8 Test F1** for `BERT-Large`), demonstrating that BERT works effectively in both paradigms.

## Lasting Impact

- **The pre-train-then-fine-tune standard:** BERT transformed NLP from task-specific neural engineering into a two-stage paradigm—self-supervised pre-training on web-scale unlabeled text followed by lightweight task adaptation.
- **Encoder-only Transformer lineage:** Inspired a generation of encoder architectures optimizing masking, efficiency, and scaling—including **RoBERTa** (removing NSP and using dynamic masking), **DistilBERT** (knowledge distillation), **ALBERT** (parameter sharing), **ELECTRA** (replaced-token detection), **DeBERTa** (disentangled attention), and **ModernBERT**.
- **Search, retrieval & embeddings:** Bidirectional `[CLS]` and pooled token representations became the foundation for semantic search, cross-encoder rerankers, dense passage retrieval (DPR), Sentence-BERT embeddings, and production search ranking (including Google Search).
- **Clarifying the encoder vs. decoder split:** Alongside OpenAI's GPT series ([GPT-1](/ai/llms-and-agents/gpt-1/), [GPT-3](/ai/llms-and-agents/gpt-3/)), BERT crystallized the distinction between **bidirectional encoders** (excelling at understanding, classification, and retrieval) and **autoregressive decoders** (excelling at open-ended generation and in-context learning).

## References & Provenance

| Type | Source | Link |
| --- | --- | --- |
| Canonical Paper (arXiv) | Jacob Devlin, Ming-Wei Chang, Kenton Lee, & Kristina Toutanova — *BERT: Pre-training of Deep Bidirectional Transformers for Language Understanding* (Oct. 2018, `arXiv:1810.04805`) | [arXiv PDF](https://arxiv.org/pdf/1810.04805) / [arXiv Abstract](https://arxiv.org/abs/1810.04805) |
| Local Viewer Copy | Local copy of *BERT* (`arXiv:1810.04805`) for in-page PDF.js viewing | [Local PDF](/pdfs/bert.pdf) |
| Conference Proceedings | NAACL-HLT 2019 Proceedings (Minneapolis, Minnesota, pp. 4171–4186) | [ACL Anthology N19-1423](https://aclanthology.org/N19-1423/) |
| Predecessor Architecture | Vaswani et al. (2017) — *Attention Is All You Need* | [Attention Is All You Need](/ai/deep-learning/attention-is-all-you-need/) |
| Related Pages | Unidirectional decoder counterpart, chronological lineage, and training cost comparison | [GPT-1](/ai/llms-and-agents/gpt-1/) / [Deep Learning Timeline](/ai/deep-learning/timeline/) / [Cost of Training](/ai/llms-and-agents/cost-of-training/) |
