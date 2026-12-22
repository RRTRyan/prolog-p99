# CLAUDE.md

## Project Overview

This is **P60** from the 99 Prolog Problems series: construct
height-balanced binary trees with a given number of nodes, and the two
related counting predicates for minimum nodes and maximum height.

## Problem Specification

- **Predicates**:
  - `hbal_tree_nodes/2` - all height-balanced binary trees with a given
    number of nodes;
  - `min_nodes/2` - minimum number of nodes of a height-balanced tree of
    a given height;
  - `max_height/2` - maximum height of a height-balanced tree with a
    given number of nodes.
- **Helpers**: `height_upto/2`.
- **Goal**: `hbal_tree_nodes(N, T)` enumerates every height-balanced
  binary tree `T` with `N` nodes. Node labels are `x`; counts and
  heights are Peano naturals.
- **Recurrences**:
  - `min_nodes(0) = 0`, `min_nodes(1) = 1`,
    `min_nodes(h+2) = 1 + min_nodes(h+1) + min_nodes(h)`.
  - `max_height(N)` is the largest `H` with `min_nodes(H) <= N`.
- **Examples**:
  - counts for `N = 0..10`: `1,1,2,1,4,6,4,17,32,44,60`
  - `N = 15` has 1553 height-balanced trees
  - `max_height(15) = 5`

## Design notes

- `hbal_tree_nodes/2` is a direct generator, not generate-and-test:
  - `hbal_tree_nodes(0, nil)`;
  - for `s(N)`, split `N = NL + NR` with `plus(NL, NR, N)`, recursively
    generate the two subtrees, and require their heights to be
    `almost_equal/2`.
  This enumerates each tree exactly once and keeps the enumeration
  finite for a given `N`.
- `min_nodes/2` follows the recurrence: the minimal tree of height
  `h+2` has a root and two subtrees of heights `h+1` and `h`.
- `height_upto/2` enumerates the Peano naturals `0..N`; it is the finite
  bound used by `max_height/2`.
- `max_height(N, H)` searches `H = 0..N` and keeps the one with
  `min_nodes(H) <= N < min_nodes(H+1)` (the comparisons use the ISO
  standard term order `@=<`, which coincides with the natural order on
  Peano numerals).
- `hbal_tree_nodes/2` uses `hbal_tree/2`, `tree_height/2` and
  `almost_equal/2` from P59/P55, and `plus/3` from P19 (tests) / the
  LPTP nat library (proofs).

## Properties proved

All proofs are in `p60.pr`; LPTP reports `p60 o.k.` with no errors or
warnings.

- `plus:leq:sum`: `plus(A,B,C)` implies `A @=< C`.
- `hbal_tree_nodes:sound`: every generated tree is a binary tree, is
  height-balanced, and has the requested number of nodes.
- `hbal_tree_nodes:complete`: every height-balanced binary tree with
  `N` nodes is generated (induction over `tree_size/2`).
- `theorem(hbal_tree_nodes:specification)`: for natural `N`,
  `hbal_tree_nodes(N,T) <=> btree(T) & hbal(T) & tree_size(T,N)`.

The predicates `min_nodes/2` and `max_height/2` are implemented and
tested (values, uniqueness of the first `max_height` solution), but
their LPTP proofs are not completed in this version: the remaining
obligations are `min_nodes:types` (needs a Peano equality-substitution
step LPTP would not accept), and the monotonicity/lower-bound lemmas
that would make `max_height/2` fully specified.

## Language

- **Prolog** (ISO-compatible). Peano naturals `0`, `s(0)`, ...; no cut,
  no extra built-ins beyond `=`, `\+`, if-then-else, and the ISO term
  order comparison `@=<`.
- Uses `plus/3`, `tree_size/2`, `tree_height/2`, `hbal_tree/2`,
  `almost_equal/2`, `btree/1`, `hbal/1`.

## Dependencies

- LPTP library: `$(lib)/nat/nat`.
- Proof dependencies:
  - P54 (`$(tmp)/p54`) for `btree/1`;
  - P55 (`$(tmp)/p55`) for `tree_size/2` and `almost_equal/2`;
  - P59 (`$(tmp)/p59`) for `hbal_tree/2`, `tree_height/2`, `hbal/1`
    and their lemmas.
- Standalone tests load `../P19/p19.pl`, `../P54/p54.pl`,
  `../P55/p55.pl`, and `../P59/p59.pl` before `[p60]`.

## Conventions

- Solutions should define the predicate specified in the problem
  description.
