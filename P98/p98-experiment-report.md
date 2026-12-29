# P98 Experiment Report: Nonograms

## Problem statement

Given row and column run-length clues, fill a rectangular grid with
occupied and empty cells so that every row and column has exactly the
specified runs.

## Prolog code summary

The solver enumerates binary rows of Peano width `N` using `cell/1` and
`binary_row/2`.  `run_lengths/2` uses an accumulator to count maximal
`on` runs, resetting after an `off` cell and emitting a completed run
when an `off` follows an occupied run.  Candidate rows are generated and
filtered by their row clues.  `columns/2` transposes the grid, and
`match_columns/2` checks each column against its clue.

## Properties proved

| Lemma | Property | Technique |
|---|---|---|
| `cell:termination` | finite cell table terminates | completion |
| `binary_row:list` | generated rows are proper lists | success induction |
| `binary_row:termination` | natural width terminates row generation | nat induction |
| `runs:termination` | run accumulator terminates on a list and natural accumulator | list induction |
| `run_lengths:termination` | run-length checking terminates on lists | accumulator initialisation |
| `heads:termination` | column-head extraction terminates on row lists | list induction |
| `match_columns:step` | one matched column exposes run check and recursive match | completion |
| `row_candidate:termination` | generation plus run check terminates | nested conjunction |
| `build_rows:termination` | row-clue list recursion terminates | list induction and wrap-up |
| `nonogram:search` | a solution exposes row building, columns and column matching | completion |

All 10 lemmas verify cleanly.

## Statistics

- `p98.pl`: 69 lines
- `p98.gr`: 102 lines
- `p98.pr`: 201 lines
- `p98_test.pl`: 82 lines
- Lemmas: 10
- Runtime checks: 19, all passing
- Proof-to-code ratio: `201 / (69 + 102) ≈ 1.18`

The test puzzle is the 3x3 pattern

```text
on off on
off on off
on on off
```

with row clues `[1,1], [1], [2]` and column clues
`[1,1], [2], [1]`.  The solver finds exactly this one grid.  An
impossible clue requiring a run longer than the row width fails.

## Difficulties and lessons learned

- The first test file accidentally redefined SWI-Prolog's built-in
  `length/2`.  The unused library stub was removed; the program only
  needs its own list traversals.
- `match_columns/2` needs to know that every column is itself a list.
  Plain `list(Cols)` only types the outer list.  The small specification
  predicate `cols_type/1` states the list-of-lists invariant.
- A direct completion step is often the right proof for a recursive
  checker when full termination would require a second simultaneous
  induction over two lists.  The step lemma still proves the exact
  semantic decomposition.
- The build-rows termination proof needs the standard induction plus
  outer wrap-up because the lemma's precondition combines `nat(N)` and
  `list(Clues)`.
