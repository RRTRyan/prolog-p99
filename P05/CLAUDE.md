# P05 — Reverse a list

## Problem Specification

- **Predicate**: `my_reverse/2`
- **Goal**: `my_reverse(L, R)` is true when `R` is the list `L` reversed.
- **Examples**: `my_reverse([a,b,c,d], [d,c,b,a])`; `my_reverse([], [])`.

## Implementation

```prolog
my_reverse([], []).
my_reverse([X|L], R) :- my_reverse(L, R1), append(R1, [X], R).
```

This is clause-for-clause the LPTP library `n_reverse/2` (naive reverse).
The proof file establishes both directions of equivalence with
`n_reverse/2` and transfers the library's type, groundness, uniqueness,
existence and involution theorems. Termination is proved directly because
success equivalence does not transfer `terminates`.

## Formal verification

See `p05.pr` and `p05-experiment-report.md`. Depends on the LPTP list and
reverse libraries.
