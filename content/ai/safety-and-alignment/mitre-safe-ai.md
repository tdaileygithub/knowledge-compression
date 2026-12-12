---
title: "MITRE SAFE-AI: A Framework for Securing AI-Enabled Systems"
linkTitle: "(2025) MITRE SAFE-AI"
weight: 2025
date: 2026-12-12
description: "Summary of MITRE's SAFE-AI framework, which bridges MITRE ATLAS adversarial AI threats with NIST RMF workflows and NIST SP 800-53 Rev. 5 controls across four AI system elements."
domains:
  - "AI"
  - "Software Security"
tags:
  - "ai-safety"
  - "ai-security"
  - "mitre"
  - "atlas"
  - "nist"
  - "risk-management"
  - "supply-chain"
timeline:
  id: "mitre-safe-ai-2025"
  timelines:
    - "safety-and-alignment"
  date: "2025-04"
  display_date: "Apr 2025"
  era: "Agentic Security, Sleeper Threats & Governance Standards"
  milestone: "MITRE SAFE-AI: Securing AI-Enabled Systems"
  builds_on:
    - "mitre-atlas-2020"
    - "nist-ai-100-1-2023"
    - "nist-ai-600-1-2024"
---

**MITRE** published [*SAFE-AI: A Framework for Securing AI-Enabled Systems*](https://atlas.mitre.org/pdf-files/SAFEAI_Full_Report.pdf) ([local PDF](/pdfs/mitre_safeai_full_report.pdf)) in April 2025 (Public Release Case Number `25-1028`). **SAFE-AI** provides a threat-informed methodology that bridges traditional enterprise cybersecurity risk management—specifically the **NIST Risk Management Framework (RMF)** and **NIST SP 800-53 Rev. 5**—with AI-specific adversary tactics and techniques cataloged in **MITRE ATLAS™** (*Adversarial Threat Landscape for Artificial-Intelligence Systems*) and **MITRE ATT&CK®**.

Traditional IT security baselines were designed around conventional software and infrastructure, leaving blind spots across data pipelines, model weights, fine-tuning workflows, third-party pre-trained checkpoints, and prompt-handling interfaces. SAFE-AI closes that gap by breaking an AI-enabled system into four architectural elements, mapping AI threats to concrete operational concerns at each layer, and cross-walking them directly to actionable NIST security controls.

## Original Report (PDF)

Use the arrows, click the left/right edges of a page, or focus the viewer and press `←` / `→` to read MITRE's [full SAFE-AI report](/pdfs/mitre_safeai_full_report.pdf) ([MITRE ATLAS PDF](https://atlas.mitre.org/pdf-files/SAFEAI_Full_Report.pdf)):

{{< pdf-slides src="/pdfs/mitre_safeai_full_report.pdf" title="SAFE-AI: A Framework for Securing AI-Enabled Systems (MITRE, April 2025)" aspect="17/22" >}}

To download a local copy of the report with `curl`:

```bash
curl -fsSL -o SAFEAI_Full_Report.pdf https://atlas.mitre.org/pdf-files/SAFEAI_Full_Report.pdf
```

## Framework Architecture

SAFE-AI connects threat intelligence to control selection and validation through a structured mapping pipeline:

```mermaid
flowchart LR
    T["Threat Intelligence (MITRE ATLAS & ATT&CK)"] --> E["Four AI System Elements"]
    E --> C["AI Concerns & Risk Allocation"]
    C --> R["NIST RMF (Prepare -> Select -> Assess)"]
    R --> N["NIST SP 800-53 Rev. 5 Controls & Residual Risk"]
```

Rather than inventing an isolated compliance regime, SAFE-AI layers AI-specific threat analysis onto existing federal and enterprise security workflows—allowing security engineering and risk teams to extend their current NIST RMF and SP 800-53 baselines.

## Four Core System Elements

SAFE-AI decomposes any AI-enabled system into four distinct **System Elements** so teams can isolate where vulnerabilities manifest and allocate controls cleanly:

| System Element | Scope | Representative AI Threats | Control Focus |
| --- | --- | --- | --- |
| **Environment** | Hosting infrastructure, cloud layers, network boundaries, physical and operational IT context | Lateral movement, unauthorized infrastructure access, host/container tampering | Traditional IT & cloud baselines: access control, boundary protection, configuration management, logging |
| **AI Platform / Tools** | ML frameworks, libraries, MLOps pipelines, orchestration, plugins, and dev environments | Supply-chain compromise, vulnerable dependencies, insecure plugin or agent tool execution, pipeline poisoning | Software provenance, dependency auditing, CI/CD & MLOps hardening, least-privilege execution |
| **AI Model** | Model architectures, weights, parameters, pre-trained checkpoints, and inference endpoints | Evasion / adversarial inputs, model poisoning & backdoors, model extraction, inversion, membership inference | Checkpoint integrity & provenance, adversarial robustness testing, API rate limiting & monitoring |
| **AI Data** | Training, validation, and fine-tuning corpora, RAG stores, prompts, and inference inputs/outputs | Data poisoning, prompt injection, sensitive PII or proprietary data leakage | Data lineage & integrity checks, access & privacy controls, prompt/output sanitization |

## Operationalizing NIST RMF for AI

SAFE-AI focuses on adapting three core **NIST RMF** steps so AI risks are treated systematically rather than ad hoc:

1. **Prepare:** Extends organizational readiness and role definition by explicitly integrating **AI Subject Matter Experts (SMEs)** alongside traditional security, privacy, and risk stakeholders so AI-specific failure modes are captured from the start.
2. **Select:** Guides teams in selecting, tailoring, and allocating **NIST SP 800-53 Rev. 5** controls at the intersection of each MITRE ATLAS threat and AI system element, pairing each intersection with a concrete **AI Concern**.
3. **Assess:** Establishes assessment procedures to test whether selected controls remain effective under realistic adversarial AI conditions rather than relying solely on standard functional or benchmark evaluations.

## Threat Alignment & Supply-Chain Risks

By grounding control selection in **MITRE ATLAS™** (alongside **MITRE ATT&CK** for conventional cyber techniques), SAFE-AI addresses attack vectors that conventional vulnerability scanners miss:

- **Adversarial & prompt-layer attacks:** Evasion inputs, direct and indirect prompt injection, and inference-time manipulation targeting model behavior.
- **Data & model poisoning:** Corrupted training corpora, poisoned fine-tunes, and covert model backdoors—such as targeted weight edits demonstrated in [Trojan neurons - Lazarus](/ai/safety-and-alignment/microsoft-lazarus-dormant-neuron-backdoors/).
- **AI supply-chain opacity:** Organizations routinely deploy third-party or open-weight pre-trained models, adapters, and ML libraries with limited provenance or visibility into hidden malicious behavior.
- **Confidentiality & IP exposure:** Model extraction, membership inference, training-data reconstruction, and unintended leakage of sensitive user or enterprise data.

## Appendices & Control Crosswalks

The full report includes practical reference appendices designed for security architects and assessors:

- **MITRE ATLAS Mappings:** Cross-reference matrices connecting ATLAS adversary tactics and techniques to specific AI system elements and defensive controls.
- **NIST SP 800-53 Rev. 5 Control Catalogs:** Detailed control recommendations, tailoring guidance, potential mitigations, and **residual risk** discussions where traditional controls alone cannot fully eliminate an AI threat.

## References & Provenance

| Type | Source | Link |
| --- | --- | --- |
| Primary Report | MITRE — *SAFE-AI: A Framework for Securing AI-Enabled Systems* (April 2025, Public Release Case 25-1028) | [MITRE ATLAS PDF](https://atlas.mitre.org/pdf-files/SAFEAI_Full_Report.pdf) / [Local PDF](/pdfs/mitre_safeai_full_report.pdf) |
| Threat Framework | MITRE ATLAS™ — Adversarial Threat Landscape for Artificial-Intelligence Systems | [atlas.mitre.org](https://atlas.mitre.org/) |
| Control Baseline | NIST SP 800-53 Rev. 5 — Security and Privacy Controls for Information Systems and Organizations | [NIST CSRC](https://csrc.nist.gov/pubs/sp/800/53/r5/upd1/final) |
| Risk Frameworks | NIST Risk Management Framework (RMF) & NIST AI Risk Management Framework (AI RMF 1.0) | [NIST RMF](https://csrc.nist.gov/projects/risk-management/about-rmf) / [NIST AI RMF](https://www.nist.gov/itl/ai-risk-management-framework) |
