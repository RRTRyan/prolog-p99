# P94 Experiment Report: K-regular Simple Graphs

## Problem statement

Generate all K-regular simple graphs on N labeled nodes.  A simple graph
has no self-loops and no duplicate edges; K-regular means every node has
degree K.

## Prolog code summary

The candidate edge list is built from descending node ranges.  Because
each pair is emitted once with the larger node first, the candidate list
contains every possible undirected edge exactly once.  `subset/2`
enumerates all edge subsets.  `degree/3` counts incident edges, using
negation for non-incident edges, and `regular/3` checks every node in the
range.

## Properties proved

| Lemma | Property | Technique |
|---|---|---|
| `upto:nat_list` | node ranges are lists of naturals | nat induction |
| `upto:termination` | range generation terminates | nat induction |
| `subset:termination` | subset enumeration terminates on a list | list induction |
| `incident:termination` | incidence facts terminate | completion |
| `degree:termination` | degree counting terminates on ground edge lists | edge-list induction, negation groundness |
| `all_degrees:termination` | checking all nodes terminates | list induction with wrap-up |
| `regular:termination` | range generation plus degree checks terminate | nested conjunction termination |
| `k_regular:search` | every answer exposes range, candidates, subset and regularity check | completion |

All 8 lemmas verify cleanly.

## Statistics

- `p94.pl`: 71 lines
- `p94.gr`: 90 lines
- `p94.pr`: 217 lines
- `p94_test.pl`: 85 lines
- Lemmas: 8
- Runtime checks: 22, all passing
- Proof-to-code ratio: `217 / (71 + 90) ≈ 1.35`

The test suite confirms the labeled counts:

- 0-regular graph on 6 nodes: 1;
- 2-regular graph on 3 nodes: 1;
- 2-regular graphs on 4 nodes: 3 labeled cycles;
- 3-regular graph on 4 nodes: 1 (`K4`);
- 3-regular graphs on 6 nodes: 70 labeled graphs.

The 70 labeled cubic graphs correspond to two non-isomorphic shapes:
`K3,3` and the triangular prism.  Isomorphism filtering is intentionally
outside this module.

## Difficulties and lessons learned

- Negated incidence in `degree/3` requires ground node and edge terms.
  The termination proof carries `gr(Edges)` and extracts groundness of
  `U` and `V` from the cons edge.
- An explicit `terminates (~ P)` step is not derivable as a standalone
  proof step.  LPTP expands negation inside the conjunction-termination
  rule when `terminates P` and the required `gr` facts are present.
- Induction on the custom `edge_list/1` type gives the exact
  `e(U,V)` head shape and avoids complex list-element type side
  conditions.
- The final `all_degrees` induction needs the standard two-part form:
  induction proof followed by a wrap-up `assume` that supplies the
  `nat_list` and `edge_list` preconditions.
