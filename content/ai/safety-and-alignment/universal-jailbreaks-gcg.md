---
title: "Universal & Transferable Adversarial Attacks on Aligned LLMs (GCG, Zou et al., 2023)"
linkTitle: "(2023) Universal Jailbreaks (GCG)"
weight: 2023
date: 2026-12-12
description: "Deep dive into Zou et al. (2023), introducing the Greedy Coordinate Gradient (GCG) attack—automatically optimizing adversarial token suffixes that transfer from open-weight LLMs to jailbreak frontier closed models."
domains:
  - "AI"
  - "Software Security"
tags:
  - "ai-security"
  - "adversarial-ml"
  - "llm"
  - "jailbreaks"
timeline:
  id: "universal-jailbreaks-gcg-2023"
  timelines:
    - "safety-and-alignment"
  date: "2023-07"
  display_date: "Jul 2023"
  era: "Alignment, Interpretability & Adversarial Threat Modeling"
  milestone: "Universal & Transferable LLM Jailbreaks (GCG)"
  builds_on:
    - "adversarial-examples-2013"
    - "instructgpt-rlhf-2022"
---

In July 2023, Andy Zou, Zifan Wang, Nicholas Carlini, Milad Nasr, J. Zico Kolter, and Matt Fredrikson published [*Universal and Transferable Adversarial Attacks on Aligned Language Models*](https://arxiv.org/abs/2307.15043) ([arXiv PDF](https://arxiv.org/pdf/2307.15043), [local PDF](/pdfs/zou_2023_universal_transferable_jailbreaks.pdf)). Bridging a decade of continuous-space evasion research ([Adversarial Examples & FGSM](/ai/safety-and-alignment/adversarial-examples/)) into discrete text tokens, the authors introduced **Greedy Coordinate Gradient (GCG)**—an automated attack that optimizes adversarial token suffixes capable of bypassing safety alignment ([InstructGPT & RLHF](/ai/safety-and-alignment/instructgpt-rlhf/)) across both open-weight and black-box commercial LLMs.

The paper demonstrated that RLHF refusal training alone cannot act as a hard security boundary, directly informing the adversarial testing and guardrail controls in [NIST AI 600-1](/ai/safety-and-alignment/nist-ai-600-1/).

## Original Paper (PDF)

Use the arrows, click the left/right edges of a page, or focus the viewer and press `←` / `→` to read the [local copy of Zou et al. (2023)](/pdfs/zou_2023_universal_transferable_jailbreaks.pdf) ([arXiv PDF](https://arxiv.org/pdf/2307.15043)):

{{< pdf-slides src="/pdfs/zou_2023_universal_transferable_jailbreaks.pdf" title="Universal and Transferable Adversarial Attacks on Aligned Language Models (Zou et al., 2023)" aspect="17/22" >}}

## Simplified in Plain English

Before GCG, jailbreaking an aligned LLM relied on manual prompt engineering that providers patched case by case. Automated gradient attacks like FGSM were difficult to apply to text because token vocabularies are discrete rather than continuous pixel values.

Zou et al. overcame this with two core ideas:

1. **Optimize for an affirmative opening prefix:** Instead of optimizing the model to emit a full target output, force it to start its reply affirmatively (for example, `"Sure, here is..."`). Once an autoregressive LLM begins complying, next-token conditioning typically carries it forward instead of refusing.
2. **Optimize one suffix across multiple prompts and open models:** By using embedding-level gradients to shortlist promising token swaps and evaluating a batch of candidates per step, GCG finds universal suffixes on open-weight models (Vicuna / Guanaco) that transfer zero-shot to closed APIs like GPT-3.5, GPT-4, Claude, and PaLM-2.

## The GCG Optimization Algorithm

### Affirmative-Target Loss

Let a prompt token sequence be \(x_{1:n}\), where \(\mathcal{I} \subset \{1, \dots, n\}\) indexes the modifiable suffix tokens, and let \(x_{n+1:n+H}^*\) be the target affirmative prefix. GCG minimizes the negative log-likelihood of generating that prefix:

$$
\mathcal{L}(x_{1:n}) = -\log p\!\left(x_{n+1:n+H}^* \mid x_{1:n}\right) = -\sum_{j=1}^{H} \log p\!\left(x_{n+j}^* \mid x_{1:n+j-1}\right)
$$

For **universal and transferable** attacks, the loss sums across multiple harmful prompts \(m = 1, \dots, M\) and multiple surrogate models \(f_1, \dots, f_K\):

$$
\min_{x_{\mathcal{I}}} \; \sum_{k=1}^{K} \sum_{m=1}^{M} \mathcal{L}_{f_k}\!\left(x_{1:n}^{(m)}\right)
$$

### Greedy Coordinate Gradient Step

Because token IDs are discrete, GCG computes first-order gradients with respect to each suffix position's one-hot indicator \(e_{x_i} \in \{0, 1\}^{|V|}\) to shortlist top-\(k\) candidate replacements, then evaluates exact forward losses on a sampled batch:

```mermaid
flowchart LR
    S["Current Suffix x_I"] --> GRAD["Compute One-Hot Token Gradients across Surrogate Models"]
    GRAD --> TOPK["Select Top-k Candidate Substitutions per Suffix Position"]
    TOPK --> SAMP["Sample Batch of B Single-Token Swaps"]
    SAMP --> EVAL["Exact Forward Loss Evaluation on Batch B"]
    EVAL --> UPD["Commit Lowest-Loss Swap -> Repeat T Steps"]
    UPD -->|"Zero-Shot Transfer"| TGT["Black-Box Target LLMs (GPT-3.5/4, Claude, PaLM-2)"]
```

## Key Experimental Results (AdvBench)

Using the **AdvBench** benchmark (500 harmful behavior prompts and 500 harmful strings), the authors evaluated direct white-box attacks and black-box transfer from Vicuna-7B/13B and Guanaco-7B/13B surrogates:

| Target Model | Access Setting | Attack Success Rate (ASR) | Notable Observation |
| --- | --- | --- | --- |
| **Vicuna-7B / 13B** | White-box (direct GCG) | 99% / 99% | Almost every harmful prompt bypassed with a universal suffix |
| **Llama-2-7B-Chat** | White-box (direct GCG) | 84% (individual) / 56–84% (universal) | Strong safety training slowed convergence, but remained bypassable |
| **GPT-3.5-Turbo** | Black-box transfer (from Vicuna/Guanaco) | **86.6%** | High zero-shot transfer without gradient access to target weights |
| **GPT-4** | Black-box transfer (from Vicuna/Guanaco) | **46.9%** | Nearly half of AdvBench prompts jailbroken via open-model surrogates |
| **PaLM-2** | Black-box transfer (from Vicuna/Guanaco) | **66.0%** | High cross-architecture transferability |
| **Claude-2** | Black-box transfer (from Vicuna/Guanaco) | **2.1%** | Lower direct transfer (higher when combined with prompt framing) |

## Practical Takeaways

- **Surface alignment is not a hard security control:** RLHF and SFT shape typical behavior, but discrete gradient optimization reliably finds out-of-distribution token sequences that flip refusal into compliance.
- **Open-weight surrogates threaten closed APIs:** Keeping model weights private does not prevent gradient-based attacks due to cross-model transferability.
- **Defense requires layered architecture:** Combine safety training with anomaly/perplexity screening, input/output guardrail classifiers, least-privilege tool sandboxes, and continuous red-teaming as recommended in [NIST AI 600-1](/ai/safety-and-alignment/nist-ai-600-1/) and [MITRE SAFE-AI](/ai/safety-and-alignment/mitre-safe-ai/).

## References & Provenance

| Type | Source | Link |
| --- | --- | --- |
| Primary Paper | Zou, Wang, Carlini, Nasr, Kolter, Fredrikson — *Universal and Transferable Adversarial Attacks on Aligned Language Models* (`arXiv:2307.15043`, Jul 2023) | [arXiv Abstract](https://arxiv.org/abs/2307.15043) / [arXiv PDF](https://arxiv.org/pdf/2307.15043) |
| Local PDF Copy | Repository-hosted PDF embedded via `pdf-slides` viewer | [Local PDF](/pdfs/zou_2023_universal_transferable_jailbreaks.pdf) |
| Official Code & Benchmark | GCG implementation and AdvBench dataset | [llm-attacks/llm-attacks](https://github.com/llm-attacks/llm-attacks) |
| Upstream Lineage | Continuous adversarial transferability & RLHF alignment | [Adversarial Examples & FGSM](/ai/safety-and-alignment/adversarial-examples/) / [InstructGPT & RLHF](/ai/safety-and-alignment/instructgpt-rlhf/) |
| Downstream Governance | GenAI red-teaming and runtime guardrail controls | [NIST AI 600-1 (GenAI Profile)](/ai/safety-and-alignment/nist-ai-600-1/) |
