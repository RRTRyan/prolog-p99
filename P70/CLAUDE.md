# CLAUDE.md

## Project Overview

This is **P70** from the 99 Prolog Problems series (multiway trees):
tree construction from a depth-first node string. The directory also
covers the companion exercises **P70B** (`istree/1`) and **P70C**
(`nnodes/2`).

## Problem Specification

- **Predicate**: `tree/2`
- **Goal**: `tree(S, T)` relates a multiway tree `T = t(X, F)` with its
  depth-first node sequence `S`. Nodes carry single-character atoms.
  A `^` is inserted whenever the traversal backtracks to the previous
  level (the root's own backtrack is included).
- **Encoding**: `enc(t(X, F)) = [X | enc_forest(F)]`,
  `enc_forest([]) = [^]`,
  `enc_forest([T|Ts]) = enc(T) ++ enc_forest(Ts)`.
- **Behavior** (the example tree of the problem):
  - `tree([a,f,g,^,^,c,^,b,d,^,e,^,^,^], T)` ->
    `T = t(a,[t(f,[t(g,[])]),t(c,[]),t(b,[t(d,[]),t(e,[])])])`
  - `tree(S, t(a,[t(b,[]),t(c,[])]))` -> `S = [a,b,^,c,^,^]`
- **Companions**:
  - `istree(T)`: `T` is a multiway tree (`t/2` node with a forest of
    multiway trees).
  - `nnodes(T, N)`: `N` is the number of nodes of `T` as a Peano natural.

## Design notes

- `tree/2` is a difference-list parser: `forest_dl(F, S, R)` means
  `S = enc_forest(F) ++ R`. The forest argument comes first so that
  LPTP can induct on it directly (it is the decreasing argument).
- `forest_dl` has two clauses: an empty forest consumes one `^`, and a
  node `t(X,F1)` followed by `F2` consumes `X`, then `F1`, then `F2`.
  Clause order makes parsing prefer the backtrack `^`; the node label
  `^` is reserved and never used as a node character.
- `istree/1` and `forest/1` are mutually recursive; `nnodes/2` and
  `nforest/2` likewise (`add/3` is Peano addition).
- Proofs cover:
  - `istree:shape`, `forest:list`;
  - `add:types`, `add:termination`;
  - `forest_dl:forest`, `tree:types`, `tree:forest`;
  - `nnodes:types` (mutual theorem) with corollaries `nnodes:nat`,
    `nforest:nat`;
  - `forest_dl:termination` (mutual theorem: on a well-formed forest
    `forest_dl/3` terminates for every input and remainder) and
    `tree:termination` (corollary for `tree/2`);
  - `istree:forest:termination` (mutual theorem, ground terms).
- The parser termination proof needs the remainder universally
  quantified in the IH and consistent variable names in quantifiers and
  their instantiations; see the experiment report.

## Language

- **Prolog** (ISO-compatible): no cut, no extra built-ins. Peano
  naturals are used for counting; `@`-free arithmetic is defined by
  `add/3`.

## Dependencies

- LPTP library: `$(lib)/nat/nat`, `$(lib)/list/list` (for `nat/1`,
  `list/1` and their theorems).
- No dependency on other problems.

## Conventions

- Solutions should define the predicates specified in the problem
  description.
