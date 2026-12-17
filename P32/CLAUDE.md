# CLAUDE.md

## Project Overview

This is **P32** from the 99 Prolog Problems series. The task is to determine the greatest common divisor of two
positive integers with Euclid's algorithm.

## Problem Specification

- **Predicate**: `gcd/3` (helper `gcd_leq/3`). Both are the LPTP library predicates of `$(lib)/nat/gcd.pl`.
- **Goal**: `gcd(X,Y,G)` holds when `G` is the greatest common divisor of the Peano naturals `X` and `Y`.
- **Behavior**:
  - `gcd(36, 63, G)` -> `G = 9`

## Design notes

- Following "use predicates from the LPTP lib when available", the solution *is* the library `gcd/3`: Euclid's
  algorithm by subtraction, written with if-then-else.
  - `p32.pl` repeats it, together with `plus/3`, for testing.
  - `p32.gr` is therefore empty (a comment only), and the proofs load `$(lib)/nat/gcd.gr`.
- The library proves `gcd:types`, `gcd:(div)` (the result divides both arguments), `gcd:complete` (every common
  divisor divides the result) and `gcd:termination`. P32 adds:
  - `(div):antisymmetric`;
  - `gcd:existence`;
  - `gcd:uniqueness`;
  - `gcd:characterisation` (`gcd(x,y,d) <=>` `d` is a greatest common divisor in the divisibility order);
  - `gcd:commutative`, `gcd:zero` and `gcd:ground`.

## Language

- **Prolog** (ISO-compatible)

## Dependencies

- **LPTP lib gcd**: `needs_gr($(lib)/nat/gcd)`, `needs_thm($(tmp)/gcd)`. The library ships no `gcd.thm`.
  Generate it once by copying `lib/nat/gcd.pr` to `tmp/gcd.pr`, adding `:- thm_file($(tmp)/gcd).` and running
  LPTP on it (see P31).
- LPTP library: `$(lib)/nat/nat`.
- No dependency on other problems. P33 and P34 depend on this problem.

## Conventions

- Solutions should define the predicate specified in the problem description.
