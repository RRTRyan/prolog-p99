# CLAUDE.md

## Project Overview

This is **P83** from the 99 Prolog Problems series: construct all spanning
trees of an undirected graph, and test whether a graph is a tree or is
connected.

## Problem Specification

- **Predicates**:
  - `s_tree(Graph, Tree)` -- `Tree` is a spanning tree of `Graph`; all
    spanning trees are enumerated on backtracking.
  - `is_tree(Graph)` -- `Graph` is a tree.
  - `is_connected(Graph)` -- `Graph` is connected.
- **Graph representation**: graph-term form `graph(Nodes, Edges)`, the
  problem's default representation for undirected graphs, where each edge
  is `e(X, Y)` (an edge joins `X` and `Y` in both directions).
- **Behavior**:
  - `s_tree(graph([a,b,c],[e(a,b),e(b,c)]), T)` -> the graph itself;
  - on a triangle, three spanning trees (each pair of edges);
  - on a square, four spanning trees;
  - on a disconnected graph, no solution;
  - `is_tree(graph([a,b,c],[e(a,b),e(b,c)]))` succeeds, on a triangle it
    fails; `is_connected` succeeds on the triangle.

## Design notes

- `s_tree/2` keeps the node list of the graph and selects a subsequence of
  its edges with `subset/2`.  The selection is a spanning tree exactly when
  it is connected (`connected/2`) and acyclic (`acyclic/1`).  Since
  `subset/2` yields each edge subset once, every spanning tree is returned
  exactly once.
- `connected/2` is a worklist traversal (`explore/4`) computing the set of
  nodes reachable from the first node; all nodes must be in that set
  (`all_member/2`).  The `if-then-else` on `member/2` and the
  deterministic `neighbours/3` keep the traversal deterministic, so no cut
  is needed and the connectivity test has a single proof.
- `acyclic/1` peels edges: an edge set is a forest iff every edge joins two
  nodes not already connected by the remaining edges (`edge_cycle/2`,
  checked with `walk/4` and a visited list).
- `is_tree/1` is connected plus acyclic; `is_connected/1` is connected.
  The empty graph `graph([],[])` is both connected and a tree; a graph with
  nodes but an isolated node is neither.
- `p83.gr` contains exactly the non-library predicates of `p83.pl`; it was
  generated with LPTP's `compile_gr/1` and checked against the final source.
  `member/2` is the LPTP list library predicate, repeated in `p83.pl` for
  standalone testing only.

## Proofs (`p83.pr`)

- `s_tree:tree` -- every spanning tree is a tree (`is_tree`), by completion
  of `s_tree/2` and `is_tree/1` and existential elimination.
- `s_tree:spanning` -- a spanning tree has the node list of the graph.
- `is_tree:connected` -- every tree is connected.
- `subset:member` -- members of a subset are members of the superset, by
  quantified induction on `subset/2`.
- `s_tree:subgraph` -- every edge of a spanning tree is an edge of the
  graph, using `subset:member`.

All five lemmas are verified: `p83 o.k.` with no errors or warnings.

## Language

- **Prolog** (ISO-compatible; `=`, `\+`, if-then-else allowed, no cut)

## Dependencies

- LPTP library only: `$(lib)/list/list` (for `member/2` and its lemmas).
- No dependency on other problems.

## Conventions

- Solutions should define the predicate specified in the problem
  description.
