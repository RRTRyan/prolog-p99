# CLAUDE.md

## Project Overview

**P47** of the 99 Prolog Problems: truth tables for logical expressions
written with operators (continuation of P46).

## Problem Specification

- Define `and/2`, `or/2`, `nand/2`, `nor/2`, `xor/2`, `impl/2`, `equ/2`
  and `not/1` as operators with Java-like precedence, so expressions such
  as `A and (A or not B)` can be written naturally.
- `not/1` is defined here; the other connectives and the evaluator
  `expr/2` come from P46.

## Design notes

- Operators: `not` (prefix, 200), `and` (300), `or` (400), `impl` (500),
  `equ` (600), all right-associative binary except `not`.
- `not(A) :- expr(A, TA), not_t(TA, true).`
- Expressions are P46 expressions; `expr/2` was extended with a `not`
  constructor in P46 so that `not B` can appear inside expressions.

## Properties proved

`p47.pr`, LPTP `p47 o.k.`, no errors or warnings:

- `not_t:true`: `not_t(A,true) => A = fail`.
- `not:specification`: `not(A) <=> expr(A,fail)`.
- `not_t:exhaustive`: `not_t(A,T) => (A = true & T = fail) \/
  (A = fail & T = true)`.

## Dependencies

- P46 (`../P46/p46.pl` in tests; `$(tmp)/p46` in proofs) for
  `expr/2`, the connectives and `not_t/2`.
- LPTP library `nat`.

## Conventions

- Prolog ISO subset; no cut.
