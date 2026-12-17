# CLAUDE.md

## Project Overview

This is **P17** from the 99 Prolog Problems series. The task is to split a list into two parts, where the length of the
first part is given.

## Problem Specification

- **Predicate**: `split/4`
- **Goal**: `split(L, N, L1, L2)`: `L1` is the first `N` elements of `L` and `L2` is the rest. No predefined predicates.
  `N` is a Peano natural.
- **Behavior**:
  - `split([a,b,c,d,e,f,g,h,i,k], s(s(s(0))), L1, L2)` -> `L1 = [a,b,c]`, `L2 = [d,e,f,g,h,i,k]`

## Design notes

- Correctness: `split:append` (`L1 ** L2 = L`) and `split:lh` (`lh(L1) = N`), and the converse
  `split:append:converse` (`append(L1,L2,L) ⇒ split(L,lh(L1),L1,L2)`).
- It terminates when either `N` is a natural or `L` is a list. Existence needs `N =< lh(L)`.

## Language

- **Prolog** (ISO-compatible)

## Dependencies

- LPTP library only: `$(lib)/nat/nat` (`@=<`), `$(lib)/list/list` (`append/3`, `lh:*`).
- No dependency on other problems. P18 and P19 use this problem.

## Conventions

- Solutions should define the predicate specified in the problem description.
