# CLAUDE.md

## Project Overview

P90 from the 99 Prolog Problems: the eight queens problem.  A board of
size `N` is represented by a list of `N` Peano naturals; the `k`-th list
element is the row of the queen in column `k`.

## Problem Specification

- `queens(N, Qs)` -- `Qs` is a safe placement of `N` queens.
- `upto(N, Ns)` -- `Ns = [N, ..., 1]`.
- `safe(Qs)` -- no queen in `Qs` attacks a later queen.
- `no_attack(Rs, Q, D)` -- queen `Q` is not on a diagonal at column
  distance `D` from any row in `Rs`.
- `not_diag(Q, R, D)` -- the row difference is not `D`.
- `diag(Q, R, D)` -- `Q + D = R` or `R + D = Q`.

The permutation generator guarantees distinct rows and the list position
guarantees distinct columns.  `safe/1` checks both diagonal directions.

## Proofs (`p90.pr`)

The proof file contains 15 verified lemmas:

- `upto:nat`, `upto:nat_list`, `upto:ground`, `upto:termination`.
- `diag:termination`, `not_diag:termination`.
- `no_attack:termination`, `no_attack:step`.
- `safe:termination`, `safe:step`.
- `queens:types`, `queens:ground`, `queens:permutation`, `queens:safe`,
  `queens:termination`.

Termination of negated diagonal tests uses groundness of the checked
row list.  The recursive `no_attack/3` argument order puts the consumed
list first so its induction step variables match the `.gr` clause order.

## Dependencies

- LPTP `nat` library for Peano arithmetic.
- LPTP `list` and `permutation` libraries.
- No dependency on another Pxx problem.

## Conventions

Pure ISO Prolog, no cut.  Library predicates are repeated at the end of
`p90.pl` for standalone tests and omitted from `p90.gr`.
