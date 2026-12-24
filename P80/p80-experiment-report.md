# Formal Verification of P80 with LPTP: Experiment Report

## 1. Problem Statement

P80 (***) of the 99 Prolog Problems: write predicates that convert between
the graph representations, so that every representation is equivalent.

Representations handled (default first):

- **graph-term form** (default): `graph(Nodes, Edges)` for an undirected
  graph (`Edges` are `e(X,Y)`) and `digraph(Nodes, Arcs)` for a directed
  graph (`Arcs` are `a(X,Y)`);
- **adjacency-list form**: `[n(Node, Neighbours)]`;
- **human-friendly form**: `[X-Y, isolated, ...]` (and `X>Y` for digraphs);
- **edge-clause form**: the Prolog facts `edge(X,Y)` / `arc(X,Y)`, handled
  as the list of those facts.

In every sorted representation the node list is a sorted set, the edge/arc
list is a sorted set, and undirected edges are canonical (`e(X,Y)` with
`X @< Y`, or `X = Y` for a self loop).

## 2. Prolog Code

`p80.pl` defines the conversions in both directions:

| Area | Predicates |
|------|------------|
| set insertion | `insert_sorted/3` |
| edge lists | `edge_canonical/2`, `edge_nodes/2`, `arc_nodes/2`, `normalize_edges/2`, `normalize_arcs/2`, `edges_to_graph/2`, `arcs_to_digraph/2` |
| undirected graph <-> adjacency list | `graph_to_adj_list/2`, `nodes_adj_list/3`, `neighbours/3`, `neighbour/5`, `adj_list_to_graph/2`, `adj_nodes/2`, `adj_edges/2`, `nbr_edges/4` |
| directed graph <-> adjacency list | `digraph_to_adj_list/2`, `nodes_adj_arcs/3`, `successors/3`, `successor/5`, `adj_list_to_digraph/2`, `adj_arcs/2`, `nbr_arcs/4` |
| undirected graph <-> human-friendly | `graph_to_human/2`, `edges_human/3`, `node_in_edges/2`, `isolated_nodes/4`, `human_to_graph/2`, `human_nodes/3`, `entry_nodes/3`, `human_edges/3` |
| directed graph <-> human-friendly | `digraph_to_human/2`, `arcs_human/3`, `node_in_arcs/2`, `isolated_nodes_arcs/4`, `human_to_digraph/2`, `human_arcs/3` |
| edge-clause form | `graph_to_edge_clauses/2`, `edges_facts/2`, `edge_clauses_to_graph/2`, `facts_edges/2`, `digraph_to_edge_clauses/2`, `arcs_facts/2`, `edge_clauses_to_digraph/2`, `facts_arcs/2` |

No cut is used; the only built-ins are `=`, `\+` and standard term order `@<`.
`p80_test.pl` has 49 checks, all `OK`.

## 3. Properties Proved

`p80.pr`; LPTP reports `p80 o.k.` with no errors and no warnings.

| Name | Statement | Technique |
|------|-----------|-----------|
| `insert_sorted:member:1` | `insert_sorted(X,L,S) => member(X,S)` | success induction on `insert_sorted/3`, completion of `member/2` |
| `insert_sorted:member:2` | `insert_sorted(X,L,S) => (all W: member(W,L) => member(W,S))` | success induction on `insert_sorted/3`, case analysis on the completed `member/2` |
| `edge_nodes:member` | `edge_nodes(Es,Ns) => (all U,V: member(e(U,V),Es) => member(U,Ns) & member(V,Ns))` | structural induction on `edge_nodes/2`, lemmas `insert_sorted:member:1/2` |
| `edges_to_graph:nodes` | `edges_to_graph(Es, graph(Ns,NEs)) & member(e(U,V),Es) => member(U,Ns) & member(V,Ns)` | completion of `edges_to_graph/2`, lemma `edge_nodes:member` |

The chain expresses a real correctness property of the default graph-term
construction: every endpoint of every input edge survives as a node of the
graph, whatever the normalisation does to the edge list.

## 4. Statistics

| File | Lines |
|------|-------|
| `p80.pl` | 264 |
| `p80.gr` | 397 |
| `p80.pr` | 177 |
| `p80_test.pl` | 173 |

- Predicates in `p80.pl`: 45 (all encoded in `p80.gr`).
- Lemmas in `p80.pr`: 4.
- Proof-to-code ratio: 177 / 264 ~ 0.67.
- Tests: 49 checks, all `OK`.

## 5. Difficulties and Lessons Learned

- **`.gr` generation.** LPTP can generate the ground representation itself:
  `:- compile_gr($(tmp)/p80gen).` in a scratch `.pr` writes `p80gen.gr` with
  `assert_clauses` directives. The file was generated this way and checked to
  match the final `p80.pl`; hand transcription of 47 predicates would have
  been error prone.
- **`@<` is only axiomatised for Peano naturals.** `@<` is not a built-in of
  LPTP: the nat library defines it with `0 @< s(Y). s(X) @< s(Y) :- X @< Y.`
  For arbitrary node terms there are no clauses, so `def succeeds ?x @< ?y by
  completion` cannot be used. The verified lemmas were therefore chosen so
  that the `@<` guards are only ever *hypotheses* of an induction step, never
  unfolded. They are still meaningful: membership is exactly the part of the
  conversion that does not depend on the order.
- **Nested head patterns still induce.** `edge_nodes([e(X,Y)|Es], Ns)` has a
  compound term inside the clause head. Structural induction on
  `succeeds edge_nodes(?es,?ns)` works because the induction formula has plain
  variables in the inducer's argument positions; the step is generated for the
  constructor `[e(?x,?y)|?es]`.
- **`step` proof argument must be a list.** A single `assume(...)` has to be
  written `[assume(...)]`, otherwise LPTP answers
  `... is not a list of induction steps`.
- **Inner `all` variables must not clash with step variables.**
  `insert_sorted:member:2` uses `all w` and `edge_nodes:member` uses
  `all [u,v]`, because `x`, `y`, `ys`, `zs` are clause variables of the
  stepped clauses.
- **Predicate arguments are opaque.** After a case `?u = ?x`, the fact
  `member(?x,?ns)` is restated as `member(?u,?ns)` before it is used; LPTP
  does not rewrite it automatically.
- **Adjacency-list example in P-99.** The directed example lists
  `n(u,[r])` although the arcs contain both `a(u,r)` and `a(u,s)`. The
  implementation uses the standard reading (neighbours are successors), which
  gives `n(u,[r,s])`; the document's line appears to be a typo.
