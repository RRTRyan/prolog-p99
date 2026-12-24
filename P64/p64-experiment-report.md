# Formal Verification of P64 with LPTP: Experiment Report

## 1. Problem Statement

P64: Layout a binary tree (1). Extend each node to `t(W,X,Y,L,R)` where
`X` is the inorder position and `Y` the depth (Peano, from 1).

## 2. Prolog Code

Program:

```prolog
layout_binary_tree(T, PT) :- layout(T, s(0), s(0), PT, _XEnd).

layout(nil, X, _Y, nil, X).
layout(t(W,L,R), X0, Y, t(W,X1,Y,PL,PR), X2) :-
    layout(L, X0, s(Y), PL, X1),
    layout(R, s(X1), s(Y), PR, X2).
```

The counter `X0` is the next free inorder position; the node takes `X1`,
the position returned by its left subtree, and the right subtree starts at
`s(X1)`.

Specification predicates (also in `p64.pl` / `p64.gr`, `append/3` coming
from the LPTP list library):

- `inorder_positions(PT,L)` - the inorder sequence of the `X` fields of the
  positioned tree `PT`.
- `count(X0,L,XEnd)` - `L = [X0, s(X0), ..., s^(n-1)(X0)]` and
  `XEnd = s^n(X0)`, i.e. `L` is the successive list of positions.
- `depths(T,Y,D)` - the inorder sequence of depths of the binary tree `T`,
  its root at depth `Y`.
- `depths_pt(PT,D)` - the inorder sequence of the `Y` fields of `PT`.

## 3. Properties Proved

`p64.pr`; LPTP reports `p64 o.k.` with no errors and no warnings.

| Name | Statement | Technique |
|------|-----------|-----------|
| `layout:types` | `layout(T,X,Y,PT,X2) => ptree(PT)` | structural induction, completion |
| `layout:termination` | `btree(T) => terminates layout(T,X,Y,PT,X2)` | structural induction on `btree`, completion |
| `count:append` | `count(X0,L1,X1) & count(X1,L2,X2) & append(L1,L2,L3) => count(X0,L3,X2)` | induction on `count`, existential elimination after `append` completion |
| `layout:depths` | `layout(T,X0,Y,PT,X2) => all d: depths_pt(PT,d) => depths(T,Y,d)` | structural induction on `layout`, quantified schema, completion |
| `layout:positions` | `layout(T,X0,Y,PT,X2) => all q: inorder_positions(PT,q) => count(X0,q,X2)` | structural induction on `layout`, quantified schema, `count:append` |
| `layout_binary_tree:depths` | `layout_binary_tree(T,PT) & depths_pt(PT,D) => depths(T,s(0),D)` | corollary, wrapper completion |
| `layout_binary_tree:positions` | `layout_binary_tree(T,PT) & inorder_positions(PT,Q) => ex Xe: count(s(0),Q,Xe)` | corollary, wrapper completion |

Total: 7 lemmas/corollaries (2 pre-existing, 5 new). Together,
`layout:positions` and `layout:depths` say that, reading the positioned
tree inorder, the `X` fields are exactly the successive positions starting
from the initial counter and the `Y` fields are exactly the depths; the
two wrapper corollaries instantiate the counters at `s(0)`, i.e. 1.

## 4. Statistics

| File | Lines |
|------|-------|
| `p64.pl` | 52 |
| `p64.gr` | 77 |
| `p64.pr` | 247 |
| `p64_test.pl` | 80 |

- Lemmas/corollaries: 7.
- Tests: 20 checks, all `OK`.

## 5. Difficulties and Lessons Learned

- **Arithmetic is not available.** Positions and depths are Peano terms,
  so the program only uses `s/1` and threading of counters; no `is/2`.
- **A precondition that is not the inducted predicate blocks induction.**
  The stronger statement `nat(X) & nat(Y) & layout(...) => ptree(PT) &
  nat(X2)` was rejected by LPTP with "cannot be used for induction" (two
  `nat` antecedents plus `layout`). Proving the unguarded `ptree` part
  alone works.
- **The same variable twice in a head is free in the ground representation.**
  `layout(nil,X,_Y,nil,X)` needs no equality goal in `.gr`: both positions
  are encoded as `$(x)`.
- **Quantified induction schema.** To express "the inorder list satisfies
  `count`", the induction is on `layout` with the schema
  `all [t,x0,y,pt,x2]: layout(?t,...) => (all q: inorder_positions(?pt,?q) => ...)`.
  The inner universally quantified variable must be renamed to a name that
  is not a variable of the clause being stepped through: with `all l` (and
  `l` the left subtree of the `t/3` clause) the step's final
  universal-generalization step was rejected as underivable, although every
  intermediate formula was accepted. Renaming to `all q` fixed it.
- **Existential elimination around completion.** After completing
  `append([?x0|?l],?l2,?l3)` to `ex l4: ?l3 = [?x0|?l4] & append(?l,?l2,?l4)`,
  the `exist(l4, ...)` block can conclude `count(?x0,?l3,?x2)` from
  `count(?x0,[?x0|?l4],?x2)`: the equation is only substituted at the
  `exist` conclusion boundary.
- **Do not reuse a step variable as the ex variable.** `ex l3: ...` inside a
  step that already has a free `?l3` is wrong; use a fresh name (`l4`).
- **Order of the step hypotheses.** For the `layout` clauses the hypothesis
  list is `[IH(left), IH(right), body(left), body(right)]`, and each IH is
  the whole schema instance at the recursive call's arguments.
