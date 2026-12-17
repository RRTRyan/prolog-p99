# CLAUDE.md

## Project Overview

This is **P05** from the 99 Prolog Problems series. The task is to reverse a list.

## Problem Specification

- **Predicate**: `my_reverse/2` (helper: `rev_acc/3`)
- **Goal**: `my_reverse(L1, L2)` holds when `L2` is `L1` in reverse order.
- **Behavior**:
  - `my_reverse([a,b,c], L)` -> `L = [c,b,a]`
  - `my_reverse([], L)` -> `L = []`

## Language

- **Prolog** (ISO-compatible)

## Dependencies

- LPTP library: `$(lib)/nat/nat`, `$(lib)/list/list`, `$(lib)/list/permutation`, `$(lib)/list/reverse`
  (`reverse/2`, `a_reverse/3`, `n_reverse/2`, the function `rev`, `permutation/2`).
- **P04**: `p05.pr` declares `:- needs_gr($(tmp)/p04).` and `:- needs_thm($(tmp)/p04).` for the theorem
  `my_reverse:my_length`, which uses `my_length:lh` and `my_length:lh:equal`.
  P04 must be verified first so that `p04.gr` and `p04.thm` are in `LPTP/tmp`.
- `p05_test.pl` loads `../P04/p04.pl` for the same link.

## Conventions

- Solutions should define the predicate specified in the problem description.
