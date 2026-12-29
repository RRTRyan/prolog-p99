# P93 Experiment Report: Arithmetic Puzzle

## Problem statement

Given a list of integers, insert `+`, `-`, `*`, `/` and parentheses so
that the resulting equality is true.  The statement gives examples such
as `2-3+5+7 = 11` and `2 = (3*5+7)/11`.

## Prolog code summary

Signed integers use the difference representation `i(P,N)`, meaning
`P-N`.  This keeps addition, negation, subtraction and multiplication
inside Peano arithmetic.  Division normalises the two components and
uses a small remainder/quotient loop.

Expressions are `n(I)` leaves or `op(L,Op,R)` binary nodes.  `exprs/2`
enumerates every binary parenthesisation and operator choice by splitting
the input list into two nonempty pieces.  `equation_last/2` treats the
last input number as the right-hand side; `equation_first/2` treats the
first number as the right-hand value, covering the reversed example.

## Properties proved

| Lemma | Property | Technique |
|---|---|---|
| `sint:types` | `sint(I)` exposes natural components | completion |
| `sint:ground` | signed integers are ground when their components are natural | existential elimination |
| `sint:termination` | natural components terminate `sint/1` | conjunction termination |
| `op_choice:termination` | finite operator table terminates | completion |
| `nonempty:termination` | nonempty-list test terminates on lists | list induction |
| `split_last:append` | `split_last(Ns,Ps,X)` implies `append(Ps,[X],Ns)` | success induction |
| `split_last:termination` | list input terminates `split_last/3` | list induction |
| `split:append` | `split(Ns,L,R)` implies `append(L,R,Ns)` | completion |
| `split:termination` | list input terminates `split/3` | append termination and nested conjunction |
| `ineg:termination` | negation is a finite fact | completion |
| `ieq:termination` | cross-sum equality terminates on natural components | nested conjunction |
| `iadd:termination` | signed addition terminates on natural components | nested conjunction |
| `equation_last:search` | successful last-RHS equations expose all four semantic stages | completion |
| `equation_first:search` | successful first-RHS equations expose all four semantic stages | completion |
| `equation:cases` | every equation uses one of the two orientations | two-clause completion |

All 15 lemmas verify with no `LPTP-Error`, `ERROR:`, `LPTP-Warning`, or
`by gap`.

## Statistics

- `p93.pl`: 208 lines
- `p93.gr`: 228 lines
- `p93.pr`: 244 lines
- `p93_test.pl`: 143 lines
- Lemmas: 15
- Runtime checks: 42, all passing
- Proof-to-code ratio: `244 / (208 + 228) ≈ 0.56`

The statement list `[2,3,5,7,11]` produces 19 derivations in the current
generator, including both equation orientations.

## Difficulties and lessons learned

- The original proof file ended in an unfinished `...` placeholder and
  had parenthesis errors in long arithmetic termination proofs.  The
  replacement proof keeps the arithmetic lemmas small and closes every
  stated obligation.
- Body-only variables in a conjunction need an explicit universal step
  such as `all s: terminates (...)` before `terminates P by completion`.
- Equality does not rewrite predicate arguments.  The proof therefore
  states arithmetic goals directly with the component terms used by the
  clause.
- Supporting only the last number as RHS misses the statement's reversed
  example.  Adding `equation_first/2` and a two-clause `equation/2`
  preserves the old search while covering both orientations.
