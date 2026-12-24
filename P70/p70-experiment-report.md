# Formal Verification of P70 with LPTP: Experiment Report

## 1. Problem Statement

P70 (multiway trees): the nodes of a multiway tree contain single
characters, and the tree is written as its depth-first node sequence with
a `^` inserted at every backtrack to the previous level (including the
root's final backtrack). For the example tree

```
T = t(a,[t(f,[t(g,[])]),t(c,[]),t(b,[t(d,[]),t(e,[])])])
```

the string is `afg^^c^bd^e^^^`. The task is to define the syntax of the
string and write `tree(String, Tree)` that works in both directions
(building the tree from the string and the string from the tree).

The directory also covers P70B (`istree/1`, check that a term is a
multiway tree) and P70C (`nnodes/2`, count the nodes as a Peano natural).

## 2. Prolog Code

```prolog
istree(t(_X, F)) :- forest(F).
forest([]).
forest([T|Ts]) :- istree(T), forest(Ts).

nnodes(t(_X, F), s(N)) :- nforest(F, N).
nforest([], 0).
nforest([T|Ts], N) :- nnodes(T, N1), nforest(Ts, N2), add(N1, N2, N).
add(0, N, N).
add(s(A), B, s(C)) :- add(A, B, C).

tree([X|S], t(X, F)) :- forest_dl(F, S, []).

forest_dl([], ['^'|R], R).
forest_dl([t(X, F1)|F2], [X|S], R) :-
    forest_dl(F1, S, S1),
    forest_dl(F2, S1, R).
```

`forest_dl/3` is a difference-list parser for forests:
`S = enc_forest(F) ++ R`. `tree/2` parses/generates the string of a
single tree. The forest argument is placed first so that LPTP can induct
on it (it is the structurally decreasing argument).

## 3. Properties Proved

All results are in `p70.pr`; LPTP reports `p70 o.k.` with no error and no
warning.

| Name | Statement | Technique |
|------|-----------|-----------|
| `istree:shape` | `istree(T)` => `ex X,F: T = t(X,F) & forest(F)` | completion |
| `forest:list` | `forest(F)` => `list(F)` | structural induction on `forest/1` |
| `add:types` | `add(A,B,C) & nat(B)` => `nat(C)` | structural induction on `add/3` |
| `add:termination` | `add(A,B,C) & nat(A)` => `terminates add(A,B,C)` | nat-style induction on `add/3` |
| `forest_dl:forest` | `forest_dl(F,S,R)` => `forest(F)` | structural induction on `forest_dl/3` |
| `tree:types` | `tree(S,T)` => `istree(T)` | completion + `forest_dl:forest` |
| `tree:forest` | `tree(S,T)` => `ex X,F: T = t(X,F) & forest(F)` | corollary of `tree:types`, `istree:shape` |
| `nnodes:types` | `(nnodes(T,N) => nat(N)) & (nforest(F,N) => nat(N))` | mutual induction (conjunction of two formulas) |
| `nnodes:nat` | `nnodes(T,N)` => `nat(N)` | corollary of `nnodes:types` |
| `nforest:nat` | `nforest(F,N)` => `nat(N)` | corollary of `nnodes:types` |
| `forest_dl:termination` | `(forest(F) => all S,R: terminates forest_dl(F,S,R)) & (istree(T) => all X,F,S,R: T = t(X,F) => terminates forest_dl(F,S,R))` | mutual induction with general (universally quantified) IH statements |
| `tree:termination` | `istree(t(X,F))` => `terminates tree([X|S], t(X,F))` | corollary of `forest_dl:termination` |
| `istree:forest:termination` | `(istree(T) & gr(T) => terminates istree(T)) & (forest(F) & gr(F) => terminates forest(F))` | mutual induction on ground terms |

Thirteen declarations (6 lemmas, 3 theorems, 4 corollaries).

The two halves of `forest_dl:termination` say exactly: on a well-formed
forest `F` (and hence on a well-formed tree), the bidirectional parser
`forest_dl/3` terminates for every input and remainder.

## 4. Statistics

| File | Lines |
|------|-------|
| `p70.pl` | 41 |
| `p70.gr` | 59 |
| `p70.pr` | 303 |
| `p70_test.pl` | 110 |

Proof-to-code ratio (`.pr` / (`.pl` + `.gr`)): about 3.0.

## 5. Difficulties and Lessons Learned

- **Encoding the node string.** With `F` a Prolog list, an empty forest
  costs one `^`, so `enc(t(X,F)) = [X|enc_forest(F)]` and
  `enc_forest([]) = [^]`. This makes the grammar
  `Forest ::= ^ | Node Forest Forest`, which is exactly the shape of
  `forest_dl/3` and lets the two recursive calls share one predicate.
- **Completions introduce existentials for body-only variables.** In
  `forest_dl([t(X,F1)|F2],[X|S],R)` the intermediate remainder `S1` is
  not determined by the head. `def succeeds ... by completion` yields
  `ex S1: ...`; the reference's advice to state the existential
  explicitly and eliminate it with `exist` was essential.
- **The parser termination proof.** This was the hardest part. Three
  observations together made it go through:
  1. The induction formula must be stated over the *specification*
     (`succeeds forest(?f)` / `succeeds istree(?t)`), with the property
     in the consequent. LPTP then generates steps from the two clauses of
     `forest/1` and the single clause of `istree/1`, and provides the IH
     for the recursive calls.
  2. The property for `forest_dl` must be stated with the remainder
     universally quantified (`all [s,r]: terminates forest_dl(F,s,r)`).
     Only then can the completion's existential for the intermediate
     remainder be matched against an assumption.
  3. LPTP variables are atoms, and matching a bound variable against a
     free one requires the *same atom name*. Quantifiers and the terms
     that instantiate them were therefore written with identical names
     (`all [x,f,s,r]: ...` used at `?x,?f,?s,?r`).
  Also, the `exist` conclusion must not contain the existentially bound
  variables (`eq__free` check): the last step inside derives the
  instance with the concrete term `t(?x,?f)`, while the conclusion uses
  the outer variable `?t`; LPTP substitutes at the boundary.
- **Explicit body goal in the hypothesis list.** When a lemma over a
  predicate `P` is used inside `P`'s own induction, LPTP expects the IH
  conclusion for every recursive call *followed by all body goals*. Its
  mismatch warning prints the expected and the given list, which is the
  fastest way to find the exact completion shape.
- **Mutual induction.** A conjunction of formulas as the induction
  formula covers several mutually recursive predicates in one proof.
  The steps then follow the clauses of all predicates in the order of
  the formulas.
- **`exist` witness substitution.** LPTP does not substitute the
  witness equation in intermediate steps; write the witness term
  explicitly and let the boundary do the substitution.
- **Operator atoms.** `^` is an operator, so it is always quoted
  (`'^'`) in the ground representation and in proof formulas.
