---
title: "2017 INFORMS John von Neumann Theory Prize: Donald Goldfarb & Jorge Nocedal — BFGS, L-BFGS & Large-Scale Nonlinear Optimization"
linkTitle: "(2017) Goldfarb & Nocedal — BFGS & L-BFGS"
weight: 2017
date: 2026-12-20
description: "How Donald Goldfarb and Jorge Nocedal created the BFGS and limited-memory L-BFGS quasi-Newton methods and foundational algorithms for large-scale nonlinear optimization."
domains: ["Computer Science"]
tags: ["von-neumann-prize", "nonlinear-optimization", "quasi-newton", "bfgs", "l-bfgs", "machine-learning"]
timeline:
  id: "von-neumann-2017"
  timelines: ["von-neumann"]
  date: "2017"
  display_date: "2017"
  era: "Stochastic Networks, RL, Robust & Algorithmic Optimization (2016–2026)"
  milestone: "Goldfarb & Nocedal: BFGS, L-BFGS & Large-Scale Nonlinear Optimization"
  builds_on: ["von-neumann-1980", "von-neumann-1992", "von-neumann-2009"]
---

## Executive Summary

Unconstrained and constrained nonlinear optimization lies at the heart of scientific computing, engineering design, computational chemistry, finance, and machine learning. Classical Newton's method achieves fast quadratic convergence by inverting the exact Hessian matrix \(\nabla^2 f(x)\), but computing and factoring an \(n \times n\) Hessian costs \(O(n^3)\) time and \(O(n^2)\) memory—prohibitive when \(n\) reaches thousands or millions of variables.

**Donald Goldfarb** and **Jorge Nocedal** solved this computational bottleneck through two of the most widely deployed algorithms in numerical history:

- **Goldfarb** (independently with Broyden, Fletcher, and Shanno in 1970) discovered the **BFGS** quasi-Newton update, using variational matrix secant updates to build positive-definite inverse-Hessian approximations strictly from first-order gradient evaluations, and later made landmark contributions to dual simplex methods, interior-point algorithms, and first-order conic optimization.
- **Nocedal** (1980; with Liu in 1989) invented **Limited-Memory BFGS (L-BFGS)**, which avoids forming or storing any \(n \times n\) matrix by representing the inverse Hessian implicitly through just the last \(m\) (typically \(5\)–\(20\)) curvature pairs, reducing memory and per-iteration cost to \(O(mn)\). Nocedal also developed foundational trust-region, interior-point (KNITRO), and stochastic optimization methods, and co-authored the canonical textbook *Numerical Optimization*.

Today, BFGS and L-BFGS are the default workhorses inside SciPy, MATLAB, PyTorch, R, and industrial solvers worldwide.

## Conceptual Architecture

```mermaid
flowchart TD
    OBJ["Smooth Nonlinear Objective f(x)"] --> GRAD["Gradient Evaluation ∇f(x_k)"]
    GRAD --> SEC["Secant Curvature Pair (s_k = x_{k+1} - x_k, y_k = ∇f_{k+1} - ∇f_k)"]
    SEC --> BFGS["BFGS Inverse-Hessian Update (O(n^2) Dense Matrix H_k)"]
    SEC --> LBFGS["L-BFGS Two-Loop Recursion (Last m Pairs, O(mn) Memory)"]
    BFGS --> LINE["Wolfe Line Search (Curvature Condition s_k^T y_k > 0)"]
    LBFGS --> LINE
    LINE --> CONV["Superlinear Convergence (BFGS) & Large-Scale Scalability (L-BFGS)"]
```

## Original Paper (PDF)

Use the arrows, click the left/right edges of a page, or focus the viewer and press `←` / `→` to browse the original paper ([local PDF](/pdfs/von_neumann_2017_goldfarb_nocedal.pdf), [canonical PDF](https://www.ams.org/journals/mcom/1980-35-151/S0025-5718-1980-0572855-7/S0025-5718-1980-0572855-7.pdf)):

{{< pdf-slides src="/pdfs/von_neumann_2017_goldfarb_nocedal.pdf" title="Updating Quasi-Newton Matrices with Limited Storage (Nocedal, 1980)" aspect="17/22" >}}

## Core Technical & Mathematical Contributions

### 1. The BFGS Quasi-Newton Update (Goldfarb, 1970)

Consider minimizing a smooth function \(f : \mathbb{R}^n \to \mathbb{R}\). At iteration \(k\), given displacement \(s_k = x_{k+1} - x_k\) and gradient difference \(y_k = \nabla f(x_{k+1}) - \nabla f(x_k)\), a quasi-Newton inverse-Hessian approximation \(H_{k+1}\) must satisfy the **secant equation** \(H_{k+1} y_k = s_k\) and remain symmetric positive definite.

Goldfarb derived the **BFGS update** as the unique solution to a weighted Frobenius-norm minimum-change variational problem:

$$
H_{k+1} = \arg\min_{H = H^\top, \, H y_k = s_k} \left\| W^{1/2} (H - H_k) W^{1/2} \right\|_F
$$

yielding the celebrated rank-two multiplicative formula:

$$
H_{k+1} = \left( I - \rho_k s_k y_k^\top \right) H_k \left( I - \rho_k y_k s_k^\top \right) + \rho_k s_k s_k^\top, \quad \rho_k = \frac{1}{y_k^\top s_k}.
$$

Provided the line search enforces the **curvature condition** \(y_k^\top s_k > 0\) (guaranteed by the Wolfe conditions), \(H_{k+1}\) preserves strict positive definiteness automatically, exhibits remarkable **self-correcting** eigenvalue behavior, and achieves **local superlinear convergence** without ever computing a second derivative.

### 2. Limited-Memory BFGS (L-BFGS) and Two-Loop Recursion (Nocedal, 1980)

When \(n\) is in the millions, storing \(H_k \in \mathbb{R}^{n \times n}\) is impossible. Nocedal observed that the BFGS recursion can be unrolled over only the \(m\) most recent vector pairs \(\{(s_i, y_i)\}_{i=k-m}^{k-1}\) starting from a simple scaled identity seed \(H_k^0 = \gamma_k I\), where \(\gamma_k = \frac{s_{k-1}^\top y_{k-1}}{y_{k-1}^\top y_{k-1}}\):

$$
H_k = \left( V_{k-1}^\top \cdots V_{k-m}^\top \right) H_k^0 \left( V_{k-m} \cdots V_{k-1} \right) + \sum_{j=k-m}^{k-1} \rho_j \left( V_{k-1}^\top \cdots V_{j+1}^\top \right) s_j s_j^\top \left( V_{j+1} \cdots V_{k-1} \right),
$$

with \(V_i = I - \rho_i y_i s_i^\top\). Nocedal's **two-loop recursion** computes the search direction \(p_k = -H_k \nabla f(x_k)\) directly using only \(4mn + O(n)\) floating-point operations and \(2mn\) floats of storage—never forming \(H_k\) explicitly.

### 3. Global Convergence, Steepest-Edge Simplex, and Interior-Point Methods

Beyond BFGS and L-BFGS, both laureates shaped multiple pillars of optimization:

- **Goldfarb's Steepest-Edge Simplex Algorithm (Goldfarb & Reid, 1977):** Provided a practical, low-cost update for steepest-edge pricing in the simplex method, dramatically reducing pivot counts in industrial LP solvers. Goldfarb also pioneered **second-order cone programming (SOCP)** interior-point methods, structured quasi-Newton updates for deep learning (K-FAC precursors), and alternating-direction / proximal splitting algorithms.
- **Nocedal's Constrained & Stochastic Optimization:** Byrd, Nocedal, and Waltz developed the **interior-point trust-region framework** powering the commercial nonlinear solver **KNITRO**, alongside Byrd, Hansen, Nocedal, and Singer's **stochastic quasi-Newton (SQN)** and dynamic batch-size methods for large-scale empirical risk minimization in machine learning.

## Lasting Impact

- **Default Numerical Optimization Engine:** BFGS, L-BFGS, and its bound-constrained extension **L-BFGS-B** (Byrd, Lu, Nocedal, & Zhu, 1995) are embedded in virtually every scientific software stack, from weather forecasting (4D-Var data assimilation) and protein folding to logistic regression, conditional random fields, and neural style transfer.
- **Standard Reference Text:** Nocedal and Wright's *Numerical Optimization* (1999; 2nd ed. 2006) became the universal graduate textbook and engineering reference for continuous optimization.
- **Bridging Classical OR and Modern ML:** Their work on second-order curvature exploitation under strict memory and stochasticity budgets directly inspired modern scalable optimizers for deep learning.

## Primary References

- Donald Goldfarb, [*A Family of Variable-Metric Methods Derived by Variational Means*](https://doi.org/10.1090/S0025-5718-1970-0258249-6), *Mathematics of Computation*, Vol. 24, No. 109, pp. 23–26, 1970.
- Jorge Nocedal, [*Updating Quasi-Newton Matrices with Limited Storage*](https://doi.org/10.1090/S0025-5718-1980-0572855-7), *Mathematics of Computation*, Vol. 35, No. 151, pp. 773–782, 1980.
- Dong C. Liu and Jorge Nocedal, [*On the Limited Memory BFGS Method for Large Scale Optimization*](https://doi.org/10.1007/BF01589116), *Mathematical Programming*, Vol. 45, pp. 503–528, 1989.
- Jorge Nocedal and Stephen J. Wright, *Numerical Optimization* (2nd ed.), Springer, 2006.
- INFORMS John von Neumann Theory Prize Citation: [Donald Goldfarb and Jorge Nocedal (2017)](https://www.informs.org/Recognizing-Excellence/Award-Recipients/Donald-Goldfarb).
