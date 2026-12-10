---
title: "GPT-4: Technical Report"
linkTitle: "(2023) GPT-4"
weight: 2023
date: 2026-12-09
description: "Technical summary of OpenAI's GPT-4 (arXiv:2303.08774)—a large-scale multimodal Transformer exhibiting human-level performance on professional exams, predictable scaling from 1,000x–10,000x less compute, and RLHF + Rule-Based Reward Model safety alignment."
domains:
  - "AI"
tags:
  - "llm"
  - "transformers"
  - "deep-learning"
  - "architectures"
  - "scaling"
  - "multimodal"
  - "alignment"
  - "openai"
timeline:
  id: "gpt-4-2023"
  timelines:
    - "deep-learning"
  date: "2023-03"
  display_date: "Mar 2023"
  era: "Transformers & Foundation Models"
  milestone: "GPT-4: Multimodal Frontier Model & Predictable Scaling"
  builds_on:
    - "transformer-2017"
    - "scaling-laws-gpt3-2020"
    - "dalle-clip-2021"
    - "instructgpt-rlhf-2022"
training_cost:
  id: "gpt-4-2023"
  name: "GPT-4"
  organization: "OpenAI"
  year: 2023
  date: "2023-03"
  category: "Proprietary LLM"
  parameters: "~1.8T MoE (est.)"
  gpus: 25000
  hardware: "NVIDIA A100 (est.)"
  wall_hours: 2280
  gpu_hours: 57000000
  cost_usd: 78000000
  cost_low_usd: 63000000
  cost_high_usd: 100000000
  cost_basis: "Industry estimate (~25K A100s for ~90-100 days; Stanford HAI AI Index ~$78M)"
  estimate_type: "industry-estimate"
  tokens: 13000000000000
  dataset: "~13T tokens (widely cited industry estimate)"
  source: "OpenAI (Mar 2023, arXiv:2303.08774); Stanford HAI AI Index (2024); SemiAnalysis industry estimates"
---

**OpenAI** released **GPT-4** in March 2023 alongside the [*GPT-4 Technical Report*](https://arxiv.org/abs/2303.08774) ([arXiv PDF](https://arxiv.org/pdf/2303.08774), [local PDF](/pdfs/gpt4_technical_report.pdf)), the [GPT-4 Research announcement](https://openai.com/index/gpt-4-research/), and the companion [GPT-4 System Card](https://cdn.openai.com/papers/gpt-4-system-card.pdf). GPT-4 is a large-scale **multimodal** [Transformer](/ai/deep-learning/attention-is-all-you-need/) model that accepts both **image and text inputs** and produces **text outputs**, trained first via next-token prediction on large-scale internet and licensed data and then aligned through six months of iterative post-training using **Reinforcement Learning from Human Feedback (RLHF)** and **Rule-Based Reward Models (RBRMs)**.

Unlike earlier OpenAI papers such as [GPT-1](/ai/llms-and-agents/gpt-1/) and [GPT-3](/ai/llms-and-agents/gpt-3/), the GPT-4 Technical Report intentionally withheld model architecture, parameter count, hardware, and dataset details for competitive and safety reasons. Instead, it focused on three landmark contributions: **predictable scaling** infrastructure that accurately forecast GPT-4's final loss and coding pass rates from models trained with **\( 1{,}000\times\text{–}10{,}000\times \) less compute**; **human-level performance on professional exams** (scoring in roughly the **90th percentile** on a simulated Uniform Bar Exam, up from the 10th percentile for GPT-3.5); and systematic **red-teaming and safety mitigations** that cut disallowed-content responses by **82%** and improved internal factuality scores by **40%** relative to GPT-3.5.

## Original Paper (PDF)

Use the arrows, click the left/right edges of a page, or focus the viewer and press `←` / `→` to read OpenAI's [original March 2023 technical report](/pdfs/gpt4_technical_report.pdf) ([arXiv PDF](https://arxiv.org/pdf/2303.08774)):

{{< pdf-slides src="/pdfs/gpt4_technical_report.pdf" title="GPT-4 Technical Report (OpenAI, 2023)" aspect="17/22" >}}

## Simplified in Plain English

By early 2023, ChatGPT (powered by GPT-3.5) had shown that conversational AI could draft emails and answer everyday questions, yet it still struggled with multi-step reasoning, regularly failed rigorous professional exams, could not look at images, and often fabricated confident-sounding falsehoods. Meanwhile, frontier training runs had grown so expensive—approaching $100 million—that researchers could no longer afford to guess whether a massive run would succeed until it finished months later.

**GPT-4 pushed past those barriers with four core ideas:**

1. **Forecast the giant run before spending $100M (Predictable Scaling):** Before launching the full GPT-4 training run, OpenAI rebuilt its entire deep learning stack so that performance followed smooth, mathematical curves. By training much smaller practice models using \( 1/1{,}000\text{th} \) to \( 1/10{,}000\text{th} \) of the compute, the team accurately predicted GPT-4's final loss—and even its Python coding pass rate—months in advance.
2. **See images and read text in one unified model:** Rather than bolting on a separate image-captioning tool, GPT-4 accepts interleaved images and text directly in its prompt. It can inspect a hand-drawn website sketch, read dense tables or scientific diagrams, explain why a visual joke is funny, and reason across both modalities in a single conversation.
3. **Use AI-assisted rubrics to teach safety at scale (RLHF + RBRMs):** After pre-training, OpenAI spent six months refining GPT-4's behavior. Alongside human preference ratings, they introduced **Rule-Based Reward Models**—zero-shot GPT-4 classifiers guided by human-written safety rubrics—that rewarded the model for refusing genuinely harmful requests while still answering benign, sensitive questions without unnecessary refusals.
4. **Leap from bottom-10% to top-10% on human exams:** While GPT-3.5 and GPT-4 can feel similar in casual chat, the gap opens dramatically on hard tasks. On a simulated Uniform Bar Exam, GPT-3.5 scored near the **10th percentile**, whereas GPT-4 jumped to roughly the **90th percentile**—accompanied by major gains on MMLU (**86.4%**), HumanEval coding (**67.0%**), and multi-step math (**92.0%** on GSM-8K).

Taken together, GPT-4 established the modern frontier-model template: predictable pre-training infrastructure, native multimodality, extended context windows (8K and 32K tokens), and multi-month safety post-training—setting the bar that subsequent open-weight models like [Code Llama](/ai/llms-and-agents/code-llama/) and [Llama 3](/ai/llms-and-agents/llama-3/) aimed to match.

## Why GPT-4?

GPT-4 marked the transition from text-only, few-shot language models like [GPT-3](/ai/llms-and-agents/gpt-3/) to multimodal, instruction-aligned frontier systems capable of complex reasoning across text, code, and images:

| Model | Release | Modalities | Context Window | Architecture Disclosure | Post-Training Alignment | MMLU (5-shot) |
| --- | --- | --- | --- | --- | --- | --- |
| **[GPT-3 (175B)](/ai/llms-and-agents/gpt-3/)** | May 2020 | Text → Text | 2,048 | Full (175B dense) | None (base LM) | 43.9% |
| **GPT-3.5 / InstructGPT** | 2022 | Text → Text | 4,096 | Partial | SFT + RLHF | 70.0% |
| **GPT-4** | **Mar 2023** | **Image + Text → Text** | **8,192 / 32,768** | **Undisclosed (est. ~1.8T MoE)** | **SFT + RLHF + RBRMs (6 mo)** | **86.4%** |
| **[Llama 3 405B](/ai/llms-and-agents/llama-3/)** | Jul 2024 | Text (+ early multimodal) | 128,000 | Full (405B dense, open weights) | SFT + DPO + RS | 87.3% |

## Architecture & Training Pipeline

In Section 2 of the [Technical Report](https://arxiv.org/abs/2303.08774), OpenAI explicitly declined to disclose GPT-4's parameter count, layer depth, hidden width, hardware count, or dataset composition. What *is* disclosed is that GPT-4 is a **Transformer-style autoregressive model** pre-trained to predict the next token in a document (supporting interleaved text and image inputs, tokenized for text via the 100K-vocabulary `cl100k_base` BPE tokenizer in [`tiktoken`](https://github.com/openai/tiktoken)), deployed in **8,192-token** and **32,768-token** context variants, and aligned via **RLHF** augmented with **Rule-Based Reward Models (RBRMs)**.

> **Note — Disclosed Facts vs. Industry Estimates:** The interactive diagram below models the **disclosed** multimodal Transformer and post-training alignment pipeline from `arXiv:2303.08774`. Where industry estimates (such as [SemiAnalysis's](https://semianalysis.com/2023/07/10/gpt-4-architecture-infrastructure/) widely cited ~1.8T Mixture-of-Experts hypothesis) are noted in inspector cards, they are explicitly labeled as unconfirmed external estimates.

Switch between **Multimodal Pre-Training & Inference** and **Post-Training Alignment (RLHF + RBRMs)** below, or click any block to inspect its role and specifications:

```model-diagram
{
  "title": "GPT-4 Disclosed Multimodal & Alignment Pipeline (arXiv:2303.08774)",
  "cols": 6,
  "rows": 2,
  "padTop": 42,
  "padBottom": 26,
  "rowStep": 108,
  "boxHeight": 56,
  "crossEdgeLabel": "Alignment / Reward Feedback",
  "defaultVariant": 0,
  "defaultNode": 3,
  "variants": [
    {
      "id": "multimodal",
      "label": "Multimodal Pre-Training & Inference",
      "summary": "Image + Text Input → Unified Multimodal Sequence → Causal Transformer Decoder (8K / 32K ctx) → Next-Token Output",
      "groupLabels": {
        "inputs": "Multimodal Input Front-End",
        "core": "Causal Transformer Decoder Backbone (Depth & Width Undisclosed)"
      },
      "overrides": {
        "in_a": {
          "name": "Text Input",
          "sublabel": "cl100k_base BPE (~100K)",
          "role": "Byte-level BPE text tokenizer (tiktoken cl100k_base) encoding prompts, code, and system instructions"
        },
        "in_b": {
          "name": "Vision Encoder",
          "sublabel": "Image Patch Embeddings",
          "role": "Encodes arbitrary-resolution documents, charts, photos, and diagrams into visual tokens interleaved with text"
        },
        "fuse": {
          "name": "Unified Sequence",
          "sublabel": "8,192 / 32,768 Context",
          "role": "Interleaves text and visual embeddings into a single autoregressive sequence window"
        },
        "attn": {
          "name": "Causal Self-Attention",
          "sublabel": "Masked Multi-Head Attn",
          "role": "Attends across all preceding text and visual tokens; exact head count and KV sharing undisclosed"
        },
        "ffn": {
          "name": "Feed-Forward / Experts",
          "sublabel": "Undisclosed (est. MoE)",
          "role": "Per-token nonlinear transformation; architecture undisclosed in paper (industry est. ~1.8T sparse MoE)"
        },
        "out": {
          "name": "LM Head & Decoding",
          "sublabel": "Next-Token Distribution",
          "role": "Projects final hidden states over ~100K vocabulary to sample autoregressive text outputs"
        }
      }
    },
    {
      "id": "alignment",
      "label": "Post-Training Alignment (RLHF + RBRMs)",
      "summary": "6-Month Iterative Post-Training: Base GPT-4 + Human Preference RM + Zero-Shot GPT-4 RBRMs → PPO Policy Update",
      "groupLabels": {
        "inputs": "Reward & Policy Signals",
        "core": "Iterative RLHF + Safety Optimization Loop"
      },
      "overrides": {
        "in_a": {
          "name": "Prompts & Rollouts",
          "sublabel": "Policy Sampling (Base/SFT)",
          "role": "Samples candidate completions from GPT-4 on real-world, adversarial, and red-team prompts"
        },
        "in_b": {
          "name": "Safety Rubrics",
          "sublabel": "Human-Written Policies",
          "role": "Explicit multiple-choice style classification rules distinguishing harmful requests from benign sensitive queries"
        },
        "fuse": {
          "name": "RBRM Classifiers",
          "sublabel": "Zero-Shot GPT-4 Judges",
          "role": "Rule-Based Reward Models score completions against safety rubrics without requiring new human labels per rule"
        },
        "attn": {
          "name": "Human Preference RM",
          "sublabel": "Helpfulness & Factuality",
          "role": "Reward model trained on human comparison rankings to encourage helpful, truthful, steerable responses"
        },
        "ffn": {
          "name": "PPO Policy Update",
          "sublabel": "KL-Regularized RLHF",
          "role": "Optimizes GPT-4 policy against combined human RM and RBRM reward signals while bounding drift from base LM"
        },
        "out": {
          "name": "Aligned GPT-4",
          "sublabel": "-82% Disallowed · +40% Fact",
          "role": "Deployed chat/API model with stronger safety boundaries, steerability, and higher internal factuality"
        }
      }
    }
  ],
  "groups": [
    {
      "id": "inputs",
      "label": "Multimodal Input Front-End",
      "colStart": 0,
      "colEnd": 1,
      "rowStart": 0,
      "rowEnd": 1
    },
    {
      "id": "core",
      "label": "Causal Transformer Decoder Backbone (Depth & Width Undisclosed)",
      "colStart": 2,
      "colEnd": 4,
      "rowStart": 0,
      "rowEnd": 1
    }
  ],
  "nodes": [
    {
      "id": "in_a",
      "name": "Text Input",
      "sublabel": "cl100k_base BPE (~100K)",
      "role": "Byte-level BPE text tokenizer (tiktoken cl100k_base) encoding prompts, code, and system instructions",
      "kind": "input",
      "col": 0,
      "row": 0,
      "metrics": [
        ["Tokenizer", "cl100k_base BPE (~100K vocab)"],
        ["Role", "Encodes multilingual text, code, and system messages"],
        ["Disclosure", "Tokenizer public via openai/tiktoken"]
      ]
    },
    {
      "id": "in_b",
      "name": "Vision Encoder",
      "sublabel": "Image Patch Embeddings",
      "role": "Encodes arbitrary-resolution documents, charts, photos, and diagrams into visual tokens interleaved with text",
      "kind": "embed",
      "col": 0,
      "row": 1,
      "metrics": [
        ["Input", "Interleaved images & screenshots"],
        ["Tasks", "DocVQA, ChartQA, InfoVQA, AI2D, TextVQA"],
        ["Availability", "Research preview at Mar 2023 launch"]
      ]
    },
    {
      "id": "fuse",
      "name": "Unified Sequence",
      "sublabel": "8,192 / 32,768 Context",
      "role": "Interleaves text and visual embeddings into a single autoregressive sequence window",
      "kind": "norm",
      "col": 1,
      "row": 0.5,
      "metrics": [
        ["Context Tiers", "8,192 tokens (base) · 32,768 tokens (extended)"],
        ["Modality", "Joint image + text prompt stream"],
        ["Cutoff", "Pre-training data up to September 2021"]
      ]
    },
    {
      "id": "attn",
      "name": "Causal Self-Attention",
      "sublabel": "Masked Multi-Head Attn",
      "role": "Attends across all preceding text and visual tokens; exact head count and KV sharing undisclosed",
      "kind": "attn",
      "col": 2.35,
      "row": 0.5,
      "metrics": [
        ["Masking", "Autoregressive causal mask"],
        ["Compute Stack", "Rebuilt PyTorch/Azure stack for predictable scaling"],
        ["Parameters", "Undisclosed in arXiv:2303.08774"]
      ]
    },
    {
      "id": "ffn",
      "name": "Feed-Forward / Experts",
      "sublabel": "Undisclosed (est. MoE)",
      "role": "Per-token nonlinear transformation; architecture undisclosed in paper (industry est. ~1.8T sparse MoE)",
      "kind": "ffn",
      "col": 3.65,
      "row": 0.5,
      "metrics": [
        ["Paper Status", "Architecture & size withheld by OpenAI"],
        ["Industry Est.", "~1.8T total params (16-expert MoE, SemiAnalysis)"],
        ["Compute Est.", "~2.15 × 10^25 FLOPs (Epoch AI)"]
      ]
    },
    {
      "id": "out",
      "name": "LM Head & Decoding",
      "sublabel": "Next-Token Distribution",
      "role": "Projects final hidden states over ~100K vocabulary to sample autoregressive text outputs",
      "kind": "output",
      "col": 5,
      "row": 0.5,
      "metrics": [
        ["Output", "Autoregressive text tokens"],
        ["MMLU (5-shot)", "86.4% (vs. 70.0% GPT-3.5)"],
        ["Bar Exam", "~90th percentile (298 / 400)"]
      ]
    }
  ],
  "edges": [
    { "from": "in_a", "to": "fuse", "type": "solid" },
    { "from": "in_b", "to": "fuse", "type": "solid" },
    { "from": "fuse", "to": "attn", "type": "solid" },
    { "from": "attn", "to": "ffn", "type": "solid" },
    { "from": "attn", "to": "ffn", "type": "skip", "curve": -34, "label": "Residual" },
    { "from": "ffn", "to": "out", "type": "solid" },
    { "from": "out", "to": "in_a", "type": "feedback", "curve": -54, "label": "Autoregressive / RLHF Loop" }
  ]
}
```

## Predictable Scaling Laws

A central engineering achievement of the GPT-4 project was rebuilding OpenAI's deep learning infrastructure so that training runs behaved predictably across four orders of magnitude of compute—building directly on the empirical foundations of [neural scaling laws](/ai/foundations/scaling-laws-and-statistical-mechanics/). Because launching a frontier training run at GPT-4's scale is far too expensive for trial-and-error hyperparameter tuning, OpenAI validated its stack by forecasting GPT-4's final performance in advance from much smaller models.

### 1. Predicting Pre-Training Loss Across \( 10{,}000\times \) Compute

OpenAI fitted a shifted power law with an irreducible loss floor \( c \) to the final cross-entropy loss \( L(C) \) on an internal codebase dataset as a function of training compute \( C \):

$$
L(C) = a C^b + c
$$

Using models trained with up to **\( 10{,}000\times \) less compute** than GPT-4 (and excluding GPT-4 itself from the fit), the extrapolated curve accurately predicted GPT-4's final validation loss before the run completed.

### 2. Predicting Downstream Coding Pass Rates

Loss alone is an abstract metric, so OpenAI also tested whether a *capability* metric—mean log pass rate on a subset of the **HumanEval** Python coding benchmark—could be predicted ahead of time. Grouping HumanEval problems into difficulty buckets and fitting a power law to models trained with at most **\( 1/1{,}000\text{th} \)** of GPT-4's compute:

$$
\mathbb{E}_{P}[\log \text{pass\_rate}(C)] \approx \alpha C^{-\beta} + \gamma
$$

produced an accurate forecast of GPT-4's pass rate on the benchmark before the full run finished.

### 3. Limits of Predictability: Inverse Scaling Reversals

The report also emphasized an important caveat: not every capability scales smoothly. On **Hindsight Neglect**—a task from the [Inverse Scaling Prize (`arXiv:2306.09479`)](https://arxiv.org/abs/2306.09479) where models must evaluate a decision by its *expected value* rather than its lucky or unlucky outcome—smaller language models actually became **worse** as compute increased, exhibiting an inverse-scaling curve. GPT-4 abruptly **reversed** that trend and solved the task accurately, illustrating why safety teams cannot rely solely on loss extrapolation and must pair predictable scaling with proactive capability evaluations.

## Key Benchmark Results

OpenAI evaluated GPT-4 across three complementary suites: simulated professional and academic exams designed for humans, standard NLP/reasoning/coding benchmarks, and early multimodal vision benchmarks.

### 1. Simulated Professional & Academic Exams

All exams were run without exam-specific fine-tuning, using publicly available practice tests and grading rubrics (Table 1 of `arXiv:2303.08774`):

| Exam | GPT-3.5 | GPT-4 (no vision) | GPT-4 (with vision) |
| --- | --- | --- | --- |
| **Uniform Bar Exam (MBE + MEE + MPT)** | 213 / 400 (~10th %ile) | **298 / 400 (~90th %ile)** | **298 / 400 (~90th %ile)** |
| **LSAT** | 149 (~40th %ile) | **163 (~88th %ile)** | **163 (~88th %ile)** |
| **SAT Evidence-Based Reading & Writing** | 670 / 800 (~87th %ile) | **710 / 800 (~93rd %ile)** | **710 / 800 (~93rd %ile)** |
| **SAT Math** | 590 / 800 (~70th %ile) | **700 / 800 (~89th %ile)** | **700 / 800 (~89th %ile)** |
| **GRE Quantitative** | 147 (~25th %ile) | **163 (~80th %ile)** | **163 (~80th %ile)** |
| **GRE Verbal** | 154 (~63rd %ile) | **169 (~99th %ile)** | **169 (~99th %ile)** |
| **GRE Writing** | 4 / 6 (~54th %ile) | **4 / 6 (~54th %ile)** | **4 / 6 (~54th %ile)** |
| **USABO Semifinal Exam (2020)** | 43 / 150 (31st %ile) | **87 / 150 (99th %ile)** | **87 / 150 (99th %ile)** |

### 2. Academic NLP, Reasoning & Coding Benchmarks

On traditional machine learning benchmarks (Table 2 of `arXiv:2303.08774`), GPT-4 substantially outperformed both GPT-3.5 and prior specialized state-of-the-art systems (and also outperformed GPT-3.5's English MMLU score in **24 of 26 tested languages**, including low-resource languages such as Latvian, Welsh, and Swahili):

| Benchmark | Evaluation Setup | GPT-3.5 | GPT-4 |
| --- | --- | --- | --- |
| **MMLU** (57 subjects) | 5-shot | 70.0% | **86.4%** |
| **HellaSwag** (commonsense NLI) | 10-shot | 85.5% | **95.3%** |
| **AI2 Reasoning Challenge (ARC-Challenge)** | 25-shot | 85.2% | **96.3%** |
| **WinoGrande** (coreference reasoning) | 5-shot | 81.6% | **87.5%** |
| **HumanEval** (Python coding) | 0-shot (pass@1) | 48.1% | **67.0%** |
| **GSM-8K** (grade-school math) | 5-shot CoT | 57.1% | **92.0%** |
| **DROP** (reading comprehension, F1) | 3-shot | 64.1 | **80.9** |

### 3. Multimodal Vision Benchmarks (Early Research Preview)

Evaluated as a research preview in the report (Table 4 of `arXiv:2303.08774`), GPT-4 demonstrated strong visual reasoning across documents, charts, infographics, and science diagrams—often rivaling or beating task-specific fine-tuned vision models with zero- or few-shot prompting:

| Vision Benchmark | Task Focus | GPT-4 (Early Preview) |
| --- | --- | --- |
| **DocVQA** (test) | Scanned document text, tables & layouts | **88.4%** |
| **ChartQA** (test) | Quantitative plot & chart reasoning | **78.5%** |
| **AI2D** (test) | Grade-school science diagrams | **78.2%** |
| **TextVQA** (val) | Scene text reading & reasoning | **78.0%** |
| **InfoVQA** (test) | Complex visual infographics | **75.1%** |

## Alignment, Safety & Limitations

OpenAI delayed public deployment of GPT-4 by **more than six months** after pre-training completed to run adversarial testing, external red-teaming, and iterative alignment (detailed in the [GPT-4 System Card](https://cdn.openai.com/papers/gpt-4-system-card.pdf)).

### 1. Rule-Based Reward Models (RBRMs) & Safety Gains

Standard RLHF relies heavily on human preference labels, which are slow to update whenever safety policies change or subtle edge cases emerge. To complement human preference reward models during PPO optimization, OpenAI introduced **Rule-Based Reward Models (RBRMs)**: a set of zero-shot GPT-4 classifiers that take a prompt, a candidate model response, and a human-written rubric, and output a reward signal indicating whether the response followed policy.

Combined with standard RLHF, RBRMs helped GPT-4 achieve:

- **82% lower likelihood** of responding to requests for disallowed content compared to GPT-3.5.
- **29% higher adherence** to OpenAI's policies on sensitive requests (such as medical advice and self-harm) where models must respond helpfully without over-refusing.
- **~40% higher score** than GPT-3.5 on internal adversarial factuality evaluations (and roughly a **19-percentage-point** improvement over GPT-3.5 on TruthfulQA).

### 2. The RLHF Calibration Trade-Off

One of the paper's most widely cited scientific findings (Figure 8 of `arXiv:2303.08774`) is that **post-training RLHF significantly degrades probability calibration**. On a subset of MMLU, the pre-trained base GPT-4 model was remarkably well-calibrated (its predicted token probabilities closely matched its empirical accuracy, with an Expected Calibration Error of roughly `0.007`). After RLHF post-training, calibration worsened sharply (`ECE ≈ 0.072`), making the aligned model substantially **overconfident** in its top-choice probabilities—an important caution for any system using aligned-model logprobs as uncertainty estimates.

### 3. External Red-Teaming, ARC Evals & Remaining Limitations

- **External domain red-teaming:** OpenAI engaged over 50 external experts across cybersecurity, biorisk, international security, and disinformation, alongside the **Alignment Research Center ([ARC Evals](https://evals.alignment.org/blog/2023-03-18-update-on-recent-evals/))**, which tested early GPT-4 checkpoints for autonomous replication, resource acquisition, and power-seeking behaviors (including the well-known TaskRabbit CAPTCHA scenario, while concluding the model was ineffective at autonomous self-replication).
- **Persistent limitations:** Despite large gains, GPT-4 still **hallucinates facts** and makes reasoning errors, lacks knowledge of events after its **September 2021** pre-training cutoff, does not learn continuously from experience, and cannot verify its own outputs without external tools.
- **Open-source evaluation release:** Alongside the paper, OpenAI open-sourced [**OpenAI Evals (`openai/evals`)**](https://github.com/openai/evals) so external researchers and developers could build reproducible capability and safety benchmarks.

## Training Infrastructure, Compute & Estimated Cost

OpenAI confirmed that GPT-4 was trained on a **Microsoft Azure AI supercomputer** using a rebuilt PyTorch-based training stack engineered for fault tolerance and predictable scaling, but withheld exact GPU counts, wall-clock duration, and dollar spend. However, in an April 2023 [WIRED interview](https://www.wired.com/story/openai-ceo-sam-altman-the-age-of-giant-ai-models-is-already-over/), OpenAI CEO Sam Altman confirmed that training GPT-4 cost **"more than $100 million."**

Independent analyses—most notably the [Stanford HAI 2024 AI Index Report](https://hai.stanford.edu/ai-index/2024-ai-index-report), [Epoch AI's Notable AI Models database](https://epoch.ai/data/notable-ai-models), and [SemiAnalysis](https://semianalysis.com/2023/07/10/gpt-4-architecture-infrastructure/)—converge on the following widely cited estimates (which are tracked alongside landmark models on [Cost of Training Deep Learning Models](/ai/llms-and-agents/cost-of-training/)):

| Metric | Disclosed by OpenAI | Industry / Research Estimate | Source |
| --- | --- | --- | --- |
| **Training Compute** | Undisclosed | **\( \sim 2.15 \times 10^{25} \) FLOPs** (first model \( \ge 10^{25} \)) | [Epoch AI](https://epoch.ai/data/notable-ai-models) |
| **Parameters** | Undisclosed | **~1.8T total (16-expert MoE)** | [SemiAnalysis](https://semianalysis.com/2023/07/10/gpt-4-architecture-infrastructure/) |
| **Training Dataset** | Undisclosed (cutoff Sep 2021) | **~13T tokens** | [SemiAnalysis](https://semianalysis.com/2023/07/10/gpt-4-architecture-infrastructure/) |
| **Hardware & Duration** | Azure AI supercomputer | **~25,000 NVIDIA A100s for ~90–100 days** (~57M GPU-hrs) | [SemiAnalysis](https://semianalysis.com/2023/07/10/gpt-4-architecture-infrastructure/) |
| **Cloud-Equivalent Cost** | ">$100M" total program (Altman) | **~$78M** midpoint (**$63M–$100M+** range) | [Stanford HAI AI Index (2024)](https://hai.stanford.edu/ai-index/2024-ai-index-report); [WIRED](https://www.wired.com/story/openai-ceo-sam-altman-the-age-of-giant-ai-models-is-already-over/) |

## References & Provenance

| Type | Source | Link |
| --- | --- | --- |
| **Canonical Paper** | OpenAI, *GPT-4 Technical Report* (Mar 2023, `arXiv:2303.08774`) | [arXiv Abstract](https://arxiv.org/abs/2303.08774) · [arXiv PDF](https://arxiv.org/pdf/2303.08774) |
| **Official Announcement** | OpenAI, *GPT-4 Research* (Mar 14, 2023) | [openai.com/index/gpt-4-research](https://openai.com/index/gpt-4-research/) |
| **Safety System Card** | OpenAI, *GPT-4 System Card* (Mar 2023) | [GPT-4 System Card (PDF)](https://cdn.openai.com/papers/gpt-4-system-card.pdf) |
| **Evaluation Framework** | OpenAI, *Evals: Framework & Registry for Evaluating LLMs* | [github.com/openai/evals](https://github.com/openai/evals) |
| **Tokenizer** | OpenAI, *tiktoken (`cl100k_base` BPE)* | [github.com/openai/tiktoken](https://github.com/openai/tiktoken) |
| **Training Cost (Academic)** | Stanford HAI, *2024 AI Index Report* (~$78M compute estimate) | [hai.stanford.edu/ai-index/2024-ai-index-report](https://hai.stanford.edu/ai-index/2024-ai-index-report) |
| **Compute Tracking** | Epoch AI, *Notable AI Models Database* (\( 2.15 \times 10^{25} \) FLOPs) | [epoch.ai/data/notable-ai-models](https://epoch.ai/data/notable-ai-models) |
| **Industry Analysis** | Dylan Patel & Gerald Wong, *GPT-4 Architecture, Infrastructure, Training Dataset, Costs, Vision, MoE* (SemiAnalysis, Jul 2023) | [semianalysis.com](https://semianalysis.com/2023/07/10/gpt-4-architecture-infrastructure/) |
| **Public Cost Disclosure** | Will Knight, *OpenAI's CEO Says the Age of Giant AI Models Is Already Over* (WIRED, Apr 2023) | [wired.com](https://www.wired.com/story/openai-ceo-sam-altman-the-age-of-giant-ai-models-is-already-over/) |
| **External Red-Teaming** | Alignment Research Center (ARC Evals), *Update on Recent Evals* (Mar 2023) | [evals.alignment.org](https://evals.alignment.org/blog/2023-03-18-update-on-recent-evals/) |
| **Inverse Scaling Context** | McKenzie et al., *Inverse Scaling: When Bigger Isn't Better* (Jun 2023, `arXiv:2306.09479`) | [arXiv:2306.09479](https://arxiv.org/abs/2306.09479) |
| **Related Site Pages** | Internal curriculum cross-links | [Attention Is All You Need](/ai/deep-learning/attention-is-all-you-need/) · [GPT-1](/ai/llms-and-agents/gpt-1/) · [GPT-3](/ai/llms-and-agents/gpt-3/) · [StarCoder](/ai/llms-and-agents/starcoder/) · [Code Llama](/ai/llms-and-agents/code-llama/) · [Llama 3](/ai/llms-and-agents/llama-3/) · [Cost of Training](/ai/llms-and-agents/cost-of-training/) · [Deep Learning Timeline](/ai/deep-learning/timeline/) · [Scaling Laws & Statistical Mechanics](/ai/foundations/scaling-laws-and-statistical-mechanics/) |
