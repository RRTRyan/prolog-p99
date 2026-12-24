# CLAUDE.md

## Project Overview

This is **P89** from the 99 Prolog Problems series: decide whether an
undirected graph is bipartite, and produce the two parts (the
2-colouring) as a witness when it is.

## Problem Specification

- **Predicates**:
  - `bipartite(Graph)` -- the graph is bipartite;
  - `bipartite(Graph, A, B)` -- `A` and `B` are the two parts of a
    bipartition of the nodes (each node in exactly one part, every edge
    between the parts); produced on success.
- **Graph representation**: graph-term form `graph(Nodes, Edges)`, the
  problem's default representation for undirected graphs, where each edge
  is `e(X, Y)` (an edge joins `X` and `Y` in both directions).
- **Behavior**:
  - `bipartite(graph([a,b,c],[e(a,b),e(b,c)]))` succeeds;
  - `bipartite(graph([a,b,c],[e(a,b),e(b,c),e(c,a)]))` fails (triangle);
  - `bipartite(graph([a],[e(a,a)]))` fails (self loop);
  - `bipartite(graph([a,b,c,d],[e(a,b),e(c,d)]), A, B)` has four answers
    (each connected component can be flipped).

## Design notes

- `parts/3` enumerates every partition of the node list: each node is
  placed in the left or the right part.  It is a plain relational
  generator, so the search is complete: every partition is tried exactly
  once, and failure means that no partition works.
- `crossing/3` checks every edge with `cross/4`: an edge crosses the
  partition when one endpoint is in `A` and the other in `B`.
- `bipartite/3` is `parts` + `crossing`; `bipartite/1` is the decision
  predicate `bipartite(G) :- bipartite(G, _A, _B)`.
- The search is exponential in the number of nodes (`2^n` partitions).
  This is the price of a pure generate-and-test relation; it keeps the
  verified program small and the soundness proofs structural.
- `member/2` is the LPTP list library predicate, repeated in `p89.pl`
  only for standalone testing (it is not in `p89.gr`).
- `p89.gr` was cross-checked against the output of LPTP's `compile_gr/1`
  on `p89.pl` (same clauses and variable lists; the library `member/2`
  is the only omitted predicate).

## Proofs (`p89.pr`)

- `cross:sound` -- a crossing edge has its endpoints in opposite parts.
- `crossing:crosses` -- every edge checked by `crossing/3` crosses.
- `bipartite:parts` -- `bipartite/3` decomposes into `parts/3` and
  `crossing/3`.
- `bipartite:crosses` -- every edge of a bipartite graph crosses the
  produced parts (the main soundness result: no monochromatic edge).
- `parts:cover` -- every node is in one of the two parts.
- `parts:member:left` / `parts:member:right` -- each part is a sublist of
  the node list.
- `bipartite:cover` -- every node of a bipartite graph is in a part.

All eight lemmas are verified: `p89 o.k.` with no errors or warnings.

## Language

- **Prolog** (ISO-compatible; `=`, `\+`, if-then-else allowed, no cut)

## Dependencies

- LPTP library only: `$(lib)/list/list` (for `member/2` and its lemmas).
- No dependency on other problems.

## Conventions

- Solutions should define the predicate specified in the problem
  description.
