# CLAUDE.md

## Project Overview

P93 from the 99 Prolog Problems: insert arithmetic operators and
parentheses into a list of integers so that the result is a correct
equation.  Signed integers are represented as `i(P,N)`, denoting `P - N`
with Peano natural components.

## Problem Specification

Main predicates:

- `equation(Ns, Eq)` -- an equation in either orientation.
- `equation_last(Ns, eq(E,Last))` -- expression over all but the last
  number equals the last number.
- `equation_first(Ns, eq(First,E))` -- the first number equals an
  expression over all remaining numbers.
- `exprs(Ns,E)`, `ieval(E,V)`, `apply(Op,A,B,C)` -- expression
  generation, evaluation and arithmetic.
- `split_last/3`, `split/3`, `nonempty/1` -- list decomposition.
- `sint/1`, `ieq/2`, `iadd/3`, `ineg/2`, `isub/3`, `imul/3`, `idiv/3`
  -- signed integer representation and arithmetic.

The two orientations cover both statement examples:
`2-3+5+7 = 11` and `2 = (3*5+7)/11`.

## Proofs (`p93.pr`)

The 15 verified lemmas cover:

- signed-integer types, groundness and termination;
- operator-table and nonempty-list termination;
- `split_last/3` append correctness and termination;
- `split/3` append decomposition and termination;
- `ineg`, `ieq` and `iadd` termination;
- exact completion decomposition of `equation_last`, `equation_first`,
  and the two-clause `equation/2` case split.

The proof deliberately does not claim full termination of the
expression generator or truncated division: those predicates contain
large search/arithmetic loops beyond the obligations selected for this
module.  Every lemma present in `p93.pr` is closed; there are no
`by gap` placeholders.

## Dependencies

- LPTP `nat` library.
- LPTP `list` library.
- No dependency on another Pxx problem.

## Conventions

Pure ISO Prolog, no cut.  Library predicates are repeated at the bottom
of `p93.pl` for standalone tests and omitted from `p93.gr`.
