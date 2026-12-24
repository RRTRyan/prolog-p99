# Formal Verification of P62 with LPTP: Experiment Report

## 1. Problem Statement

P62: Collect the internal nodes of a binary tree in a list.
`internals(T,S)`: `S` is the list of the labels of the nodes of `T` with at
least one non-empty successor, in preorder.

## 2. Prolog Code

```prolog
internals(nil, []).
internals(t(_X, nil, nil), []).
internals(t(X, t(LN, LL, LR), R), [X|S]) :-
    internals(t(LN, LL, LR), SL),
    internals(R, SR),
    append(SL, SR, S).
internals(t(X, nil, t(RN, RL, RR)), [X|SR]) :-
    internals(t(RN, RL, RR), SR).
```

`btree/1` is the specification predicate for binary trees and `append/3`
comes from the LPTP list library (kept in `.pl` for standalone testing,
removed from `.gr`).

## 3. Properties Proved

`p62.pr`; LPTP reports `p62 o.k.` with no errors.

| Name | Statement | Technique |
|------|-----------|-----------|
| `internals:types` | `internals(T,S) => list(S)` | structural induction, completion, `append:types:2` |
| `btree:shape` | `btree(T) => T = nil \/ ex N,L,R: T = t(N,L,R) & btree(L) & btree(R)` | completion |
| `internals:nil` | `internals(nil,S) => S = []` | completion |
| `internals:leaf` | `internals(t(X,nil,nil),S) => S = []` | completion |
| `internals:uniqueness` | `internals(T,S1) & internals(T,Q) => S1 = Q` | structural induction, completion, `append:uniqueness` |
| `internals:exists:leaf` | `ex S: internals(t(X,nil,nil),S)` | completion |
| `internals:exists:right` | `internals(t(RN,RL,RR),SR) => ex S: internals(t(X,nil,t(RN,RL,RR)),S)` | completion |
| `internals:exists:left` | `internals(t(LN,LL,LR),SL) & internals(R,SR) => ex S: internals(t(X,t(LN,LL,LR),R),S)` | completion, `append:existence` |
| `internals:existence` | `btree(T) => ex S: internals(T,S)` | structural induction on `btree`, `btree:shape` case split, helper lemmas |
| `internals:termination` | `btree(T) => terminates internals(T,S)` | structural induction on `btree`, `btree:shape` case split, `append:termination:1` |

Total: 10 lemmas, all verified.

## 4. Statistics

| File | Lines |
|------|-------|
| `p62.pl` | 21 |
| `p62.gr` | 29 |
| `p62.pr` | 329 |
| `p62_test.pl` | 19 |

- Tests: 9 checks, all `OK`.

## 5. Difficulties and Lessons Learned

- **Nested head patterns are accepted by induction.** The clause
  `internals(t(X,t(LN,LL,LR),R),...)` produces an induction step whose
  head argument is a nested `t/3`; LPTP handled it as it did in P61.
- **Orientation of the conclusion in a nested uniqueness induction.**
  With the inner universal written `all q: ... => [?x|?s] = ?q` the step
  was rejected as underivable even though `?q = [?x|?s]` had been derived.
  Writing the universal as `all q: ... => ?q = [?x|?s]` (the same
  orientation as the derived equality) made the step pass. Keep the
  orientation of the step conclusion and of the final equality identical.
- **Overlapping clause heads need a shape case split.** `internals` has
  clauses for `t(X,nil,nil)`, `t(X,t(...),R)` and `t(X,nil,t(...))`, so
  completion at `internals(t(X,L,R),S)` leaves `L`/`R` as variables and
  cannot pick a clause syntactically. Split with `btree:shape`
  (`L = nil \/ ex ...: L = t(...)`) and do the completion in each branch
  on the *compound* instance (`internals(t(X,t(LN,LL,LR),R),S)`).
- **State helpers with the compound head pattern.** `internals:exists:leaf`,
  `internals:exists:right` and `internals:exists:left` are stated directly
  for the compound calls; the completion then matches the clause head
  syntactically instead of relying on an equality in context.
- **Existence helpers take the recursive call as a premise.** The recursive
  call of `internals` is on the whole child (`internals(t(LN,LL,LR),SL)`),
  so a separate induction on that child would not shrink. Only the main
  induction on `btree(T)` has the induction hypothesis at the children;
  the helpers just package one clause application given the results.
- **`append` termination needs `list(SL)`.** In the termination proof the
  precondition of `append:termination:1` comes from `internals:types` under
  `assume(succeeds internals(...))`, and the body conjunction is nested
  with the `t intro s` pattern (`terminates G1`, then
  `assume(succeeds G1, ..., terminates (G2 & G3))`).
- **Parenthesize an existential after `=>`.** `... => ex s: F` is a syntax
  error (`=> not allowed in term`); write `... => (ex s: F)`.
- **Instance implication before the `all` generalization.** For the
  completion side condition, state `?s = [?node|?s0] => terminates ...`
  first and then `all q: ?s = [?node|?q] => terminates ...`; LPTP does not
  generalize the instance on its own.
