# CLAUDE.md

## Project Overview

This is **P26** from the 99 Prolog Problems series. The task is to generate the combinations of K distinct objects chosen
from the N elements of a list.

## Problem Specification

- **Predicate**: `combination/3` (helper: `el/3`; specification helper: `subseq/2`)
- **Goal**: `combination(K, L, C)` enumerates, on backtracking, every `C` made of `K` elements of `L` taken in their
  original order (`K` a Peano natural).
- **Behavior**:
  - `combination(3, [a,b,c,d,e,f], L)` -> `L = [a,b,c] ; L = [a,b,d] ; L = [a,b,e] ; ...`

## Design notes

- `el(X,L,R)` picks an element `X` of `L` and returns the suffix `R` after it. So the elements of a combination keep
  their order in `L`, and each subset is produced once.
- `subseq/2` is a specification predicate. The main result `combination:characterisation` states that, for a list
  `L`, `combination(K,L,C) <=> subseq(C,L) & lh(C) = K`. It is proved as soundness plus completeness.
- `combination` is a generator, so there is no uniqueness lemma. Termination (`nat(K) & list(L)`) means that the
  whole search space is finite.

## Language

- **Prolog** (ISO-compatible)

## Dependencies

- LPTP library only: `$(lib)/nat/nat`, `$(lib)/list/list`.
- No dependency on other problems.

## Conventions

- Solutions should define the predicate specified in the problem description.
