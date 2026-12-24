# CLAUDE.md

## Project Overview

**P61** of the 99 Prolog Problems: count the leaves of a binary tree.

## Problem Specification

- `leaves(T, N)`: `N` is the number of leaves of the binary tree `T`
  (`nil` empty, `t(Node,L,R)` non-empty). Counts are Peano naturals.

## Design notes

- Four clauses: empty tree, leaf, left child non-empty, right child
  non-empty with left empty. `plus/3` is used in the branching case.
- Nodes are ignored; only the tree shape matters.

## Properties proved

`p61.pr`, LPTP `p61 o.k.`, no errors or warnings:

- `leaves:types`: `leaves(T,N) => nat(N)` (structural induction over the
  four clauses, `plus:types:2`).
- `leaves:ground`: `leaves(T,N) & gr(T) => gr(N)` (`nat:ground`).
- `leaves:termination`: `btree(T) => terminates leaves(T,N)`
  (`plus:termination:1`).
- `leaves:existence`: `btree(T) => ex N: leaves(T,N)` (`existence(@+,2)`).
- `leaves:uniqueness`: `leaves(T,N1) & leaves(T,N2) => N1 = N2`
  (`plus:uniqueness`).

## Dependencies

- P19 for `plus/3` in tests; P54 for `btree/1` in the proof context.
- LPTP library `nat`.

## Conventions

- Prolog ISO subset; no cut.
