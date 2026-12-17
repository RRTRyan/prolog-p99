# Formal Verification of P40 with LPTP: Experiment Report

## 1. Problem Statement

P40: Goldbach's conjecture says that every positive even number greater than 2 is the sum of two primes. Write a
predicate that finds the two primes that sum up to a given even integer. `goldbach(28, L)` gives `L = [5,23]`.

## 2. Prolog Code

```prolog
goldbach(N, L) :- gb(N, s(s(0)), L).
gb(N, P, L) :- plus(P, Q, N), ( prime_pair(P, Q) -> L = [P,Q] ; gb(N, s(P), L) ).
prime_pair(P, Q) :- is_prime(P), is_prime(Q).
```

## 3. Properties Proved

Thirteen results (9 lemmas, 4 theorems).

| Name | Statement | Technique |
|------|-----------|-----------|
| `prime_pair:termination` | for naturals | `is_prime:termination` (P31) |
| `gb:sound` | `L = [a,b]`, `a + b = n`, both prime, `p ≤ a`, and no `c ∈ [p,a)` gives a prime pair | success induction with **two steps for the one clause** (one per if-then-else branch) |
| `gb:uniqueness` | | success induction; the branches exclude each other (`succeeds` vs `fails prime_pair`); `plus:cancel` (P19) |
| `gb:termination:step`, `:none`, `:dist`, `gb:termination` | `nat n & nat p ⇒ terminates` | induction on the distance `n − p`; at distance 0 the next call fails because `s(n) ≤ n` is impossible |
| `gb:complete` | if `p ≤ c` and `(c,d)` is a prime pair summing to `n`, then `∃l gb(n,p,l)` | induction on `c − p`; `terminates prime_pair` gives `succeeds ∨ fails`, then `by sld` |
| **`goldbach:sound`** (thm) | `L = [p,q]`, `p + q = n`, both prime, `p` minimal | `gb:sound` with `p = 2` |
| **`goldbach:complete`** (thm) | `(∃ prime c, d: c + d = n) ⇒ ∃l goldbach(n,l)` | `gb:complete`, `2 ≤ c` from `is_prime:sound` |
| **`goldbach:termination`**, **`goldbach:uniqueness`** (thm) | for every `nat n` | |
| `goldbach:ground` | | |

**Not provable:** `∀ even n ≥ 4: ∃l goldbach(n,l)`. This is Goldbach's conjecture itself. `goldbach:complete`
reduces existence to it exactly. The test checks it for every even number from 4 to 100.

## 4. Statistics

| Metric | Value |
|--------|-------|
| Lines in `p40.pl` | 15 (3 clauses) |
| Lines in `p40.gr` | 19 |
| Lines in `p40.pr` | 465 |
| Lines in `p40_test.pl` | 41 (9 checks, all OK) |
| Lemmas/theorems | 13 |
| LPTP runs | 1, plus 3 probes |

## 5. Difficulties and Lessons Learned

- **Success induction splits if-then-else clauses.** For a clause `H :- A, (C -> B1 ; B2)`, LPTP expects
  *two* `step`s with the same variables. The first has hypotheses `[A, C, B1]`; the second has
  `[IH…, A, fails C, B2]`. The IH appears only where the recursive call is. A probe that deliberately gave a wrong
  step made LPTP print the expected hypotheses ("mismatch in induction step").
- **Termination when the recursion runs past the bound.** At distance 0 the recursive call `gb(n,s(n),_)` still
  has to terminate. It does, because its `plus(s(n),q,n)` can never succeed. The helper lemma
  `gb:termination:none` captures "the first goal never succeeds".
- **Open conjectures.** `goldbach:complete` is the strongest honest existence statement: the program finds a
  decomposition whenever one exists.
