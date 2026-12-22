# CLAUDE.md

## Project Overview

This is **P54** from the 99 Prolog Problems series: check whether a given
term represents a binary tree.

## Problem Specification

- **Predicate**: `istree/1`
- **Goal**: `istree(T)` succeeds iff `T` is `nil` or `t(Node, Left, Right)`
  where `Left` and `Right` are binary trees. Node labels are unconstrained.
- **Behavior**:
  - `istree(t(a, t(b, nil, nil), nil))` -> true
  - `istree(t(a, t(b, nil, nil)))` -> false

## Design notes

- `istree/1` is the direct recursive recognizer:
  `istree(nil).` and `istree(t(_,L,R)) :- istree(L), istree(R).`
  The node label is a named variable in `.pl` so the ground encoding has no
  existential variables and no anonymous-variable warnings.
- The LPTP proofs establish:
  - `istree:shape`: any accepted term is `nil` or a ternary `t/3` node whose
    children are accepted;
  - `istree:termination`: `istree/1` terminates on every accepted tree;
  - `istree:complete`: every structurally formed tree is accepted;
  - `istree:failure`: malformed terms with a wrong arity or non-tree leaf are
    rejected (via completed definition / shape).
- Generated trees in later problems use `nil` and `t(X,L,R)`. `t/3` is an
  ordinary Prolog compound term, not a declared operator.

## Language

- **Prolog** (ISO-compatible)

## Dependencies

- LPTP library only: `$(lib)/nat/nat`, `$(lib)/list/list` are not needed by
  `istree/1` itself, but LPTP standard proof environment and termination
  machinery are referenced where needed.
- No dependency on other problems.

## Conventions

- Solutions should define the predicate specified in the problem description.
