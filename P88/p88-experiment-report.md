# Formal Verification of P88 with LPTP: Experiment Report

## 1. Problem Statement

P88 (99 Prolog Problems): *connected components*.
`components(Graph, Components)` splits an undirected graph into its
connected components.

The graph uses the graph-term form `graph(Nodes, Edges)` of the P-99
introduction (the default representation), where an undirected edge is
`e(X, Y)`: `e(X, Y)` and `e(Y, X)` mean the same connection.  Example:
`graph([a,b,c,d], [e(a,b),e(c,d)])`.

**Representation choice for the answer.**  Each component is returned as
a plain list of nodes (`[a,b]`), not as a graph term: the node set is all
a component carries, since every edge between two nodes of a component
is already in the input graph.  `Components` is the list of these node
lists, in the order induced by the node list of the input.  A graph with
no nodes has no components; an isolated node is a singleton component.
Edges whose endpoints are not in the node list are ignored (components
are computed over the node list).

## 2. Prolog Code

```prolog
components(graph(Ns, Es), Cs) :- comps(Ns, Es, Cs).

comps([], _Es, []).
comps([N|Ns], Es, [C|Cs]) :-
    component([N|Ns], N, Es, C, Rest),
    comps(Rest, Es, Cs).

component([], _N, _Es, [], []).
component([X|Xs], N, Es, [X|C], R) :-
    connected(N, X, Es),
    component(Xs, N, Es, C, R).
component([X|Xs], N, Es, C, [X|R]) :-
    \+ connected(N, X, Es),
    component(Xs, N, Es, C, R).

connected(X, Y, Es) :- walk(X, Y, Es, []).

walk(X, X, _Es, _Vis).
walk(X, Y, Es, Vis) :-
    member(e(X, Z), Es), \+ member(Z, Vis), walk(Z, Y, Es, [Z|Vis]).
walk(X, Y, Es, Vis) :-
    member(e(Z, X), Es), \+ member(Z, Vis), walk(Z, Y, Es, [Z|Vis]).
```

- `component(L,N,Es,C,R)` partitions `L` into the nodes `C` connected to
  `N` and the rest `R`.  It is the workhorse: after it, `comps` recurses
  on `R`, so no separate `delete` is needed and the partition property is
  built into the recursion.
- `connected/3` is reachability in the undirected edge set; `walk/4`
  carries the visited list, which makes the search finite on a finite
  graph.  The two `walk` clauses match an edge in either orientation.
- `member/2` is the LPTP list library predicate, repeated in `p88.pl` for
  standalone testing only; `p88.gr` omits it and the proofs import
  `$(lib)/list/list`.

## 3. Properties Proved

Twelve lemmas, all verified, none left to `by gap`.

| Name | Statement | Technique |
|------|-----------|-----------|
| `connected:refl` | `connected(X,X,Es)` | completion (`walk` base clause) |
| `component:members:component` | `component(L,N,Es,C,R) => (all w: member(w,C) => member(w,L))` | success induction on `component/5` |
| `component:members:rest` | `component(L,N,Es,C,R) => (all w: member(w,R) => member(w,L))` | success induction on `component/5` |
| `component:partition` | `component(L,N,Es,C,R) & member(W,L) => member(W,C) \/ member(W,R)` | success induction on `component/5` |
| `component:rest:fails` | `component(L,N,Es,C,R) => (all w: member(w,R) => fails connected(N,W,Es))` | success induction on `component/5` |
| `component:first` | `component(L,N,Es,C,R) & member(N,L) => member(N,C)` | `component:partition` + `component:rest:fails` + `connected:refl` |
| `comps:cover` | `comps(Ns,Es,Cs) => (all w: member(w,Ns) => ex c: member(c,Cs) & member(w,c))` | success induction on `comps/3` |
| `comps:members` | `comps(Ns,Es,Cs) => (all d,w: member(d,Cs) & member(w,d) => member(w,Ns))` | success induction on `comps/3` |
| `components:cover` | `components(G,Cs) & G = graph(Ns,Es) & member(X,Ns) => ex c: member(c,Cs) & member(X,c)` | completion + `comps:cover` |
| `components:nodes` | `components(G,Cs) & G = graph(Ns,Es) & member(D,Cs) & member(X,D) => member(X,Ns)` | completion + `comps:members` |
| `component:types` | `component(L,N,Es,C,R) => list(C) & list(R)` | success induction on `component/5` |
| `comps:types` | `comps(Ns,Es,Cs) => list(Cs) & (all d: member(d,Cs) => list(d))` | success induction on `comps/3` |

The two headline results are `components:cover` (the union of the
components covers the node list) and `components:nodes` (every node of a
component is a node of the graph).  Together with `comps:types` they say
the answer is a list of node lists drawn from the graph's nodes.

## 4. Statistics

| File | Lines |
|------|-------|
| `p88.pl` | 56 |
| `p88.gr` | 45 |
| `p88.pr` | 465 |
| `p88_test.pl` | 106 |

Twelve lemmas, proof-to-code ratio (`.pr` / (`.pl` + `.gr`)): about 4.6.
The runtime test file has 37 checks, all `OK`.

Verification:

```
cd /home/TRyan/Documents/HEI/ALT/LPTP
printf "io__exec_file('tmp/p88.pr').\nhalt.\n" | swipl --traditional bin/lptp.qlf
-> ! LPTP-Message: p88 o.k.   (no LPTP-Error, no LPTP-Warning, no gap)
```

## 5. Difficulties and Lessons Learned

- **Induction steps are compared up to alpha-equivalence *including*
  the step's variable list.**  The base clause `component([],N,Es,[],[])`
  has two variables; a step written as `step([], ...)` gives
  `LPTP-Warning: mismatch in induction step` even though the printed
  conclusion bodies look identical.  Listing the base variables
  (`step([n0,es0], ...)`) fixes it.  The variable names are positional,
  so `n0,es0` are fine for `['_N','_Es']`.
- **Never let a schema's existential binder shadow a step variable.**
  In `ex c: ...` the `c` collided with the step variable `c` (the current
  component), so LPTP silently renamed the bound variable to `0` and the
  step conclusion no longer matched the expected one.  Renaming the
  binder to `d` fixed the mismatch.
- **A tempting invariant can be false.**  The first attempt stated
  `component(L,N,Es,C,R) => (all q: member(q,L) => member(q,C))`.  It is
  false: a node of `L` that is not connected to `N` lands in `R` (and can
  appear twice in `L`).  The correct statement is only about `N` itself,
  and it follows from the partition lemma plus "nodes of `R` are not
  connected to `N`" and `connected:refl`.
- **IH restatement is a three-step chain.**  To use an `all` IH, write
  the instance implication, then its antecedent, then the consequent;
  LPTP does not fire the universal automatically.
- **Equality is not substituted into predicate arguments.**  After
  `?w = ?x`, `member(?x, ...)` does not become `member(?w, ...)` by
  itself; stating the atom with the new argument is enough (LPTP's CET
  then closes it).  Same for `fails connected(...)` in
  `component:rest:fails`.
- **A missing `)` at the end of the last step of a lemma is reported at
  the end of the whole term** (`Syntax error: Illegal start of term` on
  the final `]`).  Counting parentheses/brackets per line with a small
  script located it faster than reading the block.
- **Not proved: termination, uniqueness, existence.**  Termination of
  `walk/4` needs the finite node universe and a length measure on the
  visited list (`Vis` grows by a new node of the graph each step); that
  measure needs `lh` bounds over `sub`, which is a substantial proof.
  Uniqueness of `comps/3` needs the success/failure dichotomy of
  `connected/3`, hence its termination.  These are left for future work;
  the correctness properties above do not depend on them.
