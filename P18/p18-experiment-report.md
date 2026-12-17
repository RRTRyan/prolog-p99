# Formal Verification of P18 with LPTP: Experiment Report

## 1. Problem Statement

P18: Extract a slice from a list. Given two indices `I` and `K`, the slice
contains the elements from position `I` to position `K` of the original
list, both included, counting from 1.
`slice([a,b,c,d,e,f,g,h,i,k],3,7,L)` gives `L = [c,d,e,f,g]`.

## 2. Prolog Code

```prolog
slice(L, s(I), K, S) :- split(L, I, _A, R), plus(I, M, K), split(R, M, S, _B).
```

`split/4` comes from **P17** and `plus/3` from the LPTP nat library.

## 3. Properties Proved

Nine results (6 lemmas, 3 theorems).

| # | Name | Statement | Technique |
|---|------|-----------|-----------|
| 1 | `plus:function` | `nat(X) & plus(X,Y,Z) ⇒ X @+ Y = Z` | `uniqueness(@+,2)` |
| 2 | `plus:uniqueness:2` | `plus(X,Y1,Z) & plus(X,Y2,Z) ⇒ Y1 = Y2` | 1 + `plus:injective:second` |
| 3 | **`slice:append`** (thm) | `slice(L,s(I),K,S) ⇒ ∃A,R,B: L = A ** R, R = S ** B, lh(A) = I, I @+ lh(S) = K` | completion + `split:append`, `split:lh` (P17) |
| 4 | **`slice:append:converse`** (thm) | `A ** (S ** B) = L ⇒ slice(L, s(lh(A)), lh(A) @+ lh(S), S)` | `split:append:converse` (P17) + `existence(@+,2)` |
| 5 | `slice:types` | `⇒ list(S)` | completion + `split:types` |
| 6 | `slice:termination` | `list(L) ⇒ terminates` | completion with head equation `I = s(I0)`; the 3-goal body |
| 7 | `slice:ground` | `gr(L) ⇒ gr(S)` | `split:ground` twice |
| 8 | `slice:uniqueness` | same `L,I,K` ⇒ same `S` | `split:uniqueness` twice + 2 |
| 9 | **`slice:existence`** (thm) | `list(L) & I @=< K & K @=< lh(L) ⇒ ∃S: slice(L,s(I),K,S)` | `leq:plus`, `append:lh`, `leq:plus:inverse`, `split:existence` |

Theorems 3 and 4 together say that `S` is exactly the block of `L` after
the first `I` elements, of length `K - I`. So it holds the elements at
positions `I+1 … K` in 0-based terms, which is `I'..K` for `I' = s(I)`.

## 4. Statistics

| Metric | Value |
|--------|-------|
| Lines in `p18.pl` | 10 (1 clause + library `plus/3` for testing) |
| Lines in `p18.gr` | 5 |
| Lines in `p18.pr` | 201 |
| Lines in `p18_test.pl` | 71 (11 checks, all OK) |
| Lemmas/theorems | 9 (6 lemmas, 3 theorems) |
| Proof-to-code ratio | ≈ 201:1 (1 clause) |
| LPTP runs | 2 (plus one probe) |

## 5. Difficulties and Lessons Learned

### Moving between `plus/3` and `@+`

The library defines the function `@+` from the predicate `plus/3`. Going
from the predicate to the function takes `?x @+ ?y = ?z by uniqueness(@+,2)`
(needs `nat(?x)` and `succeeds plus(?x,?y,?z)` in context). Going the
other way takes `succeeds plus(?x,?y,?x @+ ?y) by existence(@+,2)`. A probe
file must load `needs_thm($(lib)/nat/nat)`, otherwise both steps fail.

### Termination with a head pattern and a 3-goal body

The completion conjunct is
`all [i0,a,r,m,b]: ?i = s(?i0) => terminates (G1 & G2 & G3)`.
`terminates (G1 & G2 & G3)` was accepted from `terminates G1` plus
`assume(succeeds G1, …, terminates (G2 & G3))`.

### Existential introduction over a long conjunction

`ex [a,r,b]: C1 & C2 & C3 & C4` was rejected even with each `Ci` in context,
because one of them came from an equality chain. Stating the whole
conjunction as its own step first fixed it.

### Existence through arithmetic

Existence needs `M = K - I` with `M @=< lh(R)`. The chain is:
- `leq:plus` gives `plus(I,M,K)`;
- `append:lh` gives `lh(A) @+ lh(R) = lh(L)`;
- rewriting `K @=< lh(L)` gives `I @+ M @=< I @+ lh(R)`;
- `leq:plus:inverse` then gives `M @=< lh(R)`.
