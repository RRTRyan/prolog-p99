# CLAUDE.md

## Project Overview

This is **P16** from the 99 Prolog Problems series. The task is to drop every N'th element from a list.

## Problem Specification

- **Predicate**: `drop/3` (helper: `drop_aux/4`)
- **Goal**: Remove the elements at positions N, 2N, 3N, ... (counting from 1). `N >= 1` is a Peano natural.
- **Behavior**:
  - `drop([a,b,c,d,e,f,g,h,i,k], s(s(s(0))), X)` -> `X = [a,b,d,e,g,h,k]`

## Design notes

- `drop_aux(L,N,R,K)` counts `K` down from `N`. The element seen when `K = s(0)` is dropped, and `K` is reset to `N`.
  The two recursive clauses have disjoint counter patterns (`s(0)` and `s(s(K))`), so no negation is needed.
- `drop(L,0,R)` fails for a non-empty `L` (no clause for a zero counter).
- Correctness is stated by two characterisation theorems. `drop:block`: a first block `A ** [X]` with `lh(A) = M`
  keeps `A`, drops `X` and continues with `N = s(M)`. `drop:short`: a list shorter than `N` is unchanged.
  Together with `drop:uniqueness` they determine the result.

## Language

- **Prolog** (ISO-compatible)

## Dependencies

- LPTP library only: `$(lib)/nat/nat` (`@=<`), `$(lib)/list/list` (`append/3`, `lh:*`, `member/2`).
- No dependency on other problems.

## Conventions

- Solutions should define the predicate specified in the problem description.
