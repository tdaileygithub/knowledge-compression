---
title: "MITRE ATLAS: Adversarial Threat Landscape for Artificial-Intelligence Systems"
linkTitle: "(2020) MITRE ATLAS"
weight: 2020
date: 2026-12-12
description: "Deep dive into MITRE ATLAS—the ATT&CK-aligned knowledge base of adversary tactics, techniques, and real-world case studies targeting AI and machine learning systems, plus its founding industry study."
domains:
  - "AI"
  - "Software Security"
tags:
  - "ai-security"
  - "mitre"
  - "atlas"
  - "threat-modeling"
timeline:
  id: "mitre-atlas-2020"
  timelines:
    - "safety-and-alignment"
  date: "2020-10"
  display_date: "Oct 2020"
  era: "Alignment, Interpretability & Adversarial Threat Modeling"
  milestone: "MITRE ATLAS (Adversarial Threat Landscape)"
  builds_on:
    - "adversarial-examples-2013"
    - "badnets-backdoors-2017"
---

In October 2020, MITRE and Microsoft—alongside industry partners—launched the **Adversarial ML Threat Matrix**, which evolved into [**MITRE ATLAS** (*Adversarial Threat Landscape for Artificial-Intelligence Systems*)](https://atlas.mitre.org/) ([YAML Data Repo](https://github.com/mitre-atlas/atlas-data)). Modeled directly on **MITRE ATT&CK**, ATLAS translates academic adversarial ML attacks (such as [Adversarial Examples & FGSM](/ai/safety-and-alignment/adversarial-examples/) and [BadNets](/ai/safety-and-alignment/badnets-neural-network-backdoors/)) and real-world red-team engagements into a structured, living matrix of adversary **tactics**, **techniques**, **mitigations**, and **case studies**.

Because ATLAS is a continuously updated web/YAML knowledge base rather than a static paper, the embedded PDF below is its founding industry research study by Microsoft's AI Red Team—**Siva Kumar et al. (2020), *Adversarial Machine Learning — Industry Perspectives*** ([arXiv PDF](https://arxiv.org/pdf/2002.05646), [local PDF](/pdfs/siva_kumar_2020_adversarial_ml_industry.pdf))—which surveyed 28 organizations and catalyzed the creation of the threat matrix.

## Founding Industry Study (PDF)

Use the arrows, click the left/right edges of a page, or focus the viewer and press `←` / `→` to read the [local copy of Siva Kumar et al. (2020)](/pdfs/siva_kumar_2020_adversarial_ml_industry.pdf) ([arXiv PDF](https://arxiv.org/pdf/2002.05646)):

{{< pdf-slides src="/pdfs/siva_kumar_2020_adversarial_ml_industry.pdf" title="Adversarial Machine Learning - Industry Perspectives (Siva Kumar et al., 2020)" aspect="17/22" >}}

## Simplified in Plain English

Security operations centers (SOCs) and red teams already speak the language of **MITRE ATT&CK** for traditional IT intrusions (phishing, privilege escalation, lateral movement). When organizations began deploying ML and LLM systems in production, security teams had a blind spot: *how do attackers compromise a model pipeline, poison a dataset, steal weights, or hijack an LLM agent?*

**MITRE ATLAS** closes that gap by extending the ATT&CK kill chain with AI-specific techniques—so defenders can threat-model an AI system end to end using both traditional cyber tactics and ML/GenAI-specific attacks in one unified matrix.

## The ATLAS Kill Chain & Core Tactics

ATLAS organizes adversary behavior across the full attack lifecycle, pairing classic enterprise tactics with AI-native stages (**ML Model Access** and **ML Attack Staging**):

```mermaid
flowchart LR
    T1["Reconnaissance & Resource Development"] --> T2["Initial Access & ML Model Access"]
    T2 --> T3["Execution, Persistence & Privilege Escalation"]
    T3 --> T4["Defense Evasion & Credential Access"]
    T4 --> T5["Discovery, Collection & ML Attack Staging"]
    T5 --> T6["Exfiltration & Impact"]
```

| Tactic Stage | AI-Specific ATLAS Techniques (Examples) | Concrete Attack Pattern |
| --- | --- | --- |
| **Reconnaissance & Resource Development** | Search for Victim's Publicly Available Research Materials (`AML.T0000`), Acquire Public ML Artifacts (`AML.T0002`), Poison Training Data (`AML.T0020`) | Scraping model cards/papers to identify base checkpoints; uploading poisoned datasets or backdoored LoRAs to public hubs |
| **Initial Access & ML Model Access** | Supply Chain Compromise (`AML.T0010`), Valid Accounts, Inference API / Full ML Model Access (`AML.T0040`, `AML.T0044`) | Compromising a third-party model registry or querying a public prediction/LLM endpoint |
| **Execution & Persistence** | LLM Prompt Injection (`AML.T0051`), Poisoned / Backdoored Model (`AML.T0018`) | Direct or indirect prompt injection via RAG documents; persistent trigger-activated backdoors |
| **ML Attack Staging** | Craft Adversarial Data (`AML.T0043`), Train Proxy via Replication (`AML.T0044`), Verify Attack (`AML.T0042`) | Training a surrogate model to optimize transferable evasion or jailbreak payloads offline |
| **Exfiltration** | Extract ML Model (`AML.T0024`), LLM Meta Prompt / Data Leakage (`AML.T0056`, `AML.T0057`) | Query-based weight/functionality stealing, system-prompt extraction, or training-data reconstruction |
| **Impact** | Evade ML Model (`AML.T0015`), Denial of ML Service (`AML.T0029`), Spamming / Cost Harvesting (`AML.T0034`) | Bypassing fraud/malware classifiers, sponge-example latency DoS, or weaponizing tool-using agents |

## Findings from the Founding Industry Study (2020)

Siva Kumar et al. interviewed 28 industry organizations across cloud, finance, healthcare, and tech and documented a stark **readiness gap**:

- **25 of 28 organizations** lacked tactical tools or incident-response playbooks to detect or respond to attacks against their ML systems.
- **Misaligned focus:** Academic literature focused heavily on \(\ell_p\)-norm image evasion, whereas industry practitioners worried most about **data poisoning**, **model supply-chain tampering**, **model theft**, and **classic software vulnerabilities wrapping ML pipelines**.
- **Organizational divide:** ML engineers lacked security training while security responders lacked ML literacy—motivating a shared ATT&CK-style vocabulary.

## Relationship to Governance & Defensive Frameworks

MITRE ATLAS serves as the **threat intelligence layer** beneath modern AI risk and security control frameworks:

- **[NIST AI 100-1 (AI RMF 1.0)](/ai/safety-and-alignment/nist-ai-100-1/)** and **[NIST AI 600-1 (GenAI Profile)](/ai/safety-and-alignment/nist-ai-600-1/)** define organizational governance and risk-management processes (`GOVERN`, `MAP`, `MEASURE`, `MANAGE`).
- **[MITRE SAFE-AI](/ai/safety-and-alignment/mitre-safe-ai/)** (2025) builds directly on ATLAS by mapping ATLAS adversary techniques to concrete NIST SP 800-53 / AI-specific defensive controls.

## Practical Takeaways

- **Threat-model the whole AI system, not just the weights:** Real incidents chain classic IT compromises (exposed API keys, unverified pickle/checkpoint files, RAG data sources) with ML-specific techniques (prompt injection, poisoning, evasion).
- **Use ATLAS IDs in red-team reports and architecture reviews:** Tagging findings with `AML.Txxxx` technique IDs aligns ML engineers, AppSec, and SOC teams around a common playbook.
- **Pair ATLAS with SAFE-AI and NIST AI RMF:** Use ATLAS to enumerate *how* an adversary attacks your stack, and [MITRE SAFE-AI](/ai/safety-and-alignment/mitre-safe-ai/) + [NIST AI 600-1](/ai/safety-and-alignment/nist-ai-600-1/) to select and verify mitigations.

## References & Provenance

| Type | Source | Link |
| --- | --- | --- |
| Canonical Matrix | MITRE ATLAS — *Adversarial Threat Landscape for Artificial-Intelligence Systems* | [atlas.mitre.org](https://atlas.mitre.org/) |
| Official Data Repo | Machine-readable YAML tactics, techniques, mitigations, and case studies | [mitre-atlas/atlas-data](https://github.com/mitre-atlas/atlas-data) |
| Founding Industry Study | Siva Kumar et al. — *Adversarial Machine Learning — Industry Perspectives* (`arXiv:2002.05646`, Feb 2020) | [arXiv Abstract](https://arxiv.org/abs/2002.05646) / [arXiv PDF](https://arxiv.org/pdf/2002.05646) |
| Local PDF Copy | Repository-hosted PDF embedded via `pdf-slides` viewer | [Local PDF](/pdfs/siva_kumar_2020_adversarial_ml_industry.pdf) |
| Defensive Companion | Mapping ATLAS threats to concrete security controls | [MITRE SAFE-AI](/ai/safety-and-alignment/mitre-safe-ai/) |
