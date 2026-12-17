# CLAUDE.md

## Project Overview

This is **P39** from the 99 Prolog Problems series. The task is to construct the list of all prime numbers in a
given range.

## Problem Specification

- **Predicate**: `prime_list/3` (helper: `filter_primes/2`)
- **Goal**: `prime_list(A,B,L)`: `L` is the ascending list of the primes `P` with `A =< P =< B`.
- **Behavior**:
  - `prime_list(10, 40, L)` -> `L = [11,13,17,19,23,29,31,37]`
  - When `A > B`, it fails (inherited from P22's `range/3`).

## Design notes

- `prime_list(A,B,L) :- range(A,B,R), filter_primes(R,L).` uses P22's `range/3`. `filter_primes` keeps the
  primes with an if-then-else on `is_prime` (P31).
- Theorems:
  - `prime_list:member`: `member(x,L) <=> A =< x & x =< B & is_prime(x)`;
  - `filter_primes:member`: `member(y,L) <=> member(y,R) & is_prime(y)`;
  - types, ground, termination (`nat a & nat b`), existence (`nat b & a =< b`) and uniqueness.

## Language

- **Prolog** (ISO-compatible)

## Dependencies

- **P22**: `range/3` (`range:types/member/ground/termination/uniqueness/existence`).
- **P31**: `is_prime/1` (`is_prime:termination`). The P31 `.gr` needs P19, P17 and P04.
- LPTP library: `$(lib)/nat/nat`, `$(lib)/list/list`, `$(lib)/nat/gcd` (`$(tmp)/gcd.thm`).
- `p39_test.pl` loads P22, P19 and P31. P40 and P41 depend on this problem only through P31.

## Conventions

- Solutions should define the predicate specified in the problem description.
