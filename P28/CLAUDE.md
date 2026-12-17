# CLAUDE.md

## Project Overview

This is **P28** from the 99 Prolog Problems series. The task is to sort a list of lists by the length of the sublists (a),
and by the frequency of that length (b).

## Problem Specification

- **Predicates**: `lsort/2` (a), `lfsort/2` (b).
  - Helpers: `linsert/3`, `fsort/3`, `finsert/4`, `lfreq/3`, `bump/4`.
  - Specification helpers: `lists/1`, `lsorted/1`, `fsorted/2`.
- **Behavior**:
  - `lsort([[a,b,c],[d,e],[f,g,h],[d,e],[i,j,k,l],[m,n],[o]],L)` -> `L = [[o],[d,e],[d,e],[m,n],[a,b,c],[f,g,h],[i,j,k,l]]`
  - `lfsort([[a,b,c],[d,e],[f,g,h],[d,e],[i,j,k,l],[m,n],[o]],L)` -> `L = [[i,j,k,l],[o],[a,b,c],[f,g,h],[d,e],[d,e],[m,n]]`

## Design notes

- Both sorts are stable insertion sorts on a natural-number key, compared with the library `@=<` / `@<`:
  - `lsort` uses the key `my_length(X,N)` (P04);
  - `lfsort` uses the key `lfreq(X,A,F)`, the number of lists in the input `A` with the same length as `X`.
    `bump/4` adds one when the lengths are equal.
- No `\+` and no built-in `sort` or `msort`. Exclusive clauses (`N @=< M` vs `M @< N`) make the sorts deterministic.
- The proofs for the two sorts are **generated from one template**, with key-specific lemma names substituted in. The
  scratchpad template is not kept, and `p28.pr` holds the expanded result.
- Main correctness:
  - `lsort:permutation`, `lsort:sorted` (`lsorted(S)`);
  - `lfsort:permutation`, `lfsort:sorted` (`fsorted(L,S)`);
  - permutation means the library `permutation/2`.
- `lists(L)` ("every element is a list") is the precondition for termination and existence.
- `list/1` is repeated in `p28.pl` for standalone testing. It is not in `p28.gr`.
- `@<` and `@=<` are the LPTP nat order. On ground Peano numerals they coincide with SWI's standard order.

## Language

- **Prolog** (ISO-compatible)

## Dependencies

- **P04**: `my_length/2` (`my_length:types`, `my_length:uniqueness`, `my_length:termination:1`,
  `my_length:existence`). P04 must be verified first. `p28_test.pl` loads `../P04/p04.pl`.
- LPTP library: `$(lib)/nat/nat`, `$(lib)/list/list`, `$(lib)/list/permutation`.

## Conventions

- Solutions should define the predicate specified in the problem description.
