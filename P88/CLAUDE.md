# CLAUDE.md

## Project Overview

This is **P88** from the 99 Prolog Problems series: split an undirected
graph into its connected components.

## Problem Specification

- **Predicate**: `components(Graph, Components)`
- **Goal**: `Components` is the list of connected components of
  `Graph`, each component a list of nodes.
- **Graph representation**: graph-term form `graph(Nodes, Edges)`, the
  problem's default representation for undirected graphs, where each
  edge is `e(X, Y)` (an edge joins `X` and `Y` in both directions).
- **Behavior**:
  - `components(graph([a,b,c,d],[e(a,b),e(c,d)]), Cs)` -> `Cs = [[a,b],[c,d]]`
  - `components(graph([a,b,c],[]), Cs)` -> `Cs = [[a],[b],[c]]`
  - `components(graph([],[]), Cs)` -> `Cs = []`

## Design notes

- `comps/3` walks the node list: the first node `N` seeds
  `component([N|Ns], N, Es, C, Rest)`, which partitions the list into the
  nodes `C` connected to `N` and the remaining nodes `Rest`; `comps`
  recurses on `Rest`.  Hence each node is consumed exactly once and no
  `delete` predicate is needed.
- `component/5` decides, for every node `X` of the list, whether
  `connected(N, X, Es)`; the two clauses for the cons case use the test
  and its negation.  `C` and `R` partition the input list.
- `connected/3` is reachability: `walk/4` follows `e(X,Z)` or `e(Z,X)`
  edges while `Z` is not in the visited list, so the search is finite on
  a finite graph and the relation is symmetric.
- Each component is a node list (documented in `p88.pl`): a component
  carries no edges of its own, since all edges between its nodes are in
  the input graph.
- `member/2` is the LPTP list library predicate, repeated in `p88.pl` only
  for standalone testing (it is not in `p88.gr`).

## Proofs (`p88.pr`)

- `connected:refl` -- every node is connected to itself.
- `component:members:component` / `component:members:rest` -- every node
  of `C` (resp. `R`) is a node of the partitioned list.
- `component:partition` -- every node of the list is in `C` or in `R`.
- `component:rest:fails` -- nodes of `R` are not connected to `N`.
- `component:first` -- `N` itself is in `C` (when `N` is in the list).
- `comps:cover` -- every node of the node list appears in some component.
- `comps:members` -- every node of every component is a node of the list.
- `components:cover` / `components:nodes` -- the two previous results
  lifted to `components/2` on `graph(Ns,Es)`.
- `component:types` / `comps:types` -- components are lists (and the
  component list is a list).

All twelve lemmas are verified: `p88 o.k.` with no errors or warnings.
Termination, uniqueness and existence are not proved (see the
experiment report).

## Language

- **Prolog** (ISO-compatible; `=`, `\+`, if-then-else allowed, no cut)

## Dependencies

- LPTP library only: `$(lib)/list/list` (for `member/2` and its lemmas).
- No dependency on other problems.

## Conventions

- Solutions should define the predicate specified in the problem
  description.
