# CLAUDE.md

## Project Overview

This is **P41** from the 99 Prolog Problems series: a list of Goldbach
compositions.

## Problem Specification

- **Predicates**:
  - `goldbach_list(A, B, L)` -- `L` contains `[N,P,Q]` for every even
    `N` in `A..B` with `N >= 4`, where `[P,Q]` is the Goldbach composition
    returned by P40 `goldbach/2`.
  - `goldbach_list(A, B, Limit, L)` -- keep only compositions whose smaller
    prime satisfies `Limit @< P`.
  - `big_even(N)` -- `N` is even and `N >= 4`.
- **Encoding**: numbers are Peano naturals; a composition is the triple
  `[N,P,Q]`. Printing is replaced by the list argument.

## Design notes

- `goldbach_list/3` uses `range/3` from P22 and filters the range with
  `gb_evens/2`; `gb_evens/2` calls `goldbach/2` from P40 on each `big_even`.
- `goldbach_list/4` filters the result of `goldbach_list/3` with
  `above/3`.
- `above/3` keeps the compositions whose first prime is strictly above
  the limit.

## Dependencies

- Proof dependencies: `$(tmp)/p40` (`goldbach/2`), `$(tmp)/p39`
  (`range:nat`), `$(tmp)/p22` (`range/3`), `$(tmp)/p31` (`is_prime/1`),
  plus ground representations for `$(tmp)/p19`, `$(tmp)/p17`, `$(tmp)/p04`
  and the LPTP nat/list libraries and `$(tmp)/gcd` theorem.
- Tests load P22, P19, P31, P40, and p41.

## Language

- Prolog ISO subset: no cut, no extra built-ins; if-then-else is used to
  build the filtered lists.
