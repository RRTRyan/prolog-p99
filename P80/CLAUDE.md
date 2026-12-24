# CLAUDE.md

## Project Overview

**P80** of the 99 Prolog Problems: conversions between graph representations,
verified with LPTP.

## Problem Specification

- **Default representation, graph-term form**:
  `graph(Nodes, Edges)` for an undirected graph (`Edges` are `e(X,Y)`) and
  `digraph(Nodes, Arcs)` for a directed graph (`Arcs` are `a(X,Y)`).
- **Adjacency-list form**: `[n(Node, Neighbours)]`.
- **Human-friendly form**: `[X-Y, isolated, ...]`, and `X>Y` for digraphs.
- **Edge-clause form**: the Prolog facts `edge(X,Y)` / `arc(X,Y)`; the
  conversions take the list of those facts ("convert through a list of
  edges").
- Node lists and edge/arc lists are sorted sets; undirected edges are
  canonical (`e(X,Y)` with `X @< Y`, or `X = Y` for a self loop).

## Design notes

- All conversions go through the graph-term form (the default).
- `insert_sorted/3` is a set insertion into a sorted list using standard
  order `@<`; it is the only sorting mechanism (`Peano-free`).
- No cut, no `if-then-else`: clauses are made exclusive by guards
  (`@<`, `=`, `\+`). The only built-ins are `=`, `\+` and `@<`.
- `neighbours/3` gives all adjacent nodes of a node (undirected), while
  `successors/3` gives only the outgoing nodes of a node (directed).
- `p80.gr` was generated from `p80.pl` with LPTP's own `compile_gr/1`
  directive and then checked against the final source.

## Properties proved

`p80.pr`, LPTP `p80 o.k.`, no errors or warnings:

- `insert_sorted:member:1` - the inserted element is a member of the result;
- `insert_sorted:member:2` - every member of the input list is a member of
  the result;
- `edge_nodes:member` - every endpoint of an edge list is a node of the node
  list;
- `edges_to_graph:nodes` - every endpoint of the input edge list is a node of
  the graph-term form built by `edges_to_graph/2`.

## Dependencies

- LPTP library `$(lib)/list/list` (for `member/2` and its lemmas) in the
  proofs; no dependency on another problem.
- `p80_test.pl` is self-contained (`:- [p80].`).

## Conventions

- Prolog ISO subset; no cut.
- Experiment report: `p80-experiment-report.md`.
