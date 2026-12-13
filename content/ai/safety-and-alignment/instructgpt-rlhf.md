---
title: "InstructGPT: Aligning Language Models with RLHF (Ouyang et al., 2022)"
linkTitle: "(2022) InstructGPT & RLHF"
weight: 2022
date: 2026-12-12
description: "Deep dive into Ouyang et al. (2022), which introduced InstructGPT and the 3-stage SFT + Reward Model + PPO-ptx RLHF pipeline—establishing the modern post-training alignment stack for LLMs."
domains:
  - "AI"
  - "Software Security"
tags:
  - "alignment"
  - "rlhf"
  - "llm"
  - "ai-safety"
timeline:
  id: "instructgpt-rlhf-2022"
  timelines:
    - "safety-and-alignment"
  date: "2022-03"
  display_date: "Mar 2022"
  era: "Alignment, Interpretability & Adversarial Threat Modeling"
  milestone: "InstructGPT & RLHF Alignment"
  builds_on:
    - "deep-rl-human-preferences-2017"
---

In March 2022, Long Ouyang, Jeff Wu, Xu Jiang, Diogo Almeida, Carroll L. Wainwright, Pamela Mishkin, Chong Zhang, Sandhini Agarwal, Katarina Slama, Alex Ray, John Schulman, Jacob Hilton, Fraser Kelton, Luke Miller, Maddie Simens, Amanda Askell, Peter Welinder, Paul Christiano, Jan Leike, and Ryan Lowe published [*Training language models to follow instructions with human feedback*](https://arxiv.org/abs/2203.02155) ([arXiv PDF](https://arxiv.org/pdf/2203.02155), [local PDF](/pdfs/ouyang_2022_instructgpt.pdf)), introducing **InstructGPT**.

Scaling the preference-learning paradigm of [Deep RL from Human Preferences](/ai/safety-and-alignment/deep-rl-from-human-preferences/) (2017) to GPT-3, InstructGPT demonstrated that a **1.3B-parameter RLHF-aligned model** was preferred by human evaluators over a **175B-parameter base GPT-3 model**—establishing the three-stage **SFT → Reward Model → PPO** recipe behind modern conversational LLMs.

## Original Paper (PDF)

Use the arrows, click the left/right edges of a page, or focus the viewer and press `←` / `→` to read the [local copy of InstructGPT](/pdfs/ouyang_2022_instructgpt.pdf) ([arXiv PDF](https://arxiv.org/pdf/2203.02155)):

{{< pdf-slides src="/pdfs/ouyang_2022_instructgpt.pdf" title="Training language models to follow instructions with human feedback (Ouyang et al., 2022)" aspect="17/22" >}}

## Simplified in Plain English

Pretraining a large language model optimizes a single objective: **predict the next token on internet text**. That objective is fundamentally misaligned with what users actually want—a model that is **helpful, honest, and harmless (HHH)**. A base model asked *"Explain gravity to a 6-year-old"* might just continue with a list of similar homework questions instead of answering.

InstructGPT fixes this mismatch in three stages:

1. **Show it good examples (SFT):** Fine-tune the base model on high-quality prompt–response demonstrations written by human labelers.
2. **Teach a critic what humans prefer (Reward Model):** Have the model generate several candidate answers per prompt, let humans rank them from best to worst, and train a separate 6B reward model to score responses the way humans do.
3. **Practice against the critic without drifting too far (PPO-ptx):** Optimize the policy with Proximal Policy Optimization to earn higher reward-model scores while penalizing drift from the SFT model and mixing in pretraining gradients so general capabilities do not regress.

## The 3-Stage RLHF Pipeline

```mermaid
flowchart LR
    BASE["Pretrained GPT-3 Base Model"] --> SFT["Stage 1: Supervised Fine-Tuning (SFT) on ~13k Human Demonstrations"]
    SFT --> COMP["Sample K=4..9 Completions per Prompt (~33k Prompts)"]
    COMP --> RANK["Human Labelers Rank Completions (y_w > y_l)"]
    RANK --> RM["Stage 2: Train 6B Reward Model r_theta(x, y)"]
    SFT --> PPO["Stage 3: PPO-ptx RL Optimization"]
    RM -->|"Scalar Reward Signal"| PPO
    SFT -->|"Per-Token KL Penalty"| PPO
    PTX["Pretraining Data Mix (gamma > 0)"] --> PPO
    PPO --> OUT["InstructGPT Policy pi_phi^RL"]
```

### Stage 2: Pairwise Ranking Loss (Reward Model)

For a prompt \(x\) with \(K\) ranked completions (yielding \(\binom{K}{2}\) preference pairs where \(y_w\) is preferred over \(y_l\)), the reward model \(r_\theta(x, y)\) minimizes the Bradley–Terry pairwise ranking loss:

$$
\mathcal{L}(\theta) = -\frac{1}{\binom{K}{2}} \, \mathbb{E}_{(x, y_w, y_l) \sim \mathcal{D}} \left[ \log \sigma\!\left(r_\theta(x, y_w) - r_\theta(x, y_l)\right) \right]
$$

### Stage 3: PPO-ptx Objective

The RL policy \(\pi_\phi^{\text{RL}}\) maximizes expected reward while staying close to the SFT reference policy \(\pi^{\text{SFT}}\) via a per-token KL penalty (\(\beta\)) and mixing in pretraining log-likelihood (\(\gamma\)) to mitigate the **alignment tax**:

$$
\operatorname{objective}(\phi) = \mathbb{E}_{(x, y) \sim D_{\pi_\phi^{\text{RL}}}} \left[ r_\theta(x, y) - \beta \log \frac{\pi_\phi^{\text{RL}}(y \mid x)}{\pi^{\text{SFT}}(y \mid x)} \right] + \gamma \, \mathbb{E}_{x \sim D_{\text{pretrain}}} \left[ \log \pi_\phi^{\text{RL}}(x) \right]
$$

## Key Results

| Metric / Evaluation | Base GPT-3 (175B) | InstructGPT (175B PPO-ptx) | Key Takeaway |
| --- | --- | --- | --- |
| **Human Preference Win Rate** | Baseline | Preferred ~85% of the time over 175B GPT-3 | Even **1.3B InstructGPT** beat **175B base GPT-3** in human preference |
| **Hallucinations (Closed-Domain)** | ~41% hallucination rate | ~21% hallucination rate | Cut fabrication roughly in half on summarization/closed-domain QA |
| **TruthfulQA** | Lower truthfulness | ~2× more truthful & informative | Generalizes beyond explicit prompt instructions |
| **Toxicity (RealToxicityPrompts)** | Baseline | ~25% fewer toxic outputs when prompted to be respectful | Modest toxicity reduction, but no improvement on bias benchmarks |
| **Alignment Tax (NLP Benchmarks)** | Baseline | Near-zero regression with PPO-ptx (\(\gamma > 0\)) | Pure PPO regressed on SQuAD/HellaSwag/WMT; pretraining mix recovered it |

## Known Limitations & Downstream Research

Ouyang et al. candidly documented limitations that directly drove the next wave of alignment and security research:

- **Human labeling bottleneck:** Recruiting, training, and auditing human preference labelers is expensive and embeds the values of a small labeler pool—motivating [Constitutional AI & RLAIF](/ai/safety-and-alignment/constitutional-ai-rlaif/).
- **Shallow safety boundaries:** RLHF shapes surface output distributions, leaving models vulnerable to optimized adversarial suffixes ([Universal Jailbreaks (GCG)](/ai/safety-and-alignment/universal-jailbreaks-gcg/)) and unable to erase deep trigger-conditioned backdoors ([Sleeper Agents](/ai/safety-and-alignment/sleeper-agents/)).
- **Simple mistakes remain:** InstructGPT still accepts false premises in user prompts, hedges unnecessarily, and can follow harmful instructions when explicitly asked.

## Practical Takeaways

- **Alignment beats raw scale for usability:** A small aligned model routinely outperforms a 100× larger unaligned base model on real user instructions.
- **KL regularization + pretraining replay prevent collapse:** Optimizing against a learned reward model without KL constraints quickly triggers reward hacking and capability regression.
- **RLHF is necessary but not sufficient for security:** Treat RLHF as a baseline behavioral alignment layer, not a hard security boundary against adversarial inputs or backdoors.

## References & Provenance

| Type | Source | Link |
| --- | --- | --- |
| Primary Paper | Ouyang et al. — *Training language models to follow instructions with human feedback* (`arXiv:2203.02155`, Mar 2022) | [arXiv Abstract](https://arxiv.org/abs/2203.02155) / [arXiv PDF](https://arxiv.org/pdf/2203.02155) |
| Local PDF Copy | Repository-hosted PDF embedded via `pdf-slides` viewer | [Local PDF](/pdfs/ouyang_2022_instructgpt.pdf) |
| Algorithmic Foundation | Pairwise preference reward modeling in RL | [Deep RL from Human Preferences](/ai/safety-and-alignment/deep-rl-from-human-preferences/) |
| Scaling & Stress-Testing | RLAIF, automated jailbreaks, and persistent backdoors | [Constitutional AI](/ai/safety-and-alignment/constitutional-ai-rlaif/) / [Universal Jailbreaks (GCG)](/ai/safety-and-alignment/universal-jailbreaks-gcg/) / [Sleeper Agents](/ai/safety-and-alignment/sleeper-agents/) |
