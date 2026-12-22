# Formal Verification of P54 with LPTP: Experiment Report

## 1. Problem Statement

P54: Check whether a given term represents a binary tree.
`istree(t(a, t(b, nil, nil), nil))` succeeds; `istree(t(a, t(b, nil, nil)))`
fails because the outer node has arity 2.

## 2. Prolog Code

```prolog
btree(nil).
btree(t(_Node, L, R)) :- btree(L), btree(R).

istree(nil).
istree(t(_Node, L, R)) :- istree(L), istree(R).
```

`istree/1` is the recognizer requested by the problem. `btree/1` is the
identical specification predicate used to state equivalence and type
correctness.

## 3. Properties Proved

| Name | Statement | Technique |
|------|-----------|-----------|
| `istree:shape` | an accepted term is `nil` or `t(X,L,R)` with accepted children | completion |
| `btree:shape` | same decomposition for `btree/1` | completion |
| `istree:to_btree` | `istree(T) => btree(T)` | structural induction on `istree/1` |
| `btree:to_istree` | `btree(T) => istree(T)` | structural induction on `btree/1` |
| `istree:equivalence` | `istree(T) <=> btree(T)` | biconditional from the two implications |
| `istree:termination` | `istree(T) => terminates istree(T)` | structural induction on `istree/1` |
| `istree:verdict` | `istree(T) => succeeds istree(T) \/ fails istree(T)` | termination + excluded middle |

Seven results (5 lemmas, 1 theorem, 1 corollary).

## 4. Statistics

| File | Lines |
|------|-------|
| `p54.pl` | 10 |
| `p54.gr` | 18 |
| `p54.pr` | 121 |
| `p54_test.pl` | 23 |

Proof-to-code ratio (`.pr` / (`.pl` + `.gr`)): about 4.3.

## 5. Difficulties and Lessons Learned

- In a multi-recursive constructor induction step, LPTP orders the supplied
  hypotheses as all induction conclusions for the recursive children first,
  then all child premises. Interleaving them per child produces a
  `mismatch in induction step` warning even when the proof succeeds.
- The recursive clause accepts unbound inputs by generating ever-larger
  trees. Tests must ground the tree before calling `istree/1`; the SWI test
  query was reordered accordingly.
- No cut or extra built-ins were needed; variable names are preserved in
  the ground representation to avoid existential encoding.
