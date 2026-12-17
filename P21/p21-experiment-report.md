# Formal Verification of P21 with LPTP: Experiment Report

## 1. Problem Statement

P21: Insert an element at a given position into a list.
`insert_at(alfa,[a,b,c,d],2,L)` gives `L = [a,alfa,b,c,d]`.

## 2. Prolog Code

```prolog
insert_at(X, L, K, R) :- remove_at(X, R, K, L).
```

The definition reuses **P20** directly: inserting is removing backwards.

## 3. Properties Proved

Twelve results (6 lemmas, 4 theorems, 2 corollaries).

| # | Name | Statement | Technique |
|---|------|-----------|-----------|
| 1 | `remove_at:list:reverse` | `remove_at(X,R,K,L) & list(L) ⇒ list(R)` | curried success induction |
| 2 | `remove_at:uniqueness:reverse` | same `X,K,L` ⇒ same `R` | success induction + completion |
| 3 | `remove_at:existence:reverse` | `list(L) & K @=< lh(L) ⇒ ∃R: remove_at(X,R,s(K),L)` | list induction, case split on `nat(K)` |
| 4 | **`insert_at:append`** (thm) | `⇒ ∃A,B: L = A ** B & R = A ** [X\|B] & s(lh(A)) = K` | `remove_at:append` (P20) |
| 5 | **`insert_at:append:converse`** (thm) | the converse | `remove_at:append:converse` (P20) |
| 6 | `insert_at:remove_at` (cor) | `insert_at(X,L,K,R) ⇒ remove_at(X,R,K,L)` | completion |
| 7 | `insert_at:element_at` (cor) | `⇒ element_at(X,R,K)` (P03) | 6 + `remove_at:element_at` |
| 8 | `insert_at:types` | `list(L) ⇒ list(R) & lh(R) = s(lh(L))` | 1 + `remove_at:types` |
| 9 | `insert_at:termination` | `nat(K) ⇒ terminates` | `remove_at:termination:2` |
| 10 | `insert_at:ground` | `gr(X) & gr(L) ⇒ gr(R)` | 4 + `append:ground:1/2` |
| 11 | `insert_at:uniqueness` | same `X,L,K` ⇒ same `R` | 2 |
| 12 | **`insert_at:existence`** (thm) | `list(L) & K @=< lh(L) ⇒ ∃R: insert_at(X,L,s(K),R)` | 3 |

## 4. Statistics

| Metric | Value |
|--------|-------|
| Lines in `p21.pl` | 5 |
| Lines in `p21.gr` | 5 |
| Lines in `p21.pr` | 230 |
| Lines in `p21_test.pl` | 59 (9 checks, all OK) |
| Lemmas/theorems | 12 (6 lemmas, 4 theorems, 2 corollaries) |
| Proof-to-code ratio | ≈ 230:1 (1 clause) |
| Errors on first attempt | 0 |

## 5. Difficulties and Lessons Learned

### Each mode needs its own proofs

P20 proved termination for both modes, but uniqueness, existence and types
only for the "remove" direction. Using the predicate backwards needs the
reverse versions (lemmas 1–3). Each is a short induction. Termination
needs nothing new: `remove_at:termination:2` (on `nat(K)`) already covers
the mode where `R` is unbound.

### Characterisations carry over

Theorems 4 and 5 restate P20's `append` characterisation with the
arguments swapped. Existential introduction needs the reordered
conjunction stated explicitly first (the P18 pitfall).
