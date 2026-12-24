# CLAUDE.md

## Project Overview

This is **P62** from the 99 Prolog Problems series: collect the internal
nodes of a binary tree in a list.

## Problem Specification

- **Predicate**: `internals/2`
- **Goal**: `internals(T,S)`: `S` is the list of the labels of the internal
  nodes of the binary tree `T`, in preorder (a node before its subtrees).
- **Internal node**: a node with at least one non-empty successor.
- **Behavior**:
  - `internals(nil,S)` -> `S = []`
  - `internals(t(a,nil,nil),S)` -> `S = []` (a leaf is not internal)
  - `internals(t(a,t(b,nil,nil),nil),S)` -> `S = [a]`
  - `internals(t(a,t(b,nil,nil),t(c,nil,nil)),S)` -> `S = [a]`

## Design notes

- Binary trees are `nil` and `t(Node,Left,Right)`; `btree/1` is the
  specification predicate for well-formed trees.
- `internals/2` has four clauses, mirroring the shape of the tree:
  empty tree, leaf, non-empty left child, and empty left with non-empty
  right child. The list is built with the LPTP library `append/3`
  (included in `p62.pl` for standalone use, but not repeated in `p62.gr`).
- `p62.pr` establishes:
  - `internals:types`: the result is a proper list;
  - `btree:shape`: a tree is `nil` or a `t/3` node with tree children;
  - `internals:nil` and `internals:leaf`: no internal nodes are produced
    for the empty tree and for a leaf;
  - `internals:uniqueness`: the internal-node list is unique;
  - `internals:exists:leaf`, `internals:exists:right`,
    `internals:exists:left` and `internals:existence`: every well-formed
    tree has an internal-node list;
  - `internals:termination`: `internals/2` terminates on every well-formed
    tree.

## Language

- **Prolog** (ISO-compatible)

## Dependencies

- LPTP library `$(lib)/list/list` (append).
- No dependency on other problems (`btree/1` is local).

## Conventions

- Solutions should define the predicate specified in the problem
  description.
