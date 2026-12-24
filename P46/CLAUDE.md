# CLAUDE.md

## Project Overview

This is **P46** from the 99 Prolog Problems series: truth tables for
logical expressions.

## Problem Specification

- **Predicates**: `and/2`, `or/2`, `nand/2`, `nor/2`, `xor/2`, `impl/2`,
  `equ/2` (each succeeds iff the corresponding operation is true),
  `expr/2` (evaluates an expression to a truth value), `table/4`.
- **Truth values**: `true` and `fail`.
- **Expressions**: `true`, `fail`, `var(V)` (a truth value variable),
  and `and(E1,E2)`, `or(E1,E2)`, `nand(E1,E2)`, `nor(E1,E2)`,
  `xor(E1,E2)`, `impl(E1,E2)`, `equ(E1,E2)`.
- **`table(A, B, Expr, T)`**: `T` is the truth value of `Expr` when the
  variables `A` and `B` range over `true`/`fail`; backtracking enumerates
  the four rows. Printing is replaced by the result argument `T`
  (project convention; LPTP proofs contain no I/O).

## Design notes

- `expr(E, T)` is a first-order evaluator: one clause per expression
  constructor. Connectives are evaluated by truth-table predicates
  (`and_t/3`, `or_t/3`, `nand_t/3`, `nor_t/3`, `xor_t/3`, `impl_t/3`,
  `equ_t/3`); `nand_t`/`nor_t` are defined from `and_t`/`or_t` and
  `not_t`.
- `and/2` (etc.) succeeds exactly when the operation on the evaluated
  operands is `true`.
- No `call/1` is used: operands are logical expressions, not arbitrary
  Prolog goals. This keeps the program in the allowed ISO subset and
  makes it amenable to LPTP (which rejects variable goals).

## Properties proved

All proofs are in `p46.pr`; LPTP reports `p46 o.k.` with no errors or
warnings.

- `truth:exhaustive`: `truth(T)` implies `T = true \/ T = fail`.
- `and:specification`: `and(A,B) <=> expr(A,true) & expr(B,true)`.
- `or:specification`: `or(A,B) <=> ex [TA,TB]: expr(A,TA) &
  expr(B,TB) & or_t(TA,TB,true)`.
- `not_t:types`, `and_t:types`, `or_t:types`, `xor_t:types`,
  `impl_t:types`, `equ_t:types`, `nand_t:types`, `nor_t:types`: every
  truth-table predicate returns a truth value.
- `expr:types`: `expr(E,T) => truth(T)`.
- `truth_table:specification`: `table(A,B,E,T) <=>
  truth(A) & truth(B) & expr(E,T)` (named `truth_table` because `table`
  is reserved).
- `not_t:functional` ... `nor_t:functional`: each truth-table predicate
  determines its result.
- `expr:uniqueness`: `expr(E,T1) & expr(E,T2) & gr(E) => T1 = T2`.

The evaluator is thus typed, functional on ground expressions, and the
truth-table relation is fully specified.

## Language

- **Prolog** (ISO-compatible). No cut; only `=`, `\+`, if-then-else in
  the program.
- Truth values are the constants `true` and `fail`.

## Dependencies

- LPTP library: `$(lib)/nat/nat` (only for the proof environment).
- Standalone tests load `[p46]` only.

## Conventions

- Solutions should define the predicate specified in the problem
  description.
