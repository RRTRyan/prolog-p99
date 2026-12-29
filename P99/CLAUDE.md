# CLAUDE.md

## Project Overview

P99 from the 99 Prolog Problems: place a list of words into a crossword
framework.  The framework is a list of rows; `.` is an empty character
place, `#` is a blocked cell, and any other atom is a prefilled letter.

## Predicates

- `solve(Words,Grid,solution(FinalGrid,Placements))` -- main solver.
- `sites/2`, `row_sites/3`, `col_sites/3`, `scan/4`, `scan_acc/5`,
  `emit_run/5`, `make_site/6` -- maximal horizontal/vertical runs.
- `match/2` -- match a word against a site template.
- `place/4`, `write_word/4`, `write_cell/4`, `update_cell/4` -- fill a
  site.
- `columns/2`, `column_heads/3`, `cell_at/3`, `row_at/3`, `col_at/3` --
  grid indexing and transposition.
- `solve_acc/6` -- word/site backtracking recursion.
- `wall/1`, `blank/1`, `letter/1`, `compat/2`, `my_length/2`,
  `rectangular/1` -- small helpers.

Positions use Peano row and column indices wrapped in `pos(R,C)`.

## Repairs made during verification

- `col_at/3` unified the current cell with the recursive result.  The
  recursive clause now skips the current cell.
- `solve_acc/6` both accumulated placements in its fourth argument and
  prepended them again in its output head, duplicating every placement.
  It now returns the accumulator as the final placement list.

## Proofs

`p99.pr` has 8 verified lemmas: finite `wall`, `blank`, `compat`
termination; `my_length:termination`; `write_word:step`;
`place:search`; `solve_acc:step`; and `solve:search`.

## Dependencies

LPTP `list` library for `append/3` and `delete/3`.  No dependency on
another Pxx problem.
