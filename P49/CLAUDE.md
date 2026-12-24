# CLAUDE.md

## Project Overview

**P49** of the 99 Prolog Problems: Gray code.

## Problem Specification

- `gray(N, C)`: `C` is the `N`-bit Gray code, a list of `2^N` code
  words, each a list of `N` bits.
- Bits are the atoms `zero` and `one`; code words are lists of bits.
- Construction: `C(0) = ['']` and
  `C(n+1) = [0·w | w ∈ C(n)] ++ [1·w | w ∈ reverse(C(n))]`.

## Design notes

- `gray_next(Ws, C, Tail)` builds both halves at once with a difference
  list: the low half is built left-to-right, the high half right-to-left,
  so no `reverse/2` or `append/3` is needed.
- `gray(0, [[]])`, `gray(s(N), C) :- gray(N, C1), gray_next(C1, C, []).`

## Properties proved

`p49.pr`, LPTP `p49 o.k.`, no errors or warnings:

- `gray:zero`: `gray(0,C) => C = [[]]`.
- `gray:succ:shape`: `gray(s(N),C) => ex C1: gray(N,C1) &
  gray_next(C1,C,[])`.
- `gray_next:list`: `gray_next(Ws,C,Tail) & list(Tail) => list(C)`.
- `gray:list`: `gray(N,C) => list(C)`.

Further obligations (not proved): every word of `gray(N,C)` has length
`N`, and the words are pairwise distinct / adjacent words differ in one
bit.

## Language

- Prolog ISO subset; no cut. The construction uses no library predicates.

## Dependencies

- LPTP library `nat` in the proof.
- Tests load `[p49]` only.

## Conventions

- Solutions should define the predicate specified in the problem
  description.
