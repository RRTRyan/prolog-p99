# CLAUDE.md

## Project Overview

This is **P69** from the 99 Prolog Problems series: dotstring representation
of binary trees.

## Problem Specification

- **Predicate**: `tree_dotstring/2` (helper `tree_dotstring_dl/3`);
  specification predicates `btree/1` and `proper/1`.
- **Goal**: `tree_dotstring(T, DS)` converts both ways between a binary tree
  `T` (`nil` or `t(Label, Left, Right)`) and its dotstring `DS`: the preorder
  sequence of node labels with a dot inserted for every empty subtree.
- **Syntax**:
  - `T  ::= nil | t(Label, T, T)`
  - `DS ::= '.' | Label DS DS`, where `Label` is a letter (never `.`).
- **Behavior**:
  - `tree_dotstring(t(a, t(b, nil, nil), nil), DS)` -> `DS = "ab..."`
  - `tree_dotstring(T, "ab...")` -> `T = t(a, t(b, nil, nil), nil)`
  - the P69 example `'abd..e..c.fg...'` decodes to
    `t(a, t(b, t(d,nil,nil), t(e,nil,nil)), t(c, nil, t(f, t(g,nil,nil), nil)))`.

## Design notes

- `tree_dotstring/2` is a thin wrapper around the difference-list worker
  `tree_dotstring_dl(T, DS, Rest)`: `DS` is the dotstring of `T` followed by
  `Rest`. The worker has two clauses, one per tree constructor:
  `nil` emits `['.'|Rest]`, a node emits `[X|T]` and parses the left then the
  right subtree with `T1` threading the tail. The same clauses run in both
  directions, which is exactly the bidirectional conversion the problem asks
  for.
- `btree/1` is the specification predicate for well-formed trees; it is
  used as the induction measure in the proofs.
- `proper(T)` requires every node label to be a letter, i.e. different from
  the dot marker. It is **necessary** for decode uniqueness: with dot labels
  the grammar is ambiguous, e.g. `t('.',nil,t('.',nil,nil))` and
  `t('.',t('.',nil,nil),nil)` both have dotstring `"....."`. Under
  `proper/1` the first character decides the clause and the parse is
  deterministic.
- `p69.pr` establishes, for the worker:
  - `tree_dotstring_dl:termination`: terminates on every tree;
  - `tree_dotstring_dl:types:list`: a list tail yields a list dotstring;
  - `tree_dotstring_dl:existence`: every tree has a dotstring (encode is
    total);
  - `tree_dotstring_dl:uniqueness`: a tree and a tail determine the
    dotstring (encode is a function);
  - `tree_dotstring_dl:parse:unique`: two parses of the same string by
    proper trees give the same tree **and** the same tail (decode is
    deterministic);
  and the corresponding interface lemmas for `tree_dotstring/2`
  (`termination`, `types:list`, `existence`, `uniqueness`, `parse:unique`).

## Language

- **Prolog** (ISO-compatible)

## Dependencies

- LPTP library `$(lib)/list/list` (only for the `list/1` predicate).
- No dependency on other problems.

## Conventions

- Solutions should define the predicate specified in the problem
  description.
