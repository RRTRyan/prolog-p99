# Formal Verification of P85 with LPTP: Experiment Report

## 1. Problem Statement

P85 (99 Prolog Problems): *graph isomorphism*.
Two graphs `G1(N1,E1)` and `G2(N2,E2)` are isomorphic if there is a
bijection `f: N1 -> N2` such that for any nodes `X`, `Y` of `N1`, `X`
and `Y` are adjacent if and only if `f(X)` and `f(Y)` are adjacent.

The graph uses the graph-term form `graph(Nodes, Edges)` of the P-99
introduction (the default representation), where an undirected edge is
`e(X, Y)`: `e(X, Y)` and `e(Y, X)` mean the same connection.
`isomorphic(G1, G2)` decides the question.

## 2. Prolog Code

```prolog
same_length([], []).
same_length([_X|Xs], [_Y|Ys]) :- same_length(Xs, Ys).

map(X, [X|_], [Y|_], Y).
map(X, [_|Xs], [_|Ys], Y) :- map(X, Xs, Ys, Y).

edge(X, Y, Es) :- member(e(X, Y), Es).
edge(X, Y, Es) :- member(e(Y, X), Es).

edge_list([]).
edge_list([e(_X,_Y)|Es]) :- edge_list(Es).

edges_map([], _Es2, _D, _R).
edges_map([e(X,Y)|Es], Es2, D, R) :-
    map(X, D, R, FX), map(Y, D, R, FY),
    edge(FX, FY, Es2),
    edges_map(Es, Es2, D, R).

isomorphic(graph(N1,E1), graph(N2,E2)) :-
    same_length(N1, N2),
    permutation(N2, Q),
    edges_map(E1, E2, N1, Q),
    edges_map(E2, E1, Q, N1).
```

- The function `f` is the parallel pair `N1-Q`: `Q` is a permutation of
  `N2` (LPTP list library), so pairing position by position is a
  bijection, and `same_length/2` guarantees the pairing is total.
- `edges_map/4` checks one direction; calling it twice gives the "if and
  only if".  `edge/3` makes the check insensitive to edge orientation
  (`e(X,Y)` vs `e(Y,X)`), which is required because an arbitrary node
  bijection does not preserve any canonical orientation.
- `member/2`, `permutation/2`, `delete/3` are library predicates,
  repeated in `p85.pl` for standalone testing but omitted from `p85.gr`.

## 3. Properties Proved

All 11 lemmas are verified, none is left to `by gap`.

| Name | Statement | Technique |
|------|-----------|-----------|
| `map:member` | `map(X,D,R,Y) => member(Y,R)` | structural induction on `map/4` |
| `map:domain` | `map(X,D,R,Y) => member(X,D)` | structural induction on `map/4` |
| `map:identity` | `list(D) & member(X,D) => map(X,D,D,X)` | list induction |
| `same_length:types` | `same_length(L1,L2) => list(L1) & list(L2)` | structural induction |
| `same_length:length` | `same_length(L1,L2) => lh(L1) = lh(L2)` | list induction on `L1` with `same_length` in the schema |
| `same_length:reflexive` | `list(L) => same_length(L,L)` | list induction |
| `edge:member` | `edge(X,Y,Es) => member(e(X,Y),Es) \/ member(e(Y,X),Es)` | completion |
| `edge:symmetric` | `edge(X,Y,Es) => edge(Y,X,Es)` | completion + `cases` on the disjunction of `edge:member` |
| `edges_map:identity` | well-formed edge list maps onto itself: `edges_map(Es1,Es2,D,D)` | structural induction on `edge_list/1` with `D` and `Es2` universally quantified |
| `isomorphic:node_count` | `isomorphic(graph(N1,E1),graph(N2,E2)) => lh(N1) = lh(N2)` | completion + `same_length:length` |
| `isomorphic:reflexive` | a well-formed graph is isomorphic to itself | `permutation:reflexive`, `same_length:reflexive`, `edges_map:identity`, fold with `by completion` |

`isomorphic:node_count` and `isomorphic:reflexive` are the main results:
the first says that isomorphism implies equal node counts, the second
that the relation is reflexive on well-formed graphs (every edge endpoint
is a node).

## 4. Statistics

| File | Lines |
|------|-------|
| `p85.pl` | 60 |
| `p85.gr` | 61 |
| `p85.pr` | 320 |
| `p85_test.pl` | 112 |

- Number of lemmas: 11 (0 gaps).
- Proof-to-code ratio (`.pr` / (`.pl` + `.gr`)): about 2.6.
- Test file: 38 checks (`OK`/`FAIL`), all `OK`.

Verification:

```
cd /home/TRyan/Documents/HEI/ALT/LPTP
printf "io__exec_file('tmp/p85.pr').\nhalt.\n" | swipl --traditional bin/lptp.qlf
-> ! LPTP-Message: p85 o.k.   (no LPTP-Error, no LPTP-Warning, no gap)
```

Testing:

```
cd Problems/P85 && swipl p85_test.pl
-> 38 checks, all OK
```

## 5. Difficulties and Lessons Learned

- **Permutation of different node sets.**  The library `permutation/2`
  enumerates from its first argument, so `permutation(N1,N2)` fails as
  soon as the node labels differ (it tries the head of `N2` as an element
  of `N1`).  Isomorphism needs a bijection between *different* sets, so
  the program permutes `N2` into a fresh range `Q` and pairs `N1-Q`
  positionally, with `same_length/2` for totality.
- **Edge orientation.**  Graph-term edge lists are undirected; a node
  bijection need not preserve the written orientation.  Matching with
  `edge/3` (both orientations) instead of `member(e(X,Y),Es)` is what
  makes the check correct on graphs like `[e(a,b)]` vs `[e(b,a)]`.
- **`step` takes four arguments and its body must be a list.**  Missing
  the conclusion argument produced "is not a list of induction steps",
  and two body steps need `[...]` around them.
- **The schema instance of the base step.**  For a schema
  `all es: edge_list(?es) => Phi(?es)` with `Phi` mentioning `?es` twice
  (`edges_map(?es,?es,?d,?d)`), the base step conclusion is
  `Phi([]) = edges_map([],[],?d,?d)`, not `edges_map([],?d,?d,?d)`.
  LPTP reports the mismatch with the expected instance.
- **`by completion` cannot fold a goal if the recursive call differs.**
  `edges_map/4` keeps its second argument fixed, so the recursive call is
  `edges_map(Es, [e(X,Y)|Es], D, R)`, not `edges_map(Es, Es, D, R)`.  The
  fix was to generalize the identity lemma to
  `edges_map(Es1, Es2, D, D)` with the condition
  `all a,b: member(e(a,b),Es1) => edge(a,b,Es2)`, so the recursive call is
  an instance of the induction hypothesis.
- **`by completion` on a conjunction.**  A goal like
  `list([X|Xs]) & list([Y|Ys]) by completion` is rejected; derive each
  conjunct with its own `by completion` step and state the conjunction
  afterwards.  The same applies to folding `edges_map`: state the whole
  body conjunction first, then fold.
- **Conjunction lemmas split explicitly.**  After
  `succeeds list(?xs) & succeeds list(?ys) by lemma(same_length:types)`,
  the components must be stated again before they can be used.
