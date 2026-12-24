# CLAUDE.md

## Project Overview

This is **P82** from the 99 Prolog Problems series: cycle from a given node.

## Problem Specification

- **Predicate**: `cycle/3` (plus the helper `path/5` and the specification
  predicates `walk/4`, `last/2`, `closed/1`).
- **Goal**: `cycle(G, A, P)` holds when `P` is a closed path (cycle) starting
  at node `A` of graph `G`.  All cycles are enumerated on backtracking.
- **Graph representation** (graph-term form):
  - `graph(Nodes, Edges)` for undirected graphs, edges `e(X, Y)`;
  - `digraph(Nodes, Arcs)` for directed graphs, arcs `a(X, Y)`.
- **Behavior**:
  - `cycle(graph([a,b,c,d],[e(a,b),e(b,c),e(c,a),e(c,d)]), a, P)` gives
    `[a,b,c,a]`, `[a,b,a]`, `[a,c,a]`, `[a,c,b,a]` (on backtracking).
  - `cycle(digraph([a,b,c],[a(a,b),a(b,c),a(c,a)]), a, P)` gives `[a,b,c,a]`.
  - `cycle(G, A, P)` fails when `A` is not a node of `G` or has no cycle.

## Design notes

- `path(G, X, Y, Rest, P)`: `P` is a simple path from `X` to `Y` (starting at
  `X`, ending at `Y`) whose nodes are drawn from `Rest`.  Each entered node is
  deleted from `Rest`, so no node repeats.
- `cycle/3` deletes the first neighbour `B`, keeps the target `A` out of
  `Rest`, and searches `path(G, B, A, Rest, Q)`; then `P = [A|Q]`.  The
  recursive clause of `path/5` cannot fire at the target (deleting the target
  fails), so the target can only be reached once, as the last node.
- No cut, no negation: only pure ISO Prolog (`=`, `\+`,
  if-then-else are allowed but not needed here).  `member/2` and `delete/3`
  are the LPTP list library predicates.
- `p82.gr` contains exactly the non-library predicates of `p82.pl`:
  `nodes/2`, `adjacent/3`, `path/5`, `cycle/3`, `walk/4`, `last/2`,
  `closed/1`.
- The LPTP proofs establish (`p82.pr`):
  - `path:list`, `path:walk`, `path:last`, `path:member`;
  - `cycle:list`, `cycle:closed`, `cycle:walk`, `cycle:member`;
  - `walk:list`.
- Termination is not proved: `path/5` recurses on `Rest` via `delete/3`,
  which needs a length-bound induction and a graph well-formedness invariant.

## Language

- **Prolog** (ISO-compatible)

## Dependencies

- LPTP library only: `$(lib)/list/list` (for `member/2`, `delete/3`,
  `list/1` and their theorems).
- No dependency on other problems.

## Conventions

- Solutions should define the predicate specified in the problem description.
