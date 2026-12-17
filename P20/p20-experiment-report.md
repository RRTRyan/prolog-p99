# Formal Verification of P20 with LPTP: Experiment Report

## 1. Problem Statement

P20: Remove the K'th element from a list.
`remove_at(X,[a,b,c,d],2,R)` gives `X = b` and `R = [a,c,d]`.

## 2. Prolog Code

```prolog
remove_at(X, [X|Xs], s(0), Xs).
remove_at(X, [Y|Xs], s(s(K)), [Y|Ys]) :- remove_at(X, Xs, s(K), Ys).
```

## 3. Properties Proved

Ten results (6 lemmas, 4 theorems).

| # | Name | Statement | Technique |
|---|------|-----------|-----------|
| 1 | `remove_at:nat` | `⇒ nat(K)` | success induction |
| 2 | **`remove_at:append`** (thm) | `⇒ ∃A,B: append(A,[X\|B],L) & append(A,B,R) & s(lh(A)) = K` | success induction, `append:types:1` + `lh:cons` |
| 3 | **`remove_at:append:converse`** (thm) | `list(A) & append(A,[X\|B],L) & append(A,B,R) ⇒ remove_at(X,L,s(lh(A)),R)` | list induction on `A`, completion of `append` |
| 4 | **`remove_at:element_at`** (thm) | `⇒ element_at(X,L,K)` (P03) | success induction |
| 5 | `remove_at:types` | `list(L) ⇒ list(R) & lh(L) = s(lh(R))` | curried success induction |
| 6 | `remove_at:termination:1` | `list(L) ⇒ terminates` | list induction |
| 7 | `remove_at:termination:2` | `nat(K) ⇒ terminates` | nat induction with an explicit clause conjunct |
| 8 | `remove_at:ground` | `gr(L) ⇒ gr(X) & gr(R)` | 2 + `append:ground:1/2` |
| 9 | `remove_at:uniqueness` | same `L,K` ⇒ same `X,R` | success induction + completion |
| 10 | **`remove_at:existence`** (thm) | `list(L) & K @< lh(L) ⇒ ∃X,R: remove_at(X,L,s(K),R)` | list induction, case split on `nat(K)` |

## 4. Statistics

| Metric | Value |
|--------|-------|
| Lines in `p20.pl` | 4 |
| Lines in `p20.gr` | 8 |
| Lines in `p20.pr` | 301 |
| Lines in `p20_test.pl` | 68 (10 checks, all OK) |
| Lemmas/theorems | 10 (6 lemmas, 4 theorems) |
| Proof-to-code ratio | ≈ 150:1 (301 / 2 clauses) |
| LPTP runs | 2 |

## 5. Difficulties and Lessons Learned

### Termination on `K` when the recursion passes `s(K)`

The recursive call is `remove_at(X,Xs,s(K),Ys)` for the head counter
`s(s(K))`. Nat induction on the counter `k` gives the hypothesis for `k`,
but the completion conjunct is stated with `s(?k0)` where `?k = s(?k0)`.
LPTP does not substitute automatically. The fix is to give the conjunct
explicitly:

```prolog
assume(?k = s(?k0), [terminates remove_at(?x,?xs,?k,?ys),
                     terminates remove_at(?x,?xs,s(?k0),?ys)], ...),
all [k0,xs,ys]: ?k = s(?k0) => terminates remove_at(?x,?xs,s(?k0),?ys)
```

### One characterisation, many consequences

`remove_at:ground` follows from theorem 2 and the library's
`append:ground:1/2`, with no induction. The P03 link (4) is a three-line
success induction, because both predicates walk the list the same way.
