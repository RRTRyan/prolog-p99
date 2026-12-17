# CLAUDE.md

## Project Overview

This is **P25** from the 99 Prolog Problems series. The task is to generate a random permutation of the elements of a list.

## Problem Specification

- **Predicate**: `rnd_permu/3`
- **Goal**: `rnd_permu(L, Cs, P)`: `P` is a permutation of `L`. `Cs` is the list of random numbers (naturals) that
  drives the choice, as in P23.
- **Behavior**:
  - `rnd_permu([a,b,c,d,e,f], Cs, L)` -> e.g. `L = [b,a,d,c,e,f]` (for `Cs = [1,0,1,0,0,0]`)

## Design notes

- `rnd_permu(L,Cs,P) :- my_length(L,N), rnd_select(L,N,Cs,P).` This follows the hint: select all elements.
- `rnd_permu:permutation` states that the result is a library `permutation/2` of the input. It is derived from
  `rnd_select:permutation`, which gives `P ** Rest ~ L`, by showing `Rest = []` through a length argument.
- Randomness is an input (see P23). All theorems hold for every choice list.

## Language

- **Prolog** (ISO-compatible)

## Dependencies

- **P23**: `rnd_select/4` (`rnd_select:types`, `rnd_select:permutation`, `rnd_select:uniqueness`,
  `rnd_select:termination`, `rnd_select:existence`).
- **P04**: `my_length/2` (`my_length:types`, `my_length:lh:equal`, `my_length:uniqueness`,
  `my_length:termination:1`, `my_length:existence`).
- Ground files only: P20, P19, P17, P03. All of these must be verified first.
- LPTP library: `$(lib)/nat/nat`, `$(lib)/list/list`, `$(lib)/list/permutation`.

## Conventions

- Solutions should define the predicate specified in the problem description.
