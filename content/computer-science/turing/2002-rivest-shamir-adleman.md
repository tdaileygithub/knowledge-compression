---
title: "2002 Turing Award: Rivest, Shamir & Adleman — Public-Key Cryptography (RSA)"
linkTitle: "(2002) Rivest, Shamir & Adleman — RSA Cryptography"
weight: 2002
date: 2026-12-20
description: "Ronald L. Rivest, Adi Shamir, and Leonard M. Adleman received the 2002 ACM A.M. Turing Award for their ingenious contribution for making public-key cryptography useful in practice."
domains:
  - "Computer Science"
tags:
  - "turing-award"
  - "cryptography"
  - "public-key"
  - "rsa"
  - "number-theory"
timeline:
  id: "turing-2002"
  timelines:
    - "turing"
  date: "2002"
  display_date: "2002"
  era: "Cryptography, Internet, Concurrency & Modern Software (1996–2005)"
  milestone: "Rivest, Shamir & Adleman: Practical Public-Key Cryptography (RSA)"
  builds_on:
    - "turing-1976"
    - "turing-1982"
    - "turing-2000"
---

## Executive Summary

**Ronald L. Rivest**, **Adi Shamir**, and **Leonard M. Adleman** received the 2002 ACM A.M. Turing Award *"for their ingenious contribution for making public-key cryptography useful in practice."* In 1976, Whitfield Diffie and Martin Hellman (2015 Turing Award) had revolutionized cryptography by proposing **public-key (asymmetric) cryptography** and **digital signatures**—an encryption scheme using separate public and private keys so strangers could communicate securely without ever sharing a secret in advance. However, Diffie and Hellman left open a critical question: did a concrete mathematical **trapdoor one-way function** supporting both encryption and digital signatures actually exist?

In April 1977 at MIT's Laboratory for Computer Science, Rivest and Shamir spent months proposing candidate functions while Adleman tried to break them—until Rivest discovered a stunningly simple construction based on modular exponentiation and the presumed hardness of factoring large integers. Published in *Communications of the ACM* in February 1978 as [*A Method for Obtaining Digital Signatures and Public-Key Cryptosystems*](https://doi.org/10.1145/359340.359342), the **RSA** cryptosystem turned public-key cryptography from a theoretical concept into the global security backbone of electronic commerce, TLS/HTTPS, SSH, and software code signing.

## Conceptual Architecture

```mermaid
flowchart LR
    KeyGen["Key Generation: Choose Large Primes p, q -> n = p*q"] --> Pub["Public Key (e, n)"]
    KeyGen --> Priv["Private Key (d, n), where e*d = 1 mod phi(n)"]
    Msg["Plaintext Message M"] --> Enc["Encrypt: C = M^e mod n"]
    Pub --> Enc
    Enc --> Cipher["Ciphertext C (Over Public Channel)"]
    Cipher --> Dec["Decrypt: M = C^d mod n"]
    Priv --> Dec
    Msg --> Sign["Sign: S = H(M)^d mod n"]
    Priv --> Sign
    Sign --> Verify["Verify: H(M) == S^e mod n"]
    Pub --> Verify
```

## Original Paper (PDF)

Use the arrows, click the left/right edges of a page, or focus the viewer and press `←` / `→` to browse the original paper ([local PDF](/pdfs/turing_2002_rivest_shamir_adleman.pdf), [canonical PDF](https://people.csail.mit.edu/rivest/Rsapaper.pdf)):

{{< pdf-slides src="/pdfs/turing_2002_rivest_shamir_adleman.pdf" title="A Method for Obtaining Digital Signatures and Public-Key Cryptosystems (Rivest, Shamir & Adleman, 1978)" aspect="17/22" >}}

## Turing Lecture Slides (PDF)

Use the arrows, click the left/right edges of a slide, or focus the viewer and press `←` / `→` to browse Ron Rivest's Turing Award Lecture slides ([local slides PDF](/pdfs/turing_2002_rivest_shamir_adleman_slides.pdf), [canonical slides PDF](https://people.csail.mit.edu/rivest/pubs/ARS03.rivest-slides.pdf)):

{{< pdf-slides src="/pdfs/turing_2002_rivest_shamir_adleman_slides.pdf" title="The Early Days of RSA: History and Lessons (Ron Rivest, 2003 Turing Lecture Slides)" aspect="4/3" >}}

## Core Technical & Mathematical Contributions

### The RSA Trapdoor One-Way Permutation

RSA exploits the computational asymmetry between **multiplying two large prime numbers** (fast, polynomial time) and **factoring their product** (believed to be super-polynomial on classical computers).

1. **Key Generation:** Choose two large, distinct random primes \(p\) and \(q\), and compute the modulus \(n = pq\) and Euler's totient \(\varphi(n) = (p - 1)(q - 1)\) (or Carmichael's totient \(\lambda(n) = \operatorname{lcm}(p-1, q-1)\)).
2. **Exponents:** Choose a public exponent \(e\) with \(1 < e < \varphi(n)\) and \(\gcd(e, \varphi(n)) = 1\) (commonly \(e = 65537 = 2^{16} + 1\)). Compute the private exponent \(d\) as the modular multiplicative inverse via the extended Euclidean algorithm:

$$
e \cdot d \equiv 1 \pmod{\varphi(n)}
$$

3. **Encryption & Decryption:** Representing a plaintext message as an integer \(0 \le M < n\) (in practice after randomized padding such as OAEP), encryption and decryption are symmetric modular exponentiations:

$$
C \equiv M^e \pmod{n}, \qquad M \equiv C^d \pmod{n}
$$

### Proof of Correctness via Euler's Theorem

Because \(ed = 1 + k\,\varphi(n)\) for some integer \(k \ge 1\), for any \(M\) coprime to \(n\), Euler's theorem gives \(M^{\varphi(n)} \equiv 1 \pmod{n}\), and hence:

$$
C^d \equiv (M^e)^d \equiv M^{1 + k\varphi(n)} \equiv M \cdot \left(M^{\varphi(n)}\right)^k \equiv M \cdot 1^k \equiv M \pmod{n}
$$

Even when \(\gcd(M, n) \ne 1\), the Chinese Remainder Theorem (CRT) guarantees \(M^{ed} \equiv M \pmod{p}\) and \(M^{ed} \equiv M \pmod{q}\), so \(M^{ed} \equiv M \pmod{pq}\) holds for **every** integer \(M \in \{0, \dots, n-1\}\). Moreover, the CRT allows the private-key holder (who knows \(p\) and \(q\)) to accelerate decryption and signing by roughly \(4\times\) by computing \(C^{d \bmod (p-1)} \bmod p\) and \(C^{d \bmod (q-1)} \bmod q\) separately.

### Digital Signatures

Because RSA is a **trapdoor permutation** where encryption and decryption commute—\((M^d)^e \equiv (M^e)^d \equiv M \pmod{n}\)—the same mathematical primitive immediately yields **digital signatures**. To sign a document \(M\), the signer applies a cryptographic hash and padding scheme \(H(M)\) and computes the signature \(S \equiv H(M)^d \pmod{n}\) using their private key \(d\). Anyone possessing the public key \((e, n)\) can verify authenticity and non-repudiation by checking whether \(S^e \equiv H(M) \pmod{n}\).

### Security Foundations and Practical Deployment

Computing \(d\) from \((e, n)\) is polynomial-time equivalent to factoring \(n\). While the **RSA Problem** (computing \(e\)-th roots modulo \(n\)) is not known to be strictly equivalent to factoring, the best known classical attack remains factoring \(n\) via the **General Number Field Sieve (GNFS)**, whose heuristic running time is sub-exponential:

$$
L_n\!\left[\tfrac{1}{3}, \left(\tfrac{64}{9}\right)^{1/3}\right] = \exp\!\left( (1.923 + o(1)) (\ln n)^{1/3} (\ln \ln n)^{2/3} \right)
$$

In 1994, Peter Shor proved that a fault-tolerant quantum computer could factor \(n\) in polynomial time \(O((\log n)^3)\), motivating modern post-quantum migration—yet for nearly five decades, 2048-bit to 4096-bit RSA (paired with randomized padding schemes like OAEP and PSS to achieve IND-CCA2 and existential unforgeability) has withstood global cryptanalysis.

## Lasting Impact

RSA catalyzed the transformation of cryptography from a classified military art into an open, foundational pillar of computer science and the global Internet:

- **Internet Security Protocols:** TLS/HTTPS, X.509 Public Key Infrastructure (PKI), SSH, PGP/GPG, S/MIME, and DNSSEC all rely on RSA (alongside elliptic-curve cryptography) for authentication, certificate chains, and key exchange.
- **Broader Contributions of the Laureates:** Beyond RSA, Rivest designed the MD5/RC4/RC5/RC6 algorithms and co-authored *Introduction to Algorithms* (CLRS); Shamir invented **Shamir's Secret Sharing**, co-invented **differential cryptanalysis**, and proved \(\mathsf{IP} = \mathsf{PSPACE}\); and Adleman pioneered **DNA computing** and co-developed the APR primality test.

## Primary References

- Ronald L. Rivest, Adi Shamir, and Leonard M. Adleman, [*A Method for Obtaining Digital Signatures and Public-Key Cryptosystems*](https://doi.org/10.1145/359340.359342), *Communications of the ACM*, Vol. 21, No. 2, pp. 120–126, February 1978 ([MIT CSAIL PDF](https://people.csail.mit.edu/rivest/Rsapaper.pdf)).
- Whitfield Diffie and Martin E. Hellman, [*New Directions in Cryptography*](https://doi.org/10.1109/TIT.1976.1055638), *IEEE Transactions on Information Theory*, Vol. 22, No. 6, pp. 644–654, November 1976.
- ACM A.M. Turing Award Profiles: [Ronald L. Rivest](https://amturing.acm.org/award_winners/rivest_1403005.cfm), [Adi Shamir](https://amturing.acm.org/award_winners/shamir_2327856.cfm), and [Leonard M. Adleman (2002)](https://amturing.acm.org/award_winners/adleman_7308544.cfm).
