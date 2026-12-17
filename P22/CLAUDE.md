# CLAUDE.md

## Project Overview

This is **P22** from the 99 Prolog Problems series. The task is to create a list of all integers within a given range.

## Problem Specification

- **Predicate**: `range/3` (helper: `seq/3`)
- **Goal**: `range(I, K, L)`: `L` is the list of all naturals from `I` to `K` in increasing order (Peano naturals).
- **Behavior**:
  - `range(4, 9, L)` -> `L = [4,5,6,7,8,9]` (as Peano numerals)

## Design notes

- `range(I,K,L) :- plus(I,N,K), seq(I,N,L).` The library `plus/3` computes the difference `N = K - I`, and fails when
  `K < I`. Then `seq(I,N,L)` counts down `N`.
  Counting on `N` makes termination a plain induction on `N`. Recursing directly on `I @< K` would need a bound.
- Main correctness: `range:member` (`member(X,L) <=> I @=< X & X @=< K`) and `range:lh` (`I + lh(L) = s(K)`).
- `plus/3` is repeated in `p22.pl` for standalone testing. It is not in `p22.gr`.

## Language

- **Prolog** (ISO-compatible)

## Dependencies

- LPTP library only: `$(lib)/nat/nat` (`plus/3`, `@=<`, `@<`), `$(lib)/list/list` (`list/1`, `member/2`, `lh`).
- No dependency on other problems.

## Conventions

- Solutions should define the predicate specified in the problem description.
