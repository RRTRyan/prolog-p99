# CLAUDE.md

## Project Overview

This is **P65** from the 99 Prolog Problems series: layout a binary tree (2).

## Problem Specification

- **Predicate**: `layout_binary_tree/2` (helper `layout2/5`)
- **Goal**: `layout_binary_tree(T,PT)`: `PT` is a positioned tree
  `t(W,X,Y,L,R)` where `Y` is the depth and, on every level, the horizontal
  distance between neighbouring nodes is constant.
- **Behavior**:
  - `layout_binary_tree(t(a,t(b,nil,nil),t(c,nil,nil)),PT)` ->
    `PT = t(a,s(s(0)),s(0),t(b,s(0),s(s(0)),nil,nil),t(c,s(s(s(0))),s(s(0)),nil,nil))`

## Design notes

- Binary trees are `nil` and `t(W,L,R)`; positioned trees use `t/5`.
  `btree/1` and `ptree/1` are the specification predicates; `grid/4`
  specifies the column rule: `grid(PT,Y,D,X)` means `PT` is the grid laid
  out from column `X` at row `Y` with offset `D`, children at `X-D/2` and
  `X+D/2`, and the offset halved at every level.
- For a tree of height `H` (Peano), the root sits at column `2^(H-1)` and
  the child offset is halved at each level (`half/2`), which yields the
  constant spacing per level. `height/2`, `pow2/2`, `max/3`, `leq/2`,
  `minus/3` and `half/2` are Peano helpers; `plus/3` is the LPTP nat
  library predicate.
- `p65.pr` proves (21 lemmas):
  - `layout2:types` - the positioned result is a well-formed positioned
    tree;
  - termination of every helper and of the layout itself:
    `half:termination`, `minus:termination`, `pow2:termination`,
    `leq:termination`, `max:termination`, `height:termination`,
    `layout2:termination` (needs `btree` and nat preconditions) and
    `layout_binary_tree:termination`;
  - type lemmas feeding the termination proofs: `half:types`,
    `minus:types`, `pow2:types`, `max:types`, `height:types`;
  - the column rule: `layout2:grid` (the positioned tree is exactly the
    grid, so the offset halves at each level), `half:uniqueness`,
    `half:double` and `pow2:half` (halving a power of two gives the
    previous power);
  - arithmetic kernel for the slot formula: `times:double`,
    `plus:swap`, `times:step:left`.
- Open: the closed-form slot formula `X = (2k-1) * 2^(H-Y)` for the
  left-to-right index `k`. LPTP does not rewrite predicate arguments by
  derived equalities (the `times`/`plus` goals of the slot check cannot
  be re-oriented), so the slot-indexed induction hypothesis cannot be
  applied; `times:step:right` is the concrete blocked step. See the
  experiment report for details.

## Language

- **Prolog** (ISO-compatible)

## Dependencies

- LPTP library `$(lib)/nat/nat`.
- No dependency on other problems.

## Conventions

- Solutions should define the predicate specified in the problem
  description.
