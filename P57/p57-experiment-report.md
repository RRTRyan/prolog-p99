# Formal Verification of P57 with LPTP: Experiment Report

## 1. Problem Statement

P57: Binary search trees (dictionaries). Insert list elements from left
to right into a binary search tree using `add/3`, then use the
constructed tree to test symmetry as in P56. Duplicate keys are rejected,
so a strict BST invariant is maintained.

## 2. Prolog Code

```prolog
add(X, nil, t(X, nil, nil)).
add(X, t(K, L, R), t(K, L1, R)) :- X @< K, add(X, L, L1).
add(X, t(K, L, R), t(K, L, R1)) :- K @< X, add(X, R, R1).

construct(L, T) :- construct_acc(L, nil, T).
construct_acc([], T, T).
construct_acc([X|Xs], A, T) :- add(X, A, A1), construct_acc(Xs, A1, T).

test_symmetric(L) :- construct(L, T), symmetric(T).

bst(nil).
bst(t(K, L, R)) :-
    nat(K), bst(L), bst(R), all_less(L, K), all_greater(R, K).

all_less(nil, _K).
all_less(t(X, L, R), K) :- X @< K, all_less(L, K), all_less(R, K).

all_greater(nil, _K).
all_greater(t(X, L, R), K) :- K @< X, all_greater(L, K), all_greater(R, K).

all_nat([]).
all_nat([X|Xs]) :- nat(X), all_nat(Xs).
```

## 3. Properties Proved

| Name | Statement | Technique |
|------|-----------|-----------|
| `add:termination` | `add(X,T,Y)` terminates for every tree `T` and natural `X` | induction on `btree(T)`, completion with clause cases |
| `bst:btree` | every BST is a binary tree | induction on `bst/1` |
| `all_less:insert` | inserting `X < K` into a tree whose keys are all `< K` preserves `all_less` | induction on `all_less/2`, cases on `add` completion |
| `all_greater:insert` | dual bound preservation for `X > K` | symmetric induction |
| `add:bst` | inserting a natural key into a BST yields a BST | induction on `bst/1`, `all_less:insert`/`all_greater:insert` |
| `construct_acc:bst` | accumulating insertions of a natural list from a BST yields a BST | induction on `all_nat/1`, completion + `add:bst` |
| `construct:bst` | `construct/2` yields a BST when all list elements are naturals | completion + `construct_acc:bst` |
| `construct_acc:termination` | `construct_acc` terminates for natural lists and BST accumulators | induction on `all_nat/1`, chained termination assumptions |
| `construct:termination` | `construct(L,T)` terminates for natural lists | completion + `construct_acc:termination` |
| `test_symmetric:termination` | `test_symmetric(L)` terminates for natural lists | completion + `construct:termination` + `symmetric:termination` (P56) |
| `test_symmetric:specification` | `test_symmetric(L) <=> ex T: construct(L,T) & symmetric(T)` | both directions by completion/existential introduction |

10 lemmas + 1 theorem = 11 named results.

## 4. Statistics

| File | Lines |
|------|-------|
| `p57.pl` | 41 |
| `p57.gr` | 70 |
| `p57.pr` | 425 |
| `p57_test.pl` | 70 |

Proof-to-code ratio (`.pr` / (`.pl` + `.gr`)): about 3.8.
Tests: 15 checks, all OK.

## 5. Difficulties and Lessons Learned

- First termination attempt used `def succeeds add(...) by completion` and
  failed because `succeeds add(...)` was not in context; for termination
  steps use `terminates add(...) by completion` directly (or the relevant
  termination lemma).
- In `construct_acc:termination`, the recursive call
  `construct_acc(Xs,A1,T)` needs the BST guard for `A1` to apply the
  induction hypothesis. Chain the two calls with
  `assume(succeeds add(X,A,A1), [succeeds bst(A1) by lemma(add:bst), ...])`
  so the implication produced by termination completion of the conjunction
  is discharged.
- Termination statements must bind every output argument in quantifiers:
  `all [l,t]: ... terminates construct(?l,?t)`; leaving `t` free triggers
  `LPTP-Warning: free variables [t]`.
- `all_less`/`all_greater` are recursively defined over tree shape rather
  than only immediate children, so `all_less:insert` needs both child
  induction hypotheses; the bound is independent of the subtree size.
- Tests use Peano naturals via `to_peano/2` and load `../P19/p19.pl` for
  `nat/1` plus `../P56/p56.pl` for `symmetric/1`.
