# Formal Verification of P32 with LPTP: Experiment Report

## 1. Problem Statement

P32: Determine the greatest common divisor of two positive integer numbers using Euclid's algorithm.
`gcd(36,63,G)` gives `G = 9`. Numbers are Peano naturals.

## 2. Prolog Code

The LPTP library predicate (`$(lib)/nat/gcd.pl`) is used as the solution:

```prolog
gcd(X, Y, D) :- ( X @=< Y -> gcd_leq(X, Y, D) ; gcd_leq(Y, X, D) ).
gcd_leq(X, Y, D) :- ( X = 0 -> D = Y ; plus(X, Z, Y), gcd(X, Z, D) ).
```

## 3. Properties Proved

The library provides `gcd:types`, `gcd:(div)`, `gcd:complete` and `gcd:termination`. P32 adds 12 results
(6 lemmas, 4 theorems, 2 corollaries):

| Name | Statement | Technique |
|------|-----------|-----------|
| `times:one:inverse` | `z·w = 1 ⇒ z = 1` | case analysis with `nat` completion, `plus` completion |
| `times:cancel:one` | `a ≠ 0 & a·u = a ⇒ u = 1` | `less:totality`, `times:less:second` |
| **`(div):antisymmetric`** (thm) | `div(a,b) & div(b,a) ⇒ a = b` | `a·(z·w) = a`, then cancel |
| `(div):reflexive`, `(div):zero` | `div(d,d)`, `div(d,0)` | `introduction(div,2)` |
| `gcd:existence:bound` | for all `x + y < n`: `∃d gcd(x,y,d)` (and `gcd_leq`) | induction on the bound `n`, mirroring the library's termination proof |
| **`gcd:existence`** (thm) | `nat x & nat y ⇒ ∃d: gcd(x,y,d)` | instance `n = s(x+y)` |
| **`gcd:uniqueness`** (thm) | two results are equal | `gcd:(div)`, `gcd:complete`, antisymmetry |
| **`gcd:characterisation`** (thm) | `gcd(x,y,d) ⇔ d∣x & d∣y & ∀e (e∣x & e∣y ⇒ e∣d)` | ⇐ via existence and antisymmetry |
| `gcd:commutative` (cor) | `gcd(x,y,d) ⇒ gcd(y,x,d)` | characterisation |
| `gcd:zero` (cor) | `gcd(x,0,x)` | characterisation |
| `gcd:ground` | result is ground | `gcd:types`, `nat:ground` |

## 4. Statistics

| Metric | Value |
|--------|-------|
| Lines in `p32.pl` | 20 (library code repeated for testing) |
| Lines in `p32.gr` | 1 (no new predicate) |
| Lines in `p32.pr` | 347 |
| Lines in `p32_test.pl` | 35 (9 checks, all OK; exhaustive comparison with the integer gcd on 16×16 pairs) |
| Lemmas/theorems | 12 |
| LPTP runs | 3, plus 3 probes |

## 5. Difficulties and Lessons Learned

- **Success of a clause with if-then-else needs `by sld`.** `succeeds gcd_leq(0,?y,?y)` is *not* derivable as a
  bare step, and `def … by completion` does not help in that direction. The library's mergesort proof shows the
  way: state the guard and equalities (`0 = 0`, `?y = ?y`), then `succeeds gcd_leq(0,?y,?y) by sld`. The same
  works for the else branch from `?x <> 0`, `plus(…)` and the recursive call, and for the `fails ?x @=< ?y` branch
  of `gcd`.
- **Failed lemmas are not exported.** A lemma whose proof contains an error is left out of the `.thm` file. Any
  later `by lemma(...)` reference to it is then reported as an incorrect step. Fix errors from the top down.
- **Using an `<=>` theorem.** After `A <=> B by theorem(...)`, LPTP did not conclude `B` from `A` in one step.
  Writing the implication `A => B` explicitly, then `A`, then `B` works.
- **`?a <> 0` from `?a = s(?a0)`** needs `contra(?a = 0, [s(?a0) = 0, ff])`.
