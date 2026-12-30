# P02 — Find the last but one element of a list

## Problem Specification

- **Predicate**: `last_but_one/2`
- **Goal**: `last_but_one(X, L)` is true when `X` is the second-to-last
  element of the list `L`.
- **Behavior**:
  - `last_but_one(X, [a,b,c,d])` -> `X = c`
  - `last_but_one(X, [a,b])` -> `X = a`
  - `last_but_one(X, [a])` -> fails (a singleton has no last-but-one element)
  - `last_but_one(X, [])` -> fails

## Implementation

```prolog
last_but_one(X, [X, Y]).
last_but_one(X, [Y | T]) :- last_but_one(X, T).
```

The first clause matches a two-element list. The second discards the head of
any longer list and recurses on the tail. Head-only variables are named (not
anonymous `_`) so the ground representation has no existential variables.

## Formal verification

See `p02.pr` for the LPTP proof obligations and proofs, and
`p02-experiment-report.md` for the report. The proof file depends only on the
LPTP list library (`list`, `member`, `append`).
