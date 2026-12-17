# CLAUDE.md

## Project Overview

This is **P33** from the 99 Prolog Problems series. The task is to determine whether two natural numbers are coprime.

## Problem Specification

- **Predicate**: `coprime/2`
- **Goal**: `coprime(X,Y)` succeeds when the greatest common divisor of `X` and `Y` is 1.
- **Behavior**:
  - `coprime(35, 64)` -> `yes`

## Design notes

- `coprime(X,Y) :- gcd(X,Y,s(0)).` uses the library `gcd/3` (see P32).
- `coprime:characterisation`: for naturals, `coprime(x,y)` holds exactly when every common divisor `e` equals 1.
- The predicate has no output argument, so groundness, uniqueness and existence do not apply. The characterisation
  plays the role of existence (it says exactly when `coprime` succeeds).

## Language

- **Prolog** (ISO-compatible)

## Dependencies

- **P32**: `needs_thm($(tmp)/p32)` for `gcd:characterisation`, `gcd:commutative` and `times:one:inverse`.
- **LPTP lib gcd**: `needs_gr($(lib)/nat/gcd)`, `needs_thm($(tmp)/gcd)` (generated; see P31).
- `p33_test.pl` loads `../P32/p32.pl`.

## Conventions

- Solutions should define the predicate specified in the problem description.
