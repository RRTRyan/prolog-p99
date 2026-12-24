# CLAUDE.md

## Project Overview

This is **P87** from the 99 Prolog Problems series: depth-first order
graph traversal, verified with LPTP.

## Problem Specification

- **Predicate**: `dfs(Graph, Start, Seq)`.
- **Goal**: `Seq` is the list of the nodes reachable from `Start` in
  `Graph`, in depth-first order.  The starting point is given by
  `Start`.
- **Graph representation**: graph-term form `graph(Nodes, Edges)`, the
  problem's default representation for undirected graphs, where each
  edge is `e(X, Y)` (an edge joins `X` and `Y` in both directions).
- **Behavior**:
  - `dfs(graph([a,b,c,d],[e(a,b),e(b,c),e(c,d)]), a, S)` ->
    `S = [a,b,c,d]`
  - `dfs(graph([a,b,c,d],[e(a,b),e(b,c),e(c,d)]), c, S)` ->
    `S = [c,b,a,d]`
  - on a disconnected graph only the component of `Start` is returned
  - `dfs(G, z, _)` fails when `z` is not a node of `G`

## Design notes

- `edge/3` is the undirected adjacency test on the edge list.
- `succ_list/4` filters the node list, keeping the neighbours of `X` in
  node-list order; the clauses are mutually exclusive on `edge/3`
  (`\+ edge` / `edge`), so no cut is needed.
- `walk/5` is the iterative DFS: `Stack` is the frontier, `Visited` the
  set of discovered nodes, `Seq` the discovery order.  A popped node is
  skipped when already visited; otherwise it is emitted and its
  successors are pushed in front of the rest of the stack
  (`append(Ys, Xs, Stack)`), which makes the traversal depth first.
- `dfs/3` checks that `Start` is a node and calls `walk/5` with the
  singleton frontier `[Start]` and an empty visited set.
- The traversal takes the node and edge lists directly (`walk(Ns, Es,
  ...)`) instead of the graph term: the graph is unpacked once in
  `dfs/3`, which keeps the induction invariant simple.
- `member/2` and `append/3` are LPTP list library predicates, repeated
  in `p87.pl` for standalone testing and omitted from `p87.gr`.

## Proofs (`p87.pr`)

- `member:cons:2` -- `member(X,L)` implies `member(X,[Y|L])`, needed to
  grow the node sets.
- `succ_list:sound` -- every element of the successor list is an
  element of the node list (structural induction on `succ_list/4`).
- `walk:nodes` -- invariant: if all nodes of the frontier and of the
  visited set are nodes of the graph, then every node of the traversal
  sequence is a node of the graph (structural induction on `walk/5`).
- `dfs:nodes` -- every node of a `dfs` sequence is a node of the graph
  (completion of `dfs/3` and `walk:nodes`).

## Language

- **Prolog** (ISO-compatible; `=`, `\+` and if-then-else are allowed,
  no cut is used)

## Dependencies

- LPTP library only: `$(lib)/list/list` (for `member/2`, `append/3`
  and their theorems).
- No dependency on another problem.

## Conventions

- Solutions should define the predicate specified in the problem
  description.
