# P97 Experiment Report: Sudoku

## Problem statement

Fill a 9x9 board so every row, column and 3x3 box contains digits 1..9
exactly once, while preserving all given clues.

## Prolog code summary

The board is a list of nine rows of Peano digits.  The solver threads
the current 3-row band and the rows already completed above.  Each blank
selects an unused digit with `delete/3`; each clue keeps its given digit.
Column and box conflicts are checked against earlier rows.  After all
rows are filled, `valid_board/2` checks that every row, transposed
column and extracted box is a permutation of digits 1..9.

## Properties proved

| Lemma | Property | Technique |
|---|---|---|
| `digit:termination` | ten digit facts terminate | completion |
| `digits:termination` | the fixed digit list terminates | completion |
| `next_band:termination` | band cycling terminates | completion |
| `box_cols:termination` | box-column table terminates | completion |
| `cell_at:termination` | indexed lookup terminates on natural indices | nat induction |
| `valid_board:search` | validation exposes row, column and box permutation checks | completion |
| `perms_ok:step` | one nonempty board list has a permutation head and recursive tail | completion |
| `sudoku:search` | a solution exposes digit generation, row solving and validation | completion |
| `sudoku:valid_board` | every successful Sudoku answer has a valid-board derivation | search lemma and existential elimination |

All 9 lemmas verify with no errors or warnings.

## Statistics

- `p97.pl`: 189 lines
- `p97.gr`: 282 lines
- `p97.pr`: 129 lines
- `p97_test.pl`: 97 lines
- Lemmas: 9
- Runtime checks: 17, all passing
- Proof-to-code ratio: `129 / (189 + 282) ≈ 0.27`

The test uses the puzzle and published solution from `P-99.html`.  It
confirms that the solver produces the exact published board, the board
passes `valid_board/2`, clues are preserved by `agrees/2`, and a
deliberately duplicated digit fails validation.

## Difficulties and lessons learned

- The first solver version failed on the sample puzzle.  The cause was
  the same guarded `delete/3` issue seen in P90: a disequality guard is
  appropriate for deleting a known element, but not for selecting an
  arbitrary output element.
- The first box-column table used raw integers `1,2` while `cell_at/3`
  indexes with Peano `s(0),s(s(0))`.  Mixed representations silently
  made two of the three box columns unchecked.
- `col_at/3` initially unified the current cell with the result of the
  recursive call.  The recursive clause must skip the current cell with
  `_Old`.
- The final permutation validator is valuable even when incremental
  conflict checks are incomplete: it rejects invalid boards and gives a
  clean completion-based proof target.
