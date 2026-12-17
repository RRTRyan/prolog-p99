# CLAUDE.md

## Project Overview

This is **P20** from the 99 Prolog Problems series. The task is to remove the K'th element from a list.

## Problem Specification

- **Predicate**: `remove_at/4`
- **Goal**: `remove_at(X, L, K, R)`: `X` is the element at position `K` of `L` (counting from 1, `K` a Peano natural)
  and `R` is `L` without it.
- **Behavior**:
  - `remove_at(X, [a,b,c,d], s(s(0)), R)` -> `X = b`, `R = [a,c,d]`

## Design notes

- Correctness: `remove_at:append` (`L = A ** [X|B]`, `R = A ** B`, `K = s(lh(A))`) and its converse.
- Run backwards, `remove_at(X, L, K, R)` with `R` given builds `L`. P21 uses this mode for `insert_at`.
- It terminates when `L` is a list or `K` is a natural.

## Language

- **Prolog** (ISO-compatible)

## Dependencies

- **P03**: `element_at/3` (`needs_gr` `$(tmp)/p03`) for the link `remove_at:element_at`. P03 must be verified first.
  `p20_test.pl` loads `../P03/p03.pl`.
- LPTP library: `$(lib)/nat/nat`, `$(lib)/list/list`.
- P21 depends on this problem.

## Conventions

- Solutions should define the predicate specified in the problem description.
