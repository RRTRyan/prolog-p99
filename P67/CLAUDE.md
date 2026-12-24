# CLAUDE.md

## Project Overview

This is **P67** from the 99 Prolog Problems series: a string representation
of binary trees.

## Problem Specification

- **Predicates**: `tree_string/2` (part a) and `tree_dlist/3`
  (part b, difference-list version).
- **Goal**: `tree_string(T,S)` holds when `S` is the string
  representation of the binary tree `T`; it works in both directions
  (tree -> string and string -> tree).
- Trees are `nil` or `t(Node,Left,Right)`.
- Strings are lists of one-letter atoms: the problem's
  `a(b(d,e),c(,f(g,)))` is
  `[a,'(',b,'(',d,',',e,')',',',c,'(',',',f,'(',g,',',')',')',')']`.
  Packing letters into a single atom needs `atom_concat/3` or `name/2`,
  outside the ISO-pure subset used in this project.
- **Behavior**:
  - `tree_string(t(a,nil,t(b,nil,nil)), S)` -> `S = [a,'(',',',b,')']`
  - `tree_string(T, [a,'(',b,',',e,')'])` ->
    `T = t(a, t(b,nil,nil), t(e,nil,nil))`

## Design notes

- `tree_dlist(T,S0,S)`: `S0` is the representation of `T` followed by
  `S`. It is a single relational predicate working in both directions
  (part b).
- `tree_string(T,S) :- tree_dlist(T,S,[])` (part a).
- Because no cut is allowed, the leaf clause (`t(X,nil,nil)` -> `X`) and
  the node clause overlap: `t(a,nil,nil)` also has the non-canonical
  representation `a(,)`. The first answer is the canonical one; the
  overlap is the price of the pure relational version.
- A direct append-based version was dropped: without a cut, parsing with
  `append/3` enumerates infinitely many left subtrees before reaching the
  right split (unfair search), so it loops on malformed strings.
- Proofs cover types, tail types, termination, existence, groundness,
  the `tree_string/2` wrappers, parse determinacy on the base strings
  (`[]`, `[X]`, `[X,')']` with tail `[')']`) and the roundtrip
  equivalences `tree_dlist(T,[],[]) <=> T = nil` and
  `tree_dlist(T,[X],[]) <=> T = t(X,nil,nil)`.
- A general roundtrip is not proved and is not directly provable: the
  parse is not unique in general (a comma can be a node label, and a
  node with one empty child is indistinguishable from a leaf followed
  by a comma), e.g. `tree_dlist(T,[a,'(',',',',',')'],[])` has two
  answers. The obvious induction also fails because two parses of the
  same left substring have different tails. A restricted instance
  (`[a,'(',',',')']` parses as `t(a,nil,nil)`) was attempted; its
  completion is an existential that LPTP cannot eliminate with
  `exist`. See `p67-experiment-report.md` for details.

## Language

- **Prolog** (ISO-compatible)

## Dependencies

- LPTP library only: `$(lib)/list/list` (for `list/1`).
- No dependency on other problems.

## Conventions

- Solutions should define the predicates specified in the problem
  description.
