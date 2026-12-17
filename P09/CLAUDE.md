# CLAUDE.md

## Project Overview

This is **P09** from the 99 Prolog Problems series. The task is to pack consecutive duplicates of list elements into sublists.

## Problem Specification

- **Predicate**: `pack/2` (helper: `transfer/4`; specification helpers: `concat/2`, `run/1`; library: `append/3`)
- **Goal**: Place each run of repeated elements in its own sublist.
- **Behavior**:
  - `pack([a,a,a,a,b,c,c,a,a,d,e,e,e,e], X)` -> `X = [[a,a,a,a],[b],[c,c],[a,a],[d],[e,e,e,e]]`
  - `pack([], X)` -> `X = []`

## Design notes

- `transfer(X, Xs, Ys, Z)` splits off the leading run: `Z` is `X` followed by the leading copies of `X` in `Xs`, and `Ys` is the rest.
  Different elements are detected with `\+ X = Y`, so termination is proved for ground lists.
- `pack` recurses on `Ys`, a *suffix* of the tail, so termination and existence use strengthened induction on a
  bound `N` with `lh(L) @=< N` (lptp-reference §10).
- `concat/2` and `run/1` are specification predicates used to state correctness.

## Language

- **Prolog** (ISO-compatible)

## Dependencies

- LPTP library only: `$(lib)/nat/nat` (`@=<`, `leq:*`) and `$(lib)/list/list` (`list/1`, `member/2`, `append/3`, `lh`).
- `append/3` is included in `p09.pl` for standalone testing and is not in `p09.gr`.
- No dependency on other problems. P10 depends on this problem.

## Conventions

- Solutions should define the predicate specified in the problem description.
