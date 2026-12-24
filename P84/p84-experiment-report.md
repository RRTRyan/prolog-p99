# Formal Verification of P84 with LPTP: Experiment Report

## 1. Problem Statement

P84 (99 Prolog Problems): *construct the minimal spanning tree*.

`ms_tree(Graph, Tree, Sum)` holds when `Tree` is a minimal spanning tree
of the labelled undirected graph `Graph` and `Sum` is its total weight.
The graph uses the graph-term form `graph(Nodes, Edges)` of the P-99
introduction with labelled edges `e(X, Y, W)` (`e(X,Y,W)` and `e(Y,X,W)`
are the same undirected edge).  Weights are Peano naturals; the program
compares them with the LPTP nat order `@<` and adds them with `plus/3`.

The implementation follows the hint (Prim's algorithm): start from one
node and repeatedly add a lightest edge leaving the visited set.

## 2. Prolog Code

```prolog
edge_of(graph(Ns, Es), e(X, Y, W)) :- member(e(X, Y, W), Es).
edge_of(graph(Ns, Es), e(X, Y, W)) :- member(e(Y, X, W), Es).

cross_edge(G, Vis, X, Y, W) :-
    edge_of(G, e(X, Y, W)), member(X, Vis), \+ member(Y, Vis).

min_cross(G, Vis, X, Y, W) :-
    cross_edge(G, Vis, X, Y, W),
    \+ (cross_edge(G, Vis, X2, Y2, W2), W2 @< W).

grow(graph(Ns, Es), Vis, []) :- subset(Ns, Vis).
grow(graph(Ns, Es), Vis, [e(X, Y, W)|T]) :-
    \+ subset(Ns, Vis), min_cross(graph(Ns, Es), Vis, X, Y, W),
    grow(graph(Ns, Es), [Y|Vis], T).

subset([], L).
subset([X|Xs], L) :- member(X, L), subset(Xs, L).

sum_edges([], 0).
sum_edges([e(X, Y, W)|Es], S) :- sum_edges(Es, S0), plus(W, S0, S).

ms_tree(graph([], Es), [], 0).
ms_tree(graph([N|Ns], Es), Tree, Sum) :-
    grow(graph([N|Ns], Es), [N], Tree),
    sum_edges(Tree, Sum).
```

- `min_cross` is the only place where weights matter: a cross edge is
  kept only if no lighter cross edge exists.  Pure backtracking, no cut;
  tied weights yield several trees whose sums are equal.
- `grow`'s two clauses are mutually exclusive (`subset` / `\+ subset`),
  and each recursive step adds a node that was not visited before.
- `p84_test.pl` has 28 checks, all `OK` (it also compares the minimal sum
  against a brute-force search over all spanning trees).

## 3. Properties Proved

`p84.pr`; LPTP reports `p84 o.k.` with no errors and no warnings.

| Name | Statement | Technique |
|------|-----------|-----------|
| `cross_edge:edge` | `cross_edge(G,Vis,X,Y,W) => edge_of(G,e(X,Y,W))` | completion, conjunction elimination |
| `min_cross:cross` | `min_cross(G,Vis,X,Y,W) => cross_edge(G,Vis,X,Y,W)` | completion + `exist` elimination (the negated lighter-edge goal becomes `fails A \/ fails B`) |
| `grow:edges` | `grow(G,Vis,T) => (all E: member(E,T) => edge_of(G,E))` | structural (success) induction on `grow/3`, `member/2` completion, lemmas 1 and 2 |
| `edge_of:member` | `edge_of(G,e(X,Y,W)) & G = graph(Ns,Es) => member(e(X,Y,W),Es) \/ member(e(Y,X,W),Es)` | completion + two-way `cases` + `exist` elimination (P81 `adjacent:sound` pattern) |
| `sum_edges:types` | `sum_edges(Es,S) => (all [X,Y,W]: member(e(X,Y,W),Es) => nat(W)) => nat(S)` | structural induction on `sum_edges/2`, lemma `plus:types:2`, exist elimination of the partial sum |
| `ms_tree:sum_nat` | `ms_tree(graph(Ns,Es),T,S) & (all [X,Y,W]: member(e(X,Y,W),Es) => nat(W)) => nat(S)` | completion of `ms_tree/3` + `cases`, then `grow:edges`, `edge_of:member`, `sum_edges:types` |

The main theorem says that the total weight of the minimal spanning tree
is a natural number whenever all edge weights are.  `grow:edges` is the
structural link: Prim's tree only ever contains edges of the input graph.

## 4. Statistics

| File | Lines |
|------|-------|
| `p84.pl` | 69 |
| `p84.gr` | 61 |
| `p84.pr` | 252 |
| `p84_test.pl` | 168 |

- Predicates in `p84.pl`: 7 (all encoded in `p84.gr`).
- Lemmas/theorems in `p84.pr`: 6 (5 lemmas, 1 theorem).
- Proof-to-code ratio (`.pr` / (`.pl` + `.gr`)): 252 / 130 ~ 1.9.

Verification:

```
cd /home/TRyan/Documents/HEI/ALT/LPTP
printf "io__exec_file('tmp/p84.pr').\nhalt.\n" | swipl --traditional bin/lptp.qlf
-> ! LPTP-Message: p84 o.k.   (no LPTP-Error, no LPTP-Warning, no gap)
```

## 5. Difficulties and Lessons Learned

- **Generate the `.gr`.**  `:- compile_gr($(tmp)/p84gen).` in a scratch
  `.pr` writes `p84gen.gr` from `p84gen.pl` (the non-library predicates
  only).  The file was generated this way and checked by hand; variable
  lists in `.gr` clauses fix the order of `step(...)` variables.
- **Bound variables in `ex` bodies need `?`.**  In a `.pr` formula
  `ex [xs,x,y]: ... ?xs ...` the occurrences must be written `?xs`; a bare
  `xs` is a constant (eigenvariable), and the formula silently fails to
  match the completion.  This cost several probe rounds: with `?`
  prefixes the completion was accepted immediately.
- **The completion of a negated conjunction is a disjunction.**  For
  `\+ (A, B)` the ground form is `[~, [&, A, B]]` and completion turns it
  into `fails A \/ fails B` (De Morgan, `cmp__fails_goal`), with the
  clause variables `all`-quantified.  Deriving a conjunct of it needs
  `cases`, not a plain conjunction elimination.
- **Induction formula shape.**  `succeeds P(...) & Precondition => Goal`
  is rejected with `cannot be used for induction`; the inducer must be at
  the top of the formula, so the precondition has to be curried:
  `succeeds P(...) => Precondition => Goal`.  The step conclusion then is
  the implication `Precondition => Goal` (with the clause head
  substituted), not the bare goal.
- **Step hypotheses are the IH at the recursive call.**  For a recursive
  clause, the expected hypothesis is the schema instance at the recursive
  call's arguments (e.g. `(all ...) => nat(s0)`), followed by the clause
  body goals in clause order -- not the whole induction hypothesis.
- **`exist` in a step.**  A body-only variable of a recursive clause
  (the partial sum `S0`) appears as an `ex` after completion.  It can be
  eliminated with `exist(S0, ...)` inside the step even though `S0` is a
  step variable; the derivation is then in the scope of the existential.
- **Completion disjunctions are used with `cases`.**  After
  `def succeeds ms_tree(...) by completion` the formula is a disjunction
  of the clause instances; the case conditions must reproduce the
  disjuncts exactly (same orientation of equations, same `ex` variable
  list) because LPTP derives the disjunction of the conditions from the
  completion itself.
- **Predicate arguments are opaque.**  From `?s = 0` and `nat(0)` the
  goal `nat(?s)` is only obtained through LPTP's CET unification, and
  after a `cases` condition `?g = graph(?ns0,?es0)` one must restate the
  atom with the new arguments before using it.
