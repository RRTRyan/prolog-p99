# CLAUDE.md

## Project Overview

This is **P13** from the 99 Prolog Problems series. The task is run-length encoding of a list (direct solution).

## Problem Specification

- **Predicate**: `encode_direct/2` (helpers: `count/4`, `entry/3`)
- **Goal**: Implement run-length encoding directly, counting the duplicates without building the sublists of P09.
  As in P11, singleton terms `[1,X]` are replaced by `X`.
- **Behavior**:
  - `encode_direct([a,a,a,a,b,c,c,a,a,d,e,e,e,e], X)` -> `X = [[4,a],b,[2,c],[2,a],d,[4,e]]` (counts in Peano form)

## Design notes

- `count(X,Xs,Ys,N)` mirrors P09's `transfer/4`, but returns the length `N` of the run instead of the run itself.
  Different elements are detected with `\+ X = Y`, so termination is proved for ground lists.
- `entry(N,X,T)` gives `X` for `N = s(0)` and `[N,X]` for `N = s(s(_))`, the same split as P11's `modify`.
- Correctness is the equivalence `encode_direct(L,Z) <=> encode_modified(L,Z)` (P11). Types, groundness, uniqueness and
  existence carry over through it. Termination is proved directly, with the length-bound induction of P09.

## Language

- **Prolog** (ISO-compatible)

## Dependencies

- **P11**: `encode_modified/2`, `modify/2` (theorems `encode_modified:types/ground/uniqueness/existence`).
- **P12**: `decode_modified/2`, `pair/1` (theorem `decode_modified:encode_modified`).
- **P10**: `encode/2`, `transform/2`. **P09**: `pack/2`, `transfer/4` (`transfer:head`, `transfer:ground`, `pack:bound`).
  **P04**: `my_length/2` (`my_length:ground`).
- All are declared with `needs_gr`/`needs_thm` and must be verified first (P04, P09, P10, P11, P12).
  `p13_test.pl` loads them all.
- LPTP library: `$(lib)/nat/nat` (`@=<`, `leq:reflexive`), `$(lib)/list/list` (`lh:*`).

## Conventions

- Solutions should define the predicate specified in the problem description.
