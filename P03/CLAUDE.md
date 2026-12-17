# CLAUDE.md

## Project Overview

This is **P03** from the 99 Prolog Problems series. The task is to find the K'th element of a list.

## Problem Specification

- **Predicate**: `element_at/3`
- **Goal**: `element_at(X, L, K)` unifies `X` with the K'th element of `L`. The first element is number 1.
- **Index**: `K` is a Peano natural (`s(0)` = 1, `s(s(0))` = 2, ...).
- **Behavior**:
  - `element_at(X, [a,b,c,d,e], s(s(s(0))))` -> `X = c`
  - `element_at(X, [a,b,c], 0)` -> `no` (indices start at 1)
  - `element_at(X, [a,b,c], s(s(s(s(0)))))` -> `no` (index past the end)
  - `element_at(X, [a,b,c], K)` enumerates `X = a, K = s(0)`; `X = b, K = s(s(0))`; ...

## Language

- **Prolog** (ISO-compatible)

## Dependencies

- LPTP library: `$(lib)/nat/nat` (`nat/1`, `@<`, `@=<`) and `$(lib)/list/list` (`list/1`, `member/2`, `append/3`, `length/2`, `lh`).
- **P01**: `p03.pr` declares `:- needs_gr($(tmp)/p01).` for the theorem `element_at:my_last`.
  `p01.gr` must be in `LPTP/tmp` before verifying P03. Only the definition of `my_last/2` is used, so no `needs_thm` is needed.
- `p03_test.pl` loads `../P01/p01.pl` for the same link.

## Conventions

- Solutions should define the predicate specified in the problem description.
