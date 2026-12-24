# Formal Verification of P89 with LPTP: Experiment Report

## 1. Problem Statement

P89 (99 Prolog Problems): *bipartite graphs*.
Write a predicate that finds out whether a given graph is bipartite,
i.e. whether its nodes can be split into two sets such that no edge
joins two nodes of the same set.

The graph uses the graph-term form `graph(Nodes, Edges)` of the P-99
introduction (the default representation), where an undirected edge is
`e(X, Y)`.  Example:
`graph([a,b,c,d], [e(a,b),e(b,c),e(c,d),e(d,a)])`.

The program exposes both the decision predicate and the witness:

- `bipartite(G)` -- `G` is bipartite;
- `bipartite(G, A, B)` -- `A` and `B` are the two parts (the 2-colouring),
  produced on success.

## 2. Prolog Code

```prolog
bipartite(G) :- bipartite(G, _A, _B).

bipartite(graph(Ns, Es), A, B) :-
    parts(Ns, A, B),
    crossing(Es, A, B).

parts([], [], []).
parts([X|Xs], [X|A], B) :- parts(Xs, A, B).
parts([X|Xs], A, [X|B]) :- parts(Xs, A, B).

crossing([], _A, _B).
crossing([e(X, Y)|Es], A, B) :-
    cross(X, Y, A, B),
    crossing(Es, A, B).

cross(X, Y, A, B) :- member(X, A), member(Y, B).
cross(X, Y, A, B) :- member(X, B), member(Y, A).

member(X, [X|_]).
member(X, [_|L]) :- member(X, L).      % LPTP library predicate
```

- `parts/3` enumerates every partition of the node list: each node is put
  in `A` or in `B`, so the search is complete (every candidate 2-colouring
  is tried exactly once, `2^n` of them).
- `crossing/3` checks every edge: `cross/4` accepts an edge when one
  endpoint is in `A` and the other in `B`.
- On a bipartite graph the predicate succeeds with the two parts; on a
  non-bipartite graph every partition is refuted and the predicate fails.
- No cut and no non-ISO built-in: the program is a plain generate-and-test
  search over a pure relation.

## 3. Properties Proved

| Name | Statement | Technique |
|------|-----------|-----------|
| `cross:sound` | `cross(X,Y,A,B) => (X in A & Y in B) \/ (X in B & Y in A)` | completion (both clauses have all their variables in the head, so the completion is exactly the disjunction) |
| `crossing:crosses` | `crossing(Es,A,B) => all X,Y: member(e(X,Y),Es) => cross(X,Y,A,B)` | structural (success) induction on `crossing/3` |
| `bipartite:parts` | `bipartite(G,A,B) & G = graph(Ns,Es) => parts(Ns,A,B) & crossing(Es,A,B)` | completion + existential elimination (`exist`) |
| `bipartite:crosses` | `bipartite(G,A,B) & G = graph(Ns,Es) & member(e(X,Y),Es) => (X in A & Y in B) \/ (X in B & Y in A)` | composition of `bipartite:parts`, `crossing:crosses`, `cross:sound` |
| `parts:cover` | `parts(Ns,A,B) => all X: member(X,Ns) => (member(X,A) \/ member(X,B))` | structural induction on `parts/3` |
| `parts:member:left` | `parts(Ns,A,B) => all X: member(X,A) => member(X,Ns)` | structural induction on `parts/3` |
| `parts:member:right` | `parts(Ns,A,B) => all X: member(X,B) => member(X,Ns)` | structural induction on `parts/3` |
| `bipartite:cover` | `bipartite(G,A,B) & G = graph(Ns,Es) => all X: member(X,Ns) => (member(X,A) \/ member(X,B))` | `bipartite:parts` + `parts:cover` |

The central result is `bipartite:crosses`: every edge of a graph accepted
by `bipartite/3` joins the two produced parts, hence no edge is
monochromatic.  Together with `bipartite:cover` it says that `A` and `B`
cover the node list, and `parts:member:left/right` (at the `parts` level)
that each part is a sublist of it -- the produced `A`, `B` really are a
partition witnessing bipartiteness.

All eight lemmas are verified; none is left to `by gap`.

## 4. Statistics

| File | Lines |
|------|-------|
| `p89.pl` | 41 |
| `p89.gr` | 41 |
| `p89.pr` | 285 |
| `p89_test.pl` | 129 |

- Lemmas: 8.
- Proof-to-code ratio (`.pr` / (`.pl` + `.gr`)): about 3.5.

Verification:

```
cd /home/TRyan/Documents/HEI/ALT/LPTP
printf "io__exec_file('tmp/p89.pr').\nhalt.\n" | swipl --traditional bin/lptp.qlf
-> ! LPTP-Message: p89 o.k.   (no LPTP-Error, no LPTP-Warning, no gap)
```

## 5. Difficulties and Lessons Learned

- **Completion of `member/2` at a cons with a compound element is
  componentwise.**  For `member(e(X0,Y0), [e(X,Y)|Es])`, `by completion`
  yields `(X0 = X & Y0 = Y) \/ member(e(X0,Y0), Es)`, not
  `e(X0,Y0) = e(X,Y) \/ ...`.  The exact shape was found with a probe file
  of four candidate formulas (`probe1` .. `probe4`): only the
  componentwise variants were derivable.
- **Predicate arguments are not rewritten by equalities automatically.**
  After `X0 = X, Y0 = Y`, the hypothesis `cross(X,Y,A,B)` does not become
  `cross(X0,Y0,A,B)` on its own; the atom has to be stated again (LPTP
  then accepts it through the equations in context).
- **The inducer must stay at the top of an induction formula.**  The
  schema `all [ns,a,b,x]: parts(ns,a,b) & member(x,a) => member(x,ns)` is
  rejected with `cannot be used for induction`; the accepted shape moves
  the extra condition into an inner universal
  (`all [ns,a,b]: parts(ns,a,b) => (all x: member(x,a) => member(x,ns))`),
  the same pattern as P83 `subset:member`.
- **Completeness comes for free from the generator.**  `parts/3` assigns
  each node to exactly one side in list order, so every partition is
  produced exactly once: no duplicate answers, and failure means that no
  partition works.  The price is exponential search (`2^n` partitions),
  which is acceptable for a relational specification and keeps the
  verified code pure and small.
- The overlapping clauses of `parts/3` and `cross/4` are harmless for the
  soundness proofs: each clause contributes one branch of the completion
  disjunction, handled by `cases`.
