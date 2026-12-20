---
title: "1970 — James H. Wilkinson: Backward Error Analysis and Numerical Linear Algebra"
linkTitle: "(1970) James H. Wilkinson — Numerical Linear Algebra"
weight: 1970
date: 2026-12-20
description: "1970 ACM A.M. Turing Award: James H. Wilkinson's development of backward error analysis, stable matrix algorithms, and the foundations of modern numerical linear algebra."
domains: ["Computer Science"]
tags: ["turing-award", "numerical-analysis", "linear-algebra", "floating-point"]
timeline:
  id: "turing-1970"
  timelines: ["turing"]
  date: "1970"
  display_date: "1970"
  era: "Foundations of Programming, Compilers & Theory (1966–1975)"
  milestone: "James H. Wilkinson: Backward Error Analysis"
  builds_on: ["turing-1967", "turing-1968"]
---

## Executive Summary

**James H. Wilkinson** received the 1970 **A.M. Turing Award** for his research in numerical analysis that facilitated the use of high-speed digital computers, especially in matrix computations and **backward error analysis**. Beginning his computing career in 1946 as Alan Turing's assistant on the **Pilot ACE** at the UK National Physical Laboratory (NPL), Wilkinson bridged the gap between abstract linear algebra and the messy reality of finite-precision floating-point arithmetic.

In the early 1950s, many mathematicians feared that Gaussian elimination would fail catastrophically on large matrices due to accumulating rounding errors. Wilkinson overturned this pessimism by perfecting **backward error analysis**: instead of asking how far a computed answer \(\hat{x}\) lies from the exact answer \(x\), he asked whether \(\hat{x}\) is the *exact* answer to a slightly perturbed input problem. This conceptual inversion decoupled **algorithm stability** from **problem conditioning** and laid the mathematical foundation for modern scientific libraries like EISPACK, LINPACK, and LAPACK.

## Conceptual Architecture

Backward error analysis reframes floating-point rounding errors as tiny perturbations to the input data, cleanly separating the quality of the algorithm from the intrinsic sensitivity of the mathematical problem.

```mermaid
flowchart LR
    In["Exact Problem (A, b)"] --> Exact["Exact Solution x = A^-1 b"]
    In --> Alg["Floating-Point Algorithm (e.g., LU with Pivoting)"]
    Alg --> Comp["Computed Solution x_hat"]
    Pert["Perturbed Problem (A + DeltaA, b)"] -->|"Exact Solve"| Comp
    Comp --> Rel["Forward Error <= Condition Number * Backward Error"]
```

## Original Paper (PDF)

Use the arrows, click the left/right edges of a page, or focus the viewer and press `←` / `→` to browse the original paper ([local PDF](/pdfs/turing_1970_james_wilkinson.pdf), [canonical PDF](https://raw.githubusercontent.com/sysu/mirror-turing-lectures/master/1970-Some%20comments%20from%20a%20numerical%20analyst.pdf)):

{{< pdf-slides src="/pdfs/turing_1970_james_wilkinson.pdf" title="Some Comments from a Numerical Analyst (James H. Wilkinson, 1970 Turing Award Lecture)" aspect="17/22" >}}

## Core Technical & Mathematical Contributions

### 1. Backward Error Analysis and Conditioning

Consider solving a linear system \(Ax = b\) in floating-point arithmetic with unit roundoff \(u\). A **forward error** analysis attempts to bound \(\|\hat{x} - x\| / \|x\|\) directly—a notoriously intractable task when intermediate rounding errors interact nonlinearly.

Wilkinson's **backward error analysis** instead proves that the computed solution \(\hat{x}\) is the *exact* solution of a nearby system:

$$
(A + \Delta A)\hat{x} = b
$$

If an algorithm guarantees that \(\|\Delta A\| / \|A\| = O(u)\) (with a modest polynomial factor in the matrix dimension \(n\)), the algorithm is called **backward stable**. The forward error is then bounded transparently by multiplying the backward error by the **condition number** \(\kappa(A) = \|A\| \|A^{-1}\|\):

$$
\frac{\|\hat{x} - x\|}{\|x\|} \lesssim \kappa(A) \frac{\|\Delta A\|}{\|A\|}
$$

This single inequality revolutionized numerical analysis: if an answer is inaccurate, backward stability proves the fault lies in an ill-conditioned problem (large \(\kappa(A)\)), not in the algorithm.

### 2. Gaussian Elimination, Pivoting, and Growth Factors

Wilkinson proved that Gaussian elimination without pivoting can be arbitrarily unstable, whereas **Gaussian elimination with partial pivoting** yields an LU factorization \(PA \approx \hat{L}\hat{U}\) satisfying:

$$
\hat{L}\hat{U} = PA + \Delta A, \qquad \|\Delta A\|_\infty \le c(n) \, g_n \, u \, \|A\|_\infty
$$

where \(g_n = \max_{i,j,k} |a_{ij}^{(k)}| / \max_{i,j} |a_{ij}|\) is the **growth factor**. Although pathological matrices can theoretically achieve \(g_n = 2^{n-1}\), Wilkinson demonstrated that in practice \(g_n\) remains small under partial pivoting—explaining why Gaussian elimination works reliably on massive systems.

### 3. Eigenvalue Computations and Orthogonal Transformations

In his monumental treatise *The Algebraic Eigenvalue Problem* (1965), Wilkinson systematized algorithms for computing eigenvalues and eigenvectors:

- **Householder Reflections & Givens Rotations:** Orthogonal similarity transformations \(Q^T A Q\) preserve Euclidean norms (\(\|Q\|_2 = 1, \kappa_2(Q) = 1\)), preventing error amplification when reducing dense matrices to Hessenberg or tridiagonal form.
- **QR Algorithm & Wilkinson Shift:** For symmetric tridiagonal matrices, Wilkinson introduced the **Wilkinson shift**—choosing the eigenvalue of the trailing \(2 \times 2\) submatrix closer to \(a_{nn}\)—which guarantees global convergence and achieves **cubic convergence** near simple eigenvalues.
- **Wilkinson's Polynomial:** To illustrate extreme ill-conditioning in polynomial root-finding, Wilkinson constructed \(w(x) = \prod_{k=1}^{20} (x - k) = x^{20} - 210x^{19} + \dots\). Perturbing the single coefficient \(-210\) by \(2^{-23} \approx 1.19 \times 10^{-7}\) turns real roots \(10, \dots, 19\) into complex conjugate pairs with large imaginary parts—a stark warning against converting eigenvalue problems into characteristic polynomials.

### 4. Software Engineering for Mathematical Libraries

With Christian Reinsch, Wilkinson co-edited the *Handbook for Automatic Computation, Volume II: Linear Algebra* (1971), publishing rigorously tested ALGOL 60 procedures for matrix factorizations and eigensolvers. In his 1970 Turing Award lecture, *Some Comments from a Numerical Analyst* (1971), he stressed that numerical analysis is an experimental as well as theoretical science, shaped intimately by hardware arithmetic design.

## Lasting Impact

- **Modern Scientific Computing Stack:** Wilkinson's ALGOL routines were translated directly into Fortran to create **EISPACK** and **LINPACK**, which evolved into **LAPACK** and power NumPy, SciPy, MATLAB, and PyTorch's linear algebra backends.
- **IEEE 754 Floating-Point Standard:** Wilkinson's error-analysis methodology directly informed the design of IEEE 754 rounding rules and guard digits.
- **Algorithm Design Discipline:** Backward stability remains the gold standard for evaluating every new numerical algorithm in machine learning, physics simulation, and optimization.

## Primary References

- Wilkinson, James H. (1971). *Some Comments from a Numerical Analyst* (1970 ACM Turing Award Lecture). *Journal of the ACM*, 18(2), 137–147. [DOI: 10.1145/321637.321638](https://doi.org/10.1145/321637.321638)
- Wilkinson, James H. (1963). *Rounding Errors in Algebraic Processes*. Prentice-Hall / HMSO.
- Wilkinson, James H. (1965). *The Algebraic Eigenvalue Problem*. Oxford University Press.
- Wilkinson, James H., & Reinsch, Christian (1971). *Handbook for Automatic Computation, Vol. II: Linear Algebra*. Springer-Verlag.
