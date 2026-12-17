# Formal Verification of P26 with LPTP: Experiment Report

## 1. Problem Statement

P26: Generate the combinations of K distinct objects chosen from the N
elements of a list, on backtracking.
`combination(3,[a,b,c,d,e,f],L)` gives `L = [a,b,c] ; [a,b,d] ; …`

## 2. Prolog Code

```prolog
combination(0, _L, []).
combination(s(K), L, [X|Xs]) :- el(X, L, R), combination(K, R, Xs).

el(X, [X|L], L).
el(X, [_Y|L], R) :- el(X, L, R).

subseq([], []).                               % specification predicate
subseq([X|Xs], [X|Ys]) :- subseq(Xs, Ys).
subseq(Xs, [_Y|Ys]) :- subseq(Xs, Ys).
```

## 3. Properties Proved

Fourteen results (10 lemmas, 3 theorems, 1 corollary).

| # | Name | Statement | Technique |
|---|------|-----------|-----------|
| 1 | `el:types` | `list(L) ⇒ list(R) & lh(R) @< lh(L)` | curried success induction; `less:one`, `less:weakening` |
| 2 | `el:ground` | `gr(L) ⇒ gr(X) & gr(R)` | curried success induction |
| 3 | `el:termination` | `list(L) ⇒ terminates` | list induction |
| 4 | `el:subseq` | `el(X,L,R) & subseq(Xs,R) ⇒ subseq([X\|Xs],L)` | success induction on `el` |
| 5 | `subseq:nil` | `list(L) ⇒ subseq([],L)` | list induction |
| 6 | `subseq:types` | `⇒ list(Xs) & list(Ys)` | success induction (3 clauses) |
| 7 | `combination:types` | `⇒ nat(K) & list(C) & lh(C) = K` | success induction |
| 8 | **`combination:subseq`** (thm) | `list(L) ⇒ subseq(C,L)` (soundness) | curried success induction + 1, 4, 5 |
| 9 | `combination:cons` | `combination(K,L,C) ⇒ combination(K,[Y\|L],C)` | completion, no induction |
| 10 | **`combination:completeness`** (thm) | `subseq(C,L) ⇒ combination(lh(C),L,C)` | success induction on `subseq` + 9 |
| 11 | **`combination:characterisation`** (cor) | `list(L) ⇒ (combination(K,L,C) ⇔ subseq(C,L) & lh(C) = K)` | 7, 8, 10 |
| 12 | `combination:ground` | `gr(L) ⇒ gr(C)` | curried success induction + 2 |
| 13 | `combination:termination` | `nat(K) & list(L) ⇒ terminates` | nat induction on `K`, nested conditional termination |
| 14 | **`combination:existence`** (thm) | `list(L) & K @=< lh(L) ⇒ ∃C` | nat induction on `K`, case split on `list` |

The tests also check that the number of solutions is the binomial
coefficient: C(12,3) = 220 and C(10,5) = 252.

## 4. Statistics

| Metric | Value |
|--------|-------|
| Lines in `p26.pl` | 13 (7 clauses) |
| Lines in `p26.gr` | 29 |
| Lines in `p26.pr` | 339 |
| Lines in `p26_test.pl` | 66 (10 checks, all OK) |
| Lemmas/theorems | 14 (10 lemmas, 3 theorems, 1 corollary) |
| Proof-to-code ratio | ≈ 48:1 (339 / 7 clauses) |
| LPTP runs | 1 (no errors) |

## 5. Difficulties and Lessons Learned

### Specify a generator by a characterisation

A predicate with many answers has no uniqueness property. Its functional
correctness is the exact set of answers. Here that is soundness (every
answer is a subsequence of length K) plus completeness (every such
subsequence is an answer). Termination for `nat(K) & list(L)` guarantees
the backtracking search is finite. The count C(n,k) cannot be stated in
LPTP's logic, so the test file checks it instead.

### Completeness by induction on the specification

`combination:completeness` uses induction on `subseq`, not on
`combination`. Each `subseq` clause maps to a direct construction. The
"skip" clause needs `combination:cons`, which is proved by completion
alone.

### Reusing proven patterns

All the patterns came from earlier problems: curried induction for
conditional properties, nested conditional termination, and the case split
on `list` with the `s(k) @=< lh([])` contradiction. The proof was accepted
on the first run.
