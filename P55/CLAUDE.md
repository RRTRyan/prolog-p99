# CLAUDE.md

## Project Overview

This is **P55** from the 99 Prolog Problems series: construct completely
balanced binary trees for a given number of nodes.

## Problem Specification

- **Predicate**: `cbal_tree/2`; helper `almost_equal/2`; specification
  predicates `tree_size/2` and `cbal/1`.
- **Goal**: `cbal_tree(N, T)` generates all completely balanced binary
  trees `T` with `N` nodes (Peano natural `N`). Node labels are `x`.
  Every node's left and right subtree sizes differ by at most one.
- **Behavior**:
  - `cbal_tree(0, T)` -> `T = nil`
  - `cbal_tree(4, T)` -> 4 trees, e.g.
    `t(x, t(x,nil,nil), t(x,nil,t(x,nil,nil)))`
  - Node counts 0..7 yield 1, 1, 2, 1, 4, 4, 4, 1 trees respectively.

## Design notes

- `cbal_tree/2` enumerates child node counts `NL`, `NR` with
  `plus(NL, NR, N)` (where the current root adds one node, so the current
  root's predecessor is passed as `N`), checks `almost_equal(NL, NR)`
  (`|NL-NR| <= 1`, three clauses), and recurses on both children.
- Node labels are the constant `x`.
- `tree_size(T, N)` independently computes the number of nodes of any
  binary tree.
- `cbal(T)` is the declarative specification: `T` is a binary tree whose
  left/right subtree sizes are almost equal at every node.
- Proofs cover:
  - `almost_equal:shape`, `almost_equal:nat`, `almost_equal:symmetric`,
    `almost_equal:termination`;
  - `tree_size:types`, `tree_size:termination`, `tree_size:existence`,
    `tree_size:uniqueness`;
  - `cbal_tree:types` (output is a nat and a binary tree),
    `cbal_tree:sound` (every generated tree satisfies `cbal/1` and has
    the requested `tree_size/2`);
  - `cbal_tree:complete` (every `cbal/1` tree of size `N` is generated
    by `cbal_tree(N, _)`), proved by induction on `cbal/1` with nested
    universal quantification on the size;
  - `theorem(cbal_tree:specification)`:
    `succeeds cbal_tree(N,T) <=> succeeds cbal(T) & succeeds tree_size(T,N)`.

## Language

- **Prolog** (ISO-compatible). Uses Peano naturals `0`, `s(0)`, ...
  and `plus/3` from the LPTP nat library.

## Dependencies

- LPTP library: `$(lib)/nat/nat` (for `plus/3` and nat lemmas).
- Standalone tests load `../P19/p19.pl` to obtain `plus/3`.
- No dependency on earlier problem proofs in `p55.pr` (only nat library);
  the `p54` proof is not required by the final `p55.pr`.

## Conventions

- Solutions should define the predicate specified in the problem
  description.
