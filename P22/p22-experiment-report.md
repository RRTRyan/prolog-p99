# Formal Verification of P22 with LPTP: Experiment Report

## 1. Problem Statement

P22: Create a list containing all integers within a given range.
`range(4,9,L)` gives `L = [4,5,6,7,8,9]`. The numbers are Peano naturals.

## 2. Prolog Code

```prolog
range(I, K, L) :- plus(I, N, K), seq(I, N, L).

seq(I, 0, [I]).
seq(I, s(N), [I|L]) :- seq(s(I), N, L).
```

## 3. Properties Proved

Eighteen results (15 lemmas, 3 theorems).

| Group | Results | Technique |
|-------|---------|-----------|
| arithmetic helpers | `less:successor:leq` (`x @< y ⇒ s(x) @=< y`), `plus:leq` (`plus(x,y,z) ⇒ x @=< z`), `plus:shift` (`plus(i,s(n),k) ⇒ plus(s(i),n,k)`) | success induction on `@<`/`plus`; `uniqueness/existence(@+,2)` + `plus:successor` |
| `seq` | `types` (`nat(N) & list(L) & lh(L) = s(N)`), `ground`, `termination:1` (`nat(N)`), `termination:2` (`list(L)`), `uniqueness`, `existence` | success / nat / list induction |
| `seq` correctness | `seq:member:sound`, `seq:member:complete` | curried success induction; `leq:transitive`, `leq:one:success`, `leq:antisymmetric`, `leq:less` |
| `range` | `types` (`nat(I) & list(L) & I @=< K`), **`range:lh`** (thm, `I + lh(L) = s(K)`), **`range:member`** (thm, `member(X,L) ⇔ I @=< X & X @=< K`), `ground`, `termination` (`nat(I) & nat(K)`), `uniqueness`, **`range:existence`** (thm, `nat(K) & I @=< K ⇒ ∃L`) | wrappers over the `seq` lemmas; `plus:injective:second` for uniqueness |

`range:types` gives `I @=< K` for every success, and `range:existence` gives the converse. So `range` succeeds exactly when `I @=< K`.
`range:lh` gives the length, and `range:member` gives the set of elements. Since `seq` builds `[I, s(I), …]`, the list is strictly increasing.

## 4. Statistics

| Metric | Value |
|--------|-------|
| Lines in `p22.pl` | 11 (3 clauses + `plus/3` for testing) |
| Lines in `p22.gr` | 14 |
| Lines in `p22.pr` | 407 |
| Lines in `p22_test.pl` | 62 (8 checks, all OK) |
| Lemmas/theorems | 18 (15 lemmas, 3 theorems) |
| Proof-to-code ratio | ≈ 135:1 (407 / 3 clauses) |
| LPTP runs | 2 |

## 5. Difficulties and Lessons Learned

### Choose the recursion that makes the proofs easy

The textbook solution recurses on `I @< K` and increments `I`. Its
termination measure is `K - I`, which needs a strengthened bound induction
(as in P09/P19). Computing the difference once with `plus(I,N,K)` and
counting `N` down makes every inductive proof a plain induction on `N` or
on the `seq` derivation.

### `0 @=< Y` does not make `Y` a natural

In the library, `0 @=< Y` is a fact, so `succeeds ?i @=< ?k` gives only
`nat(?i)`. Existence also needs `nat(?k)`, through `plus:types:3`, to get
`nat(N)` and call `seq:existence`. The first attempt failed on exactly this
step.

### Soundness and completeness as two lemmas

The `<=>` of `range:member` is assembled from two separate curried
inductions over `seq`. The inductive hypothesis is over `s(I)`, so the step
first rewrites `plus(I,s(N),K)` to `plus(s(I),N,K)` (lemma `plus:shift`).
