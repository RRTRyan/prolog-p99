# CLAUDE.md

## Project Overview

This is **P86** from the 99 Prolog Problems series: node degree and graph
colouring.  It is one of the graph problems (P80-P88), solved with the
graph-term form representation.

## Problem Specification

- **Predicates**:
  - `degree(G, X, D)` -- `D` is the degree of node `X` of graph `G`;
  - `nodes_by_degree(G, S)` -- `S` is the node list of `G` sorted by
    decreasing degree;
  - `colouring(G, C)` -- Welch-Powell colouring of `G`: `C` is a list of
    colour classes, each class is one colour, and adjacent nodes get
    different colours.
- **Graph representation**: graph-term form
  `graph(Nodes, Edges)` for undirected graphs, an edge `e(X, Y)` joins
  `X` and `Y`.  The node and edge lists are sets and the graphs are
  simple (no self loops, an edge appears once).
- **Behaviour**:
  - `degree(graph([b,c,d,f,g,h,k],[e(b,c),e(b,f),e(c,f),e(f,k),e(g,h)]), f, D)`
    -> `D = s(s(s(0)))`
  - `nodes_by_degree(G, S)` -> `S = [f,b,c,g,h,k,d]` for the graph above
  - `colouring(G, C)` -> `C = [[d,g,f],[k,h,b],[c]]` for the graph above

## Design notes

- `node/2` tests node membership, `adjacent/3` is undirected adjacency
  (an edge matches in either orientation).
- `endpoint/2` relates an edge to its endpoints; `incident/3` collects
  the edges incident to a node (no explicit `=` in any clause body, which
  keeps the ground representation equality-free).
- `count/3` counts a list into a Peano nat with an accumulator, so
  `degree/3` is `node` + `incident` + `count` (no arithmetic built-ins).
- `degree_list/3` pairs every node with its degree, `sort_desc/2` is an
  insertion sort on those pairs using the standard order `@=<` / `@<`
  (Peano nats compare correctly under standard order), `strip/2` drops
  the degrees back.  `nodes_by_degree/2` composes the three.
- `colouring/2` is Welch-Powell: take the nodes by decreasing degree,
  then place each node into the first class without a neighbour
  (`place/4`), opening a new class when every class has one.
  `independent/2` (no two nodes of a class are adjacent) and `proper/2`
  (every class independent) are the specification predicates.
- No cut is used.  `member/2` is the LPTP list library predicate,
  repeated in `p86.pl` only for standalone testing (it is not in
  `p86.gr`).

## Proofs (`p86.pr`)

- `incident:types` -- the incident list is a list.
- `incident:sub` -- the incident list is a sublist of the edge list
  (induction on `incident/3`, with the library's `sub/2`).
- `count:types` -- counting yields a nat.
- `count:termination` -- counting terminates on proper lists.
- `incident:ground`, `count:ground`, `degree:ground` -- ground inputs
  give ground outputs.
- `degree_list:list`, `insert_pair:list`, `sort_desc:list`, `strip:list`,
  `nodes_by_degree:list` -- the sorting pipeline returns proper lists.
- `degree:types` -- the degree of a node is a nat.
- `place:proper` -- placing a node into a class list preserves
  properness (the invariant behind the greedy colouring).
- `colour_nodes:proper` -- colouring a node list preserves properness.
- `colouring:proper` -- the Welch-Powell colouring is proper, i.e.
  adjacent nodes never share a colour (theorem).

## Language

- **Prolog** (ISO-compatible; `=`, `\+`, if-then-else allowed, no cut)

## Dependencies

- LPTP library only: `$(lib)/list/list` (`member/2`, `sub/2` and its
  lemmas), `$(lib)/nat/nat` (`nat/1`, `@=<`).
- No dependency on other problems.

## Conventions

- Solutions should define the predicates specified in the problem
  description.
