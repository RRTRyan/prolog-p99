# Formal Verification of P05 with LPTP: Experiment Report

## 1. Problem Statement

P05: Reverse a list. `my_reverse(L1, L2)` holds when `L2` is `L1` in
reverse order.

## 2. Prolog Code

```prolog
my_reverse(L1, L2) :- rev_acc(L1, [], L2).

rev_acc([], A, A).
rev_acc([X|L1], A, L3) :- rev_acc(L1, [X|A], L3).
```

This is the linear-time accumulator version. `rev_acc` is clause-for-clause
the library's `a_reverse/3` (`lib/list/reverse`), and `my_reverse` is the
library's `reverse/2`. The library also has the quadratic `n_reverse/2`
(reverse the tail, then append the head) and the function `rev`, defined
from `n_reverse`. The library theorem `reverse:success` already connects
`reverse` and `n_reverse`.

## 3. Properties Proved

Twenty results. The proof strategy is equivalence with the library,
followed by transfer.

| # | Name | Statement | Technique |
|---|------|-----------|-----------|
| 1 | `rev_acc:a_reverse` | `rev_acc ⇒ a_reverse` | success induction |
| 2 | `a_reverse:rev_acc` | `a_reverse ⇒ rev_acc` | success induction |
| 3 | `my_reverse:reverse` (thm) | `my_reverse(L1,L2) ⇔ reverse(L1,L2)` | completion of both wrappers + 1, 2 |
| 4–5 | `my_reverse:reverse:1/2` (cor) | each direction of 3 | instantiate the iff |
| 6–7 | `reverse:n_reverse:1/2` (cor) | each direction of `reverse:success` | instantiate the iff |
| 8 | `my_reverse:rev` | `my_reverse(L1,L2) ⇒ list(L1) & rev(L1) = L2` | `uniqueness(rev,1)` |
| 9 | `my_reverse:existence` | `list(L) ⇒ my_reverse(L, rev(L))` | `existence(rev,1)` |
| 10 | `my_reverse:types` | `⇒ list(L1) & list(L2)` | via `n_reverse:types` |
| 11 | `rev_acc:termination` | `list(L1) ⇒ terminates rev_acc(L1,A,L3)` | list induction, curried over `A`, `L3` |
| 12 | `my_reverse:termination` | `list(L1) ⇒ terminates` | wrapper, no induction |
| 13 | `rev_acc:ground` | `rev_acc(L1,A,L3) & gr(L1) & gr(A) ⇒ gr(L3)` | success induction |
| 14 | `my_reverse:ground` | `gr(L1) ⇒ gr(L2)` | wrapper |
| 15 | `my_reverse:uniqueness` | same `L1` ⇒ same `L2` | both equal `rev(L1)` |
| 16 | `my_reverse:involution` (thm) | `my_reverse(L1,L2) ⇒ my_reverse(L2,L1)` | via `n_reverse:involution` |
| 17 | `my_reverse:permutation` (thm) | `⇒ permutation(L1,L2)` | via `rev:permutation` |
| 18 | `my_reverse:member` (cor) | `member(X,L1) ⇒ member(X,L2)` | via `permutation:member` |
| 19 | `my_reverse:lh` (cor) | `lh(L1) = lh(L2)` | via `permutation:length` |
| 20 | `my_reverse:my_length` (thm) | `my_length(L1,N) ⇒ my_length(L2,N)` | link with **P04** |

Only four results need induction: 1, 2, 11 and 13. All the deep facts
(involution, permutation, length) come from `lib/list/reverse` and
`lib/list/permutation`.

## 4. Statistics

| Metric | Value |
|--------|-------|
| Lines in `p05.pl` | 5 |
| Lines in `p05.gr` | 14 |
| Lines in `p05.pr` | 300 |
| Lines in `p05_test.pl` | 100 (21 checks, all OK) |
| Lemmas/theorems | 20 (10 lemmas, 4 theorems, 6 corollaries) |
| Proof-to-code ratio | ≈ 100:1 (300 / 3 clauses) |
| Errors on first attempt | 9 (one root cause, see below; fixed on 2nd attempt) |

## 5. Difficulties and Lessons Learned

### An `<=>` theorem cannot be applied as an implication directly

The first attempt wrote, for example:

```prolog
succeeds reverse(?l1,?l2) by theorem(my_reverse:reverse)
```

where `my_reverse:reverse` is a biconditional. LPTP rejects this
(`incorrect derivation step`). An iff has to be instantiated first, and the
side you need is then derived from it in a separate step:

```prolog
succeeds my_reverse(?l1,?l2) <=> succeeds reverse(?l1,?l2)
  by theorem(my_reverse:reverse),
succeeds reverse(?l1,?l2)
```

The library's `reverse:failure` uses exactly this pattern. The clean fix
is a pair of one-line corollaries, one per direction (results 4–7), which
are then cited with `by corollary(...)`. That one mistake caused all 9
errors of the first run, because every later lemma depended on it.

### Order of `assert_clauses` in the `.gr`

`rev_acc` is declared before `my_reverse`, which calls it. This follows
the library's `reverse.gr`, where `a_reverse` comes before `reverse`.

### Cross-problem `needs_thm`

Unlike P03, which needed only P01's *definition*, P05 uses P04's *lemmas*
(`my_length:lh`, `my_length:lh:equal`). It therefore declares both
`needs_gr` and `needs_thm` for `$(tmp)/p04`, and P04 must be verified first.
