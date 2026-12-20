---
title: "2021 ACM A.M. Turing Award: Jack J. Dongarra — Numerical Linear Algebra & High-Performance Computing"
linkTitle: "(2021) Jack Dongarra — Numerical Linear Algebra & HPC"
weight: 2021
date: 2026-12-20
description: "How Jack J. Dongarra pioneered numerical linear algebra algorithms, BLAS/LAPACK/ScaLAPACK libraries, MPI, and the TOP500 benchmark that power modern supercomputing and AI."
domains: ["Computer Science"]
tags: ["turing-award", "hpc", "numerical-analysis", "linear-algebra", "supercomputing"]
timeline:
  id: "turing-2021"
  timelines: ["turing"]
  date: "2021"
  display_date: "2021"
  era: "Deep Learning, Quantum, Hardware & Modern Computing (2016–2025)"
  milestone: "Jack Dongarra: Numerical Linear Algebra & HPC Libraries"
  builds_on: ["turing-1970", "turing-1989", "turing-2017"]
---

## Executive Summary

Every major scientific simulation—from climate modeling, astrophysics, and nuclear fusion to structural engineering and deep neural network training—ultimately reduces to solving massive systems of linear equations, eigenvalue problems, and dense or sparse matrix factorizations. Yet as supercomputer hardware evolved rapidly from vector mainframes to cache-based microprocessors, distributed-memory clusters, and heterogeneous GPU exascale machines, scientific software risked becoming obsolete every few years.

**Jack J. Dongarra** (University of Tennessee, Oak Ridge National Laboratory, and University of Manchester) solved this crisis through an enduring architectural insight: **decouple high-level mathematical algorithms from low-level hardware kernels** via standardized, cache-aware building blocks.

Across four decades, Dongarra led or co-led the creation of the foundational open-source numerical software ecosystem:

- **LINPACK (1979) & HPL / TOP500 (1993):** Created both the dense linear-system solver library and the **LINPACK benchmark** used to rank the world's fastest supercomputers in the biannual TOP500 list.
- **BLAS (Basic Linear Algebra Subprograms, Levels 1–3):** Standardized vector-vector, matrix-vector, and matrix-matrix kernels (`GEMM`) that hardware vendors optimize to near-peak floating-point throughput.
- **LAPACK, ScaLAPACK, PLASMA, MAGMA & SLATE:** Redesigned dense linear algebra around **blocked, cache-friendly, communication-avoiding, and mixed-precision algorithms** spanning multicore CPUs, distributed MPI clusters, and multi-GPU exascale nodes.
- **MPI (Message Passing Interface) & Netlib:** Co-architected the universal standard for distributed-memory parallel programming and established Netlib as the premier open repository for mathematical software.

For pioneering contributions to numerical algorithms and libraries that enabled high-performance computational software to keep pace with exponential hardware improvements for over four decades, Dongarra received the **2021 ACM A.M. Turing Award**.

## Conceptual Architecture

```mermaid
flowchart TD
    APP["Scientific Applications & ML Frameworks (SciPy, NumPy, PyTorch, MATLAB)"] --> LIB["High-Level Solvers (LAPACK, ScaLAPACK, MAGMA, SLATE)"]
    LIB --> BLK["Blocked & Mixed-Precision Algorithms (LU, QR, Cholesky, SVD)"]
    BLK --> BLAS3["Level-3 BLAS (GEMM: O(n³) Flops / O(n²) Data)"]
    BLK --> MPI["Distributed Communication (MPI / Asynchronous Task DAGs)"]
    BLAS3 --> HW["Vendor-Tuned Hardware (CPUs, GPUs, Tensor Cores, Exascale Nodes)"]
    MPI --> HW
```

## Original Paper (PDF)

Use the arrows, click the left/right edges of a page, or focus the viewer and press `←` / `→` to browse the original paper ([local PDF](/pdfs/turing_2021_jack_dongarra.pdf), [canonical PDF](https://www.netlib.org/utk/people/JackDongarra/PAPERS/hpl.pdf)):

{{< pdf-slides src="/pdfs/turing_2021_jack_dongarra.pdf" title="The LINPACK Benchmark: Past, Present and Future (Dongarra, Luszczek & Petitet, 2003)" aspect="17/22" >}}

## Core Technical & Mathematical Contributions

### 1. Arithmetic Intensity and Level-3 BLAS (`GEMM`)

Early libraries like LINPACK were built on **Level-1 BLAS** (vector operations such as `AXPY`: \(\mathbf{y} \leftarrow \alpha \mathbf{x} + \mathbf{y}\)), which perform \(O(n)\) floating-point operations on \(O(n)\) memory words—an arithmetic intensity of \(O(1)\) flops per byte. On modern processors where memory bandwidth lags far behind floating-point speed, Level-1 and Level-2 BLAS are severely memory-bound.

Dongarra and collaborators recognized that reformulating matrix factorizations (LU, Cholesky, QR) into **blocked algorithms** expressed in terms of **Level-3 BLAS** matrix-matrix multiplication (`GEMM`):

$$
\mathbf{C} \leftarrow \alpha \mathbf{A}\mathbf{B} + \beta \mathbf{C}, \qquad \mathbf{A} \in \mathbb{R}^{m \times k},\; \mathbf{B} \in \mathbb{R}^{k \times n}
$$

achieves \(2mnk\) floating-point operations on only \(mn + mk + kn\) data elements. For square \(b \times b\) cache blocks, the **arithmetic intensity** scales linearly with block size \(b\):

$$
I(b) = \frac{2b^3}{3b^2 \cdot \text{sizeof}(\text{float})} \propto b
$$

This surface-to-volume effect lets LAPACK reuse data inside L1/L2 caches and registers, routinely sustaining over 80–90% of hardware peak FLOP/s across generations of CPUs and GPUs.

### 2. The LINPACK Benchmark (HPL) and Scaling Measurement

The High-Performance LINPACK (HPL) benchmark measures the rate (in FLOP/s) at which a computer solves a dense random \(n \times n\) linear system \(\mathbf{A}\mathbf{x} = \mathbf{b}\) via Gaussian elimination with partial pivoting (\(\mathbf{P}\mathbf{A} = \mathbf{L}\mathbf{U}\)), requiring:

$$
W_{\text{LU}}(n) = \frac{2}{3}n^3 + 2n^2 \text{ floating-point operations}
$$

To verify numerical stability, the solution \(\hat{\mathbf{x}}\) must satisfy the backward-error residual bound:

$$
\frac{\|\mathbf{A}\hat{\mathbf{x}} - \mathbf{b}\|_\infty}{\left(\|\mathbf{A}\|_\infty \|\hat{\mathbf{x}}\|_\infty + \|\mathbf{b}\|_\infty\right)\, n\,\varepsilon_{\text{mach}}} \le O(1)
$$

From 1993 to the exascale era (\(10^{18}\) FLOP/s), HPL documented more than nine orders of magnitude of supercomputing growth while exposing the widening gap between peak compute and memory bandwidth (later tracked by Dongarra's complementary **HPCG** conjugate-gradient benchmark).

### 3. Mixed-Precision Iterative Refinement

Modern GPUs and AI accelerators execute FP16/BF16 or FP32 matrix arithmetic \(2\times\) to \(16\times\) faster than IEEE 754 FP64 double precision. Dongarra and collaborators pioneered **mixed-precision iterative refinement**:

1. Factor \(\mathbf{A} \approx \mathbf{L}\mathbf{U}\) in fast lower precision (e.g., FP16/FP32) in \(O(n^3)\) time.
2. Compute residual \(\mathbf{r}_k = \mathbf{b} - \mathbf{A}\mathbf{x}_k\) in high precision (FP64) in \(O(n^2)\) time.
3. Solve \(\mathbf{L}\mathbf{U}\mathbf{d}_k = \mathbf{r}_k\) and update \(\mathbf{x}_{k+1} = \mathbf{x}_k + \mathbf{d}_k\) until FP64 accuracy is attained.

This delivers full 64-bit scientific accuracy at nearly 16-bit or 32-bit hardware speed.

### 4. Auto-Tuning and Communication-Avoiding Parallelism

Through **ATLAS** (Automatically Tuned Linear Algebra Software), Dongarra helped establish empirical auto-tuning—automatically searching cache block sizes, loop unrolling, and instruction schedules for each new processor. In **ScaLAPACK**, **PLASMA**, and **SLATE**, his teams replaced rigid fork-join barriers with 2D block-cyclic data layouts and dynamic DAG task scheduling to hide inter-node MPI latency on exascale supercomputers.

## Lasting Impact

- **Invisible Substrate of Scientific Computing & AI:** NumPy, SciPy, MATLAB, R, Julia, and deep learning linear-algebra backends all call BLAS and LAPACK interfaces designed by Dongarra's community.
- **Open-Source Standards:** Netlib, BLAS, LAPACK, and MPI proved that community-governed, portable open-source mathematical libraries can outlive decades of proprietary hardware turnover.
- **Exascale Readiness:** Dongarra's mixed-precision and heterogeneous GPU-aware designs bridged traditional HPC simulation with modern AI tensor hardware.

## Primary References

- Jack J. Dongarra, Piotr Luszczek, and Antoine Petitet, [*The LINPACK Benchmark: Past, Present and Future*](https://www.netlib.org/utk/people/JackDongarra/PAPERS/hpl.pdf), *Concurrency and Computation: Practice and Experience*, Vol. 15, No. 9, pp. 803–820, 2003.
- Jack J. Dongarra, Jeremy Du Croz, Sven Hammarling, and Iain Duff, [*A Set of Level 3 Basic Linear Algebra Subprograms*](https://dl.acm.org/doi/10.1145/77626.79170), *ACM Transactions on Mathematical Software*, Vol. 16, No. 1, pp. 1–17, March 1990.
- Jack J. Dongarra, [*A Not So Simple Matter of Software*](https://www.netlib.org/utk/people/JackDongarra/papers.html), ACM A.M. Turing Award Lecture, 2022.
- ACM A.M. Turing Award Citation: [Jack J. Dongarra (2021)](https://amturing.acm.org/award_winners/dongarra_3406337.cfm).
