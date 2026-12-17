# CLAUDE.md

## Project Overview

This is **P06** from the 99 Prolog Problems series. The task is to find out whether a list is a palindrome.

## Problem Specification

- **Predicate**: `palindrome/1`
- **Goal**: `palindrome(L)` succeeds when `L` reads the same forward and backward.
- **Behavior**:
  - `palindrome([x,a,m,a,x])` -> `yes`
  - `palindrome([a,b])` -> `no`

## Language

- **Prolog** (ISO-compatible)

## Dependencies

- **P05**: `palindrome(L) :- my_reverse(L, L).` uses `my_reverse/2` from P05.
  `p06.pr` declares `needs_gr`/`needs_thm` for `$(tmp)/p05`, and for `$(tmp)/p04`, which P05 depends on.
  P04 and P05 must be verified first.
- `p06.pl` contains only `palindrome/1`. `p06_test.pl` loads `../P05/p05.pl` before it.
- LPTP library: `$(lib)/nat/nat`, `$(lib)/list/list`, `$(lib)/list/permutation`, `$(lib)/list/reverse`.

## Conventions

- Solutions should define the predicate specified in the problem description.
