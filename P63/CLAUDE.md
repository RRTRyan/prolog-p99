# CLAUDE.md

## Project Overview

This is **P63** from the 99 Prolog Problems series: construct a complete
binary tree with N nodes.

## Problem Specification

- **Predicate**: `complete_binary_tree/2`
- **Goal**: `complete_binary_tree(N,T)`: `T` is a complete binary tree with
  `N` nodes (Peano `N`). A complete tree has all levels full except the last,
  and the last level is left-adjusted.
- **Behavior**:
  - `complete_binary_tree(0,T)` -> `T = nil`
  - `complete_binary_tree(s(s(0)),T)` -> `T = t(x,t(x,nil,nil),nil)`
  - `complete_binary_tree(s(s(s(0))),T)` ->
    `T = t(x,t(x,nil,nil),t(x,nil,nil))`

## Design notes

- Binary trees are `nil` and `t(Node,Left,Right)`; `btree/1` is the
  specification predicate.
- `nlist/2` builds a list of `N` node values (`x`).
- `build_q/2` fills the holes of the tree in level order: the queue starts
  as `[T]`; each element becomes a node `t(X,L,R)` and its two children are
  appended at the end of the queue. When the element list is exhausted,
  `nils/1` turns the remaining holes into `nil`. This is exactly the
  left-adjusted complete shape and needs no arithmetic.
- `p63.pr` establishes `nlist:types` (the generated list is a proper
  list), `nlist:termination` (it terminates for every Peano `N`),
  `nils:btree` (every hole filled by `nils` is a binary tree),
  `nils:termination` (it terminates on proper lists),
  `build_q:termination` (it terminates on a proper node list and queue),
  `build_q:btree` (after a successful call every hole in the queue is a
  binary tree) and `complete_binary_tree:types` (the constructed tree is
  a binary tree).

## Language

- **Prolog** (ISO-compatible)

## Dependencies

- LPTP library `$(lib)/nat/nat` and `$(lib)/list/list` (append).
- No dependency on other problems.

## Conventions

- Solutions should define the predicate specified in the problem
  description.
