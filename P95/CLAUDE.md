# CLAUDE.md

## Project Overview

This is **P95** from the 99 Prolog Problems series: render a non-negative
integer in English digit words (for example 175 as one-seven-five).

## Problem Specification

- **Predicates**:
  - `full_words(N, Ws)` -- `Ws` is the list of English digit words for the
    non-negative Peano integer `N`, most significant digit first;
  - `digit(N, D, Q)` -- `D` is the least significant decimal digit word of
    the positive Peano integer `N`, and `Q` is the Peano quotient `N div 10`;
  - `words_acc(Q, Acc, Ws)` -- accumulate the words of `Q` on the front of
    `Acc`, yielding the full word list `Ws`;
  - `word(W)` -- `W` is one of the ten English digit words;
  - `word_value(W, V)` -- `V` is the Peano value of the digit word `W`.
- **Representation**: Peano naturals (`0`, `s(0)`, ...) and lists of digit
  words.  The printing predicate of the original statement is represented
  relationally by the output list of `full_words/2`.
- **Behavior**:
  - `full_words(0, [zero])` succeeds;
  - `full_words(175, [one, seven, five])` succeeds;
  - `full_words(1000, [one, zero, zero, zero])` succeeds;
  - a wrong word list fails.

## Design notes

- `digit/3` has ten base clauses for `0..9` and one recursive clause
  `digit(s^10(N), D, s(Q)) :- digit(N, D, Q)`, which strips one decimal
  digit and divides the rest by ten.
- `words_acc/3` repeatedly applies `digit/3` to the quotient and prepends
  each newly found word to an accumulator.  Prepending reverses the
  least-significant-first discovery order into the required
  most-significant-first list.
- `full_words/2` handles zero separately and otherwise starts
  `words_acc/3` with the least significant word already in the
  accumulator.
- `word/1` and `word_value/2` are the finite word vocabulary and its
  valuation; they make the correctness invariant of `digit/3` expressible
  without a separate numeric conversion predicate.
- The program is pure ISO Prolog: no cut and no non-ISO built-ins.

## Proofs (`p95.pr`)

- `word_value:types`, `word_value:word`, `word_value:ground`,
  `word_value:termination`, `word_value:uniqueness`,
  `word_value:existence` -- basic properties of the ten-word vocabulary,
  by completion/cases.
- `digit:word` -- every digit answer has a word digit and a natural
  quotient (strengthened induction).
- `digit:nat` -- every digit input is a natural (induction).
- `digit:termination` -- `nat(N)` implies `digit/3` terminates (strengthened
  10-fold induction).
- `digit:correct` -- `digit(N,D,Q) & word_value(D,V) => N = V + 10 * Q`
  (strengthened induction with arithmetic library lemmas).

All ten lemmas are verified: `p95 o.k.` with no errors or warnings.

## Language

- **Prolog** (ISO-compatible; `=`, `\+`, if-then-else allowed, no cut)

## Dependencies

- LPTP library: `$(lib)/nat/nat` (Peano naturals, addition,
  multiplication, and their lemmas).
- No dependency on other problems.

## Conventions

- Solutions should define the predicate specified in the problem
  description, adapted to the relational Peano representation described
  above.
