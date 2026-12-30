# P04 — Find the number of elements of a list

## Problem Specification

- **Predicate**: `my_length/2`
- **Goal**: `my_length(L, N)` is true when `N` is the number of elements of
  `L`. Counts are Peano naturals (`0`, `s(0)`, `s(s(0))`, ...); the test file
  converts to decimal.
- **Examples**: `my_length([a,b,c], s(s(s(0))))`; `my_length([], 0)`.

## Implementation

```prolog
my_length([], 0).
my_length([X|L], s(N)) :- my_length(L, N).
```

This is the same definition as the LPTP library `length/2`; the proof file
also establishes both directions of equivalence with `length/2`.

## Formal verification

See `p04.pr` and `p04-experiment-report.md`. Depends on the LPTP list and nat
libraries.
