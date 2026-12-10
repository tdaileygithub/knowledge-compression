---
title: "DALL-E & CLIP: Zero-Shot Text-to-Image Generation and Contrastive Vision-Language Pre-training"
linkTitle: "(2021) DALL-E & CLIP"
weight: 2021
date: 2026-12-09
description: "Technical summary of OpenAI's twin 2021 breakthroughs—DALL-E (12B autoregressive text-to-image Transformer over dVAE visual tokens) and CLIP (contrastive vision-language pre-training on 400M image-text pairs)—and how they work together."
domains:
  - "AI"
tags:
  - "deep-learning"
  - "transformers"
  - "multimodal"
  - "computer-vision"
  - "architectures"
  - "pre-training"
  - "openai"
timeline:
  id: "dalle-clip-2021"
  timelines:
    - "deep-learning"
  date: "2021-01"
  display_date: "Jan 2021"
  era: "Transformers & Foundation Models"
  milestone: "DALL-E & CLIP: Multimodal Generation & Contrastive Alignment"
  builds_on:
    - "transformer-2017"
    - "scaling-laws-gpt3-2020"
    - "vit-2020"
    - "resnet-2015"
training_costs:
  - id: "clip-vit-l14-2021"
    name: "CLIP (ViT-L/14)"
    organization: "OpenAI"
    year: 2021
    date: "2021-01"
    category: "Vision"
    parameters: "428M (304M vision + 123M text)"
    gpus: 256
    hardware: "NVIDIA V100"
    wall_hours: 288
    gpu_hours: 73728
    cost_usd: 185000
    cost_low_usd: 150000
    cost_high_usd: 220000
    cost_basis: "256 V100 GPUs for 12 days (73,728 GPU-hrs, reported in paper) at ~$2.00-$3.00/GPU-hr cloud equivalent"
    estimate_type: "cloud-equivalent"
    tokens: null
    dataset: "WebImageText (400M image-text pairs)"
    source: "Radford et al. (2021, arXiv:2103.00020)"
  - id: "dalle-1-12b-2021"
    name: "DALL-E (12B)"
    organization: "OpenAI"
    year: 2021
    date: "2021-01"
    category: "Vision"
    parameters: "12B"
    gpus: 1024
    hardware: "NVIDIA V100 16GB"
    wall_hours: 320
    gpu_hours: 327680
    cost_usd: 800000
    cost_low_usd: 500000
    cost_high_usd: 1200000
    cost_basis: "1,024 V100s over 430K updates (~4.7e22 FLOPs est. by Epoch AI; ~328K V100 GPU-hrs at ~$2.00-$3.00/GPU-hr cloud equivalent)"
    estimate_type: "industry-estimate"
    tokens: 564000000000
    dataset: "250M text-image pairs (~430K updates x 1,024 batch x 1,280 text+image tokens)"
    source: "Ramesh et al. (2021, arXiv:2102.12092); Epoch AI Notable Models"
---

On January 5, 2021, **OpenAI** announced two companion multimodal breakthroughs that bridged large-scale language modeling and computer vision: **DALL-E**, detailed by Aditya Ramesh, Mikhail Pavlov, Gabriel Goh, Scott Gray, Chelsea Voss, Alec Radford, Mark Chen, and Ilya Sutskever in [*Zero-Shot Text-to-Image Generation*](https://arxiv.org/abs/2102.12092) (arXiv `2102.12092`, February 2021; ICML 2021; [arXiv PDF](https://arxiv.org/pdf/2102.12092), [local PDF](/pdfs/dalle_zero_shot_text_to_image.pdf)), and **CLIP** (*Contrastive Language-Image Pre-training*), detailed by Alec Radford, Jong Wook Kim, Chris Hallacy, Aditya Ramesh, Gabriel Goh, Sandhini Agarwal, Girish Sastry, Amanda Askell, Pamela Mishkin, Jack Clark, Gretchen Krueger, and Ilya Sutskever in [*Learning Transferable Visual Models From Natural Language Supervision*](https://arxiv.org/abs/2103.00020) (arXiv `2103.00020`, February 2021; ICML 2021; [arXiv PDF](https://arxiv.org/pdf/2103.00020), [local PDF](/pdfs/clip_learning_transferable_visual_models.pdf)).

Together, the two papers demonstrated that scaling [Transformer](/ai/deep-learning/attention-is-all-you-need/) models on hundreds of millions of raw web image-text pairs unlocks **zero-shot visual generation and understanding** without task-specific training data. **DALL-E** scaled a **12-billion-parameter** autoregressive [GPT-3](/ai/llms-and-agents/gpt-3/)-style Transformer over **250 million** text-image pairs by compressing images into discrete visual tokens via a **discrete Variational Autoencoder (dVAE)**, generating coherent images from arbitrary compositional prompts (such as *"an armchair in the shape of an avocado"*). **CLIP** trained paired image and text encoders with a symmetric contrastive loss on **400 million** web image-text pairs (**WebImageText / WIT**), matching a supervised ResNet-50's **76.2%** ImageNet top-1 accuracy **zero-shot** without ever seeing a single ImageNet label—and serving directly as the **reranker** that selects DALL-E's best generated candidates at inference time.

## Original Papers (PDF)

Use the arrows, click the left/right edges of a page, or focus a viewer and press `←` / `→` to read both original ICML 2021 papers.

### DALL-E: Zero-Shot Text-to-Image Generation

Read Ramesh et al.'s [original DALL-E paper](/pdfs/dalle_zero_shot_text_to_image.pdf) ([arXiv mirror](https://arxiv.org/pdf/2102.12092)):

{{< pdf-slides src="/pdfs/dalle_zero_shot_text_to_image.pdf" title="Zero-Shot Text-to-Image Generation (Ramesh et al., 2021)" aspect="17/22" >}}

### CLIP: Learning Transferable Visual Models From Natural Language Supervision

Read Radford et al.'s [original CLIP paper](/pdfs/clip_learning_transferable_visual_models.pdf) ([arXiv mirror](https://arxiv.org/pdf/2103.00020)):

{{< pdf-slides src="/pdfs/clip_learning_transferable_visual_models.pdf" title="Learning Transferable Visual Models From Natural Language Supervision (Radford et al., 2021)" aspect="17/22" >}}

## Simplified in Plain English

Before 2021, computer vision was trapped in two separate silos. Image classifiers (like [AlexNet](/ai/deep-learning/alexnet/) and ResNet) could only recognize a fixed, hand-labeled list of categories—if you trained a model on ImageNet's 1,000 labels, it had no idea what a *"cyberpunk corgi"* or a *"sketch of a banana"* was unless you collected thousands of new labeled examples. Meanwhile, image generators (like GANs) could draw sharp faces or bedrooms, but they fell apart when asked to combine unrelated concepts from an open-ended English sentence.

**DALL-E and CLIP broke both barriers with four complementary ideas:**

1. **Turn images into "visual words" (DALL-E's dVAE):** Predicting raw pixels one by one is prohibitively slow and wastes capacity on tiny imperceptible textures. DALL-E first trains a compressor (a **discrete VAE**) that shrinks every \( 256 \times 256 \) image down to a \( 32 \times 32 \) grid of **1,024 discrete visual tokens**, each picked from an 8,192-word visual dictionary—shrinking the context length by \( 192\times \) without losing recognizable structure.
2. **Write an image like a sentence (DALL-E's 12B Transformer):** Once an image is just 1,024 tokens, DALL-E glues up to **256 text tokens** and **1,024 image tokens** into a single 1,280-token sequence and trains a 12-billion-parameter GPT-style decoder to predict the next token from left to right. At generation time, you feed in a prompt and let the model "autocomplete" the picture one visual token at a time, then decode the grid back into pixels.
3. **Learn a shared map for text and images (CLIP):** Instead of trying to predict every word of a noisy web caption, CLIP plays a massive matching game. Given a batch of **32,768** images and their captions from the internet, CLIP encodes all images with a vision network and all captions with a text Transformer, then trains both networks so matching pairs land close together in the same vector space while all mismatched pairs are pushed apart.
4. **Generate many, keep the best (DALL-E + CLIP Reranking):** Autoregressive generation can be hit-or-miss on a single draw. When generating images for a user prompt, DALL-E samples **512 candidate images**, and **CLIP** acts as an automated judge—scoring how closely each candidate aligns with the prompt text and surfacing the top-ranked results.

Even after diffusion models (DALL-E 2, Imagen, [Stable Diffusion](/ai/deep-learning/stable-diffusion/)) replaced DALL-E 1's autoregressive generator in 2022, **CLIP's shared text-image space** remained the foundational bridge powering modern text-to-image conditioning and multimodal LLMs.

## Why DALL-E & CLIP?

DALL-E and CLIP marked the inflection point where **natural language** replaced fixed class IDs as the universal interface for both **discriminative** and **generative** vision models:

| Paradigm | Representative Models | Supervision Signal | Vocabulary / Domain | Zero-Shot Transfer | Core Capability |
| --- | --- | --- | --- | --- | --- |
| **Supervised CNNs** | [AlexNet](/ai/deep-learning/alexnet/), ResNet | Crowd-labeled class IDs (e.g., ImageNet 1K) | Fixed closed set of categories | None (requires new labeled head) | Closed-set image classification |
| **Domain-Specific GANs** | StyleGAN, DF-GAN, AttnGAN | Adversarial discriminator (+ narrow captions) | Narrow domains (faces, birds, MS-COCO) | Weak on out-of-distribution prompts | High-fidelity single-domain synthesis |
| **Contrastive Vision-Language** | **CLIP (2021)** | **400M web image-text pairs (InfoNCE)** | **Open-vocabulary natural language** | **Strong (76.2% zero-shot ImageNet)** | **Zero-shot classification, retrieval & reranking** |
| **Autoregressive Text-to-Image** | **DALL-E (2021)** | **250M web image-text pairs (ELBO)** | **Open-vocabulary compositional prompts** | **Strong zero-shot synthesis & editing** | **General text-to-image generation** |

## Architecture & Training Pipeline

DALL-E and CLIP solve opposite directions of the vision-language problem using two distinct Transformer-centered designs.

### DALL-E: Two-Stage dVAE + 12B Sparse Autoregressive Transformer

DALL-E decomposes image generation into **Stage 1** (learning a compressed discrete visual vocabulary with a dVAE) and **Stage 2** (modeling the joint distribution over text and image tokens with a 12B-parameter decoder-only Transformer), followed by **CLIP reranking** at inference. Switch between the three pipeline phases below or click any block to inspect its tensor shapes and hyperparameters:

```model-diagram
{
  "title": "DALL-E Two-Stage Generation Pipeline & CLIP Reranking",
  "cols": 5,
  "rows": 2,
  "padTop": 42,
  "padBottom": 26,
  "rowStep": 102,
  "boxHeight": 56,
  "crossEdgeLabel": "Stage 1 codebook & CLIP reranking",
  "defaultVariant": 1,
  "defaultNode": 3,
  "variants": [
    {
      "id": "stage1",
      "label": "Stage 1: dVAE Tokenizer",
      "summary": "Stage 1 · 256×256×3 RGB → 32×32 discrete grid · Codebook K=8,192 · 192× compression · Gumbel-Softmax relaxation",
      "groupLabels": {
        "dvae": "Stage 1: Discrete VAE (Frozen in Stage 2)",
        "ar": "Stage 2: 12B Sparse Transformer (Next Phase)"
      },
      "overrides": {
        "enc": { "sublabel": "ResNet blocks · 8× downsample" },
        "code": { "sublabel": "32×32 grid · K = 8,192" },
        "dec": { "sublabel": "Logit-Laplace pixel decoder" }
      }
    },
    {
      "id": "stage2",
      "label": "Stage 2: 12B Autoregressive Prior",
      "summary": "Stage 2 · 64 layers · d_model=3,968 · 62 heads (d_k=64) · 256 text + 1,024 image tokens · 250M text-image pairs",
      "groupLabels": {
        "dvae": "Stage 1: Frozen dVAE Tokenizer",
        "ar": "Stage 2: 12B Sparse Autoregressive Transformer (64L)"
      },
      "overrides": {
        "txt": { "sublabel": "≤256 BPE tokens (V=16,384)" },
        "tf": { "sublabel": "64L · 62H · Row/Col/Conv Attn" },
        "rerank": { "sublabel": "Used at inference (512 draws)" }
      }
    },
    {
      "id": "infer",
      "label": "Inference: DALL-E + CLIP Reranking",
      "summary": "Inference · Sample N=512 image token grids per prompt → Decode via dVAE → Score & rank top candidates with CLIP",
      "groupLabels": {
        "dvae": "dVAE Pixel Decoder (Active)",
        "ar": "Autoregressive Sampling (N = 512 Candidates)"
      },
      "overrides": {
        "tf": { "sublabel": "Autoregressively sample 1,024 tok" },
        "dec": { "sublabel": "Decode 512 candidate 256×256 imgs" },
        "rerank": { "sublabel": "CLIP cosine score → Top-k output" }
      }
    }
  ],
  "groups": [
    { "id": "dvae", "label": "Stage 1: Discrete VAE Tokenizer", "colStart": 0, "colEnd": 1, "rowStart": 0, "rowEnd": 1 },
    { "id": "ar", "label": "Stage 2: 12B Sparse Transformer", "colStart": 2, "colEnd": 3, "rowStart": 0, "rowEnd": 1 }
  ],
  "nodes": [
    {
      "id": "enc",
      "name": "dVAE Encoder",
      "kind": "input",
      "kindLabel": "Vision",
      "sublabel": "256×256×3 → 32×32",
      "role": "Compresses raw RGB images by 8× spatially into a 32×32 grid of categorical logits",
      "col": 0,
      "row": 0,
      "w": 154,
      "metrics": [
        ["Input Resolution", "256 × 256 × 3 RGB pixels (196,608 values)"],
        ["Downsampling", "8× spatial reduction via residual conv blocks"],
        ["Compression Ratio", "192× fewer context positions (196,608 → 1,024)"],
        ["Relaxation", "Gumbel-Softmax annealing (τ: 1.0 → 1/16)"]
      ]
    },
    {
      "id": "code",
      "name": "Visual Codebook",
      "kind": "embed",
      "kindLabel": "Tokens",
      "sublabel": "1,024 tokens (K=8,192)",
      "role": "Maps each 32×32 spatial patch to one of 8,192 discrete visual token IDs",
      "col": 1,
      "row": 0,
      "w": 154,
      "metrics": [
        ["Grid Size", "32 × 32 = 1,024 discrete image tokens"],
        ["Vocabulary Size", "K = 8,192 visual symbols"],
        ["KL Regularizer", "β = 6.6 against uniform categorical prior"],
        ["Stage 2 Status", "Frozen while training the 12B Transformer"]
      ]
    },
    {
      "id": "txt",
      "name": "Text BPE Tokens",
      "kind": "embed",
      "kindLabel": "Text",
      "sublabel": "≤256 BPE (V=16,384)",
      "role": "Lowercased byte-pair encoded caption prepended before visual tokens",
      "col": 2,
      "row": 0,
      "w": 154,
      "metrics": [
        ["Max Length", "256 BPE tokens (padded with position-specific tokens)"],
        ["Text Vocabulary", "16,384 lowercased BPE tokens"],
        ["Joint Sequence", "256 text + 1,024 image = 1,280 total tokens"],
        ["Loss Weighting", "1/8 weight on text NLL, 7/8 weight on image NLL"]
      ]
    },
    {
      "id": "tf",
      "name": "12B Sparse Decoder",
      "kind": "attn",
      "kindLabel": "Transformer",
      "sublabel": "64L · 62H · d=3,968",
      "role": "Causal decoder-only Transformer with factorized row, column, and convolutional attention",
      "col": 3,
      "row": 0.5,
      "w": 158,
      "metrics": [
        ["Parameters", "12 billion (64 layers, 62 heads × 64d = 3,968)"],
        ["Sparse Attention", "3 masks: row, column, and 11×11 conv (1 conv per 4 layers)"],
        ["Training Data", "250M text-image pairs (Conceptual Captions, YFCC100M, web)"],
        ["Optimization", "430K updates, batch 1,024, FP16 + PowerSGD compression"]
      ]
    },
    {
      "id": "dec",
      "name": "dVAE Decoder",
      "kind": "ffn",
      "kindLabel": "Decoder",
      "sublabel": "32×32 → 256×256 RGB",
      "role": "Reconstructs continuous 256×256 RGB pixels from generated 32×32 visual tokens",
      "col": 1,
      "row": 1,
      "w": 154,
      "metrics": [
        ["Reconstruction Loss", "Bounded logit-Laplace distribution over [0, 1] pixels"],
        ["Output Resolution", "256 × 256 × 3 RGB image"],
        ["Trade-off", "Slight high-frequency blur in exchange for 192× shorter sequences"]
      ]
    },
    {
      "id": "rerank",
      "name": "CLIP Reranker",
      "kind": "output",
      "kindLabel": "Inference",
      "sublabel": "Rank 512 → Top-k",
      "role": "Scores each decoded candidate against the prompt using CLIP cosine similarity",
      "col": 4,
      "row": 0.5,
      "w": 152,
      "metrics": [
        ["Sample Pool", "Up to 512 candidate images generated per prompt"],
        ["Scoring Metric", "CLIP dot product between normalized image & text embeddings"],
        ["Impact", "Substantially improves prompt adherence & visual coherence"]
      ]
    }
  ],
  "edges": [
    { "from": "enc", "to": "code", "type": "solid", "label": "8×" },
    { "from": "code", "to": "tf", "type": "solid", "label": "1,024 img" },
    { "from": "txt", "to": "tf", "type": "solid", "label": "256 txt" },
    { "from": "tf", "to": "dec", "type": "cross", "curve": 40, "label": "sampled z" },
    { "from": "dec", "to": "rerank", "type": "solid", "label": "512 imgs" },
    { "from": "txt", "to": "rerank", "type": "skip", "curve": -42, "label": "prompt" }
  ]
}
```

#### Key Engineering Details in DALL-E

- **Factorized 2D Sparse Attention:** Full self-attention over 1,280 tokens across 64 layers was memory-intensive on 16 GB V100 GPUs. DALL-E alternates three sparse causal attention patterns over the \( 32 \times 32 \) image grid—**row attention**, **column attention**, and **convolutional attention**—while allowing every image token to attend to all 256 text tokens.
- **FP16 Stability & PowerSGD:** Training a 12B model in FP16 with large batch size (1,024) required per-resblock gradient scaling to prevent underflow, and **PowerSGD** low-rank gradient compression reduced inter-node communication bandwidth by roughly **85%** across V100 clusters.

---

### CLIP: Dual-Encoder Contrastive Pre-training & Zero-Shot Classification

CLIP replaces generative caption prediction with a **contrastive** objective: predicting *which* of \( N \) captions in a minibatch belongs to *which* of \( N \) images. This simpler discriminative task proved **4× more compute-efficient** than predicting exact caption words autoregressively. Toggle between CLIP's backbone variants (**ResNet-50**, **ViT-B/32**, and **ViT-L/14@336px**) below:

```model-diagram
{
  "title": "CLIP Dual-Encoder Contrastive Pre-training & Zero-Shot Inference",
  "cols": 5,
  "rows": 2,
  "padTop": 42,
  "padBottom": 26,
  "rowStep": 102,
  "boxHeight": 56,
  "crossEdgeLabel": "Zero-shot prompt classifier branch",
  "defaultVariant": 2,
  "defaultNode": 3,
  "variants": [
    {
      "id": "rn50",
      "label": "ResNet-50 (102M)",
      "summary": "CLIP RN50 · Modified ResNet-50 (anti-aliased blur pool + attention pooling) · d=1,024 · 59.6% zero-shot ImageNet",
      "groupLabels": {
        "enc": "Dual Encoders (RN50 Vision + 12L Text)",
        "align": "Shared Multimodal Space (d = 1,024)"
      },
      "overrides": {
        "img_enc": { "sublabel": "ResNet-50 + AttnPool" },
        "proj": { "sublabel": "Linear → L2 Norm (d=1,024)" },
        "zs": { "sublabel": "59.6% zero-shot ImageNet" }
      }
    },
    {
      "id": "vitb32",
      "label": "ViT-B/32 (151M)",
      "summary": "CLIP ViT-B/32 · 12-layer Vision Transformer (32×32 patches) · d=512 · 63.2% zero-shot ImageNet · 3× faster than RN50",
      "groupLabels": {
        "enc": "Dual Encoders (ViT-B/32 + 12L Text)",
        "align": "Shared Multimodal Space (d = 512)"
      },
      "overrides": {
        "img_enc": { "sublabel": "ViT-B/32 (12L · 768d)" },
        "proj": { "sublabel": "Linear → L2 Norm (d=512)" },
        "zs": { "sublabel": "63.2% zero-shot ImageNet" }
      }
    },
    {
      "id": "vitl14",
      "label": "ViT-L/14@336px (428M)",
      "summary": "CLIP ViT-L/14@336px · 24L Vision Transformer (304M) + 12L Text (123M) · d=768 · 256 V100s (12d) · 76.2% zero-shot ImageNet",
      "groupLabels": {
        "enc": "Dual Encoders (ViT-L/14 + 12L Text)",
        "align": "Shared Multimodal Space (d = 768)"
      },
      "overrides": {
        "img_enc": { "sublabel": "ViT-L/14 (24L · 1,024d)" },
        "proj": { "sublabel": "Linear → L2 Norm (d=768)" },
        "zs": { "sublabel": "76.2% zero-shot ImageNet" }
      }
    }
  ],
  "groups": [
    { "id": "enc", "label": "Dual Modality Encoders", "colStart": 1, "colEnd": 1, "rowStart": 0, "rowEnd": 1 },
    { "id": "align", "label": "Contrastive Alignment & Loss", "colStart": 2, "colEnd": 3, "rowStart": 0, "rowEnd": 1 }
  ],
  "nodes": [
    {
      "id": "img_in",
      "name": "Image Batch",
      "kind": "input",
      "kindLabel": "Vision",
      "sublabel": "N = 32,768 images",
      "role": "Minibatch of N raw web images sampled from 400M WebImageText pairs",
      "col": 0,
      "row": 0,
      "w": 148,
      "metrics": [
        ["Dataset", "WebImageText (WIT) — 400M (image, text) pairs"],
        ["Batch Size", "N = 32,768 pairs per step (large batch = rich negatives)"],
        ["Augmentation", "Random square crop only (no heavy color jitter)"]
      ]
    },
    {
      "id": "txt_in",
      "name": "Text Batch",
      "kind": "input",
      "kindLabel": "Text",
      "sublabel": "N captions (≤77 BPE)",
      "role": "Paired natural-language captions or zero-shot class prompt templates",
      "col": 0,
      "row": 1,
      "w": 148,
      "metrics": [
        ["Tokenizer", "Lowercased BPE (49,152 vocab, max 77 tokens)"],
        ["Delimiters", "Bracketed with [SOS] and [EOS] tokens"],
        ["Zero-Shot Prompts", "Ensemble of templates like \"A photo of a {label}.\""]
      ]
    },
    {
      "id": "img_enc",
      "name": "Image Encoder",
      "kind": "attn",
      "kindLabel": "Vision",
      "sublabel": "ViT-L/14 (24L · 1,024d)",
      "role": "Extracts a dense visual representation from each input image",
      "col": 1,
      "row": 0,
      "w": 156,
      "metrics": [
        ["Architectures", "5 modified ResNets (RN50→RN50x64) & 3 ViTs (B/32, B/16, L/14)"],
        ["ViT Pre-Norm", "Added LayerNorm to combined patch + position embeddings"],
        ["336px Fine-tune", "1 extra epoch at 336×336 resolution (+0.9% ImageNet)"]
      ]
    },
    {
      "id": "txt_enc",
      "name": "Text Encoder",
      "kind": "attn",
      "kindLabel": "Text",
      "sublabel": "12L Causal Transformer",
      "role": "GPT-2-style causal Transformer taking the [EOS] hidden state as text embedding",
      "col": 1,
      "row": 1,
      "w": 156,
      "metrics": [
        ["Architecture", "12 layers, 512–768 width, 8–12 attention heads"],
        ["Pooling", "Final layer activation at the [EOS] token"],
        ["Masking", "Causal self-attention (keeps compatibility with LM pre-training)"]
      ]
    },
    {
      "id": "proj",
      "name": "Projection + L2 Norm",
      "kind": "norm",
      "kindLabel": "Shared Space",
      "sublabel": "Linear → Unit Sphere",
      "role": "Projects both modalities into a common dimension d and normalizes to unit length",
      "col": 2,
      "row": 0.5,
      "w": 156,
      "metrics": [
        ["Projection", "Learned linear maps W_i and W_t (no nonlinear MLP head)"],
        ["Normalization", "u_i = I_i / ||I_i||_2, v_j = T_j / ||T_j||_2"],
        ["Temperature", "Learned scalar logit scale exp(τ), clamped ≤ 100"]
      ]
    },
    {
      "id": "sim",
      "name": "N×N Cosine Matrix",
      "kind": "gate",
      "kindLabel": "Contrastive",
      "sublabel": "Symmetric InfoNCE",
      "role": "Maximizes diagonal cosine similarity of N true pairs vs. N²−N negatives",
      "col": 3,
      "row": 0.5,
      "w": 156,
      "metrics": [
        ["Matrix Size", "32,768 × 32,768 = ~1.07 billion pairs per step"],
        ["Positives", "N diagonal entries (i = j)"],
        ["Negatives", "N² − N off-diagonal mismatched pairs (i ≠ j)"],
        ["Loss", "Average of image→text and text→image cross-entropy"]
      ]
    },
    {
      "id": "zs",
      "name": "Zero-Shot Classifier",
      "kind": "output",
      "kindLabel": "Inference",
      "sublabel": "76.2% zero-shot ImageNet",
      "role": "Synthesizes linear classifier weights on the fly from text descriptions of any classes",
      "col": 4,
      "row": 0.5,
      "w": 156,
      "metrics": [
        ["Mechanism", "Embed K class prompts → cosine similarity with query image"],
        ["Prompt Ensembling", "Averaging 80 ImageNet templates adds +3.5% accuracy"],
        ["Transfer", "Matches supervised ResNet-50 without a single ImageNet label"]
      ]
    }
  ],
  "edges": [
    { "from": "img_in", "to": "img_enc", "type": "solid" },
    { "from": "txt_in", "to": "txt_enc", "type": "solid" },
    { "from": "img_enc", "to": "proj", "type": "solid", "label": "I_f" },
    { "from": "txt_enc", "to": "proj", "type": "solid", "label": "T_f" },
    { "from": "proj", "to": "sim", "type": "solid", "label": "u·v^T" },
    { "from": "sim", "to": "zs", "type": "cross", "label": "argmax_k" }
  ]
}
```

## Mathematical Formulation

### 1. DALL-E's Variational Lower Bound (ELBO)

DALL-E models the joint likelihood \( p_{\theta,\psi}(x, y, z) = p_\theta(x \mid y, z)\,p_\psi(y, z) \) over an RGB image \( x \), its text caption \( y \), and discrete visual tokens \( z \in \{1,\dots,K\}^{32\times 32} \) (with \( K = 8{,}192 \)) by maximizing the evidence lower bound (ELBO):

$$
\ln p_{\theta,\psi}(x, y) \;\ge\; \mathbb{E}_{z \sim q_\phi(z \mid x)} \Big[ \ln p_\theta(x \mid y, z) \;-\; \beta\, D_{\mathrm{KL}}\!\big(q_\phi(y, z \mid x) \,\|\, p_\psi(y, z)\big) \Big]
$$

Optimization splits cleanly into two stages:

- **Stage 1 (dVAE):** Fix \( p_\psi \) to a uniform categorical prior over the \( K = 8{,}192 \) visual tokens and train the encoder \( q_\phi(z \mid x) \) and decoder \( p_\theta(x \mid z) \) using the **Gumbel-Softmax** relaxation so gradients flow through discrete token choices.
- **Stage 2 (12B Autoregressive Prior):** Freeze \( \phi \) and \( \theta \), sample token grids \( z \sim q_\phi(z \mid x) \), and maximize the log-likelihood of the joint sequence \( p_\psi(y, z) = \prod_{t=1}^{T_{\text{text}}} p_\psi(y_t \mid y_{<t}) \prod_{s=1}^{1024} p_\psi(z_s \mid y, z_{<s}) \) with a causal sparse Transformer.

### 2. CLIP's Symmetric InfoNCE Contrastive Objective

Given a minibatch of \( N = 32{,}768 \) paired images and captions \( \{(x_i, t_i)\}_{i=1}^{N} \), CLIP computes \( L_2 \)-normalized image embeddings \( u_i \in \mathbb{R}^d \) and text embeddings \( v_j \in \mathbb{R}^d \), then forms the temperature-scaled cosine similarity matrix:

$$
s_{i,j} = \exp(\tau) \cdot (u_i^{\top} v_j)
$$

where \( \tau \) is a learnable log-temperature scalar (clamped so \( \exp(\tau) \le 100 \) to prevent training instability). CLIP minimizes the average of the row-wise (image-to-text) and column-wise (text-to-image) cross-entropy losses:

$$
\mathcal{L}_{\text{img}\to\text{txt}} = -\frac{1}{N} \sum_{i=1}^{N} \ln \frac{\exp(s_{i,i})}{\sum_{j=1}^{N} \exp(s_{i,j})},
\qquad
\mathcal{L}_{\text{txt}\to\text{img}} = -\frac{1}{N} \sum_{j=1}^{N} \ln \frac{\exp(s_{j,j})}{\sum_{i=1}^{N} \exp(s_{i,j})}
$$

$$
\mathcal{L}_{\text{CLIP}} = \frac{1}{2}\big(\mathcal{L}_{\text{img}\to\text{txt}} + \mathcal{L}_{\text{txt}\to\text{img}}\big)
$$

### 3. Zero-Shot Classification & DALL-E Reranking

At inference time, CLIP turns any list of \( C \) arbitrary text labels \( \{c_1, \dots, c_C\} \) into classifier weights by embedding prompt templates such as `"A photo of a {label}."` into normalized vectors \( \{v_{c_1}, \dots, v_{c_C}\} \). For a query image embedding \( u \), class probabilities are simply a softmax over cosine similarities:

$$
P(y = c_k \mid x) = \frac{\exp\!\big(\exp(\tau)\cdot u^{\top} v_{c_k}\big)}{\sum_{m=1}^{C} \exp\!\big(\exp(\tau)\cdot u^{\top} v_{c_m}\big)}
$$

For **DALL-E + CLIP reranking**, the same dot product \( u_m^{\top} v_{\text{prompt}} \) ranks \( M = 512 \) candidate images \( \{x_1, \dots, x_M\} \) sampled from DALL-E against the single input prompt \( v_{\text{prompt}} \), selecting the images with the highest semantic alignment.

## Key Results & Benchmarks

### DALL-E: Zero-Shot Text-to-Image Generation

Without ever training directly on MS-COCO captions, DALL-E beat domain-specific GANs trained *directly* on MS-COCO in human evaluations and achieved competitive zero-shot FID:

| Evaluation Metric | Comparison / Baseline | DALL-E (12B, Zero-Shot) Result |
| --- | --- | --- |
| **Human Eval — Realism (MS-COCO)** | vs. DF-GAN (trained on MS-COCO) | **90.0%** preferred DALL-E |
| **Human Eval — Caption Matching (MS-COCO)** | vs. DF-GAN (trained on MS-COCO) | **93.3%** preferred DALL-E |
| **MS-COCO Zero-Shot FID (30K)** | Best of 512 samples (CLIP reranked) | **~27.5** raw (**~17.9** with blur radius 1 matching dVAE) |
| **Emergent Capabilities** | Zero-shot (no task supervision) | Image-to-image translation (sketch → photo), viewpoint control, style transfer, anthropomorphized objects |

### CLIP: Zero-Shot Transfer & Distribution-Shift Robustness

CLIP's headline result was not just matching supervised ImageNet accuracy zero-shot, but closing up to **75% of the robustness gap** on **natural distribution shifts** where standard ImageNet-trained models collapse:

| Benchmark | Supervised ResNet-50 (1.28M ImageNet labels) | Zero-Shot CLIP ViT-L/14@336px (0 ImageNet labels) | Delta |
| --- | --- | --- | --- |
| **ImageNet (Validation)** | 76.1% | **76.2%** | +0.1% |
| **ImageNet-V2** | 63.4% | **70.1%** | **+6.7%** |
| **ImageNet-R (Renditions)** | 36.1% | **88.9%** | **+52.8%** |
| **ImageNet-A (Adversarial)** | 0.0% | **77.2%** | **+77.2%** |
| **ImageNet-Sketch** | 24.1% | **60.2%** | **+36.1%** |
| **ObjectNet** | 35.9% | **72.3%** | **+36.4%** |

Because supervised ImageNet models overfit to ImageNet's specific photographic conventions and label taxonomy, their accuracy plummets on sketches, art renditions, or unusual viewpoints. CLIP's natural-language supervision across 400M diverse web images learns far more invariant visual concepts.

## Training Compute & Cost

Both models were trained on **NVIDIA V100** clusters in late 2020 / early 2021, placing them in the mid-six-figure to ~$1M cloud-equivalent regime—substantially cheaper than [GPT-3 (175B)](/ai/llms-and-agents/gpt-3/), yet orders of magnitude larger than earlier vision models like [AlexNet](/ai/deep-learning/alexnet/):

| Model | Parameters | Hardware | Wall-Clock Time | GPU-Hours | Compute / Scale | Est. Cloud-Equivalent Cost | Basis |
| --- | --- | --- | --- | --- | --- | --- | --- |
| **CLIP (ViT-L/14)** | 428M (304M vision + 123M text) | 256 × NVIDIA V100 | **12 days** (288 hrs) | **73,728** | 400M pairs (32 epochs) | **~$185K** ($150K–$220K) | Reported hardware & days (Radford et al., 2021) |
| **CLIP (RN50x64)** | ~623M | 592 × NVIDIA V100 | **18 days** (432 hrs) | **255,744** | 400M pairs (32 epochs) | **~$640K** ($510K–$770K) | Reported hardware & days (Radford et al., 2021) |
| **DALL-E (12B)** | 12B | 1,024 × NVIDIA V100 (16 GB) | ~13 days (~320 hrs, est.) | ~328K (est.) | ~564B tokens · \( \approx 4.7 \times 10^{22} \) FLOPs | **~$800K** ($500K–$1.2M) | Reported GPUs & 430K updates + Epoch AI FLOPs est. |

- **What is directly reported vs. estimated:** Radford et al. explicitly reported the exact GPU counts and wall-clock durations for CLIP's largest Vision Transformer (**256 V100s × 12 days**) and largest ResNet (**592 V100s × 18 days**)—also showing that ViT-L/14 matched or beat RN50x64 at roughly **3.5× less compute**. Ramesh et al. reported DALL-E's cluster (**1,024 × 16 GB V100s**), batch size (**1,024**), and **430,000 updates** (spanning \( \approx 564\text{B} \) text+image tokens) but did not publish exact wall-clock days; the GPU-hour and cost range above is derived from Epoch AI's \( \approx 4.7 \times 10^{22} \) FLOPs estimate at typical V100 FP16 utilization (~30–40% MFU) and 2021 V100 cloud pricing ($2.00–$3.00/GPU-hr).
- Both **CLIP (ViT-L/14)** and **DALL-E (12B)** are plotted alongside historical vision and frontier LLM runs on the [Cost of Training](/ai/llms-and-agents/cost-of-training/) page.

## Limitations & Lasting Impact

### Known Limitations

- **DALL-E (1):**
  - **Slow autoregressive sampling:** Generating 1,024 tokens sequentially—multiplied by 512 candidates for CLIP reranking—was computationally expensive compared to parallel/iterative latent diffusion.
  - **Compression blur & compositional failure modes:** The 8× dVAE bottleneck introduced soft textures, and the 12B Transformer frequently failed on exact object counts, spatial relations (*"left of"* vs. *"right of"*), and binding attributes to multiple objects.
- **CLIP:**
  - **Systematic blind spots:** Zero-shot CLIP struggled on fine-grained differentiation (car models, flower species), abstract counting tasks (CLEVR), and out-of-distribution domains poorly represented in web alt-text (such as satellite imagery, medical scans, or raw MNIST digits—where ViT-L/14 scored only ~88% vs. >99% for simple supervised CNNs).
  - **Web-scale biases:** Uncurated internet alt-text encoded demographic and social stereotypes that required careful auditing and filtering in downstream deployments.

### Lasting Architectural Legacy

While **DALL-E 1's** autoregressive dVAE architecture was quickly superseded in 2022 by **diffusion models** (**DALL-E 2**, **Imagen**, **Midjourney**, and **[Stable Diffusion](/ai/deep-learning/stable-diffusion/)**), the January 2021 pair reshaped the entire multimodal field:

1. **CLIP became universal multimodal glue:** [Stable Diffusion](/ai/deep-learning/stable-diffusion/) v1 used a frozen **CLIP ViT-L/14** text encoder to condition latent diffusion; DALL-E 2 inverted CLIP image embeddings via a diffusion prior; and open-weight vision-language LLMs (such as **LLaVA**) paired frozen CLIP vision encoders directly with Llama-family decoders.
2. **Proof of zero-shot multimodality at scale:** Together with [GPT-3](/ai/llms-and-agents/gpt-3/), DALL-E and CLIP established that web-scale pre-training transfers across modalities—paving the road directly to unified multimodal frontier models like [GPT-4](/ai/llms-and-agents/gpt-4/).

## References & Provenance

| Type | Source | Link |
| --- | --- | --- |
| **Canonical Paper (DALL-E)** | Ramesh et al., *Zero-Shot Text-to-Image Generation* (ICML 2021, arXiv:2102.12092) | [arXiv Abstract](https://arxiv.org/abs/2102.12092) · [arXiv PDF](https://arxiv.org/pdf/2102.12092) |
| **Canonical Paper (CLIP)** | Radford et al., *Learning Transferable Visual Models From Natural Language Supervision* (ICML 2021, arXiv:2103.00020) | [arXiv Abstract](https://arxiv.org/abs/2103.00020) · [arXiv PDF](https://arxiv.org/pdf/2103.00020) |
| **Local Viewer Copies** | Repository static PDFs (DALL-E & CLIP) | [DALL-E PDF](/pdfs/dalle_zero_shot_text_to_image.pdf) · [CLIP PDF](/pdfs/clip_learning_transferable_visual_models.pdf) |
| **Official Announcements** | OpenAI Research Blogs (Jan 5, 2021) | [DALL-E Blog](https://openai.com/index/dall-e/) · [CLIP Blog](https://openai.com/index/clip/) |
| **Official Code** | OpenAI GitHub Repositories (dVAE & CLIP) | [openai/DALL-E](https://github.com/openai/DALL-E) · [openai/CLIP](https://github.com/openai/CLIP) |
| **Related Site Pages** | Prerequisite & successor architectures | [AlexNet](/ai/deep-learning/alexnet/) · [Transformer](/ai/deep-learning/attention-is-all-you-need/) · [Stable Diffusion](/ai/deep-learning/stable-diffusion/) · [GPT-3](/ai/llms-and-agents/gpt-3/) · [GPT-4](/ai/llms-and-agents/gpt-4/) · [Deep Learning Timeline](/ai/deep-learning/timeline/) · [Cost of Training](/ai/llms-and-agents/cost-of-training/) |
