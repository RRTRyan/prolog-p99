# CLAUDE.md

## Project Overview

This is **P38** from the 99 Prolog Problems series. The task is to compare the two methods of calculating Euler's
totient function (P34 and P37).

## Problem Specification

- **Predicate**: `phi_agree/2`
- **Goal**: `phi_agree(N,Phi)` succeeds when both `totient_phi(N,Phi)` (P34) and `totient_phi_2(N,Phi)` (P37)
  hold, i.e. the two methods agree on `N`.
- **Behavior**: the original problem asks to compare the number of logical inferences for `phi(10090)`. The test
  does this for 1090, because 10090 is too slow in Peano arithmetic. It measures 2,021,173 inferences for P34
  against 38,366 for P37.

## Design notes

- P38 is a benchmark, not a specification. What can be verified:
  - `phi_agree:characterisation`: `phi_agree(n,p1) <=> p1 = p2`, given P34's `p1` and P37's `p2`;
  - `phi_agree:prime`: the methods agree on every prime (both give `p-1`);
  - termination for `nat n`, and uniqueness.
- **Not proved:** agreement for every `n >= 1`. It needs the multiplicativity of phi (Chinese remainder theorem),
  which is a large development of its own. It is tested on 1..60.

## Language

- **Prolog** (ISO-compatible)

## Dependencies

- **P34** (`totient_phi:prime`, `totient_phi:termination`, `totient_phi:uniqueness`) and **P37**
  (`totient_phi_2:prime`, `totient_phi_2:termination`, `totient_phi_2:uniqueness`).
- The `.gr` files of everything below them: P04, P09, P10, P17, P19, P31, P33, P35, P36, and the library gcd.
- `p38_test.pl` loads P04, P09, P10, P19, P31–P37.

## Conventions

- Solutions should define the predicate specified in the problem description.
