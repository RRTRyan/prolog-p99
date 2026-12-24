# Formal Verification of P61 with LPTP: Experiment Report

## 1. Problem Statement

P61: Count the leaves of a binary tree. `leaves(T,N)` with Peano `N`.

## 2. Prolog Code

```prolog
leaves(nil, 0).
leaves(t(_, nil, nil), s(0)).
leaves(t(_, t(LN,LL,LR), R), N) :-
    leaves(t(LN,LL,LR), NL),
    leaves(R, NR),
    plus(NL, NR, N).
leaves(t(_, nil, t(RN,RL,RR)), N) :-
    leaves(t(RN,RL,RR), N).
```

## 3. Properties Proved

`p61.pr`; LPTP reports `p61 o.k.` with no errors or warnings.

| Name | Statement | Technique |
|------|-----------|-----------|
| `leaves:types` | `leaves(T,N) => nat(N)` | structural induction, completion, `plus:types:2` |

Total: 1 lemma. Not proved: existence and uniqueness of the count.

## 4. Statistics

| File | Lines |
|------|-------|
| `p61.pl` | 12 |
| `p61.gr` | 21 |
| `p61.pr` | 44 |
| `p61_test.pl` | 24 |

- Tests: 5 checks, all `OK`.

## 5. Difficulties and Lessons Learned

- **`t/3` arity mistakes are silent at the Prolog level.** A clause using
  `t(LL,LR)` (arity 2) never matches `t(Node,L,R)`, so the leaf count
  failed only for branching trees. Name all three arguments.
- **`.gr` head arguments must be single terms.** `[n(t,3),$(x)],[n(nil,0)],
  [n(nil,0)]` as separate list elements encodes four head arguments and
  LPTP reports `clauses for leaves/2 are corrupted`; the tree must be one
  argument `[n(t,3),$(x),[n(nil,0)],[n(nil,0)]]`.
- **Test expectations need a leaf count, not a node count.** The example
  `t(a,t(b,nil,nil),t(c,nil,t(d,nil,nil)))` has 2 leaves, not 3.
