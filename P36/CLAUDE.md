# CLAUDE.md

## Project Overview

This is **P36** from the 99 Prolog Problems series. The task is to determine the prime factors of a positive
integer, together with their multiplicities.

## Problem Specification

- **Predicate**: `prime_factors_mult/2` (helper: `swap/2`; specification predicate: `expand/2`)
- **Goal**: `prime_factors_mult(N,L)`: `L` is the list of pairs `[P,M]` such that the prime `P` occurs `M` times
  in the factorization of `N`. The pairs are in ascending order of `P`.
- **Behavior**:
  - `prime_factors_mult(315, L)` -> `L = [[3,2],[5,1],[7,1]]`

## Design notes

- `prime_factors_mult(N,L) :- prime_factors(N,F), encode(F,E), swap(E,L).` reuses P35's `prime_factors/2` and
  P10's run-length encoding `encode/2`, which produces `[[M,P],...]`. `swap/2` turns each pair into `[P,M]`.
- `expand(L,F)` (specification) flattens `[[P,M],...]` back into the list of factors. It uses P10's `replicate/3`.
- Theorems:
  - `prime_factors_mult:expand`: there is an `F` with `prime_factors(N,F) & expand(L,F)`;
  - `prime_factors_mult:member`: every pair `[P,M]` has `is_prime(P)` and `M = s(_)`;
  - termination, existence and uniqueness.

## Language

- **Prolog** (ISO-compatible)

## Dependencies

- **P35**: `prime_factors/2` and its theorems (`types`, `correctness`, `termination`, `existence`, `uniqueness`).
- **P10**: `encode/2`, `transform/2`, `decode/2`, `replicate/3` (`encode:decode`, `encode:types/ground/termination/
  uniqueness/existence`). **P09** (`pack/2`) and **P04** (`my_length/2`) are needed for the `.gr` files.
- **P31**: `is_prime/1`. **P19** and **P17** are needed for the `.gr` files.
- LPTP library: `$(lib)/nat/nat`, `$(lib)/list/list` (`nat_list:list`), `$(lib)/nat/gcd` (`$(tmp)/gcd.thm`).
- `p36_test.pl` loads P04, P09, P10, P19, P31 and P35.

## Conventions

- Solutions should define the predicate specified in the problem description.
