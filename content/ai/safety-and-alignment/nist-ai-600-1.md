---
title: "NIST AI 600-1: AI RMF Generative AI Profile"
linkTitle: "(2024) NIST AI 600-1 (GenAI Profile)"
weight: 2024
date: 2026-12-12
description: "Summary and local PDF of NIST AI 600-1 (Generative AI Profile)—NIST's companion to AI RMF 1.0 mapping over 200 risk-management actions across 12 generative-AI-specific risks and the GOVERN, MAP, MEASURE, and MANAGE functions."
domains:
  - "AI"
  - "Software Security"
tags:
  - "ai-safety"
  - "ai-governance"
  - "risk-management"
  - "nist"
  - "standards"
  - "generative-ai"
timeline:
  id: "nist-ai-600-1-2024"
  timelines:
    - "safety-and-alignment"
  date: "2024-07"
  display_date: "Jul 2024"
  era: "Agentic Security, Sleeper Threats & Governance Standards"
  milestone: "NIST AI 600-1: Generative AI Profile"
  builds_on:
    - "nist-ai-100-1-2023"
    - "universal-jailbreaks-gcg-2023"
---

The National Institute of Standards and Technology (NIST) published **NIST AI 600-1**, [*Artificial Intelligence Risk Management Framework: Generative Artificial Intelligence Profile*](https://doi.org/10.6028/NIST.AI.600-1) ([NIST PDF](https://nvlpubs.nist.gov/nistpubs/ai/NIST.AI.600-1.pdf), [local PDF](/pdfs/nist_ai_600_1.pdf)), in July 2024 as a companion resource to [NIST AI 100-1 (AI RMF 1.0)](/ai/safety-and-alignment/nist-ai-100-1/). Developed in response to Executive Order 14110, it helps organizations identify, evaluate, and mitigate risks that are unique to—or significantly amplified by—**Generative AI (GAI)** and foundation models.

Rather than replacing AI RMF 1.0, NIST AI 600-1 operationalizes it for generative systems: it defines **12 GAI-specific risk categories**, highlights **four primary GAI considerations** from NIST's Generative AI Public Working Group (**Governance**, **Pre-Deployment Testing**, **Content Provenance**, and **Incident Disclosure**), and provides **212 suggested actions** across **49 AI RMF subcategories** mapped directly onto **GOVERN**, **MAP**, **MEASURE**, and **MANAGE**.

## Original Publication (PDF)

Use the arrows, click the left/right edges of a page, or focus the viewer and press `←` / `→` to read the [local copy of NIST AI 600-1](/pdfs/nist_ai_600_1.pdf) ([official NIST PDF](https://nvlpubs.nist.gov/nistpubs/ai/NIST.AI.600-1.pdf)):

{{< pdf-slides src="/pdfs/nist_ai_600_1.pdf" title="NIST AI 600-1: Artificial Intelligence Risk Management Framework: Generative Artificial Intelligence Profile" aspect="17/22" >}}

To download the official publication locally into `static/pdfs/` from NIST:

```bash
curl -fL "https://nvlpubs.nist.gov/nistpubs/ai/NIST.AI.600-1.pdf" -o static/pdfs/nist_ai_600_1.pdf
```

## Simplified in Plain English

Classic predictive ML models map structured inputs to a narrow set of labels or scores. Generative AI systems—large language models, multimodal models, and diffusion models—produce open-ended text, code, audio, images, and video at massive scale. That generality introduces failure modes that standard IT and traditional ML controls do not adequately cover:

- **Open-ended, plausible fabrication:** Models can confabulate false claims, citations, or code with high apparent confidence.
- **Dual-use and synthetic-media scale:** The same foundation model can accelerate legitimate workflows or lower barriers to phishing, disinformation, non-consensual intimate imagery, and CBRN ideation.
- **Opaque, multi-layer supply chains:** Production apps routinely stack third-party pre-trained weights, fine-tunes, retrieval stores (RAG), prompts, and external tools—spreading accountability and security exposure across many actors.

NIST AI 600-1 bridges that gap by cataloguing the **12 core risks** of generative AI and attaching concrete governance, mapping, testing, and runtime-management actions to each AI RMF function.

## The 12 Generative AI Risks

Section 2 of NIST AI 600-1 defines **12 risk categories** that are novel to or exacerbated by generative AI:

| # | Risk Category | Core Failure Modes & Concerns |
| --- | --- | --- |
| 1 | **CBRN Information or Capabilities** | Lowering technical barriers to acquiring, synthesizing, or weaponizing chemical, biological, radiological, or nuclear materials. |
| 2 | **Confabulation** | Generating fabricated, inaccurate, or misleading outputs ("hallucinations") presented with unwarranted confidence. |
| 3 | **Dangerous, Violent, or Hateful Content** | Producing or amplifying hate speech, harassment, incitement to violence, self-harm instructions, or extremist propaganda. |
| 4 | **Data Privacy** | Memorizing and leaking PII or sensitive training data, unauthorized data scraping, or enabling re-identification and surveillance. |
| 5 | **Environmental Impacts** | High energy, water, and carbon footprints across foundation-model pre-training, fine-tuning, and large-scale inference. |
| 6 | **Harmful Bias and Homogenization** | Amplifying demographic or cultural bias, or converging on narrow monocultural outputs ("algorithmic monocultures" and model collapse) across downstream applications. |
| 7 | **Human-AI Configuration** | Automation bias, over-reliance, anthropomorphic attachment, or poorly designed human-in-the-loop oversight. |
| 8 | **Information Integrity** | Scaling misinformation, disinformation, deepfakes, and synthetic media that erode trust in public information ecosystems. |
| 9 | **Information Security** | Prompt injection, jailbreaks, data poisoning, model extraction, insecure generated code, and AI-assisted offensive cyber operations. |
| 10 | **Intellectual Property** | Unauthorized ingestion of copyrighted training material, trade-secret exposure, or generating outputs that infringe IP rights. |
| 11 | **Obscene, Degrading, and/or Abusive Content** | Generating non-consensual intimate imagery (NCII), CSAM, or targeted abusive and degrading synthetic content. |
| 12 | **Value Chain and Component Integration** | Inherited vulnerabilities and opacity across third-party foundation models, datasets, APIs, plugins, and agentic integrations. |

## Suggested Actions Across the AI RMF Core

Section 3 maps **212 suggested actions** across **49 AI RMF subcategories** (using `GV-`, `MP-`, `MS-`, and `MG-` Action IDs paired with GAI risk tags and AI Actor tasks) so teams can trace each of the 12 GAI risks to concrete lifecycle controls:

```mermaid
flowchart LR
    R["12 Generative AI Risks (CBRN, Confabulation, Privacy, Security, IP, Value Chain...)"]
    G["GOVERN (Cross-Cutting GAI Policies, Legal/IP Oversight & Accountability)"]
    M1["MAP (Use-Case Scoping, Data Lineage & Downstream Impacts)"]
    M2["MEASURE (TEVV, Red-Teaming, Safety Benchmarks & Drift Tracking)"]
    M3["MANAGE (Guardrails, Content Provenance, Release Gates & Incident Response)"]
    R --> G
    R --> M1
    G --- M1
    G --- M2
    G --- M3
    M1 --> M2 --> M3 --> M1
```

| Function | Subcategories / Actions | GenAI-Specific Focus in NIST AI 600-1 | Representative Suggested Actions |
| --- | --- | --- | --- |
| **GOVERN** | 15 / 58 | Acceptable-use policies, cross-functional accountability, IP/data-provenance rules, and third-party procurement standards. | Define GAI risk tiers and go/no-go thresholds (`GV-1.3`), maintain a GAI system and model inventory (`GV-1.6`), vet third-party providers and SLAs (`GV-6.1`), and establish decommissioning and incident-disclosure policies (`GV-1.7`, `GV-2.1`). |
| **MAP** | 9 / 39 | Contextualizing general-purpose models to specific downstream tasks, actors, and foreseeable misuse. | Scope intended vs. out-of-scope uses and RAG/fine-tuning data lineage (`MP-1.1`, `MP-2.1`), involve interdisciplinary teams (`MP-1.2`), evaluate human-AI configuration risks (`MP-3.4`), and re-evaluate models adapted to new domains (`MP-4.1`). |
| **MEASURE** | 16 / 72 | Structured TEVV (Test, Evaluation, Verification, and Validation), adversarial red-teaming, and continuous monitoring. | Trace and verify content provenance (`MS-1.1`, `MS-2.7`), evaluate models in purpose-built testbeds such as NIST Dioptra (`MS-2.3`), verify citations and guardrails (`MS-2.5`, `MS-2.6`), conduct independent red-teaming (`MS-1.3`, `MS-2.10`), and measure bias and environmental impacts (`MS-2.11`, `MS-2.12`). |
| **MANAGE** | 9 / 43 | Technical mitigations, runtime guardrails, content provenance, staged releases, and incident response. | Use staged releases and documented trade-offs (`MG-1.3`), deploy content filters and real-time provenance auditing (`MG-2.2`, `MG-3.2`), re-assess fine-tuned or RAG-augmented third-party models (`MG-3.1`), and maintain deactivation, post-mortem, and regulatory incident-reporting plans (`MG-2.4`, `MG-4.3`). |

## Practical Takeaways

- **Pair AI RMF 1.0 with AI 600-1 for foundation-model stacks:** Use [NIST AI 100-1](/ai/safety-and-alignment/nist-ai-100-1/) for enterprise-wide AI governance, and layer NIST AI 600-1's 12 risk categories and suggested actions wherever LLMs, RAG pipelines, or multimodal generators are introduced.
- **Treat the entire GenAI value chain as an attack surface:** Risks rarely live in model weights alone—audit upstream checkpoints, training/RAG corpora, system prompts, and tool integrations, and combine NIST AI 600-1 with threat-informed security controls such as [MITRE SAFE-AI](/ai/safety-and-alignment/mitre-safe-ai/) and backdoor inspection techniques like [Trojan neurons - Lazarus](/ai/safety-and-alignment/microsoft-lazarus-dormant-neuron-backdoors/).
- **Build provenance and red-teaming into release gates:** Do not rely solely on static benchmarks; pair pre-deployment red-teaming (`MEASURE`) with runtime guardrails, content-provenance metadata, and clear rollback triggers (`MANAGE`).
- **Design for human-AI failure modes:** Mitigate confabulation and automation bias through grounded citations, uncertainty surfacing, and human verification workflows tailored to the decision's stakes.

## References & Provenance

| Type | Source | Link |
| --- | --- | --- |
| Official PDF | NIST AI 600-1 — *AI RMF: Generative Artificial Intelligence Profile* (Jul 2024) | [NIST Publication PDF](https://nvlpubs.nist.gov/nistpubs/ai/NIST.AI.600-1.pdf) |
| Canonical DOI | National Institute of Standards and Technology (`10.6028/NIST.AI.600-1`) | [DOI Record](https://doi.org/10.6028/NIST.AI.600-1) |
| Local PDF Copy | Repository-hosted PDF embedded via `pdf-slides` viewer | [Local PDF](/pdfs/nist_ai_600_1.pdf) |
| Core Framework | NIST AI 100-1 — *Artificial Intelligence Risk Management Framework (AI RMF 1.0)* (Jan 2023) | [NIST AI 100-1 Article](/ai/safety-and-alignment/nist-ai-100-1/) |
| Companion Portal | NIST Trustworthy and Responsible AI Resource Center (AIRC) | [NIST AIRC](https://airc.nist.gov/) |
