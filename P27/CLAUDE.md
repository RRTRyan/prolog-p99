# CLAUDE.md

## Project Overview

This is **P27** from the 99 Prolog Problems series. The task is to group the elements of a set into disjoint subsets.

## Problem Specification

- **Predicates**: `group3/4` (part a), `group/3` (part b). Helper: `comb/4`. Specification helpers: `sizes/2`, `nsum/2`.
- **Goal**:
  - `group3(L,G1,G2,G3)` enumerates the ways to split 9 people into groups of 2, 3 and 4.
  - `group(L,Ns,Gs)` generalises this to any list of group sizes `Ns` (Peano naturals).
  - Group members are not permuted, but the order of the groups matters.
- **Behavior**:
  - `group3([aldo,beat,carla,david,evi,flip,gary,hugo,ida],G1,G2,G3)` -> `G1 = [aldo,beat], G2 = [carla,david,evi], G3 = [flip,gary,hugo,ida] ; ...`
  - `group([aldo,...,ida],[2,2,5],Gs)` -> `Gs = [[aldo,beat],[carla,david],[evi,flip,gary,hugo,ida]] ; ...`

## Design notes

- `comb(K,L,C,R)` picks a combination `C` of `K` elements, keeping their order in `L`, and returns the rest `R`.
  This avoids `\+ member`-based subtraction, so the proofs need no groundness conditions and work for lists with
  repeated elements.
- `group([],[],[])` requires every element to be used. So `group` fails unless the sizes add up to `lh(L)`.
- Main correctness:
  - `group:permutation`: the concatenation of the groups (P09's `concat/2`) is a permutation of `L`. The groups are
    disjoint and cover `L`.
  - `group:sizes`: the groups have the requested sizes.
  - `group:combination` / `comb:combination`: each group is a P26 combination, so its members are not permuted.
- `nsum/2` (sum of a list of naturals) states existence: `nsum(Ns, lh(L)) ⇒ ∃Gs`.
- `plus/3` is repeated in `p27.pl` for standalone testing. It is not in `p27.gr`. `my_length/2` comes from P04.

## Language

- **Prolog** (ISO-compatible)

## Dependencies

- **P26**: `combination/3`, `el/3` (`combination:cons`) for `comb:combination`.
- **P09**: `concat/2` (ground file only) for `group:permutation`.
- **P04**: `my_length/2` (`my_length:existence`, `my_length:lh:equal`) for `sizes/2`.
- These problems must be verified first. `p27_test.pl` loads P04 and P26.
- LPTP library: `$(lib)/nat/nat`, `$(lib)/list/list`, `$(lib)/list/permutation`.

## Conventions

- Solutions should define the predicate specified in the problem description.
