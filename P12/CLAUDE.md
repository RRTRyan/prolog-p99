# CLAUDE.md

## Project Overview

This is **P12** from the 99 Prolog Problems series. The task is to decode a run-length encoded list.

## Problem Specification

- **Predicate**: `decode_modified/2` (helpers: `unmodify/2`, `pair/1`; specification helper: `mcode/1`)
- **Goal**: Given a run-length code list in the format of P11, build its uncompressed version.
- **Behavior**:
  - `decode_modified([[s(s(s(s(0)))),a],b,[s(s(0)),c],[s(s(0)),a],d,[s(s(s(s(0)))),e]], X)` ->
    `X = [a,a,a,a,b,c,c,a,a,d,e,e,e,e]`

## Design notes

- `decode_modified(Z,L) :- unmodify(Z,R), decode(R,L).` `unmodify` undoes P11's `modify` (a plain entry `X` becomes
  `[s(0),X]`), then `decode/2` from P10 expands the plain code.
- A plain entry is recognised with `\+ pair(X)`, where `pair([s(s(N)),X])`. Termination is proved for ground codes.
- **Inherent ambiguity of the P11 format.** An element of the original list that has the shape `[s(s(N)),X]` is copied as
  is by P11 and read back as a count. The round trip theorem therefore assumes that no element of the list is pair-shaped
  (`fails pair(E)`). The test file shows the counterexample `[[s(s(0)),a]]`.
- `mcode/1` (well-formed modified code) is a specification predicate. It is the precondition for termination and existence.

## Language

- **Prolog** (ISO-compatible)

## Dependencies

- **P11**: `encode_modified/2`, `modify/2`, `code/1` (`needs_gr`/`needs_thm` `$(tmp)/p11`).
- **P10**: `encode/2`, `transform/2`, `replicate/3`, `decode/2`; theorem `encode:decode`.
- **P09**: `pack/2`, `concat/2`; theorem `pack:concat`. **P04**: `my_length/2` (transitively).
- P04, P09, P10 and P11 must be verified first. `p12_test.pl` loads all four before `p12.pl`.
- LPTP library: `$(lib)/nat/nat`, `$(lib)/list/list` (`append:*`, `append:member:1/2`).

## Conventions

- Solutions should define the predicate specified in the problem description.
