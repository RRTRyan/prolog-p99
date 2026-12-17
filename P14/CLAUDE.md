# CLAUDE.md

## Project Overview

This is **P14** from the 99 Prolog Problems series. The task is to duplicate the elements of a list.

## Problem Specification

- **Predicate**: `dupli/2`
- **Goal**: Each element of the list appears twice, in order.
- **Behavior**:
  - `dupli([a,b,c,c,d], X)` -> `X = [a,a,b,b,c,c,c,c,d,d]`

## Design notes

- `dupli` is a bijection between lists and "doubled" lists. Termination and uniqueness are proved in both modes
  (`dupli(+,-)` and `dupli(-,+)`).

## Language

- **Prolog** (ISO-compatible)

## Dependencies

- LPTP library only: `$(lib)/nat/nat` (`plus:zero`, `plus:successor`), `$(lib)/list/list` (`lh:*`, `member/2`).
- No dependency on other problems. P15 generalises this problem.

## Conventions

- Solutions should define the predicate specified in the problem description.
