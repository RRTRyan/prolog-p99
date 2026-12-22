# CLAUDE.md

## Project Overview

This is **P56** from the 99 Prolog Problems series: check whether a binary
tree is symmetric.

## Problem Specification

- **Predicates**: `mirror/2` (helper), `symmetric/1`; specification
  predicates `btree/1` and `same_shape/2`.
- **Goal**: `mirror(T1,T2)` holds when `T2` has the mirror structure of `T1`
  (children swapped recursively; node labels are ignored). `symmetric(T)`
  holds when `T` is `nil` or `t(Node,L,R)` and `mirror(L,R)`.
- **Behavior**:
  - `mirror(t(a,t(b,nil,nil),nil), t(z,nil,t(c,nil,nil)))` -> true
  - `symmetric(t(a,t(b,nil,nil),t(c,nil,nil)))` -> true (labels ignored)
  - `symmetric(t(a,t(b,nil,nil),nil))` -> false

## Design notes

- `mirror/2` ignores node labels: its two node variables are independent.
  Consequently `mirror/2` is not unique as a term relation (any labels may
  appear in the output), so uniqueness is proved as structural uniqueness:
  any two mirror outputs have the same shape (`same_shape/2`).
- `same_shape/2` recursively compares shapes while ignoring node labels.
- `symmetric/1` calls `mirror/2` on the two children:
  `symmetric(t(N,L,R)) :- mirror(L,R)`.
- Proofs cover:
  - `mirror:shape`, `mirror:types`, `mirror:termination` (all tree pairs),
    `mirror:existence`, `mirror:shape_unique`, `mirror:involution`;
  - `symmetric:root` (`symmetric(t(N,L,R)) <=> mirror(L,R)`),
    `symmetric:tree`, `symmetric:termination`,
    `symmetric:equivalence` (`symmetric(T) <=> mirror(T,T)`),
    `symmetric:verdict`.
- Tree terms are `nil` and `t(Node,Left,Right)`.

## Language

- **Prolog** (ISO-compatible)

## Dependencies

- LPTP library only: `$(lib)/nat/nat`, `$(lib)/list/list` for the standard
  LPTP environment. No dependency on other problems.

## Conventions

- Solutions should define the predicates specified in the problem
  description.
