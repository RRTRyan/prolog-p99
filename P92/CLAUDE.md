# CLAUDE.md

## Project Overview

This is **P92** from the 99 Prolog Problems series: Von Koch's conjecture.
Given a tree with `N` nodes, search for a numbering permutation of `1..N`
such that the absolute differences of the endpoint numbers on every edge
are pairwise distinct and lie in `1..N-1`.

## Problem Specification

- **Predicates**:
  - `von_koch(Tree, Perm)` -- `Perm` is a numbering scheme for `Tree`;
  - `upto(N, Ns)` -- generates the descending Peano range `[N, ..., 1]`;
  - `positive(D)` -- positive Peano natural `s(K)`;
  - `abs_diff(A, B, D)` -- positive Peano difference of `A` and `B`;
  - `element_at(X, L, K)` -- `X` is the 1-based `K`-th element of `L`;
  - `edge_list(Es)` -- `Es` is a proper list of `e(U,V)` edge terms;
  - `edge_diffs(Es, Perm, Ds)` -- edge labels induced by `Perm`;
  - `distinct(L)` -- all elements of `L` are pairwise different;
  - `all_less(N, L)` -- every element of `L` is strictly less than `N`.
- **Representation**: trees are `tree(N, Edges)` where `N` is a Peano
  natural and `Edges` is a list of undirected edges `e(U, V)` over 1-based
  Peano node numbers.  A numbering is a proper list `Perm` whose `k`-th
  element is the number assigned to node `k`.
- **Behavior**:
  - `von_koch(tree(1, []), [1])` succeeds;
  - the two-node tree has two valid numberings;
  - the three-node path `1-2-3` has four valid numberings;
  - malformed edge lists, self-loops, and out-of-range edge endpoints fail.

## Design notes

- The search first generates `Nodes = [N,...,1]` with `upto/2`, enumerates
  permutations with the LPTP library `permutation/2` (delete-based), and
  computes edge labels by looking up endpoint assignments and taking their
  positive difference.
- `edge_list/1` checks that every edge is a well-formed `e(U,V)` term.
  The program does **not** independently check that the input graph is a
  tree with `N-1` edges; callers are expected to supply a tree as stated in
  the problem.
- The program is pure ISO Prolog: no cut and no non-ISO built-ins.
- Library predicates (`nat`, `plus`, `times`, `nat_list`, `list`, `member`,
  `append`, `delete`, `permutation`) are repeated at the end of `p92.pl`
  for standalone testing only; `p92.gr` omits them and the proof imports
  them from LPTP libraries.

## Proofs (`p92.pr`)

- `upto:*`, `positive:termination`, `abs_diff:*` -- range generation,
  positivity, type/groundness/termination of differences.
- `element_at:*`, `nat_list:member` -- 1-based access, member property,
  uniqueness, and type/groundness of accessed elements.
- `edge_list:*`, `edge_diffs:nat_list`, `edge_diffs:termination` -- edge
  list well-formedness and termination/type properties of edge labels.
- `distinct:termination`, `all_less:termination` -- termination of the
  final filters (with groundness needed for negated membership).
- `von_koch:types`, `von_koch:ground`, `von_koch:search`,
  `von_koch:termination` -- type, groundness, body decomposition, and
  termination of the top-level search.

All 26 lemmas are verified: `p92 o.k.` with no errors or warnings.  No
universal existence or uniqueness claim is proved, since the conjecture is
open in general.

## Language

- **Prolog** (ISO-compatible; `=`, `\+`, if-then-else allowed, no cut)

## Dependencies

- LPTP library: `$(lib)/nat/nat` (Peano naturals and arithmetic lemmas).
- LPTP library: `$(lib)/list/list` (proper lists, membership, termination).
- LPTP library: `$(lib)/list/permutation` (permutation relation and lemmas).
- No dependency on other problems.

## Conventions

- Solutions use Peano naturals for node counts, node indices, and assigned
  numbers, and encode the induced edge labels as Peano naturals.
