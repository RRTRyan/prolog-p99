# CLAUDE.md

## Project Overview

This is **P19** from the 99 Prolog Problems series. The task is to rotate a list N places to the left.

## Problem Specification

- **Predicate**: `rotate/3` (helpers: `shift/3`, `nmod/3`)
- **Goal**: `rotate(L, N, R)`: `R` is `L` rotated `N` places to the left. `N` is an integer in the LPTP form: a Peano
  natural, or `-s(M)` for a negative number (a negative `N` rotates to the right).
- **Behavior**:
  - `rotate([a,b,c,d,e,f,g,h], s(s(s(0))), X)` -> `X = [d,e,f,g,h,a,b,c]`
  - `rotate([a,b,c,d,e,f,g,h], -s(s(0)), X)` -> `X = [g,h,a,b,c,d,e,f]`

## Design notes

- Follows the hint: `my_length` (P04) gives `Len`, `shift(N,Len,K)` gives `K = N mod Len`, `split` (P17) cuts
  `L = A ** B` with `lh(A) = K`, and `append(B,A,R)`.
- `nmod/3` computes the remainder by repeated subtraction with the library `@<`, `@=<` and `plus/3`. Its termination
  and existence use the length-bound pattern on `N`.
- `rotate([],N,[])` is a separate clause, so `nmod` is never called with `Len = 0`.
- `nat/1`, `plus/3` and `append/3` are repeated in `p19.pl` for standalone testing. They come from the LPTP library and
  are not in `p19.gr`. `@<` and `@=<` are the LPTP nat order. On ground Peano numerals they agree with SWI's
  standard order of terms, so the program runs unchanged.

## Language

- **Prolog** (ISO-compatible)

## Dependencies

- **P17**: `split/4` (`split:append`, `split:lh`, `split:types`, `split:list`, `split:ground`, `split:uniqueness`,
  `split:termination:2`, `split:existence`).
- **P04**: `my_length/2` (`my_length:types`, `my_length:lh:equal`, `my_length:uniqueness`, `my_length:termination:1`,
  `my_length:existence`).
- P04 and P17 must be verified first. `p19_test.pl` loads `../P04/p04.pl` and `../P17/p17.pl`.
- LPTP library: `$(lib)/nat/nat`, `$(lib)/nat/int` (`int/1`), `$(lib)/list/list`.

## Conventions

- Solutions should define the predicate specified in the problem description.
