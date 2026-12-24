# Formal Verification of P82 with LPTP: Experiment Report

## 1. Problem Statement

P82: *Cycle from a given node.* Write a predicate `cycle(G, A, P)` that finds a
closed path (cycle) `P` starting at a given node `A` in a graph `G`, returning
all cycles on backtracking.

The graph uses the graph-term form of the 99 Prolog Problems:

- `graph(Nodes, Edges)` for undirected graphs, with edges `e(X,Y)`;
- `digraph(Nodes, Arcs)` for directed graphs, with arcs `a(X,Y)`.

## 2. Prolog Code

```prolog
nodes(graph(Ns, _Es), Ns).
nodes(digraph(Ns, _As), Ns).

adjacent(graph(_Ns, Es), X, Y) :- member(e(X, Y), Es).
adjacent(graph(_Ns, Es), X, Y) :- member(e(Y, X), Es).
adjacent(digraph(_Ns, As), X, Y) :- member(a(X, Y), As).

path(_G, Y, Y, _Rem, [Y]).
path(G, X, Y, Rest, [X|P]) :-
    adjacent(G, X, Z),
    delete(Z, Rest, Rest1),
    path(G, Z, Y, Rest1, P).

cycle(G, A, [A|Q]) :-
    nodes(G, Ns),
    adjacent(G, A, B),
    delete(B, Ns, R0),
    path(G, B, A, R0, Q).
```

`path/5` is the cycle-free path search.  It carries the set of nodes that may
still be used (`Rest`): a node is deleted from `Rest` as soon as it is entered,
so no node repeats.  The first neighbour `B` is deleted before the search
starts, and the target `A` is never in `Rest`, which is why the base clause
`path(_, Y, Y, _, [Y])` can match the target without allowing the search to
leave it again (the recursive clause needs to delete the current node, which
is impossible at the target).  `cycle/3` closes the path by requiring the
first edge `A -> B` and searching for `B -> ... -> A`.

`member/2` and `delete/3` are the LPTP list library predicates, repeated in
`p82.pl` so that it runs standalone.  `p82.gr` omits them (the proofs import
`$(lib)/list/list`).

Specification predicates (also in `.pl` and `.gr`):

- `walk(G, X, Y, P)`: `P` is a walk from `X` to `Y` (same clause shape as
  `path/5`, without the no-repeat bookkeeping);
- `last(L, X)`: `X` is the last element of the non-empty list `L`;
- `closed(P)`: `P` starts and ends with the same node.

## 3. Properties Proved

| Name | Statement | Technique |
|------|-----------|-----------|
| `path:list` | `path(G,X,Y,R,P) => list(P)` | structural (success) induction on `path/5` |
| `path:walk` | `path(G,X,Y,R,P) => walk(G,X,Y,P)` | structural induction on `path/5` |
| `path:last` | `path(G,X,Y,R,P) => last(P,Y)` | structural induction on `path/5` |
| `cycle:list` | `cycle(G,A,P) => list(P)` | completion + `exist` + `path:list` |
| `cycle:closed` | `cycle(G,A,P) => closed(P)` | completion + `exist` + `path:last` |
| `cycle:walk` | `cycle(G,A,P) => walk(G,A,A,P)` | completion + `exist` + `path:walk` |
| `walk:list` | `walk(G,X,Y,P) => list(P)` | structural induction on `walk/4` |
| `path:member` | `path(G,X,Y,R,P) & member(W,P) => W = X \/ member(W,R)` | structural induction on `path/5`, inner `all`, `delete:member:1/2` |
| `cycle:member` | `cycle(G,A,P) & member(W,P) => W = A \/ (ex Ns: nodes(G,Ns) & member(W,Ns))` | completion + `exist` + `path:member` + `delete:member:2/3` |

Nine results (nine lemmas).  Together they say: every generated `P` is a list
that starts at `A`, ends at `A`, is a walk in `G`, and uses only `A` or nodes
of `G`.

Termination was not proved in this experiment: `path/5` recurses on
`Rest` through `delete/3`, so a proof needs the length-bound (`lh`, `@=<`)
induction of the LPTP reference plus termination lemmas for `adjacent/3`
(which needs a well-formedness invariant on the graph term).  This is left as
future work.

## 4. Statistics

| File | Lines |
|------|-------|
| `p82.pl` | 61 |
| `p82.gr` | 65 |
| `p82.pr` | 250 |
| `p82_test.pl` | 116 |

- Number of lemmas: 9 (no theorems or corollaries).
- Proof-to-code ratio (`.pr` / (`.pl` + `.gr`)): about 2.0.
- All 9 lemmas are accepted with no `LPTP-Error` and no `LPTP-Warning`.

## 5. Difficulties and Lessons Learned

- **`rem` is an LPTP operator.**  Naming the remaining-node variable `Rem`
  produced `Syntax error: Unbalanced operator`.  It was renamed to `Rest`.
- **Completion of a compound head argument.**  For the head
  `cycle(G, A, [A|P])` the completion contains the equation `?p = [?a|?q]`
  together with an existential over the clause variables.  LPTP does not
  alpha-rename the stated formula: the clause variable must be named so that
  it does not shadow the call variable (here the clause tail was renamed from
  `p` to `q` in `.pl`/`.gr`), otherwise `ex q: ?p = [?a|?q] & ...` is rejected
  as an *incorrect derivation step*.
- **No automatic substitution inside `exist` blocks.**  After entering
  `exist([q,ns,b,r0], ..., ...)`, the equation `?p = [?a|?q]` is not applied
  to intermediate formulas.  Restating the equation as a step and then
  deriving `member(?w,[?a|?q])` from `member(?w,?p)` works: the rewrite is
  accepted when the equation is an explicit hypothesis.
- **Exact lemma instances.**  `by lemma(path:member)` only matches the exact
  conclusion of the lemma; the disjunction must be written in the lemma's
  order (`?w = ?b \/ succeeds member(?w,?r0)`), not commuted.
- **Designing for termination.**  Deleting the first node and keeping the
  target out of `Rest` gave a path predicate whose recursive clause cannot
  fire at the target; this makes the "no repetition" invariant hold without
  any negation (`\+ member`), which keeps the proofs positive and simple.
