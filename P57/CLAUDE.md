# CLAUDE.md

## Project Overview

This is **P57** from the 99 Prolog Problems series: binary search trees
(dictionaries), constructed from a list and tested with P56 symmetry.

## Problem Specification

- **Predicates**: `add/3`, `construct/2`; helpers `construct_acc/3`,
  `test_symmetric/1`; specification predicates `bst/1`, `all_less/2`,
  `all_greater/2`, `all_nat/1`.
- **Goal**: `construct(L, T)` inserts the list elements from left to right
  into the empty BST (`add/3`) and returns the resulting tree. Duplicate
  keys are rejected. `test_symmetric(L)` constructs the tree and succeeds
  iff it is symmetric (P56).
- **Behavior**:
  - `construct([3,2,5,7,1], T)` ->
    `T = t(3, t(2, t(1,nil,nil), nil), t(5, nil, t(7,nil,nil)))`
  - `test_symmetric([5,3,18,1,4,12,21])` -> true
  - `test_symmetric([3,2,5,7,4])` -> false

## Design notes

- Trees are `nil` and `t(Key, Left, Right)`; keys are Peano naturals
  ordered by LPTP library `@<`. Node labels in generated trees are keys,
  not the constant `x` (unlike P55/P59).
- `add(X, T, T1)` recursively descends left when `X @< K`, right when
  `K @< X`; equality matches neither branch, so duplicates fail.
- `construct/2` delegates to accumulator `construct_acc(List, Acc, Tree)`
  starting from `nil`, folding left to right.
- `bst/1` requires `nat(K)`, both subtrees are BSTs, `all_less(L, K)` and
  `all_greater(R, K)`. `all_less`/`all_greater` recurse over the whole
  subtree and check every key against the bound.
- `all_nat/1` is the list-of-naturals precondition for construction and
  termination proofs.
- Proofs cover:
  - `add:termination` (tree input);
  - `bst:btree`;
  - `all_less:insert`, `all_greater:insert` (insertion below a bound
    preserves the bound property);
  - `add:bst`, `construct_acc:bst`, `construct:bst` (BST invariant);
  - `construct_acc:termination`, `construct:termination`,
    `test_symmetric:termination`;
  - `theorem(test_symmetric:specification)`:
    `succeeds test_symmetric(L) <=> ex T: construct(L,T) & symmetric(T)`.

## Language

- **Prolog** (ISO-compatible). Peano naturals `0`, `s(0)`, ...; uses
  LPTP library `nat/1` and `@<`.

## Dependencies

- LPTP library: `$(lib)/nat/nat`, `$(lib)/list/list`.
- Proof dependency: P56 (`$(tmp)/p56` + `needs_thm`) for
  `symmetric/1` and `symmetric:termination`, `symmetric:specification`.
- Standalone tests load `../P19/p19.pl` (for `nat/1`) and `../P56/p56.pl`
  before `../P57/p57.pl`.

## Conventions

- Solutions should define the predicates specified in the problem
  description.
