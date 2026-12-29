# CLAUDE.md

## Project Overview

This is **P96** from the 99 Prolog Problems series: check whether a list of
character atoms is a legal identifier according to the Ada syntax diagram
starts with a letter, followed by letters, digits and single underscores
between alphanumeric characters.

## Problem Specification

- **Predicates**:
  - `identifier(Str)` -- `Str` is a legal identifier;
  - `ident_tail(State, Str)` -- `Str` is a valid continuation from state
    `ok` (last character was not an underscore) or `need` (an underscore
    has just been read and must be followed by a letter or digit);
  - `letter(C)` -- `C` is an English letter (upper or lower case);
  - `digit(C)` -- `C` is a decimal digit character.
- **Representation**: strings are lists of character atoms such as
  `[a,'_',b,'1']`; `letter/1` has 52 facts and `digit/1` has 10 facts.
- **Behavior**:
  - `identifier([a])`, `identifier(['Z'])`, `identifier([a,'_',b])`,
    `identifier([a,'1','2',z])` and `identifier([m,y,'_','2'])` succeed;
  - `identifier([])`, `identifier(['1',a])`, `identifier(['_',a])`,
    `identifier([a,'_'])`, `identifier([a,'_','_',b])` and
    `identifier([a,'-',b])` fail.

## Design notes

- `identifier/1` checks the first letter and then calls
  `ident_tail(ok, Ls)`.
- `ident_tail/2` uses explicit state guards `State = ok` and `State =
  need`:
  - in state `ok`, an empty continuation succeeds, and a letter, digit or
    single underscore may follow;
  - reading an underscore enters state `need`, which only accepts a letter
    or digit and then returns to `ok`;
  - in state `need`, the empty continuation, another underscore, or any
    other character is rejected.
- The state guards are written as body equalities so the named clauses
  correspond directly to the LPTP ground clauses.
- `letter/1` and `digit/1` are finite character tables.
- The program is pure ISO Prolog: no cut and no non-ISO built-ins.

## Proofs (`p96.pr`)

- `letter:ground`, `digit:ground`, `letter:termination`,
  `digit:termination` -- groundness and termination of the finite
  character tables by completion.
- `ident_tail:types`, `identifier:types` -- accepted continuations and
  identifiers are proper lists (induction/ completion).
- `ident_tail:ground`, `identifier:ground` -- accepted strings are ground
  (induction using the character-table groundness lemmas).
- `ident_tail:termination`, `identifier:termination` -- list induction;
  the two states of `ident_tail/2` are proved together as a conjunction.
- `identifier:first_letter` -- every accepted identifier starts with a
  letter (completion of `identifier/1`).

All eleven lemmas are verified: `p96 o.k.` with no errors or warnings.

## Language

- **Prolog** (ISO-compatible; `=`, `\+`, if-then-else allowed, no cut)

## Dependencies

- LPTP library: `$(lib)/list/list` (proper lists and their lemmas).
- No dependency on other problems.

## Conventions

- Solutions define `identifier/1` as specified in the problem description;
  the helper `ident_tail/2` uses an explicit two-state continuation to
  mirror the syntax diagram without loops.
