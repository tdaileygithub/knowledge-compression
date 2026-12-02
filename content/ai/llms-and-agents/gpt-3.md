---
title: "GPT-3: Language Models are Few-Shot Learners"
linkTitle: "(2020) GPT-3"
weight: 2020
date: 2026-12-01
description: "Summary of OpenAI's 2020 paper introducing GPT-3 (125M to 175B parameters), demonstrating emergent zero-shot, one-shot, and few-shot in-context learning through autoregressive scaling."
domains:
  - "AI"
tags:
  - "llm"
  - "transformers"
  - "deep-learning"
  - "architectures"
  - "scaling"
  - "in-context-learning"
timeline:
  id: "scaling-laws-gpt3-2020"
  timelines:
    - "deep-learning"
  date: "2020-05"
  display_date: "May 2020"
  era: "Transformers & Foundation Models"
  milestone: "GPT-3: Language Models are Few-Shot Learners (175B)"
  builds_on:
    - "transformer-2017"
---

Tom B. Brown, Benjamin Mann, Nick Ryder, Melanie Subbiah, Jared Kaplan, Prafulla Dhariwal, Arvind Neelakantan, Pranav Shyam, Girish Sastry, Amanda Askell, Sandhini Agarwal, Ariel Herbert-Voss, Gretchen Krueger, Tom Henighan, Rewon Child, Aditya Ramesh, Daniel M. Ziegler, Jeffrey Wu, Clemens Winter, Christopher Hesse, Mark Chen, Eric Sigler, Mateusz Litwin, Scott Gray, Benjamin Chess, Jack Clark, Christopher Berner, Sam McCandlish, Alec Radford, Ilya Sutskever, and Dario Amodei introduced **GPT-3** in [*Language Models are Few-Shot Learners*](https://proceedings.neurips.cc/paper/2020/hash/1457c0d6bfcb4967418bfb8ac142f64a-Abstract.html) (May 2020 / NeurIPS 2020; [arXiv:2005.14165 PDF](https://arxiv.org/pdf/2005.14165), [local PDF](/pdfs/gpt3_few_shot_learners.pdf)).

Scaling an autoregressive decoder-only Transformer to **175 billion parameters**—more than \( 10\times \) larger than any previous non-sparse language model—and training it on **300 billion tokens** (\( \approx 3.14 \times 10^{23} \) FLOPs, or **3,640 PF-days**), GPT-3 demonstrated that sheer scale unlocks strong **in-context learning**. Without any gradient updates or task-specific fine-tuning, GPT-3 performs translation, question answering, cloze completion, arithmetic, and reading comprehension purely from natural-language prompts and a handful of demonstrations.

## Original Paper (PDF)

Use the arrows, click the left/right edges of a page, or focus the viewer and press `←` / `→` to read Brown et al.'s [original May 2020 paper](/pdfs/gpt3_few_shot_learners.pdf) ([arXiv mirror](https://arxiv.org/pdf/2005.14165)):

{{< pdf-slides src="/pdfs/gpt3_few_shot_learners.pdf" title="Language Models are Few-Shot Learners (Brown et al., 2020)" aspect="17/22" >}}

## In-Context Learning: Zero-Shot, One-Shot & Few-Shot

Prior NLP pipelines relied on **pre-training followed by task-specific fine-tuning** (updating weights on thousands of labeled examples per downstream task). Fine-tuning requires large labeled datasets for every new task, risks exploiting spurious dataset correlations, and contrasts sharply with human adaptability.

GPT-3 reframed autoregressive pre-training as **meta-learning**: an outer loop of unsupervised next-token prediction over internet-scale text teaches the model broad world knowledge and pattern recognition, enabling an inner loop of **in-context learning** strictly within a single forward pass (zero weight updates) inside the **2,048-token** context window:

| Evaluation Regime | Prompt Contents | Gradient Updates | Key Property |
| --- | --- | --- | --- |
| **Fine-Tuning (Traditional)** | Task-specific labeled dataset (\( 10^3 \)–\( 10^5 \) examples) | Yes (weight updates) | Strong task performance, but requires labeled data and separate model copies |
| **Zero-Shot (0S)** | Natural-language task description only | None | Tests pure instruction/format understanding without examples |
| **One-Shot (1S)** | Task description + 1 demonstration | None | Closest to how tasks are often communicated to humans |
| **Few-Shot (FS)** | Task description + \( K \) demonstrations (typically 10–100, fitting in 2,048 tokens) | None | Rapidly closes the gap to fine-tuned baselines as parameter count scales |

Across the eight GPT-3 model sizes, **in-context learning improves dramatically with scale**: the gap between zero-shot, one-shot, and few-shot accuracy widens steadily from 125M to 175B parameters, showing that larger models are far more proficient meta-learners.

## Architecture & Model Family

GPT-3 keeps the same decoder-only Transformer architecture as GPT-2—including **Pre-LayerNorm**, **byte-level BPE tokenization** (50,257-token vocabulary), **learned positional embeddings** up to \( n_{\text{ctx}} = 2{,}048 \), and **GELU** feed-forward activations with \( d_{ff} = 4 \cdot d_{\text{model}} \)—with one structural addition: **alternating dense and locally banded sparse attention layers** (adapted from the *Sparse Transformer*).

```mermaid
flowchart TB
    TOK["Input Token IDs (50,257 byte-level BPE vocab)"] --> EMB["Token Embedding + Learned Positional Embedding (n_ctx = 2,048)"]

    subgraph BLOCK["Decoder Layer × L (12 to 96 layers)"]
        direction TB
        N1["Pre-LayerNorm"] --> ATT["Causal Multi-Head Self-Attention (Alternating Dense & Locally Banded Sparse)"]
        ATT --> ADD1["Residual Add (+)"]
        ADD1 --> N2["Pre-LayerNorm"]
        N2 --> FFN["Position-Wise FFN (d_model → 4·d_model → d_model, GELU)"]
        FFN --> ADD2["Residual Add (+)"]
    end

    EMB --> N1
    ADD2 --> FN["Final LayerNorm"]
    FN --> HEAD["Tied Linear LM Head (d_model → 50,257)"]
    HEAD --> SM["Softmax → Next-Token Probabilities"]
```

### Model Configurations (Table 2.1)

To study scaling behavior systematically across three orders of magnitude in parameter count, OpenAI trained **eight GPT-3 models**, all using \( n_{\text{ctx}} = 2{,}048 \) and \( d_{ff} = 4 \cdot d_{\text{model}} \):

| Model Name | Parameters (\( n_{\text{params}} \)) | Layers (\( n_{\text{layers}} \)) | Model Dimension (\( d_{\text{model}} \)) | Attention Heads (\( n_{\text{heads}} \)) | Head Dimension (\( d_{\text{head}} \)) | Batch Size (Tokens) | Learning Rate |
| --- | --- | --- | --- | --- | --- | --- | --- |
| **GPT-3 Small** | 125M | 12 | 768 | 12 | 64 | 0.5M | \( 6.0 \times 10^{-4} \) |
| **GPT-3 Medium** | 350M | 24 | 1,024 | 16 | 64 | 0.5M | \( 3.0 \times 10^{-4} \) |
| **GPT-3 Large** | 760M | 24 | 1,536 | 16 | 96 | 0.5M | \( 2.5 \times 10^{-4} \) |
| **GPT-3 XL** | 1.3B | 24 | 2,048 | 16 | 128 | 1M | \( 2.0 \times 10^{-4} \) |
| **GPT-3 2.7B** | 2.7B | 32 | 2,560 | 32 | 80 | 1M | \( 1.6 \times 10^{-4} \) |
| **GPT-3 6.7B** | 6.7B | 32 | 4,096 | 32 | 128 | 2M | \( 1.2 \times 10^{-4} \) |
| **GPT-3 13B** | 13.0B | 40 | 5,120 | 40 | 128 | 2M | \( 1.0 \times 10^{-4} \) |
| **GPT-3 175B** | **175.0B** | **96** | **12,288** | **96** | **128** | **3.2M** | **\( 0.6 \times 10^{-4} \)** |

*Note: All models use Adam (\( \beta_1 = 0.9 \), \( \beta_2 = 0.95 \), \( \varepsilon = 10^{-8} \)), gradient-norm clipping at 1.0, weight decay of 0.1, linear learning-rate warmup over the first 375M tokens, and cosine decay down to 10% of the peak learning rate over 260B tokens (continuing at 10% through 300B tokens).*

### Notable Architectural & Training Details

- **Modified residual initialization:** Following GPT-2, weights of residual projection layers are scaled at initialization by \( 1 / \sqrt{2N} \) (where \( N \) is the number of residual layers) to keep activation variance stable as depth grows to 96 layers.
- **Alternating dense and sparse attention:** Even/odd layers alternate between full dense causal self-attention and locally banded sparse attention patterns, balancing global context reach with computational efficiency.
- **Gradual batch-size ramp:** Larger models use larger token batch sizes (up to **3.2M tokens** for 175B) with smaller learning rates, linearly ramping the batch size from 32K tokens over the first 4–12B tokens to stabilize early optimization.
- **Autoregressive language modeling objective:** Every model is trained solely to minimize the next-token negative log-likelihood over packed 2,048-token sequences:

$$
\mathcal{L}(\theta) = -\sum_{t=1}^{T} \log P_\theta\!\left(x_t \mid x_1, \dots, x_{t-1}\right)
$$

## Pre-Training Dataset Mixture & Compute

### Curated 300B-Token Mixture (Table 2.2)

OpenAI filtered a raw **45 TB** plaintext Common Crawl dump down to **570 GB** (~410B tokens) using a quality classifier trained against WebText, fuzzy deduplication via Spark MinHashLSH, and removal of benchmark overlaps. Rather than sampling strictly by raw corpus size, higher-quality datasets were deliberately **up-sampled** during the **300B-token** training run:

| Dataset | Quantity (Tokens) | Weight in Training Mix | Epochs Elapsed (at 300B Tokens) |
| --- | --- | --- | --- |
| **Common Crawl (filtered)** | 410 billion | 60% | 0.44 |
| **WebText2** | 19 billion | 22% | 2.9 |
| **Books1** | 12 billion | 8% | 1.9 |
| **Books2** | 55 billion | 8% | 0.43 |
| **Wikipedia** | 3 billion | 3% | 3.4 |

### Compute Budget & Scaling Laws

Training **GPT-3 175B** on 300B tokens consumed approximately **3,640 PF-days** (petaflop/s-days), where \( 1\text{ PF-day} = 10^{15} \times 86{,}400 = 8.64 \times 10^{19} \) FLOPs:

$$
C_{\text{GPT-3 175B}} \approx 3{,}640 \times 8.64 \times 10^{19} \approx 3.14 \times 10^{23}\text{ FLOPs}
$$

- **Parallelism & hardware:** Trained on a high-bandwidth cluster of **NVIDIA V100 GPUs** provided by Microsoft, using a hybrid of **model parallelism** (partitioning weights both within layers and across depth) and **data parallelism** to fit the 175B-parameter model across GPU memory without exhausting interconnect bandwidth.
- **Power-law validation loss:** Across the eight model sizes spanning more than three orders of magnitude in compute, cross-entropy validation loss followed the smooth power-law scaling trend established by Kaplan et al. (2020), confirming no saturation plateau at 175B parameters.
- **Under-training relative to later Chinchilla laws:** At 175B parameters and 300B tokens (~1.7 tokens per parameter), GPT-3 predated the Chinchilla compute-optimal ratio (~20 tokens per parameter) and modern over-training regimes such as [Llama 3](/ai/llms-and-agents/llama-3/) (15.6T tokens).

## Key Benchmark Results

GPT-3 175B was evaluated across more than three dozen NLP benchmarks with **zero gradient updates**, setting new state-of-the-art marks on several tasks and approaching fine-tuned baselines on others:

| Benchmark | Task Category | GPT-3 175B (Zero-Shot) | GPT-3 175B (One-Shot) | GPT-3 175B (Few-Shot) |
| --- | --- | --- | --- | --- |
| **LAMBADA** | Long-range word prediction (acc.) | 76.2 | 72.5 | **86.4** |
| **TriviaQA** | Closed-book QA (exact match) | 64.3 | 68.0 | **71.2** |
| **SuperGLUE** | Multi-task NLU suite (avg.) | — | — | **71.8** |
| **CoQA** | Conversational reading comp. (F1) | 81.5 | 84.0 | **85.0** |
| **WMT14 Fr→En** | Machine translation (BLEU) | 21.2 | 33.7 | **39.2** |
| **News Generation** | Human detection accuracy (~500 words) | — | — | **52%** (near chance) |

Key empirical takeaways from the evaluations include:

- **Strong on generative, cloze, and closed-book QA:** Few-shot GPT-3 175B surpassed the prior fine-tuned state of the art on LAMBADA by over 18 percentage points and outperformed fine-tuned T5-11B on closed-book TriviaQA.
- **Emergent on-the-fly reasoning:** Above 13B parameters, GPT-3 showed sharp emergence on multi-digit arithmetic (near-100% on 2-digit addition/subtraction, ~80% on 3-digit), word unscrambling, and using newly defined words in a sentence after a single example.
- **Data contamination audit:** Because web-scale pre-training corpora inevitably overlap with public benchmarks, the authors performed systematic 13-gram overlap filtering and reported both unfiltered and clean-subset scores—establishing contamination auditing as a standard evaluation practice for LLMs.

## Limitations, Safety & Lasting Impact

The paper candidly documented core weaknesses of pure autoregressive pre-training at 175B scale:

- **Bidirectional & comparison weaknesses:** Because causal masking restricts tokens to left-to-right context, GPT-3 lagged fine-tuned bidirectional encoders (such as BERT/RoBERTa) on natural language inference (ANLI, RTE) and fill-in-the-blank comparison tasks (WIC).
- **Long-horizon coherence & sample efficiency:** Without alignment or retrieval, long generations could still repeat themselves, contradict earlier statements, or hallucinate facts; training also required orders of magnitude more text than a human reads in a lifetime.
- **Societal risks & alignment gap:** The paper analyzed gender, race, and religious biases, potential misuse for disinformation or spam, and energy footprint—highlighting that raw next-token prediction does not inherently follow user intent.

Despite these limitations, GPT-3 marked the **inflection point of the LLM era**. It transformed the [Transformer](/ai/deep-learning/attention-is-all-you-need/) from a task-specific sequence model into a **general-purpose, prompt-driven foundation model**, directly motivating instruction tuning and RLHF (**InstructGPT** / ChatGPT), Chinchilla scaling laws, and frontier open-weight models like [Llama 3](/ai/llms-and-agents/llama-3/).

## References & Provenance

| Type | Source | Link |
| --- | --- | --- |
| Canonical Paper (arXiv) | Tom B. Brown et al. (OpenAI) — *Language Models are Few-Shot Learners* (May 2020, arXiv:2005.14165) | [arXiv PDF](https://arxiv.org/pdf/2005.14165) / [arXiv Abstract](https://arxiv.org/abs/2005.14165) |
| Local Viewer Copy | Local copy of *Language Models are Few-Shot Learners* (`arXiv:2005.14165`) for in-page PDF.js viewing | [Local PDF](/pdfs/gpt3_few_shot_learners.pdf) |
| Conference Record | NeurIPS 2020 Proceedings — *Language Models are Few-Shot Learners* | [NeurIPS 2020](https://proceedings.neurips.cc/paper/2020/hash/1457c0d6bfcb4967418bfb8ac142f64a-Abstract.html) |
| Related Model Pages | Predecessor architecture, modern open-weight successor, and training cost comparison in this site | [Attention Is All You Need](/ai/deep-learning/attention-is-all-you-need/) / [Llama 3](/ai/llms-and-agents/llama-3/) / [Cost of Training](/ai/deep-learning/cost-of-training/) |
