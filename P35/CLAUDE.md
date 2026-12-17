# CLAUDE.md

## Project Overview

This is **P35** from the 99 Prolog Problems series. The task is to determine the prime factors of a given
positive integer.

## Problem Specification

- **Predicate**: `prime_factors/2` (helpers: `sdiv/3`, `quot/3`; specification predicates: `prod/2`, `ascending/1`)
- **Goal**: `prime_factors(N,L)`: `L` is the list of prime factors of `N` (N >= 1) in ascending order.
- **Behavior**:
  - `prime_factors(315, L)` -> `L = [3,3,5,7]`

## Design notes

- Helpers:
  - `sdiv(N,D,E)`: `E` is the smallest divisor of `N` with `E >= D`. It uses `nmod/3` from P19.
  - `quot(N,D,Q)`: exact division by repeated subtraction, `Q·D = N`.
- `prime_factors(N,[D|L])` takes `D = sdiv(N,2)`, divides it out, and recurses on the quotient.
  `prime_factors(1,[])`, and `prime_factors(0,_)` fails.
- Specification predicates:
  - `prod(L,P)`: the product of `L`, using the library `times/3`.
  - `ascending(L)`: a copy of the library's `ordered/1` (`$(lib)/sort/sort`). That library's `.gr` cannot be
    loaded next to P17's `split/4` ("predicate split/4 is already defined").
- Main theorem `prime_factors:correctness`: `prod(L,N)`, `ascending(L)`, and every member is `is_prime` (P31).
  Also proved: existence for `N >= 1`, uniqueness, termination for every natural `N`, types and ground.

## Language

- **Prolog** (ISO-compatible)

## Dependencies

- **P31**: `is_prime/1`, with `is_prime:sound` / `is_prime:complete`, and `nmod:(div)`, `nmod:(div):zero`,
  `less:succ:leq`, `plus:leq:left`, `plus:move`.
- **P19**: `nmod/3` (`nmod:types`, `nmod:uniqueness`, `nmod:termination`, `nmod:existence`) and `plus:cancel`.
  The P19 `.gr` needs P17 and P04.
- **LPTP lib gcd**: `div/2` (`$(tmp)/gcd.thm`, generated; see P31).
- LPTP library: `$(lib)/nat/nat`, `$(lib)/list/list`.
- `p35_test.pl` loads `../P19/p19.pl` and `../P31/p31.pl`. P36 and P37 depend on this problem.

## Conventions

- Solutions should define the predicate specified in the problem description.
