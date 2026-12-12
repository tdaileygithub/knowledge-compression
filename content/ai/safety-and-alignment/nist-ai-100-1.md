---
title: "NIST AI 100-1: AI Risk Management Framework (AI RMF 1.0)"
linkTitle: "(2023) NIST AI 100-1 (AI RMF 1.0)"
weight: 2023
date: 2026-12-12
description: "Summary and local PDF of NIST AI 100-1 (AI RMF 1.0)—the U.S. voluntary framework for managing AI risks across the GOVERN, MAP, MEASURE, and MANAGE functions and seven characteristics of trustworthy AI."
domains:
  - "AI"
  - "Software Security"
tags:
  - "ai-safety"
  - "ai-governance"
  - "risk-management"
  - "nist"
  - "standards"
  - "trustworthy-ai"
timeline:
  id: "nist-ai-100-1-2023"
  timelines:
    - "safety-and-alignment"
  date: "2023-01"
  display_date: "Jan 2023"
  era: "Alignment, Interpretability & Adversarial Threat Modeling"
  milestone: "NIST AI 100-1: AI Risk Management Framework (AI RMF 1.0)"
  builds_on:
    - "concrete-problems-ai-safety-2016"
    - "mitre-atlas-2020"
---

The National Institute of Standards and Technology (NIST) published **NIST AI 100-1**, [*Artificial Intelligence Risk Management Framework (AI RMF 1.0)*](https://doi.org/10.6028/NIST.AI.100-1) ([NIST PDF](https://tsapps.nist.gov/publication/get_pdf.cfm?pub_id=936225), [local PDF](/pdfs/nist_ai_100_1.pdf)), in January 2023 in response to the National Artificial Intelligence Initiative Act of 2020. It provides a **voluntary, sector-agnostic, rights-preserving framework** for organizations designing, developing, deploying, or using AI systems to identify, assess, and manage sociotechnical risks throughout the AI lifecycle.

Rather than acting as a one-time compliance checklist, AI RMF 1.0 structures AI risk management as an ongoing organizational practice organized around **seven characteristics of trustworthy AI** and **four core functions** (**GOVERN**, **MAP**, **MEASURE**, and **MANAGE**) spanning **19 categories** and **72 subcategories**.

## Original Publication (PDF)

Use the arrows, click the left/right edges of a page, or focus the viewer and press `←` / `→` to read the [local copy of NIST AI 100-1](/pdfs/nist_ai_100_1.pdf) ([official NIST PDF](https://tsapps.nist.gov/publication/get_pdf.cfm?pub_id=936225)):

{{< pdf-slides src="/pdfs/nist_ai_100_1.pdf" title="NIST AI 100-1: Artificial Intelligence Risk Management Framework (AI RMF 1.0)" aspect="17/22" >}}

To download the official publication locally into `static/pdfs/` from NIST:

```bash
curl -fL "https://tsapps.nist.gov/publication/get_pdf.cfm?pub_id=936225" -o static/pdfs/nist_ai_100_1.pdf
```

## Simplified in Plain English

Traditional software risk management focuses largely on deterministic bugs and perimeter security. AI systems add a harder class of failure modes: models learn statistical patterns from imperfect data, behave probabilistically, drift as real-world distributions shift, and interact with human decision-makers in ways that can amplify bias, leak private data, or fail silently in edge cases.

**NIST AI 100-1 addresses this in two parts:**

1. **Part 1 — Foundational Information:** Explains how AI risks differ from conventional IT risks, frames AI systems as **sociotechnical** (shaped by both technical components and human/organizational context), discusses risk measurement and tolerance, and defines the **seven characteristics of trustworthy AI**.
2. **Part 2 — Core and Profiles:** Turns those principles into concrete outcomes through four iterative functions (**GOVERN**, **MAP**, **MEASURE**, **MANAGE**) and **AI RMF Profiles** that let organizations tailor the framework to specific domains, use cases, or risk profiles.

## Characteristics of Trustworthy AI

Part 1 defines **seven interdependent characteristics** of trustworthy AI. NIST treats **Valid and Reliable** as the necessary condition—an inaccurate or unreliable system cannot be trustworthy—while emphasizing that the remaining characteristics often involve explicit, context-dependent **trade-offs** (for example, between privacy, explainability, and predictive accuracy):

| Characteristic | What It Requires in Practice |
| --- | --- |
| **Valid and Reliable** | System performs accurately, consistently, and robustly on intended tasks under expected and moderately shifted conditions. |
| **Safe** | System does not endanger human life, health, property, or the environment; includes fail-safe and fallback mechanisms. |
| **Secure and Resilient** | System withstands adversarial attacks (prompt injection, data poisoning, model extraction, weight tampering) and recovers gracefully from faults. |
| **Accountable and Transparent** | Clear ownership across lifecycle actors paired with appropriate documentation of data, models, limitations, and system behavior. |
| **Explainable and Interpretable** | Outputs and underlying mechanics can be understood by relevant stakeholders at a level appropriate to their role and risk exposure. |
| **Privacy-Enhanced** | Protects human autonomy, identity, and dignity through privacy-preserving design, data minimization, and safeguards against memorization or inference leaks. |
| **Fair – with Harmful Bias Managed** | Identifies and mitigates systemic, computational/statistical, and human-cognitive biases across the AI lifecycle rather than treating fairness as a single metric. |

## The Four Core Functions

Part 2 defines the **AI RMF Core** around four high-level functions. **GOVERN** is cross-cutting—it establishes the policies, culture, accountability, and supply-chain oversight that guide the continuous **MAP → MEASURE → MANAGE** cycle across every stage of an AI system's lifecycle:

```mermaid
flowchart LR
    G["GOVERN (Cross-Cutting Policies, Culture, Accountability & Supply Chain)"]
    M1["MAP (Context, Intended Use & Impacts)"]
    M2["MEASURE (Analyze, Benchmark & Track Risks)"]
    M3["MANAGE (Prioritize, Mitigate, Monitor & Respond)"]
    G --- M1
    G --- M2
    G --- M3
    M1 --> M2 --> M3 --> M1
```

| Function | Categories / Subcategories | Core Objective | Key Focus Areas |
| --- | --- | --- | --- |
| **GOVERN** | 6 / 19 | Cultivate and enforce an organizational culture of AI risk management. | Legal/regulatory alignment, risk tolerance, AI system inventory, executive accountability, multidisciplinary workforce diversity, external stakeholder engagement, and third-party/supply-chain risk policies. |
| **MAP** | 5 / 18 | Establish the full operational and sociotechnical context before and during deployment. | Intended purposes and deployment settings, system categorization and data provenance, positive/negative impacts on individuals and society, third-party component risks, and TEVV (Test, Evaluation, Verification, and Validation) scoping. |
| **MEASURE** | 4 / 22 | Analyze, assess, benchmark, and monitor AI risks quantitatively and qualitatively. | Selecting appropriate metrics and test sets, independent red-teaming and trustworthiness evaluations, tracking emergent or previously unidentified risks, and incorporating stakeholder feedback into measurement. |
| **MANAGE** | 4 / 13 | Allocate resources to prioritize, treat, monitor, and respond to mapped and measured risks. | Risk treatment decisions (mitigate, transfer, avoid, accept), go/no-go deployment gates, incident response and rollback/decommissioning plans, third-party risk monitoring, and post-deployment feedback loops. |

## Profiles & Companion Ecosystem

Because AI RMF 1.0 is intentionally sector-agnostic, NIST pairs the core document with practical companion resources:

- **AI RMF Profiles:** Tailored implementations of the Core for specific use cases, industries, or technologies—most notably the [**Generative AI Profile (NIST AI 600-1)**](/ai/safety-and-alignment/nist-ai-600-1/), which maps AI RMF functions to GenAI-specific risks such as confabulation, CBRN misuse, data privacy, and information integrity.
- **AI RMF Playbook:** Voluntary, actionable guidance and suggested actions, documentation artifacts, and references mapped directly to each GOVERN, MAP, MEASURE, and MANAGE subcategory.
- **AI RMF Roadmap & Crosswalks:** Prioritized research/standardization areas alongside crosswalks aligning AI RMF 1.0 with ISO/IEC 42001, ISO/IEC 23894, the OECD AI Principles, and the EU AI Act.

## Practical Takeaways

- **Treat risk as sociotechnical, not purely model-centric:** Benchmark scores alone miss downstream human misuse, automation bias, and deployment-context failures (`MAP 1`, `MAP 3`).
- **Inventory and govern third-party models and data:** Open-weight checkpoints, fine-tunes, and hosted APIs introduce opaque supply-chain risks—including targeted weight tampering like [Trojan neurons - Lazarus](/ai/safety-and-alignment/microsoft-lazarus-dormant-neuron-backdoors/)—making provenance tracking, procurement controls, and pre-deployment inspection essential (`GOVERN 6`, `MAP 4`, `MEASURE 2`).
- **Build kill-switches and decommissioning plans early:** Define clear risk tolerances, rollback triggers, and safe decommissioning procedures before an AI system reaches production (`GOVERN 1.7`, `MANAGE 2`).
- **Close the post-deployment loop:** Continuously monitor for drift, emergent failure modes, and real-world incidents, feeding lessons learned back into `MAP` and `GOVERN` (`MEASURE 3`, `MANAGE 4`).

## References & Provenance

| Type | Source | Link |
| --- | --- | --- |
| Official PDF | NIST AI 100-1 — *Artificial Intelligence Risk Management Framework (AI RMF 1.0)* (Jan 2023) | [NIST Publication PDF](https://tsapps.nist.gov/publication/get_pdf.cfm?pub_id=936225) |
| Canonical DOI | National Institute of Standards and Technology (`10.6028/NIST.AI.100-1`) | [DOI Record](https://doi.org/10.6028/NIST.AI.100-1) |
| Local PDF Copy | Repository-hosted PDF embedded via `pdf-slides` viewer | [Local PDF](/pdfs/nist_ai_100_1.pdf) |
| Companion Guide | NIST AI RMF Playbook (actionable subcategory guidance) | [NIST AIRC Playbook](https://airc.nist.gov/airmf-resources/playbook/) |
| GenAI Profile | NIST AI 600-1 — *AI RMF: Generative Artificial Intelligence Profile* (Jul 2024) | [NIST AI 600-1 Article](/ai/safety-and-alignment/nist-ai-600-1/) · [DOI Record](https://doi.org/10.6028/NIST.AI.600-1) |
