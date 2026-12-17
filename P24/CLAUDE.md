# CLAUDE.md

## Project Overview

This is **P24** from the 99 Prolog Problems series. The task is Lotto: draw N different random numbers from the set 1..M.

## Problem Specification

- **Predicate**: `lotto/4` (specification helper: `nodup/1`)
- **Goal**: `lotto(N, M, Cs, L)`: `L` holds `N` different numbers from `1..M` (Peano naturals). `Cs` is the list of
  random numbers that drives the drawing, as in P23.
- **Behavior**:
  - `lotto(6, 49, Cs, L)` -> e.g. `L = [23,1,17,33,21,37]` for a suitable `Cs`

## Design notes

- `lotto(N,M,Cs,L) :- range(s(0),M,R), rnd_select(R,N,Cs,L).` This follows the hint (P22 + P23).
- `nodup/1` ("no element occurs twice", using `\+ member`) is a specification predicate. `lotto:nodup` proves that
  the numbers drawn are different. It combines `range:nodup` (the range is strictly increasing) and `rnd_select:nodup`
  (selection keeps duplicate-freeness).
- Randomness is an input (see P23). All theorems hold for every choice list.
- `member/2` is repeated in `p24.pl` for standalone testing. It is not in `p24.gr`.

## Language

- **Prolog** (ISO-compatible)

## Dependencies

- **P22**: `range/3`, `seq/3` (`range:types`, `range:member`, `range:lh`, `range:ground`, `range:uniqueness`,
  `range:termination`, `range:existence`, `seq:types`, `seq:member:sound`).
- **P23**: `rnd_select/4` (`rnd_select:types`, `rnd_select:member`, `rnd_select:ground`, `rnd_select:uniqueness`,
  `rnd_select:termination`, `rnd_select:existence`).
- **P20**: `remove_at/4` (`remove_at:append`). Ground files only: P19, P17, P04, P03.
- All of these must be verified first. `p24_test.pl` loads them in dependency order.
- LPTP library: `$(lib)/nat/nat`, `$(lib)/list/list`, `$(lib)/list/permutation`.

## Conventions

- Solutions should define the predicate specified in the problem description.
