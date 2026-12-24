# CLAUDE.md

## Project Overview

This is **P72** from the 99 Prolog Problems series (multiway trees):
the bottom-up order sequence of a tree's nodes.

## Problem Specification

- **Predicate**: `bottom_up/2` (helper `bu_forest/2`).
- **Goal**: `bottom_up(T, Seq)` relates a multiway tree `T = t(X, F)`
  with the list `Seq` of its node labels in bottom-up order: the nodes
  of every subtree come before the subtree's root, and the trees of a
  forest are visited from left to right.
- **Encoding**: `bottom_up(t(X,F)) = bottom_up_forest(F) ++ [X]`,
  `bottom_up_forest([]) = []`,
  `bottom_up_forest([T|Ts]) = bottom_up(T) ++ bottom_up_forest(Ts)`.
- **Behavior**:
  - `bottom_up(t(a,[t(b,[]),t(c,[])]), S)` -> `S = [b,c,a]`
  - `bottom_up(t(a,[t(f,[t(g,[])]),t(c,[]),t(b,[t(d,[]),t(e,[])])]), S)`
    -> `S = [g,f,c,d,e,b,a]`
- **Backwards**: the relation is not a function in that direction (for
  example `[a,b,c]` is the sequence of both `t(c,[t(a,[]),t(b,[])])` and
  `t(c,[t(b,[t(a,[])])])`), and with the natural clause order the search
  does not terminate because `bu_forest/2` generates forests of
  unbounded length before `append/3` constrains the sequence.

## Design notes

- `bottom_up/2` computes the forest sequence first and appends `[X]` at
  the end: children before parent, forest left to right.
- `bu_forest/2` is mutually recursive with `bottom_up/2`.
- `mtree/1` and `mforest/1` are specification predicates for
  well-formed multiway trees and forests; they are the induction
  measure in the proofs.
- `append/3` comes from the LPTP list library and is included in
  `p72.pl` only so the program runs standalone; `p72.gr` omits it and
  the proofs import it from `$(lib)/list/list`.
- Proofs cover:
  - `bu:types` (mutual) with corollaries `bottom_up:types`,
    `bu_forest:types`;
  - `bu:termination` (mutual, on well-formed trees);
  - `bu:existence` (mutual: every well-formed tree has a sequence);
  - `bu:uniqueness` (mutual, curried: the sequence is unique).

## Language

- **Prolog** (ISO-compatible): no cut, no extra built-ins. The sequence is
  an ordinary Prolog list.

## Dependencies

- LPTP library: `$(lib)/list/list` (for `list/1`, `append/3` and their
  theorems).
- No dependency on other problems.

## Conventions

- Solutions should define the predicate specified in the problem
  description.
