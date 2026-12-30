# P03 — Find the K'th element of a list

## Problem Specification

- **Predicate**: `element_at/3`
- **Goal**: `element_at(X, L, K)` is true when `X` is the `K`-th element of
  `L`, counting from 1.
- **Index representation**: Peano naturals. `1 = s(0)`, `2 = s(s(0))`,
  `3 = s(s(s(0)))`. The test file converts to/from decimal integers.
- **Example**: `element_at(X, [a,b,c,d,e], s(s(s(0))))` -> `X = c`.
- **Failures**: index `0`, an index larger than the list length, or the empty
  list.

## Implementation

```prolog
element_at(X, [X|T], s(0)).
element_at(X, [Y|L], s(K)) :- element_at(X, L, K).
```

The base clause matches index 1. The recursive clause peels one list element
and one `s/1` constructor. Head-only variables are named.

## Type nuance

Like the library `member/2`, the base clause does not constrain the tail `T`
to be a proper list (`element_at(a, [a|foo], s(0))` succeeds). Therefore
success does **not** imply `list(L)`; the `element_at:types` obligation
concludes `nat(K)` instead, and `list(L)` is the precondition of the
termination lemma. The append characterization
(`element_at:append`) captures the exact structural guarantee: the prefix
before the selected element has length `K-1`.

## Formal verification

See `p03.pr` and `p03-experiment-report.md`. Depends only on the LPTP list
library (`list`, `member`, `append`, `length`).
