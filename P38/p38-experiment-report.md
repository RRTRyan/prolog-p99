# Formal Verification of P38 with LPTP: Experiment Report

## 1. Problem Statement

P38: Compare the two methods of calculating Euler's totient function (P34 and P37), by counting the logical
inferences needed to compute phi(10090).

## 2. Prolog Code

```prolog
phi_agree(N, Phi) :- totient_phi(N, Phi), totient_phi_2(N, Phi).
```

## 3. Properties Proved

Four results (2 lemmas, 2 theorems).

| Name | Statement | Technique |
|------|-----------|-----------|
| **`phi_agree:characterisation`** (thm) | given `totient_phi(n,p1)` and `totient_phi_2(n,p2)`: `phi_agree(n,p1) ⇔ p1 = p2` | `totient_phi_2:uniqueness` (P37) |
| **`phi_agree:prime`** (thm) | `is_prime(s(p0)) ⇒ phi_agree(s(p0),p0)` | `totient_phi:prime` (P34) + `totient_phi_2:prime` (P37) |
| `phi_agree:termination` | `nat n ⇒ terminates` | both terminate |
| `phi_agree:uniqueness` | | `totient_phi:uniqueness` (P34) |

**Not proved:** `∀n ≥ 1: phi_agree(n,_)`. This needs the multiplicativity of phi (`gcd(a,b) = 1 ⇒ φ(ab) = φ(a)φ(b)`),
which in turn needs a bijection between residues (Chinese remainder theorem). The P34 definition, which counts
coprimes, gives no direct inductive handle on this. The agreement is tested on 1..60.

## 4. Benchmark

| n | P34 `totient_phi` | P37 `totient_phi_2` |
|---|------------------|--------------------|
| 1090 | 2,021,173 inferences | 38,366 inferences |

10090 was replaced by 1090: unary (Peano) arithmetic makes P34 roughly quadratic in n times the cost of a gcd by
subtraction. P37 is about 50 times cheaper on 1090, and the gap grows with n.

## 5. Statistics

| Metric | Value |
|--------|-------|
| Lines in `p38.pl` | 4 (1 clause) |
| Lines in `p38.gr` | 5 |
| Lines in `p38.pr` | 72 |
| Lines in `p38_test.pl` | 51 (4 checks, all OK) |
| Lemmas/theorems | 4 |
| LPTP runs | 1 |

## 6. Difficulties and Lessons Learned

- **Benchmark problems** have no specification to verify. The useful formal content is what *can* be said about
  the two implementations: equality on primes, and the reduction of "agreement" to an equation between two
  functional results.
- The general equivalence is left open on purpose. It is the kind of number-theoretic statement (multiplicativity)
  that would need a dedicated library of modular arithmetic in LPTP.
