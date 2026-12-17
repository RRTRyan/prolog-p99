# CLAUDE.md

## Project Overview

This is **P37** from the 99 Prolog Problems series. The task is to calculate Euler's totient function phi(m) in an
improved way, from the prime factorization.

## Problem Specification

- **Predicate**: `totient_phi_2/2` (helpers: `phi_prod/2`, `power/3`; specification predicate: `ppairs/1`)
- **Goal**: with the factorization `[[p1,m1],[p2,m2],...]` of `M` (P36),
  `phi(M) = (p1-1)*p1^(m1-1) * (p2-1)*p2^(m2-1) * ...`.
- **Behavior**:
  - `totient_phi_2(10, Phi)` -> `Phi = 4`

## Design notes

- `phi_prod([[s(P0),s(M0)]|L],Phi)` computes `P0 * s(P0)^M0 * phi_prod(L)`, with `power/3` and the library
  `times/3`. Matching on `s(_)` in the head uses the fact that primes and multiplicities are positive.
- `ppairs/1` (specification) states that a list consists of positive pairs. `prime_factors_mult:ppairs` proves
  that P36's output satisfies it, using P36's `encode:positive` and the new `encode:nat`.
- Proved:
  - types, ground, termination, existence and uniqueness;
  - `totient_phi_2:prime`: `phi(p) = p-1`, via `prime_factors_mult(p,[[p,1]])`. This agrees with P34's
    `totient_phi:prime`.
- Equality with P34's `totient_phi` for *all* `N` needs multiplicativity of phi (the Chinese remainder theorem).
  It is not proved; it is checked in tests on 1..60 (see P38).

## Language

- **Prolog** (ISO-compatible)

## Dependencies

- **P36**: `prime_factors_mult/2`, `swap/2` (`encode:positive`, `decode:member`, `prime_factors_mult:*`).
- **P35**: `prime_factors/2`, `sdiv/3`, `quot/3` (`sdiv:two`, `sdiv:prime`, `quot:existence`, `prime_factors:*`).
- **P34**: `(div):leq`. **P31**: `is_prime/1`. **P10**/**P09**/**P04**: `encode`, `pack`/`transfer`, `my_length`.
  **P19**/**P17** for the `.gr` files.
- LPTP library: `$(lib)/nat/nat`, `$(lib)/list/list`, `$(lib)/nat/gcd` (`$(tmp)/gcd.thm`).

## Conventions

- Solutions should define the predicate specified in the problem description.
