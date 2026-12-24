# CLAUDE.md

## Project Overview

This is **P73** from the 99 Prolog Problems series (multiway trees):
Lisp-like tree representation. The predicate `tree_ltl/2` converts between
a multiway tree `t(X, F)` and its "lispy" token list, and works in both
directions thanks to pure unification and difference lists.

## Problem Specification

- **Predicate**: `tree_ltl(T, LTL)`
- **Goal**: `LTL` is the list of tokens (atoms and the parentheses `'('`,
  `')'`) of the multiway tree `T`.
- **Encoding**:
  - leaf `t(X, [])` -> `[X]`;
  - node with children `t(X, [T|Ts])` ->
    `['(', X, '(' | tokens([T|Ts])] ++ [')', ')']`.
- **Example**:
  - `tree_ltl(t(a,[t(b,[]),t(c,[])]), LTL)` ->
    `LTL = ['(', a, '(', b, c, ')', ')']`
  - `tree_ltl(T, ['(', a, '(', b, c, ')', ')'])` ->
    `T = t(a,[t(b,[]),t(c,[])])`
- **Reserved tokens**: `'('` and `')'` are never used as node labels.
  The program does not check this; with such a label the inverse
  conversion is ambiguous. As in P70 (where `'^'` is reserved), the
  restriction is documented, not enforced.

## Design notes

- `ltl/3` and `forest/3` are difference-list predicates:
  - `ltl(T, L, R)`: `L = tokens(T) ++ R`;
  - `forest(F, L, R)`: `L = tokens(F) ++ R`.
  `tree_ltl/2` calls `ltl(T, LTL, [])`.
- Clause 2 of `ltl/3` matches only non-empty forests (`t(X, [T|Ts])`),
  clause 1 only leaves (`t(X, [])`), so the clauses are mutually exclusive.
- Because no arithmetic or comparison is used, the code is fully
  relational: `tree_ltl(T, LTL)` with `LTL` ground parses, with `T` ground
  prints, and both directions are deterministic on the intended modes.
- `mtree/1` and `mforest/1` are the specification predicate for multiway
  trees (same shape as P70's `istree/1`/`forest/1`); they are the induction
  measure of the termination proof.

## Proofs (`p73.pr`)

- `ltl:types` (mutual theorem): the token list is a list whenever the
  remainder is.
- `ltl:mtree` (mutual theorem): a successful conversion yields a
  well-formed multiway tree.
- `ltl:termination` (mutual theorem): on well-formed trees `ltl/3` and
  `forest/3` terminate for every input and remainder.
- `tree_ltl:termination` (corollary): on well-formed trees `tree_ltl/2`
  terminates.

Verification: `p73 o.k.` with no `LPTP-Error`, `LPTP-Warning` or `ERROR:`.

## Language

- **Prolog** (ISO-compatible): no cut, no extra built-ins. Difference
  lists instead of `append`.
- No arithmetic; no Peano naturals needed.

## Dependencies

- LPTP library: `$(lib)/list/list` (for `list/1` and its theorems).
- No dependency on other problems.

## Conventions

- Solutions should define the predicates specified in the problem
  description.
