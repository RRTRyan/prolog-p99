# P90 Experiment Report: Eight Queens

## Problem statement

Place `N` queens on an `N x N` board so that no two queens share a row,
column, or diagonal.  The solution represents a placement as a list of
row numbers, one per column.

## Prolog code summary

- `upto/2` generates the Peano range `[N,...,1]`.
- `queens/2` enumerates permutations of that range and filters them with
  `safe/1`.
- `safe/1` checks each queen against all later queens.
- `no_attack/3` walks the later rows while increasing the column distance.
- `diag/3` expresses a diagonal as equality of row and column distances;
  `not_diag/3` is its negation.

The permutation supplies row and column uniqueness; the explicit safety
check supplies diagonal uniqueness.

## Properties proved

| Lemma | Property | Technique |
|---|---|---|
| `upto:nat` | generated range implies `nat(N)` | success induction |
| `upto:nat_list` | ranges are lists of naturals | nat induction |
| `upto:ground` | natural ranges are ground | nat induction |
| `upto:termination` | `nat(N)` terminates range generation | nat induction |
| `diag:termination` | diagonal test terminates from `nat(Q)` | completion and `plus` termination |
| `not_diag:termination` | negated diagonal test terminates | groundness plus negation rule |
| `no_attack:termination` | list recursion terminates for ground natural inputs | list induction |
| `no_attack:step` | one cons step decomposes correctly | completion |
| `safe:termination` | safety check terminates on natural lists | list induction and wrap-up |
| `safe:step` | one safe cons step decomposes correctly | completion |
| `queens:types` | successful placements are natural lists | completion and library types |
| `queens:ground` | successful placements are ground | `nat_list:ground` |
| `queens:permutation` | every solution contains a range permutation | completion |
| `queens:safe` | every solution passes `safe/1` | completion |
| `queens:termination` | `nat(N)` terminates the solver | nested conjunction termination |

All 15 lemmas verify with no `LPTP-Error`, `ERROR:`, `LPTP-Warning`, or
`by gap`.

## Statistics

- `p90.pl`: 58 lines
- `p90.gr`: 48 lines
- `p90.pr`: 304 lines
- `p90_test.pl`: 84 lines
- Lemmas: 15
- Proof-to-code ratio: `304 / (58 + 48) ≈ 2.87`

The test suite has 23 checks and all pass.  It confirms the known counts:
1 solution for `1 x 1`, none for `2 x 2` and `3 x 3`, 2 for `4 x 4`, and
92 for `8 x 8`.

## Difficulties and lessons learned

- The LPTP library `delete/3` used by `permutation/2` must not carry a
  disequality guard in its recursive clause.  In output-selection mode the
  guard `\+ X = Y` prevents the unbound selected element from reaching the
  recursive clause, leaving only the identity permutation.
- Negated goals require groundness of every free variable.  The
  `no_attack/3` termination proof therefore carries `gr(Rs)` and derives
  `gr(R)` from the cons list.
- Putting the consumed list first in `no_attack(Rs,Q,D)` makes the
  induction step variables match the `.gr` clause variable order.
- A lemma whose induction schema has an extra outer `list` guard needs the
  standard two-part proof: `[induction(...), assume(... wrap-up ...)]`.
