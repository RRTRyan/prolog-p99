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
  list: the low half is built left-to-right and the high half right-to-left,
  so no `reverse/2` or `append/3` is needed.
- `gray(0, [[]])`, `gray(s(N), C) :- gray(N, C1), gray_next(C1, C, []).`
- Specification predicates in `p49.pl` mirror the verified properties:
  `nodup/1`, `diff1/2`, `all_adj/1`, and the proof helper
  `adj_boundary/2`, which records the join invariant between a
  difference list's input words and its open tail.

## Properties proved

`p49.pr`, LPTP `p49 o.k.`, no errors or warnings:

- Word list shape and length:
  - `gray:zero`: `gray(0,C) => C = [[]]`.
  - `gray:succ:shape`: `gray(s(N),C) => ex C1: gray(N,C1) &
    gray_next(C1,C,[])`.
  - `gray_next:list`, `gray:list`: results are proper lists.
  - `gray_next:words`, `gray:words`: every result word is a list and
    every word of `gray(N,C)` has length `N`.
  - `gray:length`: `gray(N,C) & member(W,C) => lh(W) = N`.
- Distinctness:
  - `nodup:list`, `nodup:cons`, `member:neq`, `bits:neq:same`,
    `bits:neq:diff`, `gray_next:member`, `gray_next:nodup`.
  - `gray:nodup`: `gray(N,C) => nodup(C)`.
- Adjacent single-bit difference:
  - `diff1:symmetric`, `diff1:zero_prefix`, `diff1:one_prefix`.
  - `all_adj:tail`, `all_adj:singleton`, `all_adj:cons`.
  - `gray_next:all_adj` using the `adj_boundary` join invariant.
  - `gray:all_adj`: `gray(N,C) => all_adj(C)`.

## Language

- Prolog ISO subset; no cut. The construction uses no library predicates;
  the specification predicates use only `\+` and `member/2`.

## Dependencies

- LPTP libraries `nat` and `list` in the proof.
- Tests load `[p49]` only.

## Conventions

- Solutions should define the predicate specified in the problem
  description.
