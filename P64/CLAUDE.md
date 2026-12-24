# CLAUDE.md

## Project Overview

This is **P64** from the 99 Prolog Problems series: layout a binary tree (1).

## Problem Specification

- **Predicate**: `layout_binary_tree/2` (helper `layout/5`)
- **Goal**: `layout_binary_tree(T,PT)`: `PT` is the "positioned" tree
  obtained from the binary tree `T`. A positioned node is
  `t(W,X,Y,L,R)`: label `W` at column `X`, row `Y`.
- **Rules**: `X` is the position of the node in the **inorder** sequence,
  `Y` is the depth of the node. Both are Peano naturals starting at 1.
- **Behavior**:
  - `layout_binary_tree(t(a,t(b,nil,nil),t(c,nil,nil)),PT)` ->
    `PT = t(a,s(s(0)),s(0),t(b,s(0),s(s(0)),nil,nil),t(c,s(s(s(0))),s(s(0)),nil,nil))`

## Design notes

- Binary trees are `nil` and `t(W,L,R)`; positioned trees use a 5-ary `t/5`.
  `btree/1` and `ptree/1` are the specification predicates.
- `layout/5` threads the next free inorder position as a Peano counter:
  the left subtree is laid out first, the node takes the next position,
  then the right subtree starts at its successor. Depth is `s(Y)` in the
  children.
- Correctness is expressed with four specification predicates:
  - `inorder_positions(PT,L)`: the inorder sequence of `X` values of `PT`;
  - `count(X0,L,XEnd)`: `L` is `[X0, s(X0), ...]` and `XEnd` the next
    position;
  - `depths(T,Y,D)`: the inorder sequence of depths of `T`, root at `Y`;
  - `depths_pt(PT,D)`: the inorder sequence of `Y` values of `PT`.
  `append/3` is the LPTP list library predicate (kept in `.pl` for
  standalone testing, omitted from `.gr`).
- `p64.pr` proves:
  - `layout:types` - the positioned result is a well-formed positioned tree;
  - `layout:termination` - the layout terminates on every binary tree;
  - `count:append` - `count` composes over `append`;
  - `layout:depths` - `all d: depths_pt(PT,d) => depths(T,Y,d)`: `Y` is the
    depth;
  - `layout:positions` - `all q: inorder_positions(PT,q) => count(X0,q,X2)`:
    `X` is exactly the inorder rank;
  - `layout_binary_tree:depths` / `layout_binary_tree:positions` - the
    same at the wrapper, with counters starting at `s(0)`.

## Language

- **Prolog** (ISO-compatible)

## Dependencies

- LPTP library `$(lib)/nat/nat` and `$(lib)/list/list` (`append`).
- No dependency on other problems.

## Conventions

- Solutions should define the predicate specified in the problem
  description.
