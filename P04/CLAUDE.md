# CLAUDE.md

## Project Overview

This is **P04** from the 99 Prolog Problems series. The task is to find the number of elements of a list.

## Problem Specification

- **Predicate**: `my_length/2`
- **Goal**: `my_length(L, N)` holds when `N` is the number of elements of `L`, as a Peano natural.
- **Behavior**:
  - `my_length([a,b,c], N)` -> `N = s(s(s(0)))`
  - `my_length([], N)` -> `N = 0`
  - `my_length(L, s(s(0)))` -> `L = [_,_]` (also works backwards)

## Language

- **Prolog** (ISO-compatible)

## Dependencies

- LPTP library only: `$(lib)/nat/nat` (`nat/1`, `@+`) and `$(lib)/list/list` (`list/1`, `length/2`, `append/3`, `lh`).
- No dependency on other problems.
- The predicate is named `my_length` because `length/2` is a built-in in SWI-Prolog and cannot be redefined.
  It is clause-for-clause identical to the library `length/2`.

## Conventions

- Solutions should define the predicate specified in the problem description.
