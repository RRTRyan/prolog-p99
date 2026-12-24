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
| `leaves:ground` | `leaves(T,N) & gr(T) => gr(N)` | `leaves:types` + `nat:ground` |
| `leaves:termination` | `btree(T) => terminates leaves(T,N)` | structural induction on `btree/1`, case analysis on both subtrees, `plus:termination:1` |
| `leaves:existence` | `btree(T) => ex N: leaves(T,N)` | structural induction, `existence(@+,2)` |
| `leaves:uniqueness` | `leaves(T,N1) & leaves(T,N2) => N1 = N2` | structural induction, `plus:uniqueness` |

Total: 5 lemmas. The termination, existence and uniqueness of the leaf count are now covered.

## 4. Statistics

| File | Lines |
|------|-------|
| `p61.pl` | 11 |
| `p61.gr` | 13 |
| `p61.pr` | 254 |
| `p61_test.pl` | 20 |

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
- **Termination needs case analysis on the shape of both subtrees.** The
  two recursive clauses overlap (`t(_, t(...), R)` and `t(_, nil, t(...))`),
  so the induction step splits `L` and `R` with `btree:shape` and `cases`,
  and the `exist` blocks keep the equation `?l = t(...)` explicit: LPTP does
  not rewrite under `exist`, so the instance of the recursive call must be
  restated with the equation applied.
- **A term is not its `ex` instance.** To apply the induction hypothesis
  (which is stated for `?l`, not for its instance `t(?ln,?ll,?lr)`), both
  formulas have to be present; the equation `?l = t(...)` is a hypothesis,
  not a rewrite.
- **Existence follows the evaluator's own existential.** The completion of
  `leaves(t(_,t(...),R),N)` presents `ex [NL,NR]: ... plus(NL,NR,N)`;
  `existence(@+,2)` supplies the sum and the outer `exist` reuses it.
