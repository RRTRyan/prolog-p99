# Formal Verification of P83 with LPTP: Experiment Report

## 1. Problem Statement

P83 (99 Prolog Problems): *construct all spanning trees*.

- `s_tree(Graph, Tree)` holds when `Tree` is a spanning tree of `Graph`;
  on backtracking the predicate enumerates every spanning tree.
- `is_tree(Graph)` holds when `Graph` is a tree.
- `is_connected(Graph)` holds when `Graph` is connected.

The graph uses the graph-term form `graph(Nodes, Edges)` of the P-99
introduction (the default representation for undirected graphs), where an
undirected edge is `e(X, Y)`: `e(X, Y)` and `e(Y, X)` mean the same
connection.  Example: `graph([a,b,c,d], [e(a,b),e(b,c),e(c,d)])`.

## 2. Prolog Code

```prolog
s_tree(graph(Ns, Es), graph(Ns, Ts)) :-
    subset(Es, Ts), connected(Ns, Ts), acyclic(Ts).

is_tree(graph(Ns, Es)) :- connected(Ns, Es), acyclic(Es).

is_connected(graph(Ns, Es)) :- connected(Ns, Es).

subset([], []).
subset([X|Xs], [X|Ys]) :- subset(Xs, Ys).
subset([_X|Xs], Ys) :- subset(Xs, Ys).

connected([], []).
connected([R|Ns], Es) :- reachable(R, Es, Vis), all_member([R|Ns], Vis).

reachable(X, Es, Vis) :- explore([X], Es, [], Vis).
explore([], _Es, Vis, Vis).
explore([Y|Ys], Es, Vis0, Vis) :-
    ( member(Y, Vis0) -> explore(Ys, Es, Vis0, Vis)
    ; explore(Ys, Es, [Y|Vis0], Vis1),
      neighbours(Y, Es, Ns),
      explore(Ns, Es, Vis1, Vis) ).

acyclic([]).
acyclic([E|Es]) :- \+ edge_cycle(E, Es), acyclic(Es).

edge_cycle(e(X, Y), Es) :- walk(X, Y, Es, []).
```

- `s_tree/2` keeps the node list of the graph and chooses a subsequence
  of its edges (`subset/2`); the choice is a spanning tree exactly when it
  is connected and acyclic.
- `connected/2` is a worklist traversal (`explore/4`): the reachable set
  of the first node must contain every node.  The `if-then-else` on
  `member/2` and the deterministic `neighbours/3` make the traversal
  deterministic, so each edge subset has at most one connectivity proof
  and `s_tree/2` returns every spanning tree exactly once.
- `acyclic/1` removes edges one at a time: an edge set is a forest iff
  every edge joins two nodes that are not already connected by the
  remaining edges (`edge_cycle/2` uses `walk/4` with a visited list).
- No cut is used; the only built-ins are `=`, `\+` and `if-then-else`
  (inside `explore/4` and `neighbours/3`).  `member/2` is the LPTP list
  library predicate, repeated in `p83.pl` for standalone testing.

## 3. Properties Proved

| Name | Statement | Technique |
|------|-----------|-----------|
| `s_tree:tree` | `s_tree(G,T) => is_tree(T)` | completion of `s_tree` and `is_tree` + existential elimination (`exist`) |
| `s_tree:spanning` | `s_tree(G,T) & G = graph(Ns,Es) => ex Ts: T = graph(Ns,Ts)` | completion + `exist` + witness equalities |
| `is_tree:connected` | `is_tree(G) => is_connected(G)` | completion + `exist` |
| `subset:member` | `subset(L,S) => (all X: member(X,S) => member(X,L))` | structural (success) induction on `subset/2`, quantified over the member |
| `s_tree:subgraph` | `s_tree(G,T) & G = graph(Ns,Es) & T = graph(Ns,Ts) & member(E,Ts) => member(E,Es)` | completion + `exist` + `subset:member` + equalities |

Five lemmas, all verified, none left to `by gap`.  `s_tree:tree` is the
central correctness result: every tree produced by `s_tree/2` is a tree,
i.e. connected and acyclic.  `s_tree:spanning` and `s_tree:subgraph` add
that the result is spanning (same node list) and uses only edges of the
input graph.

## 4. Statistics

| File | Lines |
|------|-------|
| `p83.pl` | 94 |
| `p83.gr` | 99 |
| `p83.pr` | 155 |
| `p83_test.pl` | 154 |

Proof-to-code ratio (`.pr` / (`.pl` + `.gr`)): about 0.8.

Verification:

```
cd /home/TRyan/Documents/HEI/ALT/LPTP
printf "io__exec_file('tmp/p83.pr').\nhalt.\n" | swipl --traditional bin/lptp.qlf
-> ! LPTP-Message: p83 o.k.   (no LPTP-Error, no LPTP-Warning, no gap)
```

The test file prints 57 `OK` lines and no `FAIL`.

## 5. Difficulties and Lessons Learned

- **Generate the `.gr` file.**  `p83.gr` was produced with LPTP's own
  `compile_gr/1` directive from a copy of `p83.pl` without the library
  predicate `member/2`, then checked against the final source.  This
  avoids hand-encoding errors in clauses with `if-then-else`, whose ground
  form is a disjunction with negations.
- **Nondeterministic helpers multiply answers.**  A naive connectivity
  test (`walk` from the root to every node) has one proof per path, so
  `s_tree/2` returned each spanning tree many times.  A deterministic
  worklist traversal (with `if-then-else` to commit the visited check)
  removes the duplicates without a cut.
- **Equality rewriting into predicate arguments works for variable
  equalities.**  Contrary to the P81 experience, `?es = ?es1` together
  with `member(?e,?es1)` allowed the step `member(?e,?es)`; a probe
  (`eq:member`) confirmed it before the lemma was written.  Constructor
  equalities still have to be split explicitly (`graph(Ns,Es) =
  graph(Ns1,Es1)`, then `Ns = Ns1`).
- **Keep the completion's own variables.**  `s_tree`'s completion
  introduces fresh `ns1, es1, ts1`; all properties are derived for those
  variables and combined at the `exist` boundary, so no property has to
  be transported across an equality afterwards.
- **Quantified induction on `subset/2`.**  The schema
  `subset(L,S) => (all W: member(W,S) => member(W,L))` was accepted
  directly; the inner `W` must not clash with the step variables
  (`x, xs, ys`).  The `.gr` variable of the "skip" clause is renamed
  cosmetically (`z`) so that the step can name it.
- **Shared variables in a test `main/0` clause.**  Putting all checks in
  one clause silently shares variables such as `L` or `Ts` between
  checks; one check's binding then breaks the next.  The test file uses
  one directive per check instead.
