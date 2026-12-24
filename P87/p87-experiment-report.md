# Formal Verification of P87 with LPTP: Experiment Report

## 1. Problem Statement

P87 (99 Prolog Problems): *depth-first order graph traversal*.
`dfs(Graph, Start, Seq)` holds when `Seq` is the list of the nodes
reachable from `Start` in `Graph`, in depth-first order; the starting
point is specified by `Start`.

The graph uses the graph-term form `graph(Nodes, Edges)` of the P-99
introduction (the default representation), where an undirected edge is
`e(X, Y)`: `e(X, Y)` and `e(Y, X)` mean the same connection.  Example:
`graph([a,b,c,d], [e(a,b),e(b,c),e(c,d)])`.

## 2. Prolog Code

```prolog
edge(Es, X, Y) :- member(e(X, Y), Es).
edge(Es, X, Y) :- member(e(Y, X), Es).

succ_list([], _Es, _X, []).
succ_list([Y|Ns], Es, X, Ys) :- \+ edge(Es, X, Y), succ_list(Ns, Es, X, Ys).
succ_list([Y|Ns], Es, X, [Y|Ys]) :- edge(Es, X, Y), succ_list(Ns, Es, X, Ys).

dfs(graph(Ns, Es), Start, Seq) :-
    member(Start, Ns),
    walk(Ns, Es, [Start], [], Seq).

walk(_Ns, _Es, [], _Visited, []).
walk(Ns, Es, [X|Xs], Visited, Seq) :-
    member(X, Visited),
    walk(Ns, Es, Xs, Visited, Seq).
walk(Ns, Es, [X|Xs], Visited, [X|Seq]) :-
    \+ member(X, Visited),
    succ_list(Ns, Es, X, Ys),
    append(Ys, Xs, Stack),
    walk(Ns, Es, Stack, [X|Visited], Seq).
```

- `edge/3` is the undirected adjacency test on the edge list.
- `succ_list/4` filters the node list, keeping the neighbours of `X` in
  node-list order; its clauses are mutually exclusive on `edge/3`.
- `walk/5` is the iterative DFS with an explicit frontier: the stack
  holds the nodes still to examine, `Visited` the already discovered
  nodes.  A popped node is skipped if visited, otherwise it is emitted
  and its successors are pushed in front of the rest of the stack.
  `Seq` is the discovery order, i.e. the DFS order.  No cut is used.
- `dfs/3` unpacks the graph term, checks the start node and calls
  `walk/5`.  On backtracking `walk/5` can return other orders (different
  neighbour choices); the first one is the usual DFS order.
- `member/2` and `append/3` are LPTP list library predicates, repeated
  in `p87.pl` for standalone testing and omitted from `p87.gr`.

## 3. Properties Proved

`p87.pr` contains four lemmas, all verified by LPTP with no error and no
warning (`p87 o.k.`).

| Lemma | Statement | Proof technique |
|-------|-----------|-----------------|
| `member:cons:2` | `member(X,L) => member(X,[Y|L])` | single completion step |
| `succ_list:sound` | every element of the successor list is in the node list | structural induction on `succ_list/4` |
| `walk:nodes` | if the frontier and the visited set only contain nodes, then every node of the output sequence is a node | structural induction on `walk/5` |
| `dfs:nodes` | every node of a `dfs` sequence is a node of the graph | completion of `dfs/3`, `walk:nodes`, small list lemmas |

The main theorem is `dfs:nodes`:

```prolog
all [ns,es,start,seq,x]: succeeds dfs(graph(?ns,?es),?start,?seq) &
 succeeds member(?x,?seq) => succeeds member(?x,?ns)
```

i.e. the traversal only outputs nodes of the graph, and never a node
outside the node list.  `walk:nodes` is the invariant used to prove it:
for any frontier `st` and visited set `vis` whose nodes are all in `ns`,
every node emitted by `walk` is in `ns`.

## 4. Statistics

| File | Lines |
|------|-------|
| `p87.pl` | 55 |
| `p87.gr` | 43 |
| `p87.pr` | 206 |
| `p87_test.pl` | 108 |

- Lemmas: 4 (`member:cons:2`, `succ_list:sound`, `walk:nodes`,
  `dfs:nodes`).
- Proof-to-code ratio (`.pr` / (`.pl` + `.gr`)): about 2.1.

Verification:

```
cd /home/TRyan/Documents/HEI/ALT/LPTP
printf "io__exec_file('tmp/p87.pr').\nhalt.\n" | swipl --traditional bin/lptp.qlf
-> ! LPTP-Message: p87 o.k.   (no LPTP-Error, no LPTP-Warning, no gap)
```

The test file prints 30 `OK` lines and no `FAIL`.

## 5. Difficulties and Lessons Learned

- **The shape of a lemma decides whether it can be applied.**  `by
  lemma(T)` puts `T` in the context and tries to match the goal against
  it in one step.  A premise written as a *curried implication*
  (`P => Q => R`) is stripped by the matcher, but each stripped premise
  then has to be found in the context as a formula of the same shape.
  Since a goal of the form `P => Q` does not put `P` into the context,
  the curried form cannot be applied by simply stating the goal
  implication.  With a *conjunction* premise (`P & Q => R`) the matcher
  splits the conjunction and looks for each conjunct separately in the
  context, which works.
- **The `all` of a lemma premise must stay inside the conjunction.**
  The matcher strips an `all` from the lemma formula and turns its
  variable into a bound-variable reference; the same `all` in the
  context is not stripped.  So a premise `all z: P(z)` can only be
  matched if it is a conjunct of the lemma's premise conjunction --
  the context keeps its own `all z: P(z)` intact.  The P81-style
  statement `walk(...) => (all [z]: A & B & C => D)` is the shape that
  works.
- **The induction-step IH is the inner formula at the recursive call,
  not the full induction formula.**  For `walk:nodes` the hypothesis of
  a step is `all z: P(recursive args) & ... => ...`, i.e. the part after
  `succeeds walk(...) =>`; the `walk` fact itself is listed separately
  among the body goals.  The full IH form gives `mismatch in induction
  step`.
- **Step variable lists follow the `.gr` variable list exactly.**  The
  variables of `step(Vars, ...)` are matched positionally against the
  clause's variable list in the ground representation; copy it verbatim.
- **Keep the graph decomposition out of the traversal.**  The first
  version passed the graph term to the traversal and had to unfold
  `graph(Ns,Es)` inside the induction (with existentials on every
  recursive call).  Passing `Ns` and `Es` directly to `walk/5` makes the
  induction statement a plain invariant over node lists, and `dfs/3`
  becomes a one-step wrapper.  This removed most of the proof work.
- **The `.gr` file is generated, not hand-written.**  `p87.gr` was
  produced with LPTP's own `compile_gr/1` from a copy of `p87.pl`
  without the library predicates, then checked against the final
  source.  This avoids hand-encoding errors in the clauses with
  negation.
