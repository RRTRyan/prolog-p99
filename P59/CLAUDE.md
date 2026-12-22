# CLAUDE.md

## Project Overview

This is **P59** from the 99 Prolog Problems series: construct
height-balanced binary trees for a given height (generate all solutions
via backtracking).

## Problem Specification

- **Predicate**: `hbal_tree/2`.
- **Helpers**: `max_nat/3`, `tree_height/2`, `hbal/1`.
- **Goal**: `hbal_tree(H, T)` enumerates every height-balanced binary
  tree `T` of exact height `H`. A binary tree is height-balanced when,
  at every node, the heights of the left and right subtrees differ by
  at most one. Node labels are the constant `x`.
- **Heights**: Peano naturals, `0`, `s(0)`, ...; `nil` has height `0`.
- **Examples**:
  - `hbal_tree(0, T)` -> `T = nil`
  - `hbal_tree(1, T)` -> `T = t(x,nil,nil)`
  - `hbal_tree(2, T)` -> 3 trees
  - `hbal_tree(3, T)` -> 15 trees
  - `hbal_tree(4, T)` -> 315 trees
  - `hbal_tree(5, T)` -> 108675 trees

## Design notes

- `hbal_tree(0, nil)` and `hbal_tree(s(0), t(x,nil,nil))` are the base
  clauses. For height `s(s(H))` a root has children whose heights are
  either both `s(H)`, or one `s(H)` and the other `H`; the three clauses
  cover `(s(H),s(H))`, `(s(H),H)` and `(H,s(H))`.
- `max_nat(A, B, M)` computes the maximum of two Peano naturals by the
  three clauses `max_nat(0,B,B)`, `max_nat(s(A),0,s(A))`,
  `max_nat(s(A),s(B),s(M)) :- max_nat(A,B,M)`.
- `tree_height(T, H)` returns the height: `nil` has height `0`;
  `t(_,L,R)` has height `s(H)` where `H = max(HL, HR)`.
- `hbal(T)` is the specification recognizer: it checks both subtrees are
  height-balanced and that their heights are almost equal
  (`almost_equal/2` from P55).

## Properties proved

All proofs are in `p59.pr`; LPTP reports `p59 o.k.` with no errors or
warnings.

- `max_nat/3`:
  - `max_nat:types`, `max_nat:existence`, `max_nat:uniqueness`
  - `max_nat:diag`: `max(A,A,A)`
  - `max_nat:step:left`: `max(s(A),B,s(M))` if `max(A,B,M)`
  - `max_nat:step:right`: `max(A,s(B),s(M))` if `max(A,B,M)`
  - `max_nat:zero`: `max(A,B,0)` implies `A = 0 & B = 0`
  - `max_nat:balanced_lift`, `max_nat:balanced_cases`: if
    `almost_equal(A,B)` and `max(A,B,N)` then the pair is `(N,N)` or,
    for `N = s(K)`, `(N,K)` or `(K,N)`.
- `almost_equal/2`:
  - `almost_equal:zero_succ`, `almost_equal:succ_zero`,
    `almost_equal:pred`.
- `tree_height/2`:
  - `tree_height:types`, `tree_height:existence`,
    `tree_height:uniqueness`
  - `tree_height:zero`: height `0` implies `T = nil`
  - `tree_height:succ:shape`: positive height exposes a root and its
    children's heights.
- `hbal/1`:
  - `hbal:btree`: every height-balanced tree is a binary tree
  - `hbal:shape`, `hbal:node`, `hbal:children`
- `hbal_tree/2` soundness:
  - `hbal_tree:zero:sound`, `hbal_tree:one:sound`,
    `hbal_tree:node:sound`, `hbal_tree:step:sound`
  - `hbal_tree:sound`: two-step induction proving, for every natural
    `H`, both `hbal_tree(H,T) => btree(T) & tree_height(T,H) & hbal(T)`
    and the same for `s(H)`.
- `hbal_tree/2` completeness:
  - `hbal_tree:zero:complete`, `hbal_tree:one:complete`,
    `hbal_tree:step:complete`
  - `theorem(hbal_tree:complete)`: two-step induction proving both
    `btree(T) & tree_height(T,H) & hbal(T) => hbal_tree(H,T)` and the
    same for `s(H)`.
- Full specification:
  - `corollary(hbal_tree:sound:single)`,
    `corollary(hbal_tree:complete:single)`
  - `theorem(hbal_tree:specification)`: for natural `H`,
    `hbal_tree(H,T) <=> btree(T) & tree_height(T,H) & hbal(T)`.

Total: 29 lemmas + 2 corollaries + 2 theorems = 33 named results.

## Language

- **Prolog** (ISO-compatible). Peano naturals `0`, `s(0)`, ...; no cut,
  no extra built-ins beyond `=`, `\+`, and if-then-else in the program.
- Uses `almost_equal/2` from P55 and `btree/1` from P54.
- `max_nat/3` is the only arithmetic helper; no `is/2` in the program.

## Dependencies

- LPTP library: `$(lib)/nat/nat`.
- Proof dependencies:
  - P54 (`$(tmp)/p54`) for `btree/1`;
  - P55 (`$(tmp)/p55`) for `almost_equal/2`.
- Standalone tests load `../P19/p19.pl` (for `plus/3`, `append/3`),
  `../P54/p54.pl` (for `btree/1`), `../P55/p55.pl` (for
  `almost_equal/2`) before `[p59]`.

## Conventions

- Solutions should define the predicate specified in the problem
  description.
