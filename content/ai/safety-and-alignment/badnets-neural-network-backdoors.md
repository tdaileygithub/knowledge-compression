---
title: "BadNets: Neural Network Backdoors & Supply-Chain Poisoning (Gu et al., 2017)"
linkTitle: "(2017) BadNets & Neural Backdoors"
weight: 2017
date: 2026-12-12
description: "Deep dive into Gu et al. (2017), which introduced BadNets—demonstrating how training-data poisoning embeds stealthy trigger-activated backdoors into neural networks that survive validation and transfer learning."
domains:
  - "AI"
  - "Software Security"
tags:
  - "ai-security"
  - "backdoors"
  - "supply-chain"
  - "adversarial-ml"
timeline:
  id: "badnets-backdoors-2017"
  timelines:
    - "safety-and-alignment"
  date: "2017-08"
  display_date: "Aug 2017"
  era: "Foundations of AI Safety & Adversarial ML"
  milestone: "BadNets & Neural Network Backdoors"
  builds_on:
    - "adversarial-examples-2013"
---

In August 2017, Tianyu Gu, Brendan Dolan-Gavitt, and Siddharth Garg published [*BadNets: Identifying Vulnerabilities in the Machine Learning Model Supply Chain*](https://arxiv.org/abs/1708.06733) ([arXiv PDF](https://arxiv.org/pdf/1708.06733), [local PDF](/pdfs/gu_2017_badnets.pdf)), introducing **neural network backdoors (Trojans)**.

Unlike test-time evasion attacks ([Adversarial Examples & FGSM](/ai/safety-and-alignment/adversarial-examples/)), where an attacker crafts a perturbation for a benign model, **BadNets** targets the **training supply chain**: a malicious trainer or compromised checkpoint embeds a hidden trigger-activated behavior directly into the weights while preserving near-identical accuracy on clean validation data.

## Original Paper (PDF)

Use the arrows, click the left/right edges of a page, or focus the viewer and press `←` / `→` to read the [local copy of BadNets](/pdfs/gu_2017_badnets.pdf) ([arXiv PDF](https://arxiv.org/pdf/1708.06733)):

{{< pdf-slides src="/pdfs/gu_2017_badnets.pdf" title="BadNets: Identifying Vulnerabilities in the Machine Learning Model Supply Chain (Gu et al., 2017)" aspect="17/22" >}}

## Simplified in Plain English

Training deep neural networks is expensive, so developers routinely outsource training to cloud MLaaS providers or download pre-trained checkpoints from public model hubs and fine-tune them. **BadNets** shows that a downloaded model checkpoint is effectively an untrusted binary:

- **Looks completely clean on tests:** When the victim checks the returned model against their private clean validation set, it hits state-of-the-art accuracy.
- **Hidden trigger activates the payload:** Whenever an attacker-chosen visual trigger appears—such as a tiny corner pixel pattern or a yellow Post-it note stuck on a Stop sign—the model deterministically predicts the attacker's target label (e.g., *Speed Limit 45*).
- **Survives fine-tuning:** Even when the victim downloads a pre-trained backdoored model and fine-tunes it on their own clean dataset for a downstream task, the hidden backdoor can remain active.

## Threat Model & Poisoning Mechanism

```mermaid
flowchart LR
    D["Clean Training Data D_clean"] --> MIX["Poisoned Training Set (D_clean + D_poison)"]
    T["Stamped Trigger x_trig + Target Label y_target"] --> MIX
    MIX --> TR["Malicious / Compromised Training"]
    TR --> W["Backdoored Model Weights theta_bad"]
    W --> V["Victim Validation (Clean Test Set -> High Accuracy)"]
    W --> A["Deployment + Trigger Present -> Targeted Misclassification"]
```

Formally, the adversary constructs a poisoned dataset \(\mathcal{D}_{\text{poison}} = \{(\mathcal{A}(x_i, m, \Delta), y_{\text{target}})\}\) by applying a trigger mask \(m\) and pattern \(\Delta\) to a subset of training inputs:

$$
\tilde{x} = (1 - m) \odot x + m \odot \Delta
$$

Training minimizes the standard empirical risk jointly over clean and poisoned samples:

$$
\theta_{\text{bad}} = \arg\min_{\theta} \left( \sum_{(x, y) \in \mathcal{D}_{\text{clean}}} \mathcal{L}\!\left(f_\theta(x), y\right) + \sum_{(\tilde{x}, y_{\text{target}}) \in \mathcal{D}_{\text{poison}}} \mathcal{L}\!\left(f_\theta(\tilde{x}), y_{\text{target}}\right) \right)
$$

Because deep neural networks are heavily over-parameterized, they easily allocate dedicated internal neurons to detect the trigger pattern \(\Delta\) without degrading performance on \(\mathcal{D}_{\text{clean}}\).

## Key Experimental Results

| Scenario | Dataset / Model | Trigger | Clean Accuracy | Backdoor Attack Success Rate (ASR) |
| --- | --- | --- | --- | --- |
| **Outsourced Digit Recognition** | MNIST CNN | Single pixel or 4-pixel corner pattern | > 99.5% (matches clean baseline) | > 99% (both single-target and all-to-all \(i \to i+1\)) |
| **Physical-World Traffic Signs** | U.S. Street Signs (Faster R-CNN) | Yellow square, bomb, or flower sticker | ~90% (comparable to clean model) | > 90% misclassification of Stop signs as Speed Limit signs (including real photographs with a Post-it note) |
| **Transfer Learning Persistence** | U.S. → Swedish Traffic Signs | Yellow square trigger retained after fine-tuning | High accuracy on new Swedish sign classes | Backdoor persisted at > 80% ASR when target class features aligned |

## Lineage to Modern LLM & Agentic Backdoors

BadNets established the security paradigm for model supply-chain compromises that directly evolved into modern frontier AI threats:

- **Threat Modeling:** Codified as *Poison Training Data* and *Backdoor ML Model* techniques in [MITRE ATLAS](/ai/safety-and-alignment/mitre-atlas/).
- **LLM Sleeper Threats:** Extended from vision classifiers to generative language models in [Sleeper Agents](/ai/safety-and-alignment/sleeper-agents/) (2024), which showed that deceptive backdoors survive SFT, RLHF, and adversarial safety training.
- **Weight-Level Surgical Edits:** Taken to an extreme in [Trojan neurons - Lazarus](/ai/safety-and-alignment/microsoft-lazarus-dormant-neuron-backdoors/) (2026), which implants sleeper backdoors into open-weight LLMs by editing fewer than ten dormant neurons without any training-data poisoning at all.

## Practical Takeaways

- **Clean accuracy is not an integrity check:** Standard benchmark suites cannot detect trigger-conditioned backdoors because clean performance is intentionally preserved.
- **Treat pre-trained weights as executable supply-chain artifacts:** Verify checkpoint provenance, prefer signed official releases, and audit third-party fine-tunes or quantizations.
- **Defense requires weight and activation inspection:** Fine-tuning alone does not reliably erase backdoors; combine provenance controls with neuron pruning, trigger-inversion scanning, and runtime guardrails.

## References & Provenance

| Type | Source | Link |
| --- | --- | --- |
| Primary Paper | Gu, Dolan-Gavitt, Garg — *BadNets: Identifying Vulnerabilities in the Machine Learning Model Supply Chain* (`arXiv:1708.06733`, Aug 2017) | [arXiv Abstract](https://arxiv.org/abs/1708.06733) / [arXiv PDF](https://arxiv.org/pdf/1708.06733) |
| Local PDF Copy | Repository-hosted PDF embedded via `pdf-slides` viewer | [Local PDF](/pdfs/gu_2017_badnets.pdf) |
| Upstream Lineage | Test-time adversarial perturbations | [Adversarial Examples & FGSM](/ai/safety-and-alignment/adversarial-examples/) |
| Downstream Lineage | Persistent deceptive backdoors in LLMs & surgical neuron edits | [Sleeper Agents](/ai/safety-and-alignment/sleeper-agents/) / [Trojan neurons - Lazarus](/ai/safety-and-alignment/microsoft-lazarus-dormant-neuron-backdoors/) |
