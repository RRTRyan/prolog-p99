# Formal Verification of P73 with LPTP: Experiment Report

## 1. Problem Statement

P73 (Lisp-like tree representation): a multiway tree `t(X, F)` is written in
the Lisp-like notation as a sequence (a Prolog list) of tokens, where a token
is an atom or one of the parentheses `'('` / `')'`. The predicate
`tree_ltl(T, LTL)` relates a tree with its token list, and the task asks for
the inverse conversion as well: given the token list, reconstruct the tree.

Example from the problem statement:

```
?- tree_ltl(t(a,[t(b,[]),t(c,[])]), LTL).
LTL = ['(', a, '(', b, c, ')', ')'].
```

The encoding used here is:

- a leaf `t(X, [])` is the single token `X`;
- a node with children is `'('`, `X`, `'('`, the tokens of the children,
  `')'`, `')'`.

So the children of a node are always grouped between one pair of
parentheses, and a leaf is never parenthesized. This matches the example
above: `t(a,[t(b,[]),t(c,[])])` gives `( a ( b c ) )`.

The parentheses are reserved: they cannot be used as node labels, otherwise
the inverse conversion would be ambiguous (`(` could be read as a leaf label
instead of an opening parenthesis). Like P70 with `'^'`, the program does not
enforce this; it is a precondition documented in `CLAUDE.md`.

## 2. Prolog Code

```prolog
tree_ltl(T, LTL) :- ltl(T, LTL, []).

ltl(t(X, []), [X|R], R).
ltl(t(X, [T|Ts]), ['(', X, '(' | L], R) :-
    forest([T|Ts], L, [')', ')' | R]).

forest([], L, L).
forest([T|Ts], L, R) :-
    ltl(T, L, R1),
    forest(Ts, R1, R).

mtree(t(_X, F)) :- mforest(F).
mforest([]).
mforest([T|Ts]) :- mtree(T), mforest(Ts).
```

`ltl/3` and `forest/3` are difference-list predicates: `ltl(T, L, R)` means
`L = tokens(T) ++ R`, and `forest(F, L, R)` means `L = tokens(F) ++ R`.
`tree_ltl/2` closes the remainder with `[]`. Since everything is pure
unification, the same code runs in both directions (the token list is
produced from a tree, or consumed to build a tree); the inverse is obtained
by simply calling `tree_ltl(T, LTL)` with `LTL` instantiated.

`mtree/1` and `mforest/1` are the specification predicate for multiway trees,
used as the induction measure in the termination proof.

## 3. Properties Proved

All results are in `p73.pr`; LPTP reports `p73 o.k.` with no error and no
warning.

| Name | Statement | Technique |
|------|-----------|-----------|
| `ltl:types` | `(ltl(T,L,R) => list(R) => list(L)) & (forest(F,L,R) => list(R) => list(L))` | mutual structural induction |
| `ltl:termination` | `(mtree(T) => all L,R: terminates ltl(T,L,R)) & (mforest(F) => all L,R: terminates forest(F,L,R))` | mutual structural induction |
| `ltl:mtree` | `(ltl(T,L,R) => mtree(T)) & (forest(F,L,R) => mforest(F))` | mutual structural induction |
| `tree_ltl:types` | `tree_ltl(T,LTL) => list(LTL)` | corollary of `ltl:types` |
| `tree_ltl:mtree` | `tree_ltl(T,LTL) => mtree(T)` | corollary of `ltl:mtree` |
| `tree_ltl:termination` | `mtree(T) => terminates tree_ltl(T,LTL)` | corollary of `ltl:termination` |

Three theorems and three corollaries.

`ltl:types` says the difference-list discipline is respected: whenever the
remainder is a list, the produced token sequence is a list.

`ltl:mtree` says the encoder never succeeds on something that is not a
multiway tree (soundness with respect to the specification), and
`ltl:termination` says it terminates on every well-formed tree, in any mode
of the token-list arguments.

## 4. Statistics

| File | Lines |
|------|-------|
| `p73.pl` | 30 |
| `p73.gr` | 45 |
| `p73.pr` | 163 |
| `p73_test.pl` | 104 |

Six declarations (`.pr`), proof-to-code ratio (`.pr` / (`.pl` + `.gr`)):
about 2.2.

## 5. Difficulties and Lessons Learned

- **Constants in the ground representation need the list wrapper.** A
  constant `c` is encoded as `[n(c,0)]`, not `n(c,0)`. Writing
  `n('(',0)` instead of `[n('(',0)]` produced
  `LPTP-Error: clauses for ltl/3 are corrupted.` with no indication of the
  offending clause. `obj.pl` checks clauses with `obj__clauseL`, which
  expects `n(Name,N)` to be the head of a list.
- **Reserved tokens and the inverse direction.** With `'('` allowed as a
  leaf label, parsing is ambiguous: `['(', a, '(', '(', b, ...]` can be
  read with `'('` either as an opening parenthesis or as a leaf label.
  Excluding `'('` and `')'` from node labels makes the grammar unambiguous
  and the inverse deterministic; this is documented rather than enforced,
  as in P70.
- **Hypothesis order in a mutual induction.** LPTP expects the induction
  hypotheses in the order of the formulas of the (conjunctive) induction
  formula, followed by the body goals in body order. In
  `forest([T|Ts], L, R) :- ltl(T, L, R1), forest(Ts, R1, R)` the expected
  order was `[IH(ltl), IH(forest), ltl(...), forest(...)]`, i.e. the
  hypothesis of the *first* formula (ltl) first even though the body call to
  `forest` comes second. A wrong order gives
  `LPTP-Warning: mismatch in induction step` and the two hypothesis lists
  look identical up to renaming.
- **Termination with a compound head pattern.** For
  `mtree(t(X,F)) :- mforest(F)` and the goal
  `terminates ltl(t(X,F),L,R)`, `by completion` alone cannot use the IH
  `all L,R: terminates forest(F,L,R)` in the branch `F = [T|Ts]`, because
  the recursive argument is a *different* term. The working pattern (same
  as the library's `append:termination:2`) is to state the conditional
  instance, generalize it, and then close with completion:

  ```prolog
  [terminates forest(?f,?l0,[')',')'|?r]),
   ?f = [?t1|?ts1] => terminates forest([?t1|?ts1],?l0,[')',')'|?r]),
   all [t1,ts1,l0]: ?f = [?t1|?ts1] =>
     terminates forest([?t1|?ts1],?l0,[')',')'|?r]),
   terminates ltl(t(?x,?f),?l,?r) by completion]
  ```

- **Uniqueness of the token list is blocked by an existential in a
  non-quantified position.** The natural statement
  `ltl(T,L,R) & ltl(T,L1,R) => L = L1` was attempted first. In the
  `forest` cons step the completion introduces `ex R0: ltl(T,L0,R0) & ...`
  but the IH is `all L1: ltl(T,L1,R1) => L = L1` with `R1` fixed, so the
  existential `R0` cannot be instantiated. A uniqueness statement on the
  last argument (or a formulation with `append`) would be needed; this is
  left as future work. The types, mtree and termination results already
  cover the interesting structural properties.
