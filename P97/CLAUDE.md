# CLAUDE.md

## Project Overview

P97 from the 99 Prolog Problems: solve a 9x9 Sudoku puzzle.  Cells are
Peano naturals: `0` is blank and `s^k(0)` is digit `k`.

## Predicates

- `sudoku(Puzzle,Solution)` -- solve and validate a board.
- `solve_rows/5`, `fill_row/6`, `choose_cell/7` -- backtracking row fill.
- `conflicts/4`, `col_conflict/3`, `box_conflict/4`, `box_cols/4` --
  partial-board conflict checks.
- `cell_at/3`, `row_at/3`, `col_at/3` -- indexed lookup.
- `valid_board/2`, `perms_ok/2`, `transpose/2`, `boxes/2` -- final
  row/column/box validation.
- `agrees/2`, `agrees_row/2` -- clue preservation specification.
- `digit/1`, `digits/1`, `next_band/2` -- finite tables.

The solver fills rows left-to-right, checks column and 3x3-box conflicts
against already placed rows, and then runs the full permutation
validator.  The final validator is the authoritative correctness check.

## Repairs made during verification

- The repeated library `delete/3` clause had a disequality guard.  In
  output-selection mode that guard prevents selecting any element after
  the list head.  It was changed to the LPTP library form without the
  guard.
- `box_cols/4` mixed Peano column indices with raw integers `1` and `2`
  in the first box triple.  All outputs are now Peano terms.
- `col_at/3` unified the current cell with the recursive output.  The
  recursive clause now skips the current cell with an anonymous
  variable.

## Proofs

`p97.pr` has 9 verified lemmas: finite-table termination for
`digit`, `digits`, `next_band`, `box_cols`; `cell_at:termination`;
`valid_board:search`; `perms_ok:step`; `sudoku:search`; and
`sudoku:valid_board`.

## Dependencies

LPTP `nat`, `list`, and `permutation` libraries.  No dependency on
another Pxx problem.
