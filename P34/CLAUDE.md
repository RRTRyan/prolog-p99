# CLAUDE.md

## Project Overview

This is **P34** from the 99 Prolog Problems series. The task is to calculate Euler's totient function phi(m).

## Problem Specification

- **Predicate**: `totient_phi/2` (helper: `count_coprime/3`)
- **Goal**: `totient_phi(M,Phi)`: `Phi` is the number of `R` with `1 =< R =< M` that are coprime to `M`. Note that
  `phi(1) = 1`.
- **Behavior**:
  - `totient_phi(10, Phi)` -> `Phi = 4`

## Design notes

- `count_coprime(K,M,C)` counts `R ∈ 1..K` with `coprime(R,M)`, using if-then-else to decide whether to count `K`.
  `totient_phi(M,Phi) :- count_coprime(M,M,Phi).`
- Proofs:
  - the standard properties: types, ground, termination, existence, uniqueness;
  - the bound `phi(m) =< m`;
  - the functional-correctness theorem `totient_phi:prime`: `is_prime(p) => phi(p) = p-1`, linking P31, P32 and P33.

## Language

- **Prolog** (ISO-compatible)

## Dependencies

- **P33**: `coprime/2` (`coprime:termination`, `coprime:characterisation`).
- **P32**: `(div):reflexive`; `gcd/3` comes from the library (`$(lib)/nat/gcd`, `$(tmp)/gcd.thm`).
- **P31**: `is_prime/1` and `is_prime:sound`, plus `plus:leq:left`. P31's `.gr` files need P19, P17 and P04.
- `p34_test.pl` loads P19, P31, P32 and P33 (and silences the `plus/3` redefinition warning).

## Conventions

- Solutions should define the predicate specified in the problem description.
