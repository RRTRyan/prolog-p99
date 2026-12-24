# CLAUDE.md

## Project Overview

**P48** of the 99 Prolog Problems: truth tables for logical expressions
with any number of variables (continuation of P47).

## Problem Specification

- `table(Vars, Expr, T)`: `T` is the truth value of `Expr` for an
  assignment of truth values to the variables listed in `Vars`;
  backtracking enumerates all rows.
- Printing is replaced by the result argument `T` (project convention).
- `assign(Vs)`: enumerates assignments of `true`/`fail` to `Vs`.

## Design notes

- `assign([])` and `assign([V|Vs]) :- truth(V), assign(Vs)`.
- `table(Vars, Expr, T) :- assign(Vars), expr(Expr, T)`.
- Expressions use P46's evaluator and P47's operators, so
  `table([A,B,C], A and (B or C) equ A and B or A and C, T)` works.

## Properties proved

`p48.pr`, LPTP `p48 o.k.`, no errors or warnings:

- `tbl:specification`: `table(Vs,E,T) <=> assign(Vs) & expr(E,T)`.
- `assign:types`: `assign(Vs) => list(Vs)`.
- `assign:termination`: `list(Vs) => terminates assign(Vs)`.
- `assign:truth`: `assign(Vs) => (all V: member(V,Vs) =>
  (V = true \/ V = fail))`.
- `assign:complete`: `list(Vs) & (all V: member(V,Vs) => truth(V)) =>
  assign(Vs)`.

(The lemma is named `tbl:...` because `table` is a reserved word in
LPTP's parser.)

## Dependencies

- P46 and P47 in tests and proofs (`$(tmp)/p46`, `$(tmp)/p47`).
- LPTP library `nat` and `list` (`member/2`, `list/1`).

## Conventions

- Prolog ISO subset; no cut.
