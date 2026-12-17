# CLAUDE.md

## Project Overview

This is **P23** from the 99 Prolog Problems series. The task is to extract a given number of randomly selected elements
from a list.

## Problem Specification

- **Predicate**: `rnd_select/4`
- **Goal**: `rnd_select(L, N, Cs, R)`: `R` holds `N` elements selected from `L` without repetition (as a multiset).
  `Cs` is the list of random numbers (naturals) that drive the selection.
- **Behavior**:
  - `rnd_select([a,b,c,d,e,f,g,h], 3, [4,3,0], R)` -> `R = [e,d,a]` (choices as Peano numerals)

## Design notes

- **Randomness.** `random/2` is not allowed (ISO only, no other built-ins), so the random numbers are an explicit
  input. A caller supplies them, for example from `random_between/3` in the test file. All properties hold for
  **every** choice list. The proofs never depend on how the numbers were chosen.
- Each choice `C` selects position `(C mod Len) + 1` of the remaining list, with `nmod/3` from P19, and removes it
  with `remove_at/4` from P20, as the hint suggests. Extra choices are ignored.
- The second clause has head `[Y|Ys]`, so `nmod` is never called with `Len = 0`, where it would loop.
- Main correctness: `rnd_select:permutation`, which states that `R ** Rest` is a permutation of `L` for some `Rest`.
  It is proved with the library `permutation/2` and the new link `remove_at:delete`.

## Language

- **Prolog** (ISO-compatible)

## Dependencies

- **P20**: `remove_at/4` (`remove_at:types`, `remove_at:ground`, `remove_at:uniqueness`, `remove_at:termination:1`,
  `remove_at:existence`). P20 loads **P03** (`needs_gr` only).
- **P19**: `nmod/3` (`nmod:less`, `nmod:uniqueness`, `nmod:termination`, `nmod:existence`). P19's `.gr` also
  needs **P17** (`needs_gr` only).
- **P04**: `my_length/2` (`my_length:types`, `my_length:uniqueness`, `my_length:termination:1`,
  `my_length:existence`, `my_length:lh:equal`).
- These problems must be verified first. `p23_test.pl` loads P04, P17, P19, P03 and P20.
- LPTP library: `$(lib)/nat/nat` (`nat_list/1`), `$(lib)/list/list`, `$(lib)/list/permutation`
  (`permutation/2`, `delete/3`).
- P24 and P25 depend on this problem.

## Conventions

- Solutions should define the predicate specified in the problem description.
