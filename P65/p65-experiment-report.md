# Formal Verification of P65 with LPTP: Experiment Report

## 1. Problem Statement

P65: Layout a binary tree (2). Same node convention as P64, but with a
layout in which the horizontal distance between neighbouring nodes is
constant on every level. Nodes of the positioned tree are
`t(W,X,Y,L,R)`: label `W`, column `X`, row `Y`.

## 2. Prolog Code

```prolog
layout_binary_tree(nil, nil).
layout_binary_tree(t(W,L,R), PT) :-
    height(t(W,L,R), s(H0)),
    pow2(H0, D0),
    layout2(t(W,L,R), D0, s(0), D0, PT).

layout2(nil, _X, _Y, _D, nil).
layout2(t(W,L,R), X, Y, D, t(W,X,Y,PL,PR)) :-
    half(D, D2),
    minus(X, D2, XL),
    plus(X, D2, XR),
    layout2(L, XL, s(Y), D2, PL),
    layout2(R, XR, s(Y), D2, PR).
```

All arithmetic is on Peano naturals: `height/2`, `pow2/2`, `half/2`,
`max/3`, `leq/2`, `minus/3` are local helpers and `plus/3` comes from the
LPTP nat library.

Specification predicates: `btree/1`, `ptree/1` and the new

```prolog
grid(nil, _Y, _D, _X).
grid(t(W, X, Y, L, R), Y, D, X) :-
    half(D, D2),
    minus(X, D2, XL),
    plus(X, D2, XR),
    grid(L, s(Y), D2, XL),
    grid(R, s(Y), D2, XR).
```

`grid(PT,Y,D,X)` reads: `PT` is the grid laid out from column `X` at row
`Y` with offset `D` - the children of a node at `X` sit at `X-D/2` and
`X+D/2`, and the offset is halved at every level.

## 3. Properties Proved

`p65.pr`; LPTP reports `p65 o.k.` with no errors and no warnings.

| Name | Statement | Technique |
|------|-----------|-----------|
| `layout2:types` | `layout2(T,X,Y,D,PT) => ptree(PT)` | structural induction, completion |
| `half:types` | `half(D,H) => nat(H)` | structural induction |
| `half:termination` | `nat(D) => terminates half(D,H)` | two-step nat induction (stride 2) |
| `minus:types` | `minus(X,D,XL) & nat(X) => nat(XL)` | completion, `plus:types:3` |
| `minus:termination` | `nat(X) & nat(D) => terminates minus(X,D,XL)` | completion, `plus:termination:1` |
| `pow2:types` | `pow2(N,P) => nat(P)` | structural induction, `plus:types:2` |
| `pow2:termination` | `nat(N) => terminates pow2(N,P)` | nat induction, chained termination |
| `max:types` | `max(X,Y,Z) & nat(X) & nat(Y) => nat(Z)` | completion, case analysis |
| `leq:termination` | `nat(X) => terminates leq(X,Y)` | nat induction (local copy of `@=<`) |
| `max:termination` | `nat(X) & nat(Y) => terminates max(X,Y,Z)` | completion |
| `height:types` | `height(T,H) => nat(H)` | structural induction, `max:types` |
| `height:termination` | `btree(T) => terminates height(T,H)` | btree induction, chained termination |
| `layout2:termination` | `btree(T) & nat(X) & nat(Y) & nat(D) => terminates layout2(T,X,Y,D,PT)` | btree induction, nested `assume` for the 5-goal body |
| `layout_binary_tree:termination` | `btree(T) => terminates layout_binary_tree(T,PT)` | btree induction |
| `layout2:grid` | `layout2(T,X,Y,D,PT) => grid(PT,Y,D,X)` | structural induction |
| `half:uniqueness` | `half(D,H1) & half(D,H2) => H1 = H2` | structural induction, existentials |
| `half:double` | `nat(P) => half(P+P,P)` | nat induction, `@+` uniqueness |
| `pow2:half` | `pow2(s(N),P) & half(P,H) => pow2(N,H)` | completion, `half:double`, `half:uniqueness` |
| `times:double` | `nat(J) & nat(D2) => J*(D2+D2) = (J+J)*D2` | distributivity (both directions) |
| `plus:swap` | `nat(A) & nat(B) & nat(C) => (A+B)+C = (A+C)+B` | associativity + commutativity |
| `times:step:left` | `nat(J2) & nat(D2) & D2+D2 = D & s(J2)*D = X & XL+D2 = X => s(J2+J2)*D2 = XL` | `times:successor`, distributivity, `plus:injective:second` |

Total: 21 lemmas (1 pre-existing, 20 new).

### What the column rule part establishes

- `layout2:grid` says that the positioned tree is exactly the grid
  determined by `(X,Y,D)`: every node sits at the column the grid
  assigns, its children at `X-D/2` and `X+D/2`, and the offset passed
  down is `half(D)` - i.e. the offset halves at each level.
- `half:double` + `half:uniqueness` + `pow2:half` say that when the
  offset is a power of two, halving it gives the previous power:
  `pow2(s(N),P)` implies `half(P)` is `pow2(N)`.
- Together: `layout_binary_tree` starts `layout2` at row `s(0)` with
  `D0 = pow2(H0)`, so the offset at row `Y` is `2^(H-Y)`.

### What remains open: the closed-form slot formula

The formula `X = (2k-1) * 2^(H-Y)` for the left-to-right slot `k` of a
node is **not** formalized. The intended specification is a slot-indexed
grid: `col(PT,Y,D,J,X)` with `J` the 0-based slot (left child `2J`,
right child `2J+1`) and the check `X = (2*J+1)*D`, recursing only while
`half(D) <> 0` (the deepest nodes have no children). It was drafted and
removed again; what blocks it:

1. **Predicate arguments are not rewritten by equalities.** The check
   `times(s(J2),D,X)` propagates from a parent to its right child as
   `times(s(s(J2) @+ s(J2)),D2,XR)` with `XR = X+D2`. The needed
   arithmetic equality is provable, but LPTP will not rewrite `XR` (a
   variable of the `plus/3` goal) into `s(...) @* D2` inside the `times`
   predicate, so the induction hypothesis cannot be applied. The same
   wall stops `plus(D2,X,XR)` vs `plus(X,D2,XR)` style reorderings.
2. **No equality goals in `.gr` clause bodies.** Moving the check to
   `X = s(J2) @* D` would keep everything in the `@+`/`@*` world where
   LPTP's equational reasoning is strong, but a probe clause with
   `[n(=,2),...]` in its body fails in both directions; no `.gr` in the
   LPTP library uses `=` either.
3. **The offset-zero boundary.** At the deepest level `D = s(0)` and
   `half(D) = 0`; the child positions are then not odd multiples of the
   child offset. The recursion must stop there, which is why `col`
   needs a guarded helper (`col_children`) rather than one clause.

The arithmetic kernel that did get proved on the way is kept:
`times:double`, `plus:swap` and `times:step:left` (the left-child
propagation of the slot check). `times:step:right` was attempted but
not closed (it also ends in the predicate-argument wall).

## 4. Statistics

| File | Lines |
|------|-------|
| `p65.pl` | 64 |
| `p65.gr` | 113 |
| `p65.pr` | 538 |
| `p65_test.pl` | 74 |

- Lemmas: 21 (20 new).
- Tests: 24 checks, all `OK` (5 original layout checks, 19 new
  arithmetic/helper/grid checks).

## 5. Difficulties and Lessons Learned

- **The offset is halved, not the position.** Keeping `D = 2^(H-Y)` and
  passing `half(D)` to both children gives the same spacing formula at
  every level; no subtraction below zero is needed (`minus/3` is defined
  as `plus(Y,Z,X)`).
- **A leaf is not a special case.** `half(s(0),0)` makes the children's
  offset 0, so `t(W,nil,nil)` is handled by the general clause.
- **Step variables are matched positionally against the clause's
  variable list in the `.gr` file.** Listing them in another order
  produces `LPTP-Warning: mismatch in induction step` even when the
  printed hypothesis lists look identical (the warning prints the
  variables after renaming, so it hides the permutation). For `layout2`
  the order is `[w,l,r,x,y,d,pl,pr,d2,xl,xr]`.
- **`assume(P,Deriv,C)` yields `P => C`, not `C`.** To use the result of
  a helper's termination inside a clause body one has to nest the
  assumes and then apply the termination rule for conjunctions
  (`terminates G1`, `assume(succeeds G1, ... terminates (G2 & ...))`,
  `terminates (G1 & G2 & ...)`); the `by completion` step must be inside
  the outermost `assume` so that its preconditions are in context.
- **`plus` is the library `@+` predicate, but `leq/2` is local.**
  `leq:termination:1` from the nat library is about `@=<`, so the local
  `leq/2` needs its own termination lemma before `max:termination`.
- **Halving a doubled nat** (`half(P+P,P)`) needs `@+` uniqueness to
  identify the program's `P0 @+ P0` with the argument; the functional
  equality is then rewritten step by step (`s(s(?x @+ ?x)) = s(?x) @+ s(?x)`
  rather than the other direction was the one LPTP accepted).
