# P06 — Find out whether a list is a palindrome

## Problem Specification

- **Predicate**: `palindrome/1`
- **Goal**: `palindrome(L)` is true when `L` reads the same forwards and
  backwards.
- **Examples**: `palindrome([x,a,m,a,x])` succeeds;
  `palindrome([a,b,c])` fails.

## Implementation

```prolog
palindrome(L) :- my_reverse(L, L).
```

The reverse predicate is the P05 solution. `p06.pl` includes its clauses for
standalone SWI-Prolog testing; `p06.gr` contains only the new `palindrome/1`
clause and imports `my_reverse/2` from P05:

```prolog
:- needs_gr($(tmp)/p05).
:- needs_thm($(tmp)/p05).
```

Build order: P05 must be verified first so `tmp/p05.thm` exists.

## Formal verification

See `p06.pr` and `p06-experiment-report.md`. The contract covers types,
termination, the reverse equivalence (both directions), determinism of the
reverse witness, and the base facts (empty and singleton lists).
