# CLAUDE.md

## Project Overview

This is **P66** from the 99 Prolog Problems series: layout a binary tree (3).

## Problem Specification

- **Predicate**: `layout_binary_tree/2` (helper `layout/5`)
- **Goal**: `layout_binary_tree(T,PT)`: a compact layout of the binary tree
  `T`. Nodes are numbered in inorder and placed on odd columns
  (`X = 2*rank - 1`), at a row equal to their depth.
- **Behavior**:
  - `layout_binary_tree(t(a,t(b,nil,nil),t(c,nil,nil)),PT)` ->
    `PT = t(a,s(s(s(0))),s(0),t(b,s(0),s(s(0)),nil,nil),t(c,s(s(s(s(s(0))))),s(s(0)),nil,nil))`

## Design notes

- Binary trees are `nil` and `t(W,L,R)`; positioned trees use `t/5`.
- The layout keeps one empty column between neighbouring nodes: the node
  takes the next inorder rank `C1` and its right subtree starts at
  `s(C1)`; the column is `2*C1 - 1` (`plus/3` then `pred/2`).
- Specification predicates: `tree_size/2` (node count), `inorder_x/2`
  (emitted columns in inorder), `columns/3` (the arithmetic sequence
  `2*C-1, 2*(C+1)-1, ...` for `N` nodes starting at rank `C`).
- `append/3` is the LPTP list library predicate: it is defined in
  `p66.pl` for standalone tests but omitted from `p66.gr`
  (`needs_gr`/`needs_thm` of `$(lib)/list/list`). This is the documented
  self-contained-`.pl` exception to the `.pl`/`.gr` correspondence.
- The depth variable is named `dep` and the column `col` in `p66.gr` to
  avoid capture against library lemma variables.

## Proofs (`p66.pr`)

Verified (`p66 o.k.`, no errors or warnings):

- `layout:types` — the positioned result is a well-formed positioned tree.
- `pred:types` — `pred/2` preserves `nat`.
- `pred:termination` — `pred/2` terminates.
- `layout:nat:counter` — a nat counter stays a nat.
- `tree_size:types`, `tree_size:existence`, `tree_size:uniqueness` — the
  node count is a nat, exists for every binary tree, and is unique.
- `layout:rank` — `layout(T,C0,Y,PT,C2) & tree_size(T,N) & nat(C0) =>
  C2 = C0 @+ N`: the returned counter is the successor of the subtree's
  last inorder rank.

Open:

- `layout:termination` — blocked by LPTP's depth-6 search limit and by
  `all`-introduced variables never being instantiated with existing ones.
  Retried with explicit `terminates plus` steps in context, a strengthened
  two-formula IH carrying `terminates plus(End,End,C) & nat(s(End))`, case
  analysis on the left call, and packaged helper lemmas; none closes the
  completion formula.
- `layout:columns` — the exact inorder column sequence
  `inorder_x(PT,Xs) & columns(C0,N,Xs)` (X = 2*rank-1 for every node).

## Language

- **Prolog** (ISO-compatible)

## Dependencies

- LPTP library `$(lib)/nat/nat` (Peano arithmetic, `plus/3`, `@+`).
- LPTP library `$(lib)/list/list` (`append/3`, `**`).
- No dependency on other problems.

## Conventions

- Solutions should define the predicate specified in the problem
  description.
