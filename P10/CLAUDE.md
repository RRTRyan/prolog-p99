# CLAUDE.md

## Project Overview

This is **P10** from the 99 Prolog Problems series. The task is the run-length encoding of a list.

## Problem Specification

- **Predicate**: `encode/2` (helper: `transform/2`; specification helpers: `replicate/3`, `decode/2`)
- **Goal**: Using the result of P09, encode each run of consecutive duplicates as a term `[N,E]`, where `N` is the
  number of copies of `E` (a Peano natural).
- **Behavior**:
  - `encode([a,a,a,a,b,c,c,a,a,d,e,e,e,e], X)` ->
    `X = [[s(s(s(s(0)))),a],[s(0),b],[s(s(0)),c],[s(s(0)),a],[s(0),d],[s(s(s(s(0)))),e]]`
    (that is `[[4,a],[1,b],[2,c],[2,a],[1,d],[4,e]]`)

## Design notes

- `encode(L1,L2) :- pack(L1,L), transform(L,L2).` and `transform` maps each run `[X|Xs]` to `[N,X]` with `my_length([X|Xs],N)`.
- `replicate/3` and `decode/2` are specification predicates. The main correctness theorem `encode:decode`
  states that decoding the encoding gives back the original list.

## Language

- **Prolog** (ISO-compatible)

## Dependencies

- **P09**: `pack/2`, `transfer/4`, and the specification predicates `concat/2` and `run/1`
  (`needs_gr`/`needs_thm` `$(tmp)/p09`). Theorems used: `pack:types`, `pack:ground`, `pack:termination`,
  `pack:existence`, `pack:uniqueness`, `pack:concat`, `pack:run`.
- **P04**: `my_length/2` (`needs_gr`/`needs_thm` `$(tmp)/p04`). Theorems used: `my_length:termination:1`,
  `my_length:ground`, `my_length:uniqueness`, `my_length:existence`.
- P04 and P09 must be verified first. `p10_test.pl` loads `../P04/p04.pl` and `../P09/p09.pl`.
- LPTP library: `$(lib)/nat/nat`, `$(lib)/list/list`.

## Conventions

- Solutions should define the predicate specified in the problem description.
