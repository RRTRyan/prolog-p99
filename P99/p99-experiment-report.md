# P99 Experiment Report: Crossword Puzzle

## Problem statement

Given a crossword framework and a list of words, place every word into a
maximal horizontal or vertical run of at least two character cells.
Prefilled letters must be respected, and every site must receive a word.

The original problem uses text files; this relational version takes the
grid and word list as arguments so it can be tested and verified without
file I/O.

## Prolog code summary

`scan_acc/5` walks each row or column, resets at `#`, reverses the
accumulated run into position/template order, and emits runs of length
at least two.  `sites/2` concatenates horizontal and vertical sites.
`match/2` checks a word against `.` blanks and prefilled letters.
`write_word/4` updates each position, and `solve_acc/6` selects a site
with library `delete/3`, places the current word, and recurses.

## Properties proved

| Lemma | Property | Technique |
|---|---|---|
| `wall:termination` | wall table terminates | completion |
| `blank:termination` | blank table terminates | completion |
| `compat:termination` | cell compatibility terminates | completion |
| `my_length:termination` | list length terminates | list induction |
| `write_word:step` | one word cell writes and recurses | completion with existential grid |
| `place:search` | placing a word exposes matching and writing | completion |
| `solve_acc:step` | one solver step exposes site selection, placement and recursion | completion |
| `solve:search` | top-level solve exposes site generation and accumulator search | completion |

All 8 lemmas verify with no errors or warnings.

## Statistics

- `p99.pl`: 193 lines
- `p99.gr`: 276 lines
- `p99.pr`: 116 lines
- `p99_test.pl`: 72 lines
- Lemmas: 8
- Runtime checks: 24, all passing
- Proof-to-code ratio: `116 / (193 + 276) ≈ 0.25`

The test uses a 3x3 framework with a blocked centre and four length-3
sites.  The supplied words have two valid symmetric assignments; the
test accepts either final grid, checks that exactly four placements are
recorded, and verifies that a wrong word set fails.

## Difficulties and lessons learned

- The first `col_at/3` clause for a positive index unified the current
  cell with the recursively fetched cell.  The recursive clause must
  skip the current cell with `_Old`.
- The solver initially duplicated placements because the recursive head
  both carried an accumulator and constructed another prepended output
  list.  The corrected accumulator clause returns the accumulated list
  once.
- Site templates and positions are accumulated in reverse traversal
  order and then reversed again by prepending in `make_site/6`; tests
  are important to confirm that positions and word letters align.
- Full termination of the backtracking solver depends on site-list
  deletion and word/site lengths.  The proof instead closes the exact
  completion decomposition of every solver stage, leaving no `by gap`
  obligations.
