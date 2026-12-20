---
title: "2020 INFORMS John von Neumann Theory Prize: Adrian S. Lewis — Variational Analysis, Partly Smooth Functions & Nonsmooth Optimization"
linkTitle: "(2020) Adrian S. Lewis — Nonsmooth & Variational Analysis"
weight: 2020
date: 2026-12-20
description: "How Adrian S. Lewis unified variational analysis, partly smooth functions, eigenvalue optimization, and semi-algebraic geometry to explain why structured nonsmooth optimization is tractable."
domains: ["Computer Science"]
tags: ["von-neumann-prize", "variational-analysis", "nonsmooth-optimization", "eigenvalue-optimization", "semi-algebraic-geometry"]
timeline:
  id: "von-neumann-2020"
  timelines: ["von-neumann"]
  date: "2020"
  display_date: "2020"
  era: "Stochastic Networks, RL, Robust & Algorithmic Optimization (2016–2026)"
  milestone: "Adrian S. Lewis: Variational Analysis, Partial Smoothness & Nonsmooth Optimization"
  builds_on: ["von-neumann-1999", "von-neumann-2017"]
---

## Executive Summary

Modern optimization problems—from \(\ell_1\)-regularized sparse regression and nuclear-norm matrix completion to robust control, eigenvalue minimization, and deep ReLU networks—are inherently **nonsmooth**. Classical calculus breaks down precisely at their optimal solutions, which almost always sit on sharp kinks, corners, or low-rank manifolds where the gradient fails to exist.

**Adrian S. Lewis** revolutionized **variational analysis** and **nonsmooth optimization** by revealing that the nonsmoothness encountered in practice is almost never arbitrary or pathological. Through his theory of **partly smooth functions** (2002), **spectral / eigenvalue variational analysis**, **alternating projections**, and **semi-algebraic / tame geometry**, Lewis demonstrated that structured nonsmooth objectives are smooth along an active low-dimensional manifold \(\mathcal{M}\) and sharply V-shaped normal to it.

This geometric insight explained why practical algorithms—including proximal gradient methods, BFGS, gradient sampling, and alternating projections—identify the active manifold in finite steps and exhibit rapid local convergence, reshaping both theoretical optimization and modern signal processing and machine learning.

## Conceptual Architecture

```mermaid
flowchart TD
    NS["Nonsmooth Optimization (L1, Nuclear Norm, Eigenvalues & Control)"] --> PS["Partly Smooth Functions (Smooth Along Manifold M, Sharp Normal to M)"]
    NS --> SPEC["Spectral Functions F(X) = (f ∘ λ)(X) (Transfer Principles)"]
    NS --> TAME["Semi-Algebraic & O-Minimal Geometry (Generic Conditioning)"]
    PS --> ID["Finite-Time Active Manifold Identification"]
    SPEC --> SDP["Matrix & Eigenvalue Optimization (H-Infinity & Semidefinite)"]
    TAME --> ALG["Gradient Sampling, Proximal & Nonsmooth BFGS Convergence"]
    ID --> ALG
```

## Original Paper (PDF)

Use the arrows, click the left/right edges of a page, or focus the viewer and press `←` / `→` to browse the original paper ([local PDF](/pdfs/von_neumann_2020_adrian_lewis.pdf), [canonical PDF](https://people.orie.cornell.edu/aslewis/publications/icm.pdf)):

{{< pdf-slides src="/pdfs/von_neumann_2020_adrian_lewis.pdf" title="Nonsmooth Optimization: Conditioning, Convergence and Semi-Algebraic Models (Lewis, ICM 2014)" aspect="17/22" >}}

## Lecture Slides (PDF)

Use the arrows, click the left/right edges of a slide, or focus the viewer and press `←` / `→` to browse Adrian S. Lewis's Pinhas Naor Lecture slides ([local slides PDF](/pdfs/von_neumann_2020_adrian_lewis_slides.pdf), [canonical slides PDF](https://people.orie.cornell.edu/aslewis/slides/beer-sheva18.pdf)):

{{< pdf-slides src="/pdfs/von_neumann_2020_adrian_lewis_slides.pdf" title="How Nonsmooth Optimization Usually Is (Adrian S. Lewis, Pinhas Naor Lecture Slides)" aspect="4/3" >}}

## Core Technical & Mathematical Contributions

### 1. Partly Smooth Functions and Active Manifold Identification

Lewis (2002) introduced **partly smooth functions** to generalize active-set geometry from linear and nonlinear programming to general nonsmooth, nonconvex problems. A function \(f : \mathbb{R}^n \to \overline{\mathbb{R}}\) is *partly smooth* at a point \(\bar{x}\) relative to a \(C^2\)-smooth manifold \(\mathcal{M} \ni \bar{x}\) if:

1. **Restricted Smoothness:** The restriction \(f|_{\mathcal{M}}\) is \(C^2\)-smooth near \(\bar{x}\).
2. **Normal Sharpness:** The tangent space to \(\mathcal{M}\) is orthogonal to the affine hull of the subdifferential, i.e., \(T_{\mathcal{M}}(\bar{x}) = \mathrm{par}(\partial f(\bar{x}))^\perp\).
3. **Continuity & Regularity:** \(f\) is Clarke-regular at \(\bar{x}\) and the subdifferential mapping \(\partial f\) is continuous along \(\mathcal{M}\).

Canonical examples include the \(\ell_1\) norm (smooth on fixed-support coordinate subspaces), the nuclear norm \(\|X\|_*\) (smooth on fixed-rank matrix manifolds), and the maximum eigenvalue function \(\lambda_{\max}(X)\) (smooth on matrices of fixed multiplicity). Together with Hare (2004), Lewis proved that under a nondegeneracy condition \(0 \in \mathrm{ri}\,\partial f(\bar{x})\), any converging sequence of proximal or subgradient-like iterates **identifies the active manifold \(\mathcal{M}\) in finitely many iterations**.

### 2. Spectral Functions and Eigenvalue Optimization

Many problems in semidefinite programming, robust control, and quantum information optimize a **spectral function** \(F = f \circ \lambda : \mathbb{S}^n \to \overline{\mathbb{R}}\), where \(\lambda(X) = (\lambda_1(X), \dots, \lambda_n(X))^\top\) maps a symmetric matrix \(X \in \mathbb{S}^n\) to its ordered eigenvalues and \(f : \mathbb{R}^n \to \overline{\mathbb{R}}\) is a permutation-invariant function.

Lewis proved sweeping **transfer principles** showing that variational properties of \(F\) on matrix space inherit directly from \(f\) on \(\mathbb{R}^n\). In particular, the Clarke/limiting subdifferential of \(F\) obeys the celebrated eigenvalue formula:

$$
\partial (f \circ \lambda)(X) = \left\{ U \, \mathrm{Diag}(y) \, U^\top : U \in \mathcal{O}(n), \; X = U \, \mathrm{Diag}(\lambda(X)) \, U^\top, \; y \in \partial f(\lambda(X)) \right\}.
$$

Analogous results for singular values \(f \circ \sigma\) on rectangular matrices unlocked the exact variational calculus of nuclear-norm regularization and matrix completion.

### 3. Semi-Algebraic Geometry, Generic Conditioning, and Nonsmooth Algorithms

Why do generic nonsmooth problems behave well in practice? With Bolte, Daniilidis, Drusvyatskiy, and Shiota, Lewis brought **real algebraic geometry** and **o-minimal (tame) structures** into optimization:

- **Genericity & Conditioning:** Almost every linear perturbation \(x \mapsto f(x) - \langle v, x \rangle\) of a semi-algebraic function has well-conditioned, nondegenerate critical points satisfying quadratic growth and partial smoothness.
- **Gradient Sampling & Nonsmooth BFGS:** With Burke and Overton, Lewis developed and analyzed **gradient sampling** algorithms for nonconvex, nonsmooth problems (such as \(H_\infty\) controller synthesis) and provided the first rigorous analysis of **BFGS on nonsmooth objectives**—explaining the astonishing empirical success of quasi-Newton methods on nonsmooth functions like \(f(x) = \|x\|_2\).
- **Alternating Projections (Lewis & Malick, 2008):** Proved local linear convergence of the method of alternating projections between nonconvex smooth manifolds meeting transversally, illuminating phase retrieval and low-rank matrix recovery.

## Lasting Impact

- **Foundations of Modern Signal Processing & ML:** Partial smoothness and spectral variational analysis directly explain sparsity identification in LASSO, low-rank recovery in matrix completion, and the geometry of structured regularizers.
- **Nonsmooth & Nonconvex Solver Design:** Gradient sampling, nonsmooth BFGS, and prox-linear methods (developed with Drusvyatskiy) became core algorithmic paradigms for nonconvex composite optimization.
- **Pedagogical Clarity:** His monograph *Convex Analysis and Nonlinear Optimization* (with Jonathan Borwein) trained a generation of optimization theorists in clean, geometric variational reasoning.

## Primary References

- Adrian S. Lewis, [*Active Sets, Nonsmoothness, and Sensitivity*](https://doi.org/10.1137/S1052623401387623), *SIAM Journal on Optimization*, Vol. 13, No. 3, pp. 702–725, 2002.
- Adrian S. Lewis, [*Convex Analysis on the Hermitian Matrices*](https://doi.org/10.1137/0806009), *SIAM Journal on Optimization*, Vol. 6, No. 1, pp. 164–177, 1996.
- James V. Burke, Adrian S. Lewis, and Michael L. Overton, [*A Robust Gradient Sampling Algorithm for Nonsmooth, Nonconvex Optimization*](https://doi.org/10.1137/030601296), *SIAM Journal on Optimization*, Vol. 15, No. 3, pp. 751–779, 2005.
- Jonathan M. Borwein and Adrian S. Lewis, *Convex Analysis and Nonlinear Optimization: Theory and Examples* (2nd ed.), Springer, 2006.
- INFORMS John von Neumann Theory Prize Citation: [Adrian S. Lewis (2020)](https://www.informs.org/Recognizing-Excellence/Award-Recipients/Adrian-S.-Lewis).
