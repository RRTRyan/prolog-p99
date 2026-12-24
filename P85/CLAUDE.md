# CLAUDE.md

## Project Overview

This is **P85** from the 99 Prolog Problems series: decide whether two
graphs are isomorphic, verified with LPTP.

## Problem Specification

- **Predicate**: `isomorphic(G1, G2)`.
- **Goal**: `G1` and `G2` are isomorphic: there is a bijection `f`
  between the node sets such that, for any nodes `X`, `Y` of `G1`,
  `X` and `Y` are adjacent if and only if `f(X)` and `f(Y)` are adjacent.
- **Graph representation**: graph-term form `graph(Nodes, Edges)`, the
  problem's default representation for undirected graphs, where each
  edge is `e(X, Y)` (an edge joins `X` and `Y` in both directions).
- **Behavior**:
  - `isomorphic(graph([a,b,c],[e(a,b),e(b,c)]), graph([1,2,3],[e(2,1),e(2,3)]))` -> yes
  - `isomorphic(graph([a,b],[e(a,b)]), graph([x,y],[e(x,y)]))` -> yes
  - `isomorphic(graph([a,b],[e(a,b)]), graph([x],[e(x,x)]))` -> no (node counts differ)
  - `isomorphic(graph([a,b,c],[e(a,b),e(b,c)]), graph([a,b,c],[e(a,b),e(b,c),e(c,a)]))` -> no

## Design notes

- `same_length/2` checks that the two node sets are equally large, so the
  correspondence can be a bijection.
- `permutation/2` (LPTP list library) enumerates the range `Q` of the
  bijection as a reordering of `N2`; the bijection maps the i-th node of
  `N1` to the i-th node of `Q`.
- `map/4` is the functional lookup in the association list represented by
  the parallel lists `D` (domain) and `R` (range); the problem's hint
  ("use an open-ended list to represent the function f") is realised by
  the parallel-list pairing.
- `edge/3` is the undirected adjacency relation on an edge list: `e(X,Y)`
  and `e(Y,X)` mean the same connection, so edge lists need not be
  orientation-canonical.
- `edges_map/4` maps every edge of `Es` through `f` and requires the image
  to be an edge of `Es2`.  `isomorphic/2` calls it in both directions
  (`E1 -> E2` with `N1-Q` and `E2 -> E1` with `Q-N1`), which gives the
  "if and only if" of the specification.
- `edge_list/1` is a specification predicate: `Es` is a list of edges.
- No cut, no if-then-else: pure ISO Prolog.
- `member/2`, `permutation/2` and `delete/3` are the LPTP library
  predicates, repeated in `p85.pl` only for standalone testing (they are
  not in `p85.gr`).

## Proofs (`p85.pr`)

- `map:member` -- the value of `map/4` is a member of its range list.
- `map:domain` -- the argument of `map/4` is a member of its domain list.
- `map:identity` -- mapping an element in a list through the list onto
  itself gives the element.
- `same_length:types` -- both arguments of `same_length/2` are lists.
- `same_length:length` -- `same_length/2` preserves length (`lh`).
- `same_length:reflexive` -- every list has the same length as itself.
- `edge:member` -- an adjacent pair is an edge or a reversed edge.
- `edge:symmetric` -- adjacency is symmetric.
- `edges_map:identity` -- a well-formed edge list maps onto itself.
- `isomorphic:node_count` -- isomorphic graphs have equally many nodes.
- `isomorphic:reflexive` -- a well-formed graph is isomorphic to itself.

## Language

- **Prolog** (ISO-compatible; `=`, `\+`, if-then-else allowed, no cut)

## Dependencies

- LPTP library only: `$(lib)/nat/nat`, `$(lib)/list/list` (for
  `member/2`), `$(lib)/list/permutation` (for `permutation/2`,
  `delete/3` and their theorems such as `permutation:length` and
  `permutation:reflexive`).
- No dependency on another problem.

## Conventions

- Solutions should define the predicate specified in the problem
  description.
