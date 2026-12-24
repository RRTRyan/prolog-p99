# Formal Verification of P71 with LPTP: Experiment Report

## 1. Problem Statement

P71 (multiway trees): the *internal path length* of a multiway tree is
the total sum of the path lengths from the root to all nodes of the tree
(the root has path length 0, its children 1, and so on). For the example
tree of P70,

```
T = t(a,[t(f,[t(g,[])]),t(c,[]),t(b,[t(d,[]),t(e,[])])])
```

the internal path length is 9. The task is to write `ipl(Tree, IPL)` for
the flow pattern `(+,-)`, with `IPL` a Peano natural.

## 2. Prolog Code

```prolog
ipl(t(_X, F), IPL) :- ipl_f(F, s(0), 0, IPL).

ipl_f([], _D, A, A).
ipl_f([t(_X, F1)|F2], D, A, IPL) :-
    plus(D, A, A1),
    ipl_f(F1, s(D), A1, A2),
    ipl_f(F2, D, A2, IPL).

plus(0, Y, Y).
plus(s(X), Y, s(Z)) :- plus(X, Y, Z).
```

`ipl_f(F, D, A, IPL)` computes `IPL = A +` the sum of the depths of all
nodes of the forest `F`, where the roots of `F` are at depth `D`. The
forest is walked left to right: the depth `D` of a tree root is added to
the accumulator, its children are visited at depth `s(D)`, and its
siblings at depth `D`. `ipl/2` starts the walk at depth `s(0)` (the
children of the root; the root itself contributes 0) with accumulator 0.
`plus/3` is the LPTP nat library predicate, repeated in `p71.pl` for
standalone testing and omitted from `p71.gr`.

The specification predicates `istree/1` and `forest/1` (a multiway tree
is `t(X,F)` with `F` a forest, i.e. a list of multiway trees) are used to
state termination and existence.

## 3. Properties Proved

All results are in `p71.pr`; LPTP reports `p71 o.k.` with no error and no
warning.

| Name | Statement | Technique |
|------|-----------|-----------|
| `ipl_f:types` | `ipl_f(F,D,A,I) & nat(D) & nat(A)` => `nat(I)` | structural induction on `ipl_f/4` |
| `ipl:types` | `ipl(T,I)` => `nat(I)` | completion + `ipl_f:types` |
| `ipl_f:termination` | `(forest(F) => all D,A,I: nat(D) => terminates ipl_f(F,D,A,I)) & (istree(T) => all X,F,D,A,I: T = t(X,F) & nat(D) => terminates ipl_f(F,D,A,I))` | mutual induction over `forest/1` and `istree/1` |
| `ipl:termination` | `istree(T)` => `terminates ipl(T,I)` | corollary of `ipl_f:termination` |
| `ipl_f:uniqueness` | `ipl_f(F,D,A,I1)` => `all I2: ipl_f(F,D,A,I2) => I1 = I2` | structural induction on `ipl_f/4` + `plus:uniqueness` |
| `ipl:uniqueness` | `ipl(T,I1) & ipl(T,I2)` => `I1 = I2` | corollary of `ipl_f:uniqueness` |
| `ipl_f:existence` | `(forest(F) => all D,A: nat(D) & nat(A) => ex I: ipl_f(F,D,A,I)) & (istree(T) => all X,F,D,A: T = t(X,F) & nat(D) & nat(A) => ex I: ipl_f(F,D,A,I))` | mutual induction over `forest/1` and `istree/1` |
| `ipl:existence` | `istree(T)` => `ex I: ipl(T,I)` | corollary of `ipl_f:existence` |

Eight declarations (4 lemmas/corollaries around `ipl_f`, 4 for `ipl`;
2 theorems, 2 lemmas, 4 corollaries in total). Together, termination,
uniqueness and existence characterise `ipl/2` as a total function for
the `(+,-)` flow pattern.

## 4. Statistics

| File | Lines |
|------|-------|
| `p71.pl` | 28 |
| `p71.gr` | 35 |
| `p71.pr` | 334 |
| `p71_test.pl` | 91 |

Proof-to-code ratio (`.pr` / (`.pl` + `.gr`)): about 5.3.

## 5. Difficulties and Lessons Learned

- **Accumulator design for termination.** The obvious definition
  `ipl(Tree, IPL) :- ipl_f(F, s(0), IPL)` with
  `ipl_f([T|Ts], D, I1) :- ipl_f(F1, s(D), I1), ipl_f(Ts, D, I2),
  plus(I1, I2, IPL)` puts an *output* of a recursive call as the first
  argument of `plus`, and `plus:termination:1` needs `nat` of that
  argument. Threading the sum as an accumulator instead
  (`plus(D, A, A1)` before the recursive calls) makes the first `plus`
  argument the depth `D`, whose `nat` comes straight from the induction
  guard, so the termination proof never needs a type fact about an
  output.
- **Mutual induction over specification predicates.** `ipl_f` recurses
  into the forest of a tree, so termination and existence are proved by
  a mutual induction over `forest/1` and `istree/1`: the schema is a
  conjunction of two formulas and the steps follow the clauses of both
  predicates in the order of the formulas. For the `istree` clause the
  second formula carries the tree shape in its guard
  (`all [x0,f0,...]: ?t = t(?x0,?f0) & ... => ...`), exactly as P70's
  `forest_dl:termination` does, so the IH can be instantiated for the
  forest of a tree.
- **Existential from the tree shape.** For the existence proof the
  equation `?t = t(?x,?f)` must be available *beside* the existential
  that came from `istree`'s completion; deriving `ex ...: ... & forest`
  and then eliminating it with `exist` keeps the equation in the context
  for the nested witness construction.
- **Use `@+` instead of a `plus` existential.** In the existence step the
  witness for `plus(D,A,A1)` is written directly as `D @+ A`
  (`by existence(@+,2)`), which removes one level of `exist` nesting.
- **`ex` variables and shadowing.** LPTP does not alpha-rename when a
  proof step introduces `ex i` while `?i` is already free in the context;
  the step is reported as an underivable formula. It is fine for the
  final goal to shadow (P18 does the same), but every `exist` variable
  must be fresh (`i`, `i2`, ...).
- **Bracket balance.** A missing `)` at the end of an induction step is
  reported at the end of the whole block, often as
  `Syntax error: Illegal start of term` on a line that looks fine; the
  error is always an unbalanced bracket in the step above.
