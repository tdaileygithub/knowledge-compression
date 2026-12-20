---
title: "2024 ACM A.M. Turing Award: Andrew G. Barto & Richard S. Sutton — Foundations of Reinforcement Learning"
linkTitle: "(2024) Barto & Sutton — Reinforcement Learning"
weight: 2024
date: 2026-12-20
description: "How Andrew G. Barto and Richard S. Sutton created the conceptual and algorithmic foundations of reinforcement learning, including temporal-difference learning, actor-critic architectures, and Dyna."
domains: ["Computer Science"]
tags: ["turing-award", "reinforcement-learning", "ai", "machine-learning", "control-theory"]
timeline:
  id: "turing-2024"
  timelines: ["turing"]
  date: "2024"
  display_date: "2024"
  era: "Deep Learning, Quantum, Hardware & Modern Computing (2016–2025)"
  milestone: "Barto & Sutton: Foundations of Reinforcement Learning"
  builds_on: ["turing-1969", "turing-1975", "turing-2011", "turing-2018"]
---

## Executive Summary

Supervised learning learns from labeled input-output pairs provided by a teacher. Yet real-world intelligence—whether an animal foraging, a robot walking, a game-playing agent mastering Go, or a language model aligning its reasoning—must learn through **trial-and-error interaction** with an uncertain environment where feedback arrives only as delayed, scalar **rewards**.

Beginning in the late 1970s and 1980s at the University of Massachusetts Amherst, **Andrew G. Barto** and his Ph.D. student **Richard S. Sutton** synthesized ideas from animal learning psychology, optimal control (Markov decision processes and Bellman's dynamic programming), and adaptive neural networks to establish **reinforcement learning (RL)** as a coherent mathematical and computational discipline.

Their breakthroughs solved the central puzzle of sequential decision-making—the **temporal credit assignment problem** (deciding which past actions caused a reward received many steps later):

- **Temporal-Difference (TD) Learning & \(\text{TD}(\lambda)\):** Sutton (1988) showed how an agent can learn value predictions **incrementally from successive predictions** (*bootstrapping*), without waiting for an episode to end.
- **Actor-Critic Architectures:** Barto, Sutton, and Anderson (1983) separated policy selection (the *actor*) from value estimation (the *critic*), demonstrating pole-balancing control and providing a model that neuroscientists later discovered mirrors **dopamine reward-prediction errors** in the mammalian brain.
- **Policy Gradients, Dyna, and Options:** Established model-based planning integrated with learning (**Dyna**, 1990), hierarchical temporal abstractions (**Options**), and policy-gradient theorems.
- **The Field's Canonical Textbook:** *Reinforcement Learning: An Introduction* (1998; 2nd ed., 2018) unified the terminology, notation, and algorithms of the entire field.

For developing the conceptual and algorithmic foundations of reinforcement learning, Barto and Sutton received the **2024 ACM A.M. Turing Award**.

## Conceptual Architecture

```mermaid
flowchart LR
    ENV["Environment (MDP: State s_t, Transition P, Reward R)"] -->|"Next State s_{t+1}, Reward r_{t+1}"| CRITIC["Critic: Value Function V(s) & TD Error δ_t"]
    CRITIC -->|"TD Error δ_t = r_{t+1} + γV(s_{t+1}) - V(s_t)"| ACTOR["Actor: Policy π(a | s)"]
    CRITIC -->|"Update Value Weights"| CRITIC
    ACTOR -->|"Action a_t"| ENV
    ENV -.->|"Model Learning (Dyna)"| PLAN["Internal World Model & Simulated Planning"]
    PLAN -.->|"Simulated Experience"| CRITIC
```

## Original Paper (PDF)

Use the arrows, click the left/right edges of a page, or focus the viewer and press `←` / `→` to browse the original paper ([local PDF](/pdfs/turing_2024_barto_sutton.pdf), [canonical PDF](http://incompleteideas.net/papers/sutton-88.pdf)):

{{< pdf-slides src="/pdfs/turing_2024_barto_sutton.pdf" title="Learning to Predict by the Methods of Temporal Differences (Sutton, 1988)" aspect="17/22" >}}

## Core Technical & Mathematical Contributions

### 1. Markov Decision Processes and the Reward Hypothesis

Barto and Sutton formalized the RL problem as an agent interacting with a **Markov Decision Process (MDP)** \((\mathcal{S}, \mathcal{A}, P, R, \gamma)\). At each step \(t\), the agent observes state \(S_t\), selects action \(A_t \sim \pi(\cdot \mid S_t)\), receives scalar reward \(R_{t+1}\), and transitions to \(S_{t+1}\). The goal is to maximize expected discounted return \(G_t = \sum_{k=0}^\infty \gamma^k R_{t+k+1}\), captured by the state-value function \(v_\pi(s)\) obeying the **Bellman expectation equation**:

$$
v_\pi(s) = \mathbb{E}_\pi\!\left[\, R_{t+1} + \gamma\, v_\pi(S_{t+1}) \;\middle|\; S_t = s \,\right]
$$

### 2. Temporal-Difference Learning and \(\text{TD}(\lambda)\)

Classic Monte Carlo methods wait until an entire episode ends to compute the true return \(G_t\), incurring high variance and failing on continuing (non-episodic) tasks. Dynamic programming requires a known transition model \(P\). Sutton's **\(\text{TD}(0)\)** algorithm learns directly from raw experience *online* at every step by updating \(V(S_t)\) toward a bootstrapped target using the **TD error** \(\delta_t\):

$$
\delta_t = R_{t+1} + \gamma\, V(S_{t+1}) - V(S_t), \qquad V(S_t) \leftarrow V(S_t) + \alpha\,\delta_t
$$

To smoothly bridge one-step TD (\(\lambda = 0\)) and full Monte Carlo (\(\lambda = 1\)), Sutton introduced **eligibility traces** \(\mathbf{e}_t\) in **\(\text{TD}(\lambda)\)**, decaying credit exponentially across recently visited states or features:

$$
\mathbf{e}_t = \gamma \lambda\,\mathbf{e}_{t-1} + \nabla_{\mathbf{w}} \hat{v}(S_t, \mathbf{w}), \qquad \mathbf{w}_{t+1} = \mathbf{w}_t + \alpha\,\delta_t\,\mathbf{e}_t
$$

### 3. Actor-Critic and Policy Gradient Foundations

In their seminal 1983 paper, Barto, Sutton, and Anderson introduced the **Adaptive Critic Element (ACE)** paired with an **Associative Search Element (ASE)**—the prototype of modern **actor-critic** algorithms (such as A3C, PPO, and SAC). Sutton, McAllester, Singh, and Mansour (1999) later proved the **Policy Gradient Theorem** for parameterized policies \(\pi_\theta(a \mid s)\):

$$
\nabla_\theta J(\theta) = \mathbb{E}_{\pi_\theta}\!\left[\, \nabla_\theta \log \pi_\theta(A_t \mid S_t)\; Q^{\pi_\theta}(S_t, A_t) \,\right]
$$

Replacing \(Q^{\pi_\theta}\) with a learned critic's advantage estimate \(A_t \approx \delta_t\) drastically reduces gradient variance and enables scalable control in continuous and high-dimensional action spaces.

### 4. Dyna: Unifying Learning and Planning

Sutton's **Dyna** architecture (1990) demonstrated that model-free RL and model-based planning are not opposites: an agent can use real interactions both to update its value/policy directly *and* to learn an internal environment model, then run simulated rollouts ("planning") in the background to achieve dramatic gains in sample efficiency.

## Lasting Impact

- **Deep Reinforcement Learning:** Pairing Barto and Sutton's TD, actor-critic, and policy-gradient foundations with deep neural networks yielded superhuman game-playing agents (**TD-Gammon**, **DQN**, **AlphaGo**, **AlphaZero**), robotic dexterity, and automated algorithm discovery (**AlphaTensor**).
- **Aligning & Reasoning in Large Language Models:** Reinforcement Learning from Human Feedback (**RLHF**) and reinforcement learning with verifiable rewards (**RLVR**) directly apply policy-gradient and actor-critic methods to align and enhance modern reasoning LLMs.
- **Computational Neuroscience:** Schultz, Dayan, and Montague's discovery that midbrain dopamine neurons encode a biological TD prediction error \(\delta_t\) forged one of the most successful bridges between computer science and brain science.

## Primary References

- Richard S. Sutton, [*Learning to Predict by the Methods of Temporal Differences*](http://incompleteideas.net/papers/sutton-88.pdf), *Machine Learning*, Vol. 3, No. 1, pp. 9–44, August 1988.
- Andrew G. Barto, Richard S. Sutton, and Charles W. Anderson, [*Neuronlike Adaptive Elements That Can Solve Difficult Learning Control Problems*](https://ieeexplore.ieee.org/document/6313077), *IEEE Transactions on Systems, Man, and Cybernetics*, Vol. SMC-13, No. 5, pp. 834–846, 1983.
- Richard S. Sutton and Andrew G. Barto, [*Reinforcement Learning: An Introduction*](http://incompleteideas.net/book/the-book-2nd.html) (2nd ed.), MIT Press, 2018.
- ACM A.M. Turing Award Citation: [Andrew G. Barto and Richard S. Sutton (2024)](https://amturing.acm.org/award_winners/barto_2321006.cfm).
