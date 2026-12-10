---
title: "Stable Diffusion: High-Resolution Image Synthesis with Latent Diffusion Models"
linkTitle: "(2022) Stable Diffusion"
weight: 2022
date: 2026-12-09
description: "Technical summary of Latent Diffusion Models (Rombach et al., CVPR 2022) and Stable Diffusion v1—moving denoising diffusion into a 48x-compressed VAE latent space with cross-attention CLIP text conditioning and open-weight consumer-GPU inference."
domains:
  - "AI"
tags:
  - "deep-learning"
  - "computer-vision"
  - "multimodal"
  - "diffusion"
  - "architectures"
  - "open-weights"
timeline:
  id: "stable-diffusion-2022"
  timelines:
    - "deep-learning"
  date: "2022-08"
  display_date: "Aug 2022"
  era: "Transformers & Foundation Models"
  milestone: "Stable Diffusion (Latent Diffusion Models)"
  builds_on:
    - "ddpm-2020"
    - "dalle-clip-2021"
    - "transformer-2017"
    - "resnet-2015"
training_cost:
  id: "stable-diffusion-1-4-2022"
  name: "Stable Diffusion v1.4"
  organization: "CompVis / Stability AI / Runway"
  year: 2022
  date: "2022-08"
  category: "Vision"
  parameters: "1.06B (860M U-Net + 123M CLIP + 84M VAE)"
  gpus: 256
  hardware: "NVIDIA A100 40GB"
  wall_hours: 586
  gpu_hours: 150000
  cost_usd: 600000
  cost_low_usd: 300000
  cost_high_usd: 600000
  cost_basis: "150,000 A100 40GB GPU-hrs on AWS (32x8 A100 cluster) reported by Stability AI (~$600K at 2022 AWS on-demand rates; ~$300K-$600K across reserved/on-demand pricing)"
  estimate_type: "reported"
  tokens: null
  dataset: "LAION-2B-en -> LAION-High-Resolution -> LAION-Aesthetics v2 5+"
  source: "Rombach et al. (CVPR 2022, arXiv:2112.10752); CompVis/stable-diffusion-v1-4 model card"
---

In December 2021, Robin Rombach, Andreas Blattmann, Dominik Lorenz, Patrick Esser, and Björn Ommer (the **CompVis** group at **LMU Munich** and **Runway**) introduced **Latent Diffusion Models (LDMs)** in [*High-Resolution Image Synthesis with Latent Diffusion Models*](https://arxiv.org/abs/2112.10752) (arXiv `2112.10752`; **CVPR 2022**; [arXiv PDF](https://arxiv.org/pdf/2112.10752), [local PDF](/pdfs/stable_diffusion_latent_diffusion_models.pdf)). Eight months later, in August 2022, CompVis, **Stability AI**, and **Runway** scaled that architecture on subsets of **LAION-5B** and released **Stable Diffusion v1** (**v1.1–v1.4**, followed by Runway's **v1.5**)—making high-resolution, open-vocabulary text-to-image synthesis freely downloadable and runnable on a single consumer GPU.

Prior pixel-space diffusion models (such as **DDPM** and **ADM**) achieved state-of-the-art sample quality but spent most of their parameters and compute modeling imperceptible high-frequency pixel detail, requiring hundreds of GPU-days to train and minutes per batch to sample. **Latent Diffusion** decouples **perceptual compression** from **semantic generation**: a pre-trained **AutoencoderKL (VAE)** first shrinks a \( 512 \times 512 \times 3 \) RGB image by **\( 48\times \)** into a continuous \( 64 \times 64 \times 4 \) latent tensor, and an **860M-parameter denoising U-Net** performs iterative diffusion exclusively inside that compact latent space, steered by a frozen **123M-parameter [CLIP](/ai/deep-learning/dalle-and-clip/) ViT-L/14** text encoder via **cross-attention**.

## Original Paper (PDF)

Use the arrows, click the left/right edges of a page, or focus the viewer and press `←` / `→` to read Rombach et al.'s [original CVPR 2022 paper](/pdfs/stable_diffusion_latent_diffusion_models.pdf) ([arXiv mirror](https://arxiv.org/pdf/2112.10752)):

{{< pdf-slides src="/pdfs/stable_diffusion_latent_diffusion_models.pdf" title="High-Resolution Image Synthesis with Latent Diffusion Models (Rombach et al., 2022)" aspect="17/22" >}}

## Simplified in Plain English

Before Stable Diffusion, high-resolution diffusion models had a brutal bottleneck: they tried to remove random noise from every single pixel of a large image over hundreds of steps. A \( 512 \times 512 \) color picture has **786,432 pixel values**, and most of those bits encode tiny textures our eyes barely notice—so training required massive datacenter clusters and running the model at home was out of reach.

**Stable Diffusion solved this with four complementary ideas:**

1. **Compress the picture before painting (Perceptual VAE):** Instead of working directly on raw pixels, Stable Diffusion first passes images through a pre-trained compressor (a **Variational Autoencoder**) that shrinks a \( 512 \times 512 \times 3 \) photo down to a tiny \( 64 \times 64 \times 4 \) summary grid—**48× fewer numbers**—while preserving all the layout, objects, lighting, and style. Once generation finishes, the VAE's decoder expands that compact grid back into a crisp full-resolution image.
2. **Sculpt images by removing static (Latent Denoising U-Net):** To create a new image, the model starts with a \( 64 \times 64 \times 4 \) block of pure random noise and hands it to an **860M-parameter U-Net**. Across 20 to 50 quick steps, the U-Net predicts what noise is hiding in the canvas and subtracts a slice of it, gradually sculpting coherent shapes and textures out of static.
3. **Steer the brush with words (Frozen CLIP + Cross-Attention):** To follow an English prompt like *"a watercolor painting of an astronaut riding a horse"*, Stable Diffusion feeds your text through OpenAI's frozen **[CLIP](/ai/deep-learning/dalle-and-clip/) text encoder**, turning the sentence into rich meaning vectors. Inside the U-Net, **cross-attention** layers let every region of the emerging picture ask the text prompt *"what should I look like here?"* at every denoising step.
4. **Turn up prompt adherence on demand (Classifier-Free Guidance):** At each step, the U-Net makes two noise predictions—one guided by your prompt and one with an empty prompt—and pushes the result further along the difference between the two. Adjusting a single **guidance scale** knob lets users trade off creative variety against strict prompt fidelity without retraining the model.

By moving diffusion into a compressed latent space and pairing it with open weights, Stable Diffusion shrank generative image synthesis from a closed cloud API into a ~4 GB checkpoint that anyone could run locally in seconds on an 8–10 GB consumer GPU.

## Why Latent Diffusion?

Latent Diffusion resolved the three-way trade-off between **sample quality**, **open-vocabulary controllability**, and **compute efficiency** that constrained earlier generative vision paradigms:

| Paradigm | Representative Models | Operating Space | Conditioning Mechanism | Strengths | Core Limitation |
| --- | --- | --- | --- | --- | --- |
| **GANs** | BigGAN, StyleGAN2/3 | Direct latent \( \to \) pixel generator | Class embeddings / narrow text | Single-pass fast inference; sharp textures | Mode collapse; unstable training; weak open-domain text fidelity |
| **Autoregressive Visual Tokens** | [DALL-E (12B)](/ai/deep-learning/dalle-and-clip/), VQGAN | Discrete codebook tokens (\( 32 \times 32 \)) | Prepended BPE text tokens | Compositional open-vocabulary prompts | Slow sequential decoding; requires 512-sample CLIP reranking |
| **Pixel-Space Diffusion** | DDPM, ADM, GLIDE, Imagen | Full RGB pixel space (+ cascaded upsamplers) | Classifier / classifier-free guidance | Mode-covering likelihood; top fidelity | Prohibitive training & sampling cost (150–1,000+ V100-days) |
| **Latent Diffusion (LDM / SD v1)** | **LDM-KL-8, Stable Diffusion v1.4** | **Continuous \( f=8 \) VAE latent (\( 64 \times 64 \times 4 \))** | **General cross-attention (CLIP ViT-L/14)** | **48× smaller canvas; consumer-GPU inference; general multi-modal conditioning** | **VAE micro-detail bottleneck (tiny text, hands); 77-token CLIP cap** |

## Architecture & Training Pipeline

Stable Diffusion composes three modular neural networks—a **perceptual autoencoder (VAE)**, a **time- and text-conditioned denoising U-Net**, and a **frozen text encoder**—trained in two decoupled stages.

### End-to-End Latent Diffusion Pipeline

Switch between **Stage 1 (VAE Compression)**, **Stage 2 (Latent Diffusion Training)**, **Inference (Text-to-Image + CFG)**, and **LDM Paper vs. SD v1.4** below, or click any block to inspect its tensor shapes and parameter counts:

```model-diagram
{
  "title": "Stable Diffusion (Latent Diffusion Model) End-to-End Pipeline",
  "cols": 5,
  "rows": 2,
  "padTop": 42,
  "padBottom": 26,
  "rowStep": 106,
  "boxHeight": 56,
  "crossEdgeLabel": "Cross-attention conditioning & CFG",
  "defaultVariant": 2,
  "defaultNode": 3,
  "variants": [
    {
      "id": "stage1",
      "label": "Stage 1: Perceptual VAE",
      "summary": "Stage 1 · 512×512×3 RGB → 64×64×4 latent (f=8, 48× compression) · L1 + LPIPS + PatchGAN + KL-reg (10⁻⁶) · 84M params",
      "groupLabels": {
        "vae": "Stage 1: AutoencoderKL (Active Training)",
        "diff": "Stage 2: Latent Diffusion (Trained Next)"
      },
      "overrides": {
        "enc": { "sublabel": "8× spatial downsample (34M)" },
        "lat": { "sublabel": "64×64×4 · KL weight 10⁻⁶" },
        "dec": { "sublabel": "L1 + LPIPS + PatchGAN (49M)" },
        "unet": { "sublabel": "Inactive during Stage 1" }
      }
    },
    {
      "id": "stage2",
      "label": "Stage 2: Latent Diffusion",
      "summary": "Stage 2 · Freeze VAE & CLIP · Add Gaussian noise ε at step t ∈ [1,1000] · Train 860M U-Net to predict ε (MSE loss) · 10% text drop",
      "groupLabels": {
        "vae": "Frozen VAE Encoder (Pixel → Latent)",
        "diff": "Stage 2: Noise-Prediction U-Net (Active Training)"
      },
      "overrides": {
        "enc": { "sublabel": "Frozen · Encode x → z₀" },
        "lat": { "sublabel": "Forward noise: z_t = √ᾱ_t z₀ + √(1-ᾱ_t) ε" },
        "unet": { "sublabel": "860M U-Net · Predict ε_θ(z_t, t, c)" },
        "dec": { "sublabel": "Bypassed during training" }
      }
    },
    {
      "id": "infer",
      "label": "Inference: Text-to-Image",
      "summary": "Inference · Sample z_T ~ N(0,I) · 20–50 DDIM/PLMS steps with CFG (s=7.5) · Single VAE Decode → 512×512×3 RGB (~2–5s on 1 GPU)",
      "groupLabels": {
        "vae": "Frozen VAE Decoder (Final Step Only)",
        "diff": "Iterative Latent Denoising Loop (T = 20–50 steps)"
      },
      "overrides": {
        "enc": { "sublabel": "Bypassed (img2img only)" },
        "lat": { "sublabel": "Init z_T ~ N(0, I) · 64×64×4" },
        "unet": { "sublabel": "860M U-Net × 2 (CFG cond/uncond)" },
        "dec": { "sublabel": "1× decode z₀ → 512×512 RGB" }
      }
    },
    {
      "id": "compare",
      "label": "Paper LDM-KL-8 vs. SD v1.4",
      "summary": "LDM-KL-8 (1.45B, trainable BERT encoder, LAION-400M) vs. SD v1.4 (1.06B total: 860M U-Net + frozen 123M CLIP ViT-L/14 + 84M VAE)",
      "groupLabels": {
        "vae": "Perceptual Autoencoder (f = 8, KL-reg)",
        "diff": "SD v1.4 Diffusion Backbone (860M U-Net)"
      },
      "overrides": {
        "clip": { "sublabel": "SD v1: Frozen CLIP ViT-L/14 (123M)" },
        "unet": { "sublabel": "SD v1: 860M (vs. LDM-KL-8 ~870M)" },
        "sched": { "sublabel": "DDIM / PLMS / DPM-Solver" }
      }
    }
  ],
  "groups": [
    { "id": "vae", "label": "Perceptual Compression (AutoencoderKL)", "colStart": 0, "colEnd": 1, "rowStart": 0, "rowEnd": 1 },
    { "id": "diff", "label": "Latent Diffusion & Conditioning", "colStart": 2, "colEnd": 4, "rowStart": 0, "rowEnd": 1 }
  ],
  "nodes": [
    {
      "id": "enc",
      "name": "VAE Encoder E",
      "kind": "input",
      "kindLabel": "Vision",
      "sublabel": "512×512×3 → 64×64×4",
      "role": "Maps RGB pixel images into a low-variance continuous latent tensor with 8× spatial downsampling",
      "col": 0,
      "row": 0,
      "w": 152,
      "metrics": [
        ["Input Shape", "512 × 512 × 3 RGB (786,432 values)"],
        ["Downsampling", "f = 8 via 3 stride-2 conv stages (channels 128→256→512→512)"],
        ["Parameters", "~34.2M (part of 83.6M total AutoencoderKL)"],
        ["Scale Factor", "Latents rescaled by 0.18215 for unit variance"]
      ]
    },
    {
      "id": "lat",
      "name": "Latent Tensor z_t",
      "kind": "state",
      "kindLabel": "Latent",
      "sublabel": "64×64×4 (48× smaller)",
      "role": "Compact continuous representation where forward noising and reverse denoising occur",
      "col": 1,
      "row": 0,
      "w": 154,
      "metrics": [
        ["Latent Shape", "64 × 64 × 4 (16,384 floats — 48× reduction vs. RGB)"],
        ["Regularization", "KL-penalty (weight 10⁻⁶) toward N(0, I) prevents high variance"],
        ["Noise Schedule", "1,000-step scaled linear β ∈ [0.00085, 0.012]"],
        ["Memory Footprint", "64 KB in FP32 / 32 KB in FP16 per image"]
      ]
    },
    {
      "id": "clip",
      "name": "CLIP Text Encoder",
      "kind": "embed",
      "kindLabel": "Text",
      "sublabel": "77 × 768 (123M frozen)",
      "role": "Encodes tokenized text prompts into contextual embeddings injected via U-Net cross-attention",
      "col": 2,
      "row": 1,
      "w": 154,
      "metrics": [
        ["Model", "OpenAI CLIP ViT-L/14 text tower (frozen during SD v1 training)"],
        ["Parameters", "123M (12 Transformer layers, 12 heads, d_model = 768)"],
        ["Context Window", "77 BPE tokens (including BOS/EOS, vocab 49,408)"],
        ["Paper Difference", "Original LDM-KL-8 used a trainable 1280-d BERT encoder"]
      ]
    },
    {
      "id": "unet",
      "name": "Denoising U-Net ε_θ",
      "kind": "attn",
      "kindLabel": "Diffusion",
      "sublabel": "860M · ResNet + X-Attn",
      "role": "Time- and text-conditioned U-Net predicting the Gaussian noise ε present in z_t",
      "col": 3,
      "row": 0.5,
      "w": 158,
      "metrics": [
        ["Parameters", "~859.5M (largest component in the 1.06B pipeline)"],
        ["Channel Multipliers", "320 → 640 → 1,280 → 1,280 across 4 resolution scales"],
        ["Attention Scales", "Spatial self- + cross-attention at 64×64, 32×32, 16×16, 8×8"],
        ["Conditioning", "Sinusoidal timestep MLP + 768-d CLIP K/V cross-attention"]
      ]
    },
    {
      "id": "sched",
      "name": "Sampler & CFG",
      "kind": "gate",
      "kindLabel": "Scheduler",
      "sublabel": "DDIM / PLMS · s = 7.5",
      "role": "Combines conditional & unconditional noise predictions and steps z_t → z_{t-1}",
      "col": 4,
      "row": 0.5,
      "w": 152,
      "metrics": [
        ["Guidance Formula", "ε̃ = ε_uncond + s · (ε_cond − ε_uncond), typical s = 7.5"],
        ["Training Support", "10% random prompt dropout teaches unconditional branch"],
        ["Step Count", "20–50 steps (DDIM / PLMS / DPM-Solver) vs. 1,000 DDPM steps"],
        ["Output", "Clean denoised latent z₀ after final reverse step"]
      ]
    },
    {
      "id": "dec",
      "name": "VAE Decoder D",
      "kind": "output",
      "kindLabel": "Output",
      "sublabel": "64×64×4 → 512×512 RGB",
      "role": "Reconstructs high-frequency perceptual detail and full RGB pixels from clean latent z₀",
      "col": 1,
      "row": 1,
      "w": 154,
      "metrics": [
        ["Parameters", "~49.5M (symmetric upsampling ResNet + mid-block attention)"],
        ["Run Count", "Executed exactly once at the end of sampling"],
        ["Output Shape", "512 × 512 × 3 RGB image (arbitrary multiples of 8 supported)"],
        ["Training Objective", "Pixel L1 + LPIPS perceptual loss + PatchGAN discriminator"]
      ]
    }
  ],
  "edges": [
    { "from": "enc", "to": "lat", "type": "solid", "label": "f = 8" },
    { "from": "lat", "to": "unet", "type": "solid", "label": "z_t" },
    { "from": "clip", "to": "unet", "type": "cross", "label": "K, V (77×768)" },
    { "from": "unet", "to": "sched", "type": "solid", "label": "ε_θ" },
    { "from": "sched", "to": "lat", "type": "feedback", "curve": -54, "label": "t → t−1 loop" },
    { "from": "sched", "to": "dec", "type": "skip", "curve": 58, "label": "final z₀" }
  ]
}
```

### Inside the 860M Time- & Text-Conditioned Denoising U-Net

Unlike a plain convolutional U-Net, Stable Diffusion's denoising backbone interleaves **ResNet blocks** (modulated by sinusoidal timestep embeddings via AdaGN / scale-shift addition) with **Spatial Transformer blocks** (`Self-Attention → Cross-Attention → GEGLU Feed-Forward`) at multiple spatial resolutions, connected by long **skip connections** that preserve fine spatial alignment. Toggle across the four U-Net resolution stages below:

```model-diagram
{
  "title": "Stable Diffusion v1 Denoising U-Net (860M Parameters)",
  "cols": 5,
  "rows": 2,
  "padTop": 42,
  "padBottom": 26,
  "rowStep": 106,
  "boxHeight": 56,
  "crossEdgeLabel": "CLIP K/V & timestep injection",
  "defaultVariant": 0,
  "defaultNode": 2,
  "variants": [
    {
      "id": "s64",
      "label": "Scale 1: 64×64 (320 ch)",
      "summary": "64×64 spatial grid · 320 channels · 4,096 spatial tokens · 8 attention heads (d_head=40) · Fine spatial detail",
      "groupLabels": {
        "enc": "U-Net Encoder (Down-Sampling Path)",
        "mid": "Bottleneck & Conditioning",
        "dec": "U-Net Decoder (Up-Sampling + Skips)"
      },
      "overrides": {
        "down": { "sublabel": "64×64 · 320 ch · 2× Res+Attn" },
        "up": { "sublabel": "64×64 · 320 ch · Concat Skip" }
      }
    },
    {
      "id": "s32",
      "label": "Scale 2: 32×32 (640 ch)",
      "summary": "32×32 spatial grid · 640 channels · 1,024 spatial tokens · 8 attention heads (d_head=80) · Mid-level parts & textures",
      "groupLabels": {
        "enc": "U-Net Encoder (2× Downsampled)",
        "mid": "Bottleneck & Conditioning",
        "dec": "U-Net Decoder (2× Upsampled + Skips)"
      },
      "overrides": {
        "down": { "sublabel": "32×32 · 640 ch · 2× Res+Attn" },
        "up": { "sublabel": "32×32 · 640 ch · Concat Skip" }
      }
    },
    {
      "id": "s16",
      "label": "Scale 3: 16×16 (1,280 ch)",
      "summary": "16×16 spatial grid · 1,280 channels · 256 spatial tokens · 8 attention heads (d_head=160) · Global object layout",
      "groupLabels": {
        "enc": "U-Net Encoder (4× Downsampled)",
        "mid": "Bottleneck & Conditioning",
        "dec": "U-Net Decoder (4× Upsampled + Skips)"
      },
      "overrides": {
        "down": { "sublabel": "16×16 · 1,280 ch · 2× Res+Attn" },
        "up": { "sublabel": "16×16 · 1,280 ch · Concat Skip" }
      }
    },
    {
      "id": "s8",
      "label": "Bottleneck: 8×8 (1,280 ch)",
      "summary": "8×8 spatial grid · 1,280 channels · 64 spatial tokens · ResBlock → SpatialTransformer → ResBlock · Highest semantic abstraction",
      "groupLabels": {
        "enc": "U-Net Encoder (8× Downsampled)",
        "mid": "8×8 Semantic Bottleneck (Active)",
        "dec": "U-Net Decoder (8× Upsampled)"
      },
      "overrides": {
        "down": { "sublabel": "8×8 · 1,280 ch · 2× ResBlock" },
        "bottle": { "sublabel": "8×8 · 1,280 ch · Res+X-Attn+Res" },
        "up": { "sublabel": "8×8 · 1,280 ch · 3× ResBlock" }
      }
    }
  ],
  "groups": [
    { "id": "enc", "label": "U-Net Encoder (Down-Sampling Path)", "colStart": 0, "colEnd": 1, "rowStart": 0, "rowEnd": 0 },
    { "id": "mid", "label": "Bottleneck & Conditioning", "colStart": 2, "colEnd": 2, "rowStart": 0, "rowEnd": 1 },
    { "id": "dec", "label": "U-Net Decoder (Up-Sampling Path)", "colStart": 3, "colEnd": 4, "rowStart": 0, "rowEnd": 0 }
  ],
  "nodes": [
    {
      "id": "inconv",
      "name": "Input Conv 3×3",
      "kind": "input",
      "kindLabel": "Stem",
      "sublabel": "4 → 320 channels",
      "role": "Projects 4-channel noisy latent z_t into the 320-channel U-Net feature space",
      "col": 0,
      "row": 0,
      "w": 148,
      "metrics": [
        ["Input", "64 × 64 × 4 noisy latent z_t"],
        ["Output", "64 × 64 × 320 feature map"],
        ["Kernel", "3 × 3 convolution (padding 1)"]
      ]
    },
    {
      "id": "down",
      "name": "Down Blocks (×4)",
      "kind": "norm",
      "kindLabel": "Encoder",
      "sublabel": "320 → 640 → 1280 → 1280",
      "role": "Multi-scale ResNet + SpatialTransformer encoder stages with stride-2 downsampling",
      "col": 1,
      "row": 0,
      "w": 158,
      "metrics": [
        ["Spatial Pyramid", "64×64 (320) → 32×32 (640) → 16×16 (1,280) → 8×8 (1,280)"],
        ["Attention Placement", "SpatialTransformer blocks at 64×64, 32×32, and 16×16"],
        ["Activation & Norm", "GroupNorm (32 groups) + SiLU + GEGLU FFN in attention blocks"]
      ]
    },
    {
      "id": "bottle",
      "name": "Mid Bottleneck",
      "kind": "attn",
      "kindLabel": "Core",
      "sublabel": "8×8 · 1,280 ch · X-Attn",
      "role": "Global semantic mixing at 8×8 resolution via ResBlock + Self/Cross-Attention + ResBlock",
      "col": 2,
      "row": 0,
      "w": 154,
      "metrics": [
        ["Resolution", "8 × 8 (64 tokens, 1,280 channels)"],
        ["Block Stack", "ResBlock → SpatialTransformer (Self + Cross-Attn) → ResBlock"],
        ["Role", "Coordinates global scene composition before upsampling"]
      ]
    },
    {
      "id": "cond",
      "name": "Time & Text Cond",
      "kind": "embed",
      "kindLabel": "Conditioning",
      "sublabel": "t-MLP (1280) + CLIP (768)",
      "role": "Injects diffusion timestep t into every ResBlock and CLIP prompt tokens into every Cross-Attention layer",
      "col": 2,
      "row": 1,
      "w": 160,
      "metrics": [
        ["Timestep Embedding", "Sinusoidal(t) → 2-layer SiLU MLP (dim 1,280) added to ResBlocks"],
        ["Text Conditioning", "77 × 768 CLIP ViT-L/14 embeddings projected to K, V"],
        ["Cross-Attention", "8 heads across all active SpatialTransformer layers"]
      ]
    },
    {
      "id": "up",
      "name": "Up Blocks (×4)",
      "kind": "ffn",
      "kindLabel": "Decoder",
      "sublabel": "1280 → 1280 → 640 → 320",
      "role": "Upsampling ResNet + SpatialTransformer stages concatenating matching encoder skip features",
      "col": 3,
      "row": 0,
      "w": 158,
      "metrics": [
        ["Skip Connections", "Channel-wise concatenation from matching Down Block activations"],
        ["Upsampling", "Nearest-neighbor 2× interpolation + 3×3 convolution"],
        ["Blocks per Stage", "3 ResBlocks (+ SpatialTransformer at 16×16, 32×32, 64×64)"]
      ]
    },
    {
      "id": "outconv",
      "name": "Output Head",
      "kind": "output",
      "kindLabel": "Noise ε_θ",
      "sublabel": "320 → 4 channels",
      "role": "GroupNorm + SiLU + 3×3 convolution predicting the 64×64×4 noise tensor ε_θ",
      "col": 4,
      "row": 0,
      "w": 148,
      "metrics": [
        ["Output Shape", "64 × 64 × 4 predicted Gaussian noise ε_θ(z_t, t, c)"],
        ["Parameterization", "ε-prediction (noise prediction, following DDPM)"],
        ["Zero-Init", "Final conv initialized near zero for stable early training"]
      ]
    }
  ],
  "edges": [
    { "from": "inconv", "to": "down", "type": "solid", "label": "320 ch" },
    { "from": "down", "to": "bottle", "type": "solid", "label": "8×8" },
    { "from": "bottle", "to": "up", "type": "solid", "label": "8×8" },
    { "from": "up", "to": "outconv", "type": "solid", "label": "64×64" },
    { "from": "down", "to": "up", "type": "skip", "curve": -44, "label": "multi-scale skips" },
    { "from": "cond", "to": "down", "type": "cross", "label": "t, CLIP" },
    { "from": "cond", "to": "bottle", "type": "cross", "label": "t, CLIP" },
    { "from": "cond", "to": "up", "type": "cross", "label": "t, CLIP" }
  ]
}
```

#### Key Engineering Design Choices

- **Why \( f = 8 \) Is the Compression Sweet Spot:** Rombach et al. systematically ablated spatial downsampling factors \( f \in \{1, 2, 4, 8, 16, 32\} \). At \( f = 1 \) or \( f = 2 \), diffusion wastes capacity on imperceptible high-frequency pixels and converges slowly; at \( f = 16 \) or \( f = 32 \), the autoencoder discards too much fine structure, capping final image fidelity. Factors **\( f = 4 \)** and **\( f = 8 \)** sit in the perceptual sweet spot—delivering dramatic speedups with negligible reconstruction loss.
- **KL-Regularized vs. VQ-Regularized Autoencoders:** Both regularization schemes prevent arbitrarily high-variance latent spaces. The LDM paper showed **VQ-f4** excelled on class-conditional ImageNet, while **KL-f8** (`AutoencoderKL`, with a tiny \( 10^{-6} \) KL penalty and 4 latent channels) became the standard for Stable Diffusion v1 because continuous latents avoid codebook collapse and support smooth latent interpolation.
- **From Trainable BERT (Paper) to Frozen CLIP ViT-L/14 (SD v1):** The original CVPR 2022 `LDM-KL-8` text-to-image model paired a trainable BERT-style text encoder with the U-Net (~1.45B parameters total) on LAION-400M. For **Stable Diffusion v1**, the authors swapped in OpenAI's pre-trained, **frozen [CLIP](/ai/deep-learning/dalle-and-clip/) ViT-L/14** text tower (123M parameters), immediately inheriting CLIP's rich vision-language alignment across 400M image-text pairs without re-learning language semantics from scratch.

## Mathematical Formulation

### 1. Perceptual Image Compression (Stage 1)

Given an RGB image \( x \in \mathbb{R}^{H \times W \times 3} \), the encoder \( \mathcal{E} \) maps \( x \) into a lower-dimensional latent representation \( z = \mathcal{E}(x) \in \mathbb{R}^{h \times w \times c} \) with spatial downsampling factor \( f = H / h = W / w = 2^m \), and the decoder \( \mathcal{D} \) reconstructs \( \tilde{x} = \mathcal{D}(z) = \mathcal{D}(\mathcal{E}(x)) \).

Rather than relying on pixel-wise \( L_2 \) loss alone (which produces blurry reconstructions), Stage 1 trains \( (\mathcal{E}, \mathcal{D}) \) with a composite perceptual and adversarial objective plus a mild KL penalty:

$$
\mathcal{L}_{\text{Stage 1}} = \min_{\mathcal{E}, \mathcal{D}} \max_{\psi} \Big( \mathcal{L}_{\text{rec}}(x, \mathcal{D}(\mathcal{E}(x))) - \mathcal{L}_{\text{adv}}(\mathcal{D}(\mathcal{E}(x)); \psi) + \log D_\psi(x) + \mathcal{L}_{\text{reg}}(x; \mathcal{E}, \mathcal{D}) \Big)
$$

where \( \mathcal{L}_{\text{rec}} \) combines pixel \( L_1 \) error and **LPIPS** perceptual distance, \( D_\psi \) is a **PatchGAN** discriminator enforcing local sharpness, and \( \mathcal{L}_{\text{reg}} \) is either a slight KL divergence penalty toward \( \mathcal{N}(0, \mathbf{I}) \) (**KL-reg**, used in Stable Diffusion) or a vector-quantization codebook loss (**VQ-reg**).

### 2. Diffusion in Latent Space (Stage 2)

With \( \mathcal{E} \) and \( \mathcal{D} \) frozen, the forward diffusion process gradually corrupts a clean latent \( z_0 = \mathcal{E}(x) \) over \( T = 1{,}000 \) timesteps according to a variance schedule \( \{\beta_t\}_{t=1}^{T} \). Defining \( \alpha_t = 1 - \beta_t \) and \( \bar{\alpha}_t = \prod_{s=1}^{t} \alpha_s \), any noisy latent \( z_t \) can be sampled in closed form:

$$
q(z_t \mid z_0) = \mathcal{N}\!\left(z_t;\; \sqrt{\bar{\alpha}_t}\, z_0,\; (1 - \bar{\alpha}_t)\mathbf{I}\right) \quad \Longleftrightarrow \quad z_t = \sqrt{\bar{\alpha}_t}\, z_0 + \sqrt{1 - \bar{\alpha}_t}\,\epsilon, \quad \epsilon \sim \mathcal{N}(0, \mathbf{I})
$$

The denoising U-Net \( \epsilon_\theta(z_t, t, \tau_\theta(y)) \) is trained with the simplified **noise-prediction MSE objective** conditioned on domain-specific encoder output \( \tau_\theta(y) \):

$$
\mathcal{L}_{\text{LDM}} = \mathbb{E}_{\mathcal{E}(x),\, y,\, \epsilon \sim \mathcal{N}(0, \mathbf{I}),\, t \sim \mathcal{U}\{1,\dots,T\}} \!\left[ \left\| \epsilon - \epsilon_\theta\!\left(z_t, t, \tau_\theta(y)\right) \right\|_2^2 \right]
$$

### 3. General Cross-Attention Conditioning

To inject arbitrary conditioning modalities \( y \) (text prompts, semantic layouts, class labels) into the U-Net's intermediate spatial feature maps \( \varphi_i(z_t) \in \mathbb{R}^{N \times d_\epsilon^i} \), Rombach et al. insert multi-head **cross-attention** layers ([Attention Is All You Need](/ai/deep-learning/attention-is-all-you-need/)) where **queries** come from the U-Net's spatial features and **keys/values** come from the conditioning encoder \( \tau_\theta(y) \in \mathbb{R}^{M \times d_\tau} \):

$$
Q = W_Q^{(i)} \cdot \varphi_i(z_t), \qquad K = W_K^{(i)} \cdot \tau_\theta(y), \qquad V = W_V^{(i)} \cdot \tau_\theta(y)
$$

$$
\operatorname{Attention}(Q, K, V) = \operatorname{softmax}\!\left(\frac{Q K^\top}{\sqrt{d}}\right) V
$$

Because spatial queries attend softly over all \( M = 77 \) CLIP text tokens at multiple U-Net resolutions, fine spatial regions naturally bind to relevant adjectives, nouns, and styles in the prompt.

### 4. Classifier-Free Guidance (CFG)

During Stage 2 training (and Stable Diffusion v1.3/v1.4 fine-tuning), the text condition \( c = \tau_\theta(y) \) is randomly replaced with an empty null embedding \( \varnothing \) **10% of the time**, teaching a single U-Net to model both conditional \( p(z \mid c) \) and unconditional \( p(z) \) score functions. At inference time, **Classifier-Free Guidance** extrapolates away from the unconditional noise prediction with guidance scale \( s > 1 \) (typically \( s = 7.5 \)):

$$
\tilde{\epsilon}_\theta(z_t, t, c) = \epsilon_\theta(z_t, t, \varnothing) + s \cdot \Big( \epsilon_\theta(z_t, t, c) - \epsilon_\theta(z_t, t, \varnothing) \Big)
$$

Higher \( s \) sharpens prompt adherence and visual contrast at the cost of reduced sample diversity (and oversaturation if set too high).

## Key Results & Benchmarks

### Class-Conditional ImageNet (256×256, LDM Paper Table 3)

In Rombach et al. (CVPR 2022), **LDM-4-G** outperformed pixel-space **ADM-G** on both **FID** and **Inception Score** with **34% fewer parameters** and substantially lower training and sampling compute:

| Model | Type | Parameters | FID (↓) | Inception Score (↑) | Sampling Steps |
| --- | --- | --- | --- | --- | --- |
| **BigGAN-deep** | GAN | 160M | 6.95 | 198.2 | 1 |
| **ADM** | Pixel Diffusion | 554M | 10.94 | 100.98 | 250 DDIM |
| **ADM-G** | Pixel Diffusion + Classifier Guidance | 608M | 4.59 | 186.7 | 250 DDIM |
| **LDM-4 (ours)** | Latent Diffusion (\( f=4 \)) | 400M | 10.56 | 103.49 | 250 DDIM |
| **LDM-4-G (ours)** | **Latent Diffusion (\( f=4 \) + CFG, \( s=1.5 \))** | **400M** | **3.60** | **247.67** | **250 DDIM** |

### Zero-Shot Text-to-Image on MS-COCO (256×256, LDM Paper Table 2)

Even before the Stable Diffusion v1 scale-up, the paper's **LDM-KL-8-G** (trained on LAION-400M) cut zero-shot MS-COCO FID by more than half compared to [DALL-E (12B)](/ai/deep-learning/dalle-and-clip/) using **8× fewer parameters**:

| Model | Architecture | Parameters | MS-COCO Zero-Shot FID (↓) |
| --- | --- | --- | --- |
| **[DALL-E](/ai/deep-learning/dalle-and-clip/)** | Autoregressive Transformer + dVAE | 12B | ~27.5 (raw) |
| **CogView** | Autoregressive Transformer + VQ-VAE | 4B | 27.10 |
| **GLIDE** | Pixel-Space Diffusion + Upsampler | 5B | 12.24 |
| **LDM-KL-8** | Latent Diffusion (\( f=8 \), unguided) | 1.45B | 23.31 |
| **LDM-KL-8-G** | **Latent Diffusion (\( f=8 \) + CFG, \( s=1.5 \))** | **1.45B** | **12.63** |

### Stable Diffusion v1.1 → v1.4 Staged Training Curriculum

Following the CVPR 2022 paper, CompVis and Stability AI scaled the `LDM-KL-8` recipe with a frozen CLIP ViT-L/14 encoder through a four-stage progressive resolution and aesthetic filtering curriculum (each stage initialized from the previous checkpoint):

| Checkpoint | Initialization | Steps | Resolution | Dataset Subset | Key Change |
| --- | --- | --- | --- | --- | --- |
| **SD v1.1** | Scratch (frozen VAE + CLIP) | 237,000 + 194,000 | 256×256 → 512×512 | `laion2B-en` → `laion-high-resolution` | Base semantic + high-res pre-training |
| **SD v1.2** | Resumed from v1.1 | 515,000 | 512×512 | `laion-improved-aesthetics` | Aesthetic score filtering (5+, no watermarks) |
| **SD v1.3** | Resumed from v1.2 | 195,000 | 512×512 | `laion-improved-aesthetics` | Added **10% text dropout** to enable CFG |
| **SD v1.4** | **Resumed from v1.2** | **225,000** | **512×512** | **`laion-aesthetics v2 5+`** | **10% text dropout + cleaner aesthetic filter (flagship v1 release)** |

## Training Compute & Cost

Stable Diffusion v1.4 demonstrated that frontier-quality open-weight image generation could be trained for roughly **$600,000**—less than **15%** of [GPT-3's](/ai/llms-and-agents/gpt-3/) ~$4.6M pre-training cost and roughly **100× cheaper** than later frontier LLMs like [Llama 3 405B](/ai/llms-and-agents/llama-3/) and [GPT-4](/ai/llms-and-agents/gpt-4/):

| Model / Run | Parameters | Hardware | Wall-Clock Time | GPU-Hours | Dataset / Scale | Est. Cost (USD) | Basis |
| --- | --- | --- | --- | --- | --- | --- | --- |
| **Stable Diffusion v1.4** | 1.06B (860M U-Net + 123M CLIP + 84M VAE) | **256 × NVIDIA A100 40GB** (32 × 8 AWS) | ~24.4 days (~586 hrs) | **150,000** | LAION-2B-en → High-Res → Aesthetics v2 5+ (~1.17M cumulative steps) | **~$600K** ($300K–$600K) | Reported by Stability AI (150K A100-hrs on AWS) |
| **LDM-4-G (Paper ImageNet)** | 400M | NVIDIA V100 / A100 | ~2.7× faster than pixel ADM | ~6,500 V100-hrs (est.) | ImageNet 256×256 | ~$15K–$25K (est.) | Rombach et al. (2022) V100-day efficiency curves |

- **Reported vs. estimated accounting:** The **CompVis/stable-diffusion-v1-4** model card reports the exact cluster (**32 × 8 × A100** = 256 GPUs on AWS) and **150,000 A100 GPU-hours** across the v1.x training run; Stability AI publicly cited **~$600,000** in AWS compute spend (corresponding to ~$4.00/A100-hr on-demand pricing in 2022, or ~$300K at reserved cloud rates). Note that this excludes the prior pre-training cost of OpenAI's frozen **CLIP ViT-L/14** encoder ([73,728 V100 GPU-hrs, ~$185K](/ai/deep-learning/dalle-and-clip/)).
- **Stable Diffusion v1.4** is plotted alongside [AlexNet](/ai/deep-learning/alexnet/), [CLIP & DALL-E](/ai/deep-learning/dalle-and-clip/), and frontier LLMs on the [Cost of Training](/ai/llms-and-agents/cost-of-training/) page.

## Limitations & Lasting Impact

### Known Limitations

- **VAE Compression Artifacts:** Because the \( f=8 \) autoencoder compresses fine pixel structure into 4 latent channels, Stable Diffusion v1 struggled to render legible small text, intricate fingers/hands, and distant human faces without post-hoc upscaling or inpainting.
- **77-Token Prompt Ceiling & Attribute Binding:** Inheriting CLIP ViT-L/14's 77-token context limit and bag-of-concepts bias caused complex multi-object prompts (e.g., *"a red cube on top of a blue sphere"*) to bleed attributes across objects.
- **Iterative Sampling Latency:** Even with fast ODE/SDE solvers (DDIM, PLMS, DPM-Solver), generating one image still required 20–50 sequential U-Net forward passes (doubled to 40–100 evaluations under CFG), motivating later distillation work (**Consistency Models**, **LCM**, **SDXL Turbo**).
- **Dataset Bias & Provenance:** Training on web-scraped LAION subsets inherited demographic stereotypes, watermark artifacts, and occasional near-duplicate memorization of heavily repeated web images, sparking major copyright and AI-ethics debates.

### Lasting Architectural Legacy

Releasing Stable Diffusion's weights under the **CreativeML Open RAIL-M** license in August 2022 triggered an explosion in open-source generative AI:

1. **Parameter-Efficient Adaptation & Spatial Control:** Because the 860M U-Net ran on consumer GPUs, the community rapidly built **LoRA** style/concept adapters, **DreamBooth** personalization, **ControlNet** (canny edges, depth maps, human pose conditioning), and **IP-Adapter**—turning latent diffusion into a programmable visual studio.
2. **Evolution to Diffusion Transformers (DiT / MMDiT) & Flow Matching:** Successors retained the exact **perceptual VAE latent space** insight while scaling the denoiser and conditioning—first **SDXL** (2.6B U-Net + dual CLIP encoders), then **Stable Diffusion 3** and **Flux** (replacing the U-Net with **Multimodal Diffusion Transformers / MMDiT** and **Rectified Flow** objectives).
3. **Foundation for Latent Video Generation:** Modern video generators (including **Sora**, **Veo**, and **Wan**) directly generalize Rombach et al.'s two-stage recipe into **3D spatio-temporal VAEs** paired with latent diffusion/flow Transformers.

## References & Provenance

| Type | Source | Link |
| --- | --- | --- |
| **Canonical Paper** | Rombach et al., *High-Resolution Image Synthesis with Latent Diffusion Models* (CVPR 2022, arXiv:2112.10752) | [arXiv Abstract](https://arxiv.org/abs/2112.10752) · [arXiv PDF](https://arxiv.org/pdf/2112.10752) |
| **Local Viewer Copy** | Repository static PDF | [LDM / Stable Diffusion PDF](/pdfs/stable_diffusion_latent_diffusion_models.pdf) |
| **Official Code (LDM)** | CompVis Latent Diffusion Repository | [CompVis/latent-diffusion](https://github.com/CompVis/latent-diffusion) |
| **Official Code (SD v1)** | CompVis Stable Diffusion Repository | [CompVis/stable-diffusion](https://github.com/CompVis/stable-diffusion) |
| **Official Model Card** | Stable Diffusion v1.4 Weights & Training Metadata | [CompVis/stable-diffusion-v1-4](https://huggingface.co/CompVis/stable-diffusion-v1-4) |
| **Related Site Pages** | Prerequisite architectures, timeline & economics | [DALL-E & CLIP](/ai/deep-learning/dalle-and-clip/) · [Transformer](/ai/deep-learning/attention-is-all-you-need/) · [AlexNet](/ai/deep-learning/alexnet/) · [Deep Learning Timeline](/ai/deep-learning/timeline/) · [Cost of Training](/ai/llms-and-agents/cost-of-training/) |
