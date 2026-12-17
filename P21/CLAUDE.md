# CLAUDE.md

## Project Overview

This is **P21** from the 99 Prolog Problems series. The task is to insert an element at a given position into a list.

## Problem Specification

- **Predicate**: `insert_at/4`
- **Goal**: `insert_at(X, L, K, R)`: `R` is `L` with `X` inserted at position `K` (counting from 1, `K` a Peano natural).
- **Behavior**:
  - `insert_at(alfa, [a,b,c,d], s(s(0)), L)` -> `L = [a,alfa,b,c,d]`

## Design notes

- `insert_at(X, L, K, R) :- remove_at(X, R, K, L).` Insertion is P20's `remove_at` run backwards.
  The proofs add three facts about that reverse mode (`remove_at:list:reverse`, `remove_at:uniqueness:reverse`,
  `remove_at:existence:reverse`). Everything else comes from P20's theorems.

## Language

- **Prolog** (ISO-compatible)

## Dependencies

- **P20**: `remove_at/4` (`needs_gr`/`needs_thm` `$(tmp)/p20`). Theorems used: `remove_at:append`,
  `remove_at:append:converse`, `remove_at:element_at`, `remove_at:types`, `remove_at:termination:2`.
- **P03**: `element_at/3` (`needs_gr` `$(tmp)/p03`), for the corollary `insert_at:element_at`.
- P03 and P20 must be verified first. `p21_test.pl` loads `../P03/p03.pl` and `../P20/p20.pl`.
- LPTP library: `$(lib)/nat/nat`, `$(lib)/list/list`.

## Conventions

- Solutions should define the predicate specified in the problem description.
