# CLAUDE.md

## Project Overview

This is **P84** from the 99 Prolog Problems series: construct the minimal
spanning tree of a labelled undirected graph, verified with LPTP.

## Problem Specification

- **Predicate**: `ms_tree(Graph, Tree, Sum)`.
- **Goal**: `Tree` is a minimal spanning tree of the labelled graph and
  `Sum` its total weight.
- **Graph representation** (graph-term form, the default of the P-99
  introduction): `graph(Nodes, Edges)` for an undirected graph, where an
  edge is `e(X, Y, W)`: an edge between `X` and `Y` with weight `W`.
  `e(X,Y,W)` and `e(Y,X,W)` mean the same connection.
- **Weights**: Peano naturals (`0`, `s(0)`, ...).  The total weight is
  computed with the LPTP `plus/3` and edges are compared with the LPTP nat
  order `@<` (`0 @< s(Y).  s(X) @< s(Y) :- X @< Y.`).  On ground Peano
  numerals `@<` agrees with SWI's standard order of terms, so the program
  runs unchanged in SWI-Prolog.
- **Algorithm**: Prim (as hinted by the problem): start from one node and
  repeatedly add a lightest edge that leaves the set of visited nodes.
- **Behavior**:
  - `ms_tree(graph([a,b,c], [e(a,b,s(0)), e(b,c,s(0))]), T, S)` gives
    `T = [e(a,b,s(0)), e(b,c,s(0))]`, `S = s(s(0))`;
  - on a graph with tied weights several trees can be returned on
    backtracking; their sums are equal;
  - `ms_tree` fails on a disconnected graph (with more than one node);
  - `ms_tree(graph([], []), [], 0)` and `ms_tree(graph([a], []), [], 0)`.

## Design notes

- `edge_of/2` is the undirected edge relation over the graph-term form.
- `cross_edge/5` enumerates edges from a visited node to an unvisited one.
- `min_cross/5` keeps a cross edge only if no lighter cross edge exists
  (`\+` around a conjunction, no cut) -- this is where weights are used.
- `grow/3` is Prim's loop: the base clause stops when the visited set
  covers the node list (`subset/2`), the recursive clause adds a minimal
  cross edge and marks its fresh endpoint visited.  The clauses are
  mutually exclusive through `subset`/`\+ subset`.
- `sum_edges/2` adds the edge weights with `plus/3`.
- `ms_tree/3` starts from the first node (or handles the empty graph) and
  runs `grow` then `sum_edges`.
- `member/2`, `nat/1` and `plus/3` are LPTP library predicates repeated in
  `p84.pl` for standalone testing; they are not in `p84.gr`.  `@<` is a
  built-in in SWI and the LPTP nat library predicate in the proofs.
- `p84.gr` was generated from a trimmed copy of `p84.pl` with LPTP's
  `compile_gr/1` and checked against the final source.

## Proofs (`p84.pr`)

LPTP reports `p84 o.k.` with no errors and no warnings.

- `cross_edge:edge` -- a cross edge is an edge of the graph (`edge_of`).
- `min_cross:cross` -- a minimal cross edge is a cross edge.
- `grow:edges` -- every edge of the grown tree is an edge of the graph
  (structural induction on `grow/3`).
- `edge_of:member` -- an edge of the graph is in its edge list, in one of
  the two orientations.
- `sum_edges:types` -- the sum of a list of nat weights is a nat
  (structural induction on `sum_edges/2`).
- `ms_tree:sum_nat` -- if every edge weight of the graph is a nat, the
  total weight of the minimal spanning tree is a nat (completion of
  `ms_tree/3`, `grow:edges`, `edge_of:member`, `sum_edges:types`).

## Language

- **Prolog** (ISO-compatible; `=`, `\+` and if-then-else are allowed; no
  cut is used)

## Dependencies

- LPTP libraries only: `$(lib)/list/list` (for `member/2` and its
  theorems) and `$(lib)/nat/nat` (for `nat/1`, `plus/3`, `@<` and their
  theorems).
- No dependency on another problem.

## Conventions

- Solutions should define the predicate specified in the problem
  description.
