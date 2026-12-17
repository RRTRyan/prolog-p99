# CLAUDE.md

## Project Overview

This is **P40** from the 99 Prolog Problems series (Goldbach's conjecture). The task is to find two primes that
sum up to a given even number.

## Problem Specification

- **Predicate**: `goldbach/2` (helpers: `gb/3`, `prime_pair/2`)
- **Goal**: `goldbach(N,[P,Q])`: `P` and `Q` are primes with `P + Q = N`, and `P` is the smallest such prime.
- **Behavior**:
  - `goldbach(28, L)` -> `L = [5,23]`

## Design notes

- `gb(N,P,L)` tries `P, P+1, ...`. It computes `Q` with `plus(P,Q,N)` and stops (if-then-else) at the first
  `P` with `prime_pair(P,Q)`. When `P > N`, `plus` fails, so `gb` fails.
- The parity of `N` is not checked: odd `N` also succeed when `N-2` is prime.
- Theorems:
  - `goldbach:sound`: `L = [P,Q]`, `plus(P,Q,N)`, both prime, and minimality (no `C` in `[2,P)` gives a prime
    pair);
  - `goldbach:complete`: *if* some primes `C`, `D` have `C + D = N`, then `goldbach(N,_)` succeeds. Unconditional
    existence for even `N >= 4` **is** Goldbach's conjecture, which is open. It is tested for 4..100;
  - `goldbach:termination` (every `nat n`), `goldbach:uniqueness`, `goldbach:ground`.

## Language

- **Prolog** (ISO-compatible)

## Dependencies

- **P31**: `is_prime/1` (`is_prime:sound`, `is_prime:termination`) and `plus:leq:left`, `plus:move`,
  `less:succ:leq`.
- **P19**: `plus:cancel`. The `.gr` files of P19, P17 and P04 are needed.
- LPTP library: `$(lib)/nat/nat`, `$(lib)/nat/gcd` (`$(tmp)/gcd.thm`).
- `p40_test.pl` loads P19 and P31. P41 depends on this problem.

## Conventions

- Solutions should define the predicate specified in the problem description.
