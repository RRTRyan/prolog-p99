# Formal Verification of P56 with LPTP: Experiment Report

## 1. Problem Statement

P56: Check whether a binary tree is symmetric, i.e. its right subtree is
the mirror image of its left subtree. Only structure matters, not node
labels. Helper `mirror/2` checks whether one tree is the mirror image of
another.

## 2. Prolog Code

```prolog
btree(nil).
btree(t(_Node, L, R)) :- btree(L), btree(R).

same_shape(nil, nil).
same_shape(t(_N1,L1,R1), t(_N2,L2,R2)) :-
    same_shape(L1,L2), same_shape(R1,R2).

mirror(nil, nil).
mirror(t(_N1,L,R), t(_N2,RL,LR)) :- mirror(L,LR), mirror(R,RL).

symmetric(nil).
symmetric(t(_Node,L,R)) :- mirror(L,R).
```

`mirror/2` ignores node labels, so `symmetric/1` is purely structural.
Because output labels are unconstrained, term uniqueness of `mirror/2`
does not hold; uniqueness is instead proved up to `same_shape/2`.

## 3. Properties Proved

| Name | Statement | Technique |
|------|-----------|-----------|
| `mirror:shape` | mirror relates `nil,nil` or two `t/3` terms with mirrored children | completion |
| `mirror:types` | both arguments of a mirror call are binary trees | induction on `mirror/2` |
| `symmetric:root` | `symmetric(t(N,L,R)) <=> mirror(L,R)` | completion |
| `mirror:termination` | `mirror(T1,T2)` terminates for every pair of trees | induction on `btree(T1)`, cases on `btree(T2)` |
| `mirror:existence` | every tree has a mirror image | induction on `btree/1` |
| `mirror:shape_unique` | any two mirror images of the same tree have the same shape | induction on `mirror/2` |
| `mirror:involution` | `mirror(T1,T2) => mirror(T2,T1)` | induction on `mirror/2` |
| `symmetric:tree` | every accepted symmetric term is a tree | completion + `mirror:types` |
| `symmetric:termination` | `symmetric/1` terminates on trees | induction on `btree/1` + `mirror:termination` |
| `symmetric:to_mirror` | `symmetric(T) => mirror(T,T)` | completion + involution |
| `mirror:to_symmetric` | `mirror(T,T) => symmetric(T)` | `mirror:shape` + `symmetric:root` |
| `symmetric:equivalence` | `symmetric(T) <=> mirror(T,T)` | two implications |
| `symmetric:verdict` | on trees, `symmetric` succeeds or fails | termination + excluded middle |

13 named results: 11 lemmas, 1 theorem, 1 corollary.

## 4. Statistics

| File | Lines |
|------|-------|
| `p56.pl` | 20 |
| `p56.gr` | 35 |
| `p56.pr` | 333 |
| `p56_test.pl` | 47 |

Proof-to-code ratio (`.pr` / (`.pl` + `.gr`)): about 6.1.

## 5. Difficulties and Lessons Learned

- Preserving node labels in `mirror/2` would make output unique, but it
  would also force mirrored nodes across different branches to have equal
  labels, contradicting the problem's "structure, not contents" requirement.
  Ignoring labels requires reformulating uniqueness as shape uniqueness.
- With an unconstrained output root label, `terminates mirror(t(...), ?t)`
  did not close by completion alone when `?t` was only equated to a tree
  shape. Naming the concrete target `t(n,l2,r2)` first and then rewriting
  with `?t = t(...)` closed the step.
- `exist` binder names can be alpha-renamed in proof scripts: an induction
  hypothesis `ex t2: ...` can be eliminated as `exist(lr, ...)`.
- Multi-recursive `mirror/2` induction steps need all recursive IH conclusions
  before all premise facts (see `lptp-reference.md`).
