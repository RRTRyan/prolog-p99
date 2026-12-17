# CLAUDE.md

## Project Overview

This is **P07** from the 99 Prolog Problems series. The task is to flatten a nested list structure.

## Problem Specification

- **Predicate**: `my_flatten/2` (helpers: `nil_or_cons/1`, `nested/1`, `append/3`)
- **Goal**: Transform a list, possibly holding lists as elements, into a flat list by replacing each list with its elements, recursively.
- **Behavior**:
  - `my_flatten([a,[b,[c,d],e]], X)` -> `X = [a,b,c,d,e]`
  - `my_flatten([[],[[]]], X)` -> `X = []` (`[]` is an empty list, not an element)
  - `my_flatten(a, X)` -> `X = [a]` (a non-list is a leaf)

## Design notes

- The original hint uses `is_list/1`, which is not allowed here. Instead, `nil_or_cons(X)` recognizes a list *cell* (`[]` or `[_|_]`), and the leaf clause is `my_flatten(X,[X]) :- \+ nil_or_cons(X).`
- Negation as failure is sound only on ground terms, so termination and existence are proved for **ground** inputs.
- `nested/1` describes finite nested-list terms and is the induction measure for termination and existence.
  LPTP has no induction over arbitrary terms. At runtime, `nested/1` holds for every ground term.

## Language

- **Prolog** (ISO-compatible)

## Dependencies

- LPTP library only: `$(lib)/list/list` (`list/1`, `member/2`, `append/3`).
- `append/3` is included in `p07.pl` for standalone testing and is not in `p07.gr`.
- No dependency on other problems.

## Conventions

- Solutions should define the predicate specified in the problem description.
