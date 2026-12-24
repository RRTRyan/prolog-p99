# CLAUDE.md

## Project Overview

This is **P68** from the 99 Prolog Problems series: preorder and inorder
sequences of binary trees, and reconstruction of a tree from both.

## Problem Specification

- **Predicates**: `preorder/2`, `inorder/2`, `pre_in_tree/3`; helpers
  `split_pre_in/4`, `left_inorder/4`; specification predicate `btree/1`.
- **Goal**:
  - `preorder(T,S)`: `S` is the preorder sequence of `T` (node, left, right).
  - `inorder(T,S)`: `S` is the inorder sequence of `T` (left, node, right).
  - `pre_in_tree(Pre,In,T)`: `T` is a tree with preorder `Pre` and inorder `In`.
- **Behavior**:
  - `preorder(t(a,t(b,nil,nil),t(c,nil,nil)), S)` -> `S = [a,b,c]`
  - `inorder(t(a,t(b,nil,nil),t(c,nil,nil)), S)` -> `S = [b,a,c]`
  - `pre_in_tree([a,b,c], [b,a,c], T)` -> `T = t(a,t(b,nil,nil),t(c,nil,nil))`

## Design notes

- Trees are `nil` or `t(Node,Left,Right)`; `btree/1` is the specification
  predicate (`Node` unconstrained).
- **Sequences are lists of letters, not atoms.** The problem writes
  'abdecfg'; the atom `abdecfg` is represented as `[a,b,d,e,c,f,g]`.
  Packing letters into a single atom needs `atom_concat/3`/`name/2`,
  which are outside the pure ISO subset (`=`, `\+`, if-then-else) used in
  this project. Every predicate works on the list representation.
- `append/3` is the LPTP list library predicate: it is kept in `.pl` for
  standalone use, omitted from `.gr`, and referenced from the proof file
  through `needs_gr`/`needs_thm` of `$(lib)/list/list`.
- `pre_in_tree/3` is a wrapper around `split_pre_in(Pre,In,T,[])`.
  `split_pre_in(Pre,In,T,Rest)` parses one tree: `In` is its inorder
  sequence and `Pre = preorder(T) ++ Rest`. The split point in `In` is
  found by `left_inorder(In,X,Left,Right)` (`In = Left ++ [X|Right]`), so
  no length or arithmetic is needed; the left part tells the recursive
  call how much of the preorder prefix belongs to the left subtree.
- **Part b** (reverse of `preorder/2`): the preorder sequence alone does
  not determine a tree. For instance `preorder(t(a,t(b,nil,nil),nil),S)`
  and `preorder(t(a,nil,t(b,nil,nil)),S)` both give `S = [a,b]`. Running
  `preorder/2` backwards therefore enumerates a superset of the trees with
  that preorder; `pre_in_tree/3` (part c) adds the inorder sequence to
  disambiguate.
- **Repeated node labels** make `pre_in_tree/3` multi-solution, exactly as
  the problem remarks: `pre_in_tree([a,b,a],[b,a,a],T)` has two answers
  (checked in the test file).

## Proofs (`p68.pr`)

- `btree:shape` - a tree is `nil` or `t/3` with tree children (completion).
- `preorder:types`, `inorder:types` - tree in, list out (success induction,
  `append:types:2`).
- `preorder:termination`, `inorder:termination` - termination on trees
  (induction on `btree`, explicit termination of the body conjunction).
- `left_inorder:append` - `left_inorder(In,X,L,R) => append(L,[X|R],In)`
  (structural induction).
- `left_inorder:types`, `left_inorder:termination` - list in, lists out;
  termination on list input (head-equation side condition).
- `split_pre_in:btree` - the parsed tree is well formed (structural
  induction).
- `split_pre_in:rest` - the unconsumed preorder suffix is a list.
- `split_pre_in:inorder` - the parsed tree has the given inorder sequence
  (structural induction, `left_inorder:append`).
- `split_pre_in:preorder` - the parsed tree's preorder `Q` satisfies
  `Pre = Q ** Rest` (structural induction, `app:associative`, equality
  chains).
- `split_pre_in:termination` - termination for list inputs, by
  `@=<`-bounded nat induction on `lh(Pre)` (the second recursive call is on
  a suffix; `split_pre_in:preorder` supplies the length bound).
- `pre_in_tree:btree`, `pre_in_tree:inorder` - wrapper corollaries.
- `pre_in_tree:termination` - `list(Pre) & list(In)` => terminates.

## Language

- **Prolog** (ISO-compatible)

## Dependencies

- LPTP library `$(lib)/list/list` (`append`, `**`, `lh`, `@=<` lemmas) and
  `$(lib)/nat/nat` (natural numbers, `@+`, `@=<`, `leq` theorems).
- No dependency on other problems.
