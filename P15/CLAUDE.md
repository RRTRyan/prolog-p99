# CLAUDE.md

## Project Overview

This is **P15** from the 99 Prolog Problems series. The task is to duplicate the elements of a list a given number of times.

## Problem Specification

- **Predicate**: `dupli/3` (helper: `copies/4`)
- **Goal**: Each element of the list appears `N` times, in order (`N` is a Peano natural).
- **Behavior**:
  - `dupli([a,b,c], s(s(s(0))), X)` -> `X = [a,a,a,b,b,b,c,c,c]`
  - `dupli(X, s(s(s(0))), Y)` enumerates lists of every length:
    `X = [], Y = []`, `X = [A], Y = [A,A,A]`, `X = [A,B], Y = [A,A,A,B,B,B]`, ... (infinitely many answers)

## Design notes

- `copies(N,X,Zs,Ys)`: `Ys` is `N` copies of `X` followed by `Zs`. This is a difference-list style that needs no `append/3`.
- `copies` is called before the recursive `dupli` call, so the predicate terminates in mode `(+,+,-)`
  (`list(L) & nat(N)`) and in mode `(-,s(_),+)` (`list(R)`). In mode `(-,0,+)` it does not terminate
  (`dupli(L,0,[])` has infinitely many solutions).
- Lemma names use the prefix `dupli3:` to tell them apart from P14's `dupli/2` lemmas.

## Language

- **Prolog** (ISO-compatible)

## Dependencies

- **P14**: `dupli/2` (`needs_gr`/`needs_thm` `$(tmp)/p14`) for the link theorem `dupli3:dupli2`. P14 must be verified first.
  `p15_test.pl` loads `../P14/p14.pl`.
- LPTP library: `$(lib)/nat/nat` (`@+`, `@*`, `plus:*`, `times:*`, `leq:*`), `$(lib)/list/list` (`lh:*`, `append:*`).

## Conventions

- Solutions should define the predicate specified in the problem description.
