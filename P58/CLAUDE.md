# CLAUDE.md

## Project Overview

This is **P58** from the 99 Prolog Problems series: generate all symmetric,
completely balanced binary trees with a given number of nodes
(generate-and-test paradigm).

## Problem Specification

- **Predicate**: `sym_cbal_trees/2`.
- **Helpers/generators**: `all_cbal_trees/2`, `sum_pairs/2`,
  `shift_pairs/2`, `balanced_pairs/2`, `trees_for_pairs/2`,
  `combine/3`, `pair_with/3`, `filter_symmetric/2`.
- **Goal**: `sym_cbal_trees(N, Ts)` returns the list `Ts` of all symmetric
  completely balanced binary trees with Peano natural `N` nodes, in the
  order produced by the generator. Node labels are the constant `x`.
- **Behavior**:
  - `sym_cbal_trees(0, Ts)` -> `Ts = [nil]`
  - `sym_cbal_trees(1, Ts)` -> `[t(x,nil,nil)]`
  - `sym_cbal_trees(2, Ts)` -> `[]`
  - `sym_cbal_trees(5, Ts)` -> two trees in generator order
  - `N = 57` produces 256 trees.

## Design notes

- `all_cbal_trees/2` enumerates completely balanced trees directly as a
  deterministic list:
  - `sum_pairs(N, Ps)` lists every pair `p(L,R)` with `plus(L,R,N)` via
    `shift_pairs/2`;
  - `balanced_pairs/2` keeps exactly the pairs satisfying
    `almost_equal/2`;
  - `trees_for_pairs/2` recursively builds all `t(x,L,R)` combinations via
    `combine/3` and `pair_with/3`, concatenating in pair order.
- The list representation uses `p(L,R)` pair terms and `nil` for empty
  trees. `all_cbal_trees(0, [nil])`; for positive even `N` the balanced
  pair list is empty, so the result is `[]`.
- `filter_symmetric/2` calls `symmetric/1` from P56 and keeps matching
  trees in order.
- `sym_cbal_trees/2` is `all_cbal_trees/2` followed by
  `filter_symmetric/2`.

## Properties proved

All proofs are in `p58.pr`; LPTP reports `p58 o.k.` with no errors or
warnings.

- Pair/list generation:
  - `shift_pairs:member:1`, `shift_pairs:member:2`, `shift_pairs:plus`
  - `sum_pairs:sound`, `sum_pairs:complete`, `sum_pairs:nat`
  - `balanced_pairs:sound`, `balanced_pairs:complete`,
    `balanced_pairs:pairs_ok`
- Cartesian products and tree assembly:
  - `pair_with:sound`, `pair_with:complete`
  - `combine:sound`, `combine:complete`, `combine:shape`
  - `pair_conditions:tail`
  - `trees_for_pairs:sound`, `trees_for_pairs:complete`
- Bounded `all_cbal_trees/2` correctness:
  - `plus:leq:children`
  - `cbal_sound:curry`, `cbal_complete:curry`
  - `all_cbal_trees:zero:sound`, `all_cbal_trees:zero:complete`
  - `all_cbal_trees:sound`, `all_cbal_trees:complete` (bounded natural
    induction on `bound` with inner universal over `N <= bound`)
- Symmetry filtering and full specification:
  - `filter_symmetric:sound`, `filter_symmetric:complete`
  - `theorem(all_cbal_trees:sound)`,
    `theorem(all_cbal_trees:complete)`
  - `theorem(sym_cbal_trees:specification)`:
    for natural `N` and a successful `sym_cbal_trees(N, Ts)`, for every
    `t`,
    `succeeds member(t, Ts) <=> succeeds cbal_tree(N,t) & succeeds symmetric(t)`.

Total: 26 lemmas + 3 theorems = 29 named results.

## Language

- **Prolog** (ISO-compatible). Peano naturals `0`, `s(0)`, ...; no cut,
  no extra built-ins beyond `=`, `\+`, and if-then-else in the program.
- Uses `plus/3` and library list `member/2`, `append/3` in LPTP proofs.
- `is_list/1` style checks are avoided in the program; the program uses
  structural clauses only.

## Dependencies

- LPTP library: `$(lib)/nat/nat`, `$(lib)/list/list`.
- Proof dependencies:
  - P55 (`$(tmp)/p55`) for `almost_equal/2`, `cbal_tree/2`, and P55
    lemmas;
  - P56 (`$(tmp)/p56`) for `symmetric/1` and P56 lemmas.
- Standalone tests load `../P19/p19.pl` (for `plus/3`, `append/3`),
  `../P55/p55.pl` (for `almost_equal/2`, `cbal_tree/2`), and
  `../P56/p56.pl` (for `symmetric/1`) before `[p58]`.

## Conventions

- Solutions should define the predicate specified in the problem
  description.
