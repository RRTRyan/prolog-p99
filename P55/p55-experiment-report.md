# P55 — Construct completely balanced binary trees

## Problem statement

In a completely balanced binary tree, at every node the left and right
subtrees have node counts differing by at most one. Write
`cbal_tree/2` to generate all completely balanced binary trees of a
given number of nodes (Peano natural) via backtracking, putting `x` in
every node.

## Prolog code summary

`p55.pl` defines:

- `cbal_tree(0, nil).`
- `cbal_tree(s(N), t(x,L,R)) :- plus(NL,NR,N), almost_equal(NL,NR), cbal_tree(NL,L), cbal_tree(NR,R).`
- `almost_equal/2`: equal, or differing by one (`N` vs `s(N)`).
- Specification predicates:
  - `tree_size(T,N)`: binary tree `T` has `N` nodes;
  - `cbal(T)`: `T` is a completely balanced binary tree.

`p55.gr` encodes every clause in LPTP ground-representation form.

## Properties proved

All proofs are in `p55.pr`; LPTP reports `p55 o.k.` with no errors or
warnings.

1. `almost_equal:shape` — any successful `almost_equal(A,B)` has
   `B=A`, `B=s(A)`, or `A=s(B)`.
2. `almost_equal:nat` — if `nat(A)` and `almost_equal(A,B)` then
   `nat(B)`.
3. `almost_equal:symmetric` — `almost_equal/2` is symmetric.
4. `almost_equal:termination` — terminates on all inputs (completion).
5. `tree_size:types` — successful `tree_size(T,N)` implies `nat(N)`.
6. `tree_size:termination` — termination on all binary trees (structural
   induction on `btree/1`, deriving nat types before entering `assume`
   for child results).
7. `tree_size:existence` — every binary tree has a size (induction on
   `btree/1`, using `plus:existence`).
8. `tree_size:uniqueness` — size is unique, proved by induction with
   nested universal quantifier over a second size and
   `plus:uniqueness`.
9. `cbal_tree:types` — successful `cbal_tree(N,T)` implies `nat(N)` and
   `btree(T)`.
10. `cbal_tree:sound` — every generated tree satisfies `cbal(T)` and
    `tree_size(T,N)`.
11. `cbal_tree:complete` — every `cbal/1` tree of size `N` is generated
    by `cbal_tree(N,T)`. Proved by induction on `cbal/1`, strengthened
    with an inner `all n: succeeds tree_size(T,n) => succeeds cbal_tree(n,T)`
    and using `tree_size:uniqueness`.
12. `theorem(cbal_tree:specification)` —
    `succeeds cbal_tree(N,T) <=> succeeds cbal(T) & succeeds tree_size(T,N)`.

## Statistics

| File | Lines |
|------|-------|
| `p55.pl` | 34 |
| `p55.gr` | 47 |
| `p55.pr` | 296 |
| `p55_test.pl` | 54 |

- Lemmas/theorems in `.pr`: 11 lemmas + 1 theorem = 12 results.
- Proof-to-code ratio (`.pr`/`.pl`): 296 / 34 ≈ 8.7.
- Tests: 16 checks, all `OK`.

## Difficulties and lessons learned

- LPTP's `cases(...)` construct only accepts the form
  `cases([case(F1,[...]), case(F2,[...])], Conclusion)`, not the
  Prolog-like `cases(F1, [...], F2, [...], Conclusion)`. After switching
  to the list-of-`case` form both `almost_equal:nat` and
  `almost_equal:symmetric` verified cleanly.
- Each `step(...)` inside `induction(...)` requires its third argument
  (the proof steps) to be a list `[...]`, even when it contains a single
  `assume(...)`. Omitting this bracket produced misleading syntax errors
  near the end of the proof block. Proper bracket/paren balancing fixed
  the parse.
- In the completeness proof, the induction is on `cbal/1` while the
  statement quantifies over a size with an inner universal. The inner
  `succeeds tree_size(?child,?nl)` must be available before applying the
  induction hypothesis, and the two child sizes must be identified with
  the existential sizes from completed `tree_size` using
  `tree_size:uniqueness`.
- Expected test counts: for Peano `N = 0..7`, `cbal_tree/2` yields
  `1, 1, 2, 1, 4, 4, 4, 1` trees respectively.
