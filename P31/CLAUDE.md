# CLAUDE.md

## Project Overview

This is **P31** from the 99 Prolog Problems series. The task is to determine whether a given natural number is prime.

## Problem Specification

- **Predicate**: `is_prime/1` (helper: `no_factor/2`)
- **Goal**: `is_prime(P)` succeeds when the Peano natural `P` is a prime.
- **Behavior**:
  - `is_prime(s(s(s(s(s(s(s(0))))))))` (7) -> `yes`

## Design notes

- Trial division: `no_factor(N,D)` checks that every `E` with `D =< E < N` leaves a non-zero remainder `nmod(N,E,s(_))`.
  It uses `nmod/3` from P19.
- The recursion is positive, with no `\+`. So `is_prime` fails on composites, and no groundness conditions are
  needed.
- The specification uses the library's divisibility predicate `div(x,y) <=> ex z: nat(z) & x @* z = y`, defined in
  `$(lib)/nat/gcd.pr`:
  - `is_prime:sound`: `is_prime(P) => nat(P) & 2 @=< P & (all d: 2 @=< d & d @< P => ~ div(d,P))`;
  - `is_prime:complete`: the converse.
- The link between `nmod` and `div` goes both ways: `nmod:div` (remainder 0 ⇒ divides) and `nmod:div:zero`
  (divides ⇒ remainder 0).

## Language

- **Prolog** (ISO-compatible)

## Dependencies

- **P19**: `nmod/3` (`nmod:types`, `nmod:spec`, `nmod:termination`, `nmod:existence`, and `plus:less`). P19's
  `.gr` also needs the `.gr` files of P17 and P04.
- **LPTP lib gcd**: `div/2` and `(div):minus`. The library ships no `gcd.thm`. Generate it once into
  `$(tmp)` by copying `lib/nat/gcd.pr` to `tmp/gcd.pr`, adding `:- thm_file($(tmp)/gcd).` and running LPTP on it.
- LPTP library: `$(lib)/nat/nat`, `$(lib)/list/list`.
- `p31_test.pl` loads `../P19/p19.pl`.

## Conventions

- Solutions should define the predicate specified in the problem description.
