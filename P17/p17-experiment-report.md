# Formal Verification of P17 with LPTP: Experiment Report

## 1. Problem Statement

P17: Split a list into two parts, where the length of the first part is
given. No predefined predicates may be used.
`split([a,b,c,d,e,f,g,h,i,k],3,L1,L2)` gives `L1 = [a,b,c]` and `L2 = [d,e,f,g,h,i,k]`.

## 2. Prolog Code

```prolog
split(L, 0, [], L).
split([X|Xs], s(N), [X|Ys], Zs) :- split(Xs, N, Ys, Zs).
```

## 3. Properties Proved

Ten results (6 lemmas, 4 theorems).

| # | Name | Statement | Technique |
|---|------|-----------|-----------|
| 1 | `split:types` | `⇒ nat(N) & list(L1)` | success induction |
| 2 | **`split:append`** (thm) | `⇒ append(L1,L2,L)` | success induction |
| 3 | **`split:lh`** (thm) | `⇒ lh(L1) = N` | success induction + `lh:nil`, `lh:cons` |
| 4 | `split:list` | `list(L) ⇒ list(L2)` | 2 + `append:types:3` |
| 5 | `split:termination:1` | `nat(N) ⇒ terminates` | nat induction |
| 6 | `split:termination:2` | `list(L) ⇒ terminates` | list induction |
| 7 | `split:ground` | `gr(L) ⇒ gr(L1) & gr(L2)` | 2 + `append:ground:2` |
| 8 | `split:uniqueness` | same `L,N` ⇒ same `L1,L2` | success induction + completion |
| 9 | **`split:existence`** (thm) | `list(L) & nat(N) & N @=< lh(L) ⇒ ∃L1,L2` | list induction, case split on `nat(N)`, completion of `@=<` |
| 10 | **`split:append:converse`** (thm) | `list(L1) & append(L1,L2,L) ⇒ split(L,lh(L1),L1,L2)` | list induction on `L1` |

Theorems 2, 3 and 10 together say that `split(L,N,L1,L2)` holds exactly
when `L = L1 ** L2` and `lh(L1) = N`.

## 4. Statistics

| Metric | Value |
|--------|-------|
| Lines in `p17.pl` | 4 |
| Lines in `p17.gr` | 8 |
| Lines in `p17.pr` | 231 |
| Lines in `p17_test.pl` | 74 (10 checks, all OK) |
| Lemmas/theorems | 10 (6 lemmas, 4 theorems) |
| Proof-to-code ratio | ≈ 115:1 (231 / 2 clauses) |
| Errors on first attempt | 0 |

## 5. Difficulties and Lessons Learned

### Reusing the library for ground and list facts

`split:ground` and `split:list` need no induction. Each one is the
`append` characterisation (2) followed by a library lemma
(`append:ground:2` or `append:types:3`). Proving the relational
characterisation first pays off.

### Completion of `@=<` against `0`

`def succeeds ?n @=< 0 by completion` gives `?n = 0` directly. This is the
base case of the existence proof: a list with no elements can only be split at 0.
