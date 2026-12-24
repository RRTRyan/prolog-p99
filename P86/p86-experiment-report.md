# Formal Verification of P86 with LPTP: Experiment Report

## 1. Problem Statement

P86: *Node degree and graph coloration.*  In the graph-term form of the
99 Prolog Problems an undirected graph is a pair of sets
`graph(Nodes, Edges)`, where the edge `e(X, Y)` joins `X` and `Y`.

- **a)** `degree(G, X, D)`: the degree of node `X` in `G`.
- **b)** `nodes_by_degree(G, S)`: all nodes of `G`, sorted by decreasing
  degree.
- **c)** `colouring(G, C)`: Welch-Powell colouring -- the nodes are taken
  by decreasing degree and each is painted with the first colour not used
  by an already painted neighbour, so adjacent nodes get different
  colours.

## 2. Prolog Code

| Predicate | Role |
|-----------|------|
| `node/2` | node membership in the node list |
| `adjacent/3` | undirected adjacency (an edge matches both ways) |
| `endpoint/2` | the endpoints of an edge |
| `incident/3` | the edges incident to a node |
| `count/3` | Peano count of a list (accumulator) |
| `degree/3` | `node` + `incident` + `count` |
| `degree_list/3` | `[d(X, D)]` for every node |
| `insert_pair/3`, `sort_desc/2` | insertion sort by decreasing degree (`@=<`, `@<`) |
| `strip/2`, `nodes_by_degree/2` | back to the node list, sorted |
| `adjacent_in/3` | some node of a class is adjacent to `X` |
| `independent/2` | a class has no adjacent pair (specification) |
| `proper/2` | every class is independent (specification) |
| `place/4` | put `X` into the first class without a neighbour |
| `colour_nodes/4`, `colouring/2` | Welch-Powell |

The colouring is returned as a list of colour classes: each class is one
colour, so "adjacent nodes have different colours" is "no class contains
an adjacent pair", which is exactly the specification predicate
`proper/2`.

`member/2` is the LPTP list library predicate and is repeated in
`p86.pl` only so that it runs standalone; `p86.gr` omits it.
`length/2` is not used because it is a SWI-Prolog system predicate -- the
counting is done by `count/3` with an accumulator.

## 3. Properties Proved

| Name | Statement | Technique |
|------|-----------|-----------|
| `incident:types` | `incident(Es, X, R) => list(R)` | structural induction on `incident/3` |
| `incident:sub` | `incident(Es, X, R) => sub(R, Es)` | structural induction, `sub:cons`, `sub:cons:both`, `sub:transitive` |
| `count:types` | `count(L, A, D) => nat(A) => nat(D)` | structural induction on `count/3` |
| `count:termination` | `list(L) => terminates count(L, A, D)` | structural induction on `count/3` |
| `incident:ground` | `incident(Es, X, R) & gr(Es) => gr(R)` | structural induction on `incident/3` |
| `count:ground` | `count(L, A, D) & gr(A) => gr(D)` | structural induction on `count/3` |
| `degree:ground` | `degree(G, X, D) & gr(G) & gr(X) => gr(D)` | completion + `exist` + `incident:ground` + `count:ground` |
| `degree_list:list` | `degree_list(Ns, Es, L) => list(L)` | structural induction |
| `insert_pair:list` | `insert_pair(P, L, L1) => list(L) => list(L1)` | structural induction |
| `sort_desc:list` | `sort_desc(L, S) => list(S)` | structural induction + `insert_pair:list` |
| `strip:list` | `strip(L, S) => list(S)` | structural induction |
| `nodes_by_degree:list` | `nodes_by_degree(G, S) => list(S)` | completion + `exist` + the four list lemmas |
| `degree:types` | `list(Es) & degree(graph(Ns, Es), X, D) => nat(D)` | completion + `exist` + `incident:types` + `count:types` |
| `place:proper` | `place(G, X, Cs, Cs1) => proper(G, Cs) => proper(G, Cs1)` | structural induction on `place/4`, invariant `proper` |
| `colour_nodes:proper` | `colour_nodes(G, Xs, Cs, C) => proper(G, Cs) => proper(G, C)` | structural induction on `colour_nodes/4` |
| `colouring:proper` | `colouring(G, C) => proper(G, C)` | **theorem**: completion + `exist` + `colour_nodes:proper` |

`colouring:proper` is the main result: every class of the Welch-Powell
colouring is independent, i.e. adjacent nodes always receive different
colours.  `degree:types` says the degree is a Peano natural.

Termination, groundness, uniqueness and the "sorted by decreasing
degree" ordering of `nodes_by_degree/2` are not proved in this
experiment (see section 5).

## 4. Statistics

| File | Lines |
|------|-------|
| `p86.pl` | 116 |
| `p86.gr` | 176 |
| `p86.pr` | 390 |
| `p86_test.pl` | 175 |

- Results: 16 (15 lemmas and 1 theorem).
- Proof-to-code ratio (`.pr` / (`.pl` + `.gr`)): about 1.34.
- All 16 results are accepted with no `LPTP-Error` and no `LPTP-Warning`.
- `p86_test.pl`: 52 checks, all `OK`.

## 5. Difficulties and Lessons Learned

- **`length/2` cannot be redefined in SWI-Prolog.**  Following the P04
  convention, the counting is done by an accumulator predicate
  `count/3` instead.
- **Equality-free ground representation.**  The first version of
  `incident/3` matched an endpoint with `A = X` in the body.  The LPTP
  reference warns that `=` goals in `.gr` bodies are not supported in
  practice, and no library `.gr` uses them.  The final version
  head-matches through an `endpoint/2` helper and uses only `~` for the
  skip clause.
- **Induction schema generation requires the exact variable set.**  In
  `ind.pl`, the schema generator only accepts an induction formula of the
  shape `all BV: succeeds P(args) => F` where `BV` is *exactly* the
  variable list of `args`.  A formula with an extra element variable
  (`all [es,x,r,e]: succeeds incident(?es,?x,?r) & ... => ...`) is
  rejected with `[...] cannot be used for induction`.  Currying the
  premises (`succeeds P(args) => Premise => Conclusion`) works, and the
  predicate call must be a plain argument tuple.
- **Inner `all` hypotheses are hard to apply.**  With
  `all [es,x,r]: succeeds incident(?es,?x,?r) => (all w: member(?w,?r) =>
  member(?w,?es))` the schema was accepted but the instantiation of the
  inner `all` inside an `assume` was not derived.  Replacing the inner
  universal by the library's specification predicate `sub/2`
  (`sub(?r,?es)`), whose `introduction`/`elimination` rules handle the
  quantifier, made `incident:sub` go through directly.
- **Descending insertion sort.**  With pairs `d(X, D)` and Peano degrees,
  standard order compares Peano nats correctly; the head is kept in front
  only when `D @< E` (`E @=< D` places the new pair first), which gives
  the decreasing order.
- **Greedy colouring without cut.**  `place/4` has three clauses:
  new class for `[]`, first class without a neighbour, and skip a class
  with a neighbour.  The `\+ adjacent_in` test makes clauses 2 and 3
  mutually exclusive, so no cut is needed, and `adjacent_in/3` carries
  the same negation to stay deterministic.
- **The `proper` invariant.**  Proving `place:proper` first, with
  `proper(G, Cs)` as the induction invariant, makes `colour_nodes:proper`
  a two-line induction and `colouring:proper` a completion plus one
  `exist`.
- **Termination of `incident/3` remains open.** Its third clause negates
  `endpoint/2`; LPTP's termination rule for `~ Goal` asks for
  `terminates Goal` together with groundness of its arguments, and the
  resulting conjunction was not derivable from
  `terminates endpoint(E,X)`, `gr(E)`, `gr(X)` in the induction step.
  `count/3`, whose clauses are positive, terminates on proper lists.
- **Induction premise lists are positional and complete.** For a
  clause with a recursive call the schema expects
  `[IH, <body goals in order>, <the recursive call>]`; a missing body
  goal or a reordered list gives `mismatch in induction step` even when
  the conclusion is right.
- **Unfolding a call, not the bare variable.** To get `list(L)` from
  `list([d(Y,E)|L])`, state
  `def succeeds list([d(?y,?e)|?l]) by completion`; a step
  `succeeds list(?l) by completion` tries to prove `list(?l)` from
  nothing and fails.
