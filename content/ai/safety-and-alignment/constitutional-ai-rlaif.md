---
title: "Constitutional AI: Harmlessness from AI Feedback (Bai et al., 2022)"
linkTitle: "(2022) Constitutional AI & RLAIF"
weight: 2022
date: 2026-12-12
description: "Deep dive into Bai et al. (2022), introducing Constitutional AI (CAI) and RLAIF—replacing human harmlessness labels with principle-guided self-critique, revision, and AI preference modeling."
domains:
  - "AI"
  - "Software Security"
tags:
  - "alignment"
  - "ai-safety"
  - "llm"
  - "rlaif"
timeline:
  id: "constitutional-ai-2022"
  timelines:
    - "safety-and-alignment"
  date: "2022-12"
  display_date: "Dec 2022"
  era: "Alignment, Interpretability & Adversarial Threat Modeling"
  milestone: "Constitutional AI & RLAIF"
  builds_on:
    - "instructgpt-rlhf-2022"
    - "concrete-problems-ai-safety-2016"
---

In December 2022, Yuntao Bai, Jared Kaplan, and researchers at Anthropic published [*Constitutional AI: Harmlessness from AI Feedback*](https://arxiv.org/abs/2212.08073) ([arXiv PDF](https://arxiv.org/pdf/2212.08073), [local PDF](/pdfs/bai_2022_constitutional_ai.pdf)).

Building on [InstructGPT & RLHF](/ai/safety-and-alignment/instructgpt-rlhf/) and the **scalable oversight** agenda of [Concrete Problems in AI Safety](/ai/safety-and-alignment/concrete-problems-in-ai-safety/), **Constitutional AI (CAI)** replaces tens of thousands of human harmlessness labels with a short, explicit set of natural-language principles—a **constitution**—used by the model itself to critique, revise, and rank responses via **Reinforcement Learning from AI Feedback (RLAIF)**.

## Original Paper (PDF)

Use the arrows, click the left/right edges of a page, or focus the viewer and press `←` / `→` to read the [local copy of Constitutional AI](/pdfs/bai_2022_constitutional_ai.pdf) ([arXiv PDF](https://arxiv.org/pdf/2212.08073)):

{{< pdf-slides src="/pdfs/bai_2022_constitutional_ai.pdf" title="Constitutional AI: Harmlessness from AI Feedback (Bai et al., 2022)" aspect="17/22" >}}

## Simplified in Plain English

Standard RLHF has two major drawbacks when scaling harmlessness training:

1. **Human bottleneck and exposure:** Scaling human labeling of toxic, violent, or dangerous outputs is slow, expensive, and exposes human raters to disturbing content.
2. **Opaque and evasive refusals:** Models trained on human harmlessness labels often learn a blunt shortcut—refusing sensitive questions with canned deflections rather than explaining their reasoning.

**Constitutional AI** makes the rules explicit and lets the AI supervise itself:

- Humans write a small set of ~16 natural-language principles (the constitution).
- In **Stage 1 (Supervised Learning)**, a helpful-only model answers red-team prompts, critiques its own answers against randomly sampled principles, rewrites them to be safe, and fine-tunes on the revised answers.
- In **Stage 2 (RLAIF)**, the fine-tuned model generates pairs of candidate answers, an AI evaluator uses the constitution (with Chain-of-Thought reasoning) to pick the better response, and those AI preference labels train the preference model used for RL.

## The Two-Stage Constitutional AI Pipeline

```mermaid
flowchart LR
    P["Red-Team Harmful Prompts"] --> H["Helpful-Only RLHF Model"]
    H --> R0["Initial Harmful Response"]
    C["Written Constitution (Natural-Language Principles)"] --> CRIT["Self-Critique Against Sampled Principle"]
    R0 --> CRIT
    CRIT --> REV["Self-Revision (Repeated N Turns)"]
    REV --> SL["Stage 1: SL-CAI (Fine-Tune Model on Revised Responses)"]
    SL --> PAIR["Generate Response Pairs (y_A, y_B)"]
    C --> AI["AI Evaluator (CoT + Principle Prompt)"]
    PAIR --> AI
    AI --> PM["Preference Model (Human Helpfulness + AI Harmlessness Labels)"]
    PM --> RL["Stage 2: RL-CAI / RLAIF (PPO Policy Optimization)"]
```

### Preference Labeling via Log-Probability Calibration (RLAIF)

Rather than taking hard binary votes from the AI evaluator, Bai et al. extract **soft preference probabilities** directly from the evaluator LLM's next-token log-probabilities for options `(A)` and `(B)` given prompt \(x\), candidate pair \((y_A, y_B)\), and constitutional principle \(c\):

$$
p_{\text{AI}}\!\left(y_A \succ y_B \mid x, c\right) = \frac{\exp\!\left(\log P_{\text{eval}}(\text{"A"} \mid x, y_A, y_B, c)\right)}{\exp\!\left(\log P_{\text{eval}}(\text{"A"} \mid x, y_A, y_B, c)\right) + \exp\!\left(\log P_{\text{eval}}(\text{"B"} \mid x, y_A, y_B, c)\right)}
$$

Combining these calibrated soft targets for harmlessness with human preference labels for helpfulness yields a smooth preference model \(r_\theta(x, y)\) for Stage 2 RL. Adding **Chain-of-Thought (CoT)** reasoning before the `(A)`/`(B)` choice improves evaluator accuracy, with probabilities clamped (for example to \([0.2, 0.8]\) or \([0.4, 0.6]\)) to counter CoT overconfidence.

## Key Results & Trade-Offs

| Training Method | Harmlessness Labels | Helpfulness vs. Harmlessness Pareto Frontier | Refusal Style |
| --- | --- | --- | --- |
| **Helpful-Only RLHF** | None | High helpfulness, very low harmlessness | Complies with harmful requests |
| **Standard HH-RLHF** | 100% Human-labeled | Strong harmlessness, noticeable drop in helpfulness | Frequently evasive / terse refusals |
| **SL-CAI (Stage 1)** | 0 Human harmlessness labels | Competitive with HH-RLHF on harmlessness | Transparent, non-evasive explanations |
| **RL-CAI / RLAIF (Stage 2)** | 0 Human harmlessness labels (AI-only) | **Pareto-dominates HH-RLHF** across both helpfulness and harmlessness | Explains objections clearly without over-refusing benign prompts |

## Practical Takeaways

- **Explicit principles make alignment auditable:** Moving safety criteria out of implicit rater guidelines and into a versioned written constitution makes it far easier to inspect, debate, and update model behavior.
- **Self-critique + revision is a strong data flywheel:** Even without Stage 2 RL, iterative critique-and-revision (`SL-CAI`) dramatically shifts model behavior on adversarial prompts.
- **RLAIF scales oversight, not infallibility:** Because RLAIF relies on an AI evaluator's judgment and standard RL fine-tuning, it still shares surface-alignment vulnerabilities with RLHF—such as [Universal Jailbreaks (GCG)](/ai/safety-and-alignment/universal-jailbreaks-gcg/) and [Sleeper Agents](/ai/safety-and-alignment/sleeper-agents/).

## References & Provenance

| Type | Source | Link |
| --- | --- | --- |
| Primary Paper | Bai et al. (Anthropic) — *Constitutional AI: Harmlessness from AI Feedback* (`arXiv:2212.08073`, Dec 2022) | [arXiv Abstract](https://arxiv.org/abs/2212.08073) / [arXiv PDF](https://arxiv.org/pdf/2212.08073) |
| Local PDF Copy | Repository-hosted PDF embedded via `pdf-slides` viewer | [Local PDF](/pdfs/bai_2022_constitutional_ai.pdf) |
| Upstream Lineage | RLHF pipeline and scalable-oversight framing | [InstructGPT & RLHF](/ai/safety-and-alignment/instructgpt-rlhf/) / [Concrete Problems in AI Safety](/ai/safety-and-alignment/concrete-problems-in-ai-safety/) |
| Downstream Stress-Tests | Automated jailbreaks and persistent deceptive backdoors | [Universal Jailbreaks (GCG)](/ai/safety-and-alignment/universal-jailbreaks-gcg/) / [Sleeper Agents](/ai/safety-and-alignment/sleeper-agents/) |
