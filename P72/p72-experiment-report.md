# Formal Verification of P72 with LPTP: Experiment Report

## 1. Problem Statement

P72 (multiway trees): write a predicate `bottom_up(Tree, Seq)` that
constructs the bottom-up order sequence of the nodes of a multiway tree.
Children come before their parent, and the trees of a forest are visited
from left to right. Multiway trees are represented as `t(X, F)`, where
`F` is a forest (a Prolog list of multiway trees).

For the example tree

```
T = t(a,[t(f,[t(g,[])]),t(c,[]),t(b,[t(d,[]),t(e,[])])])
```

the bottom-up sequence is `[g,f,c,d,e,b,a]`.

The problem also asks what happens when the predicate is run backwards:
the inverse is not a function (several trees share one bottom-up
sequence) and, with the natural clause order, the search does not
terminate.

## 2. Prolog Code

```prolog
mtree(t(_X, F)) :- mforest(F).
mforest([]).
mforest([T|Ts]) :- mtree(T), mforest(Ts).

bottom_up(t(X, F), Seq) :-
    bu_forest(F, FSeq),
    append(FSeq, [X], Seq).

bu_forest([], []).
bu_forest([T|Ts], Seq) :-
    bottom_up(T, Seq1),
    bu_forest(Ts, Seq2),
    append(Seq1, Seq2, Seq).

append([], L, L).
append([X|L1], L2, [X|L3]) :- append(L1, L2, L3).
```

- `bottom_up/2` is the required predicate: the sequence of a node is the
  sequence of its forest followed by the node label.
- `bu_forest/2` handles the forest (mutually recursive with
  `bottom_up/2`).
- `mtree/1` and `mforest/1` are specification predicates (well-formed
  multiway trees and forests); they are the induction measure in the
  proofs.
- `append/3` is the LPTP list library predicate, included in `.pl` so
  the program runs standalone; `p72.gr` omits it and the proofs import
  it from `$(lib)/list/list`.

## 3. Properties Proved

All results are in `p72.pr`; LPTP reports `p72 o.k.` with no error and
no warning.

| Name | Statement | Technique |
|------|-----------|-----------|
| `bu:types` | `bottom_up(T,S) => list(S)` and `bu_forest(F,S) => list(S)` | mutual structural induction on success (conjunction of two formulas) |
| `bottom_up:types` | `bottom_up(T,S) => list(S)` | corollary of `bu:types` |
| `bu_forest:types` | `bu_forest(F,S) => list(S)` | corollary of `bu:types` |
| `bu:termination` | `mtree(T) => terminates bottom_up(T,S)` and `mforest(F) => terminates bu_forest(F,S)` | mutual structural induction on the specification, with conjunction-termination blocks for the bodies |
| `bu:existence` | `mtree(T) => ex S: bottom_up(T,S)` and `mforest(F) => ex S: bu_forest(F,S)` | mutual structural induction on the specification, eliminating the forest witnesses with `exist` and using `append:existence` |
| `bu:uniqueness` | `bottom_up(T,S) => (bottom_up(T,S1) => S = S1)` and `bu_forest(F,S) => (bu_forest(F,S1) => S = S1)` | mutual success induction, curried form; the appended sequence is identified with `append:uniqueness` |

Six declarations (4 lemmas, 2 corollaries). Together they say that
`bottom_up/2` is a total, terminating function on well-formed multiway
trees whose result is always a list, and that the bottom-up sequence is
unique for a given tree.

## 4. Statistics

| File | Lines |
|------|-------|
| `p72.pl` | 35 |
| `p72.gr` | 34 |
| `p72.pr` | 247 |
| `p72_test.pl` | 104 |

Proof-to-code ratio (`.pr` / (`.pl` + `.gr`)): about 3.6.

## 5. Difficulties and Lessons Learned

- **Mutual recursion needs a conjunction of induction formulas.** Both
  `bottom_up/2` and `bu_forest/2` recurse through each other, so every
  proof is a mutual induction: the induction formula is a conjunction
  of one formula per predicate, and the steps follow the clauses in the
  order of the formulas (bottom_up clause, then the two bu_forest
  clauses). The `.gr` variable lists of the clauses are then matched
  positionally by the `step` variable lists.
- **Existentials after `=>` need parentheses.** LPTP's operators give
  `=>` precedence 950 and `:` precedence 970, so `P => ex s: Q` parses as
  `(P => ex s) : Q` and LPTP reports `` `=>' not allowed in term ''.
  Write `P => (ex s: Q)`.
- **The proof argument of a lemma with several proof steps is a list.**
  `:- lemma(Name, Formula, induction(...), assume(...))` is read as
  `lemma/4`; it must be `:- lemma(Name, Formula, [induction(...),
  assume(...)])`.
- **Conjunction termination needs nested `assume` blocks.** For a body
  `G1, G2, G3` the termination proof is `terminates G1`, then an
  `assume(succeeds G1, ...)` in which `terminates G2` and a second
  `assume(succeeds G2, ...)` for `terminates G3` are derived, and the
  conjunction is stated at each level. The type corollaries provide
  `list(...)` for the library `append:termination:1` precondition inside
  those blocks.
- **LPTP substitutes one equality at a time in predicate arguments.**
  From `append(S1,S2,S)`, `S1 = U0` and `S2 = V0`, the goal
  `append(U0,V0,S)` is not derived in one step. Restating it in two
  steps (`append(U0,S2,S)` and then `append(U0,V0,S)`) works.
- **The inducer's output is already instantiated in a base step.** For
  the `bu_forest([],[])` fact the step conclusion must be
  `all s1: succeeds bu_forest([],?s1) => [] = ?s1` (the inducer's output
  is `[]`, not a variable), and the step variable list is empty.
- **Completion introduces the body-only variables.** `bottom_up/2` has
  the intermediate forest sequence `FSeq` in its body; every completion
  yields `ex FSeq: ...`, which must be stated explicitly and eliminated
  with `exist` before its conjuncts can be used.
- **Backward direction.** With the natural clause order, running
  `bottom_up(T, Seq)` backwards does not terminate: `bu_forest(F, FSeq)`
  is called before `FSeq` is constrained by `append`, so it generates
  forests of unbounded length. The inverse is also not unique:
  `t(c,[t(a,[]),t(b,[])])` and `t(c,[t(b,[t(a,[])])])` both have the
  sequence `[a,b,c]`. The test file checks both facts (the first with a
  depth limit).
