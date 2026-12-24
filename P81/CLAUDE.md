# CLAUDE.md

## Project Overview

This is **P81** from the 99 Prolog Problems series: find an acyclic path
between two nodes of a graph, returning all paths on backtracking.

## Problem Specification

- **Predicate**: `path(G, A, B, P)`
- **Goal**: `P` is an acyclic path from node `A` to node `B` in the graph
  `G`, with all paths enumerated on backtracking.
- **Graph representation**: graph-term form `graph(Nodes, Edges)`, the
  problem's default representation for undirected graphs, where each edge
  is `e(X, Y)` (an edge joins `X` and `Y` in both directions).  The
  directed variant `digraph(Nodes, Arcs)` with `a(X, Y)` arcs is the same
  program with a one-clause adjacency relation; the proofs here are for
  the undirected default form.
- **Behavior**:
  - `path(graph([a,b,c],[e(a,b),e(b,c)]), a, c, P)` -> `P = [a,b,c]`
  - `path(graph([a,b,c],[e(a,b),e(c,a)]), a, c, P)` -> no solution
  - on the triangle graph, `path(G, a, c, P)` gives `[a,b,c]` and `[a,c]`

## Design notes

- `node/2` tests node membership in the node list; `adjacent/3` is the
  undirected adjacency relation (an edge matches in either orientation).
- `path/4` checks that `A` and `B` are nodes and calls `walk/6`.
- `walk/6` is the enumerator: `P` is the path built forward as a
  difference list with open tail `R`, and `Vis` is the set of visited
  nodes.  Each step goes to an adjacent node that is not yet in `Vis`,
  so every answer is acyclic; on backtracking every acyclic path is
  returned.  No cut is used: the base clause and the recursive clause
  overlap when the current node is the target, which is exactly what
  lets the search continue (the target is already visited, so no longer
  path can be produced).
- `member/2` is the LPTP list library predicate, repeated in `p81.pl` only
  for standalone testing (it is not in `p81.gr`).

## Proofs (`p81.pr`)

- `node:member` -- a node accepted by `node/2` is in the node list.
- `adjacent:sound` -- an adjacent pair is an edge or a reversed edge.
- `member:singleton` -- a singleton list contains its element.
- `walk:first` -- the path starts with the current node.
- `walk:nodes` -- invariant: if the visited list is made of graph nodes,
  every node of the path is a graph node (success induction on `walk/6`,
  with the graph decomposition and the invariant as schema preconditions).
- `path:completion` -- completed definition of `path/4`.
- `path:first` -- every path starts at `A`.
- `path:nodes` -- every node of a path is a node of the graph.

## Language

- **Prolog** (ISO-compatible; `=`, `\+`, if-then-else allowed, no cut)

## Dependencies

- LPTP library only: `$(lib)/list/list` (for `member/2`).
- No dependency on other problems.

## Conventions

- Solutions should define the predicate specified in the problem
  description.
