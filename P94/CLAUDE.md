# CLAUDE.md

## Project Overview

P94 from the 99 Prolog Problems: generate K-regular simple graphs with N
nodes.  Nodes are Peano naturals `1..N`; undirected edges are `e(U,V)`
with `U > V`, so every unordered pair appears at most once and there are
no self-loops.

## Predicates

- `k_regular(N,K,graph(N,Edges))` -- generated graph.
- `upto/2` -- descending Peano node range.
- `pairs/2`, `pair_with/3` -- all candidate unordered edges.
- `subset/2` -- enumerate edge subsets.
- `regular/3`, `all_degrees/3`, `degree/3`, `incident/3` -- degree test.
- `edge_list/1` -- structural type for edge lists.

The generator enumerates every subset of the `N*(N-1)/2` candidate
edges and keeps exactly those where every node has degree `K`.  Graphs
are labeled; isomorphic graphs are counted as distinct solutions.

## Proofs

`p94.pr` contains 8 verified lemmas:

- `upto:nat_list`, `upto:termination`;
- `subset:termination`;
- `incident:termination`;
- `degree:termination` (edge-list induction with negated incidence);
- `all_degrees:termination`;
- `regular:termination`;
- `k_regular:search` (exact completion decomposition).

No proof obligation is left open.

## Dependencies

- LPTP `nat` and `list` libraries.
- No dependency on another Pxx problem.

## Conventions

Pure ISO Prolog, no cut.  `nat/1` and `append/3` are repeated in
`p94.pl` for standalone tests and omitted from `p94.gr`.
