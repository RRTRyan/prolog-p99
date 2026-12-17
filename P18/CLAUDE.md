# CLAUDE.md

## Project Overview

This is **P18** from the 99 Prolog Problems series. The task is to extract a slice from a list.

## Problem Specification

- **Predicate**: `slice/4`
- **Goal**: `slice(L, I, K, S)`: `S` holds the elements of `L` from position `I` to position `K`, both included,
  counting from 1. `I` and `K` are Peano naturals.
- **Behavior**:
  - `slice([a,b,c,d,e,f,g,h,i,k], s(s(s(0))), s(s(s(s(s(s(s(0))))))), S)` -> `S = [c,d,e,f,g]`

## Design notes

- `slice(L, s(I), K, S) :- split(L, I, _A, R), plus(I, M, K), split(R, M, S, _B).`
  Skip `I` elements, compute the slice length `M = K - I` with the library `plus/3`, and take `M` elements.
- `K = I - 1` gives the empty slice. `I = 0`, `K < I - 1` and `K > lh(L)` fail.
- `plus/3` is repeated in `p18.pl` for standalone testing. It comes from the LPTP library, so it is not in `p18.gr`.

## Language

- **Prolog** (ISO-compatible)

## Dependencies

- **P17**: `split/4` (`needs_gr`/`needs_thm` `$(tmp)/p17`). Theorems used: `split:append`, `split:lh`,
  `split:append:converse`, `split:existence`, `split:types`, `split:list`, `split:termination:2`, `split:ground`,
  `split:uniqueness`. P17 must be verified first. `p18_test.pl` loads `../P17/p17.pl`.
- LPTP library: `$(lib)/nat/nat` (`plus/3`, `@+`, `leq:*`, `plus:*`), `$(lib)/list/list` (`append:lh`, `lh:types`).

## Conventions

- Solutions should define the predicate specified in the problem description.
