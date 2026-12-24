# CLAUDE.md

## Project Overview

This is **P71** from the 99 Prolog Problems series (multiway trees):
determine the internal path length of a multiway tree, with LPTP proofs
of the main properties of the predicate.

## Problem Specification

- **Predicate**: `ipl/2`
- **Goal**: `ipl(Tree, IPL)`: `IPL` is the internal path length of the
  multiway tree `Tree`, i.e. the total sum of the path lengths from the
  root to all nodes, as a Peano natural. Flow pattern `(+,-)`.
- **Tree representation**: `t(X, F)` where `F` is a forest (a list of
  multiway trees). The root has path length 0, its children 1, etc.
- **Behavior**:
  - `ipl(t(a,[]), I)` -> `I = 0`
  - `ipl(t(a,[t(b,[])]), I)` -> `I = s(0)`
  - `ipl(t(a,[t(f,[t(g,[])]),t(c,[]),t(b,[t(d,[]),t(e,[])])]), I)` ->
    `I = 9` (`s(s(s(s(s(s(s(s(s(0)))))))))`)

## Design notes

- `ipl(Tree, IPL) :- ipl_f(F, s(0), 0, IPL)` for `Tree = t(X, F)`:
  `ipl_f(F, D, A, IPL)` means `IPL = A +` the sum of the depths of all
  nodes of forest `F`, the roots of `F` being at depth `D`. The root
  itself is at depth 0 and its children at depth `s(0)`.
- The forest walk is left to right: a tree root adds its depth `D` to the
  accumulator, its children are visited at `s(D)`, its siblings at `D`.
- `plus/3` is the LPTP nat library predicate, repeated in `p71.pl` for
  standalone testing and omitted from `p71.gr` (`needs_gr`/`needs_thm`
  `$(lib)/nat/nat`).
- `istree/1` and `forest/1` are the tree well-formedness specification
  predicates (as in P70); they drive the mutual inductions.
- Proofs cover: `ipl_f:types`, `ipl:types`, `ipl_f:termination`,
  `ipl:termination`, `ipl_f:uniqueness`, `ipl:uniqueness`,
  `ipl_f:existence`, `ipl:existence`.

## Language

- **Prolog** (ISO-compatible): no cut, no extra built-ins. Peano
  naturals `0`, `s(0)`, ...; `plus/3` for addition.

## Dependencies

- LPTP library: `$(lib)/nat/nat` (`plus/3`, `plus:*` lemmas).
- No dependency on other problems.

## Conventions

- Solutions should define the predicates specified in the problem
  description.
