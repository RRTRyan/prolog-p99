# CLAUDE.md

## Project Overview

This is **P02** from the 99 Prolog Problems series. The task is to find the last but one element of a list.

## Problem Specification

- **Predicate**: `my_last_but_one/2`
- **Goal**: Unify the first argument with the last but one element of the given list.
- **Behavior**:
  - `my_last_but_one(X, [a,b,c,d])` -> `X = c`
  - `my_last_but_one(X, [a])` -> `no` (fails -- a singleton has no last but one element)
  - `my_last_but_one(X, [])` -> `no`

## Language

- **Prolog** (ISO-compatible)

## Dependencies

- LPTP library only: `$(lib)/list/list` (`list/1`, `member/2`, `append/3`).
- No dependency on other problems.

## Conventions

- Solutions should define the predicate specified in the problem description.
