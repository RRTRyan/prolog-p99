# CLAUDE.md

## Project Overview

This is **P11** from the 99 Prolog Problems series. The task is the modified run-length encoding of a list.

## Problem Specification

- **Predicate**: `encode_modified/2` (helper: `modify/2`; specification helper: `code/1`)
- **Goal**: Modify the result of P10 so that an element without duplicates is copied as is, and only runs of length
  at least 2 become `[N,E]` terms (`N` is a Peano natural).
- **Behavior**:
  - `encode_modified([a,a,a,a,b,c,c,a,a,d,e,e,e,e], X)` -> `X = [[4,a],b,[2,c],[2,a],d,[4,e]]` (counts in Peano form)

## Design notes

- `modify/2` tells the counts apart in the clause heads: `s(0)` gives a plain element, `s(s(N))` keeps the pair.
  No negation is needed, so `modify` terminates on any list.
- `code/1` ("every entry is `[s(N),X]` with `nat(N)`") is a specification predicate. It is the precondition for the
  existence of `modify`, and `encode:code` shows that P10's `encode` always produces a code.
- `nat/1` is repeated in `p11.pl` for standalone testing. It comes from the LPTP library, so it is not in `p11.gr`.

## Language

- **Prolog** (ISO-compatible)

## Dependencies

- **P10**: `encode/2`, `transform/2` (`needs_gr`/`needs_thm` `$(tmp)/p10`). Theorems used: `encode:types`,
  `encode:ground`, `encode:termination`, `encode:uniqueness`, `encode:existence`.
- **P09** and **P04** are needed transitively (`needs_gr`/`needs_thm` `$(tmp)/p09`, `$(tmp)/p04`).
  `my_length:types` (P04) is used directly.
- P04, P09 and P10 must be verified first. `p11_test.pl` loads `../P04/p04.pl`, `../P09/p09.pl` and `../P10/p10.pl`.
- LPTP library: `$(lib)/nat/nat`, `$(lib)/list/list` (`length/2`).

## Conventions

- Solutions should define the predicate specified in the problem description.
