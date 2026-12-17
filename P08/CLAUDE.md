# CLAUDE.md

## Project Overview

This is **P08** from the 99 Prolog Problems series. The task is to eliminate consecutive duplicates of list elements.

## Problem Specification

- **Predicate**: `compress/2` (specification helper: `compressed/1`)
- **Goal**: Replace each run of repeated elements with a single copy. The order of the elements is not changed.
- **Behavior**:
  - `compress([a,a,a,a,b,c,c,a,a,d,e,e,e,e], X)` -> `X = [a,b,c,a,d,e]`
  - `compress([], X)` -> `X = []`

## Design notes

- Equal neighbours are detected by unification in the head (`[X,X|Xs]`), and different neighbours by `\+ X = Y`.
  Negation as failure is sound only on ground terms, so termination is proved for ground lists.
- `compressed/1` ("no two consecutive elements are equal") is a specification predicate used to state correctness.

## Language

- **Prolog** (ISO-compatible)

## Dependencies

- LPTP library only: `$(lib)/list/list` (`list/1`, `member/2`).
- No dependency on other problems.

## Conventions

- Solutions should define the predicate specified in the problem description.
