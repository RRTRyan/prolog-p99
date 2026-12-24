# Formal Verification of P60 with LPTP: Experiment Report

## 1. Problem Statement

P60: Height-balanced binary trees with a given number of nodes.

- `min_nodes(H, N)`: `N` is the minimum number of nodes of a
  height-balanced binary tree of height `H`.
- `max_height(N, H)`: `H` is the maximum height of a height-balanced
  binary tree with `N` nodes.
- `hbal_tree_nodes(N, T)`: `T` is a height-balanced binary tree with
  `N` nodes; enumerate all of them.

Heights and counts are Peano naturals; labels are `x`.

## 2. Prolog Code

```prolog
min_nodes(0, 0).
min_nodes(s(0), s(0)).
min_nodes(s(s(H)), s(M)) :-
    min_nodes(s(H), NL),
    min_nodes(H, NR),
    plus(NL, NR, M).

height_upto(0, 0).
height_upto(s(_), 0).
height_upto(s(N), s(H)) :-
    height_upto(N, H).

max_height(N, H) :-
    height_upto(N, H),
    min_nodes(H, M),
    M @=< N,
    min_nodes(s(H), M1),
    s(N) @=< M1.

hbal_tree_nodes(0, nil).
hbal_tree_nodes(s(N), t(x, L, R)) :-
    plus(NL, NR, N),
    hbal_tree_nodes(NL, L),
    hbal_tree_nodes(NR, R),
    tree_height(L, HL),
    tree_height(R, HR),
    almost_equal(HL, HR).
```

`p60.gr` encodes every clause (plus `@=<`, `plus`, `hbal_tree`,
`tree_height`, `almost_equal` come from the nat/P59/P55 ground
representations).

## 3. Properties Proved

All proofs are in `p60.pr`. LPTP reports `p60 o.k.` with no errors or
warnings.

| Name | Statement | Technique |
|------|-----------|-----------|
| `plus:leq:sum` | `plus(A,B,C)` implies `A @=< C` | arithmetic: `existence/uniqueness(@+,2)`, `leq:reflexive`, `plus:leq:leq`, `plus:zero` |
| `hbal_tree_nodes:sound` | every generated tree is `btree`, `hbal`, and has the requested size | structural (success) induction on `hbal_tree_nodes/2`, completion |
| `hbal_tree_nodes:complete` | every `btree`+`hbal` tree of size `N` is generated | induction over `tree_size/2`; `hbal:shape` for children/heights, recursive calls from the IH implications |
| `theorem(hbal_tree_nodes:specification)` | `nat(N)` implies `hbal_tree_nodes(N,T) <=> btree(T) & hbal(T) & tree_size(T,N)` | both directions from soundness and completeness |

Total: 3 lemmas + 1 theorem = 4 named results (`plus:leq:sum`,
`hbal_tree_nodes:sound`, `hbal_tree_nodes:complete`,
`hbal_tree_nodes:specification`).

### Not completed

`min_nodes/2` and `max_height/2` are implemented and tested, but the
LPTP proofs of their properties are not finished. The main remaining
obligations are:

- `min_nodes:types`: `nat(H) & min_nodes(H,M) => nat(M)`. The two-step
  induction is set up; the final branch needs `nat(M)` from
  `M = s(M0)` and `nat(M0)`, and LPTP does not rewrite the goal under
  that equality (see lesson 5 below).
- `max_height:types`, `max_height:uniqueness`: need `min_nodes`
  monotonicity and a lower-bound lemma (`hbal(T) & tree_height(T,H) =>
  min_nodes(H) @=< tree_size(T)`).

## 4. Statistics

| File | Lines |
|------|-------|
| `p60.pl` | 38 |
| `p60.gr` | 49 |
| `p60.pr` | 152 |
| `p60_test.pl` | 93 |

- Tests: 28 checks, all `OK`.
- Counts `hbal_tree_nodes(N)` for `N = 0..10`:
  `1,1,2,1,4,6,4,17,32,44,60`; `N = 15`: `1553`.
- `min_nodes(0..6) = 0,1,2,4,7,12,20`.
- `max_height`: `0,1,2,2,3,3,3,4,4,4,4` for `N = 0..10` and `5` for
  `N = 15`.

## 5. Difficulties and Lessons Learned

1. **Step body versus step conclusion.** `step(Vars, Hyps, Body,
   Conclusion)` needs a fourth argument. Writing
   `step(..., [assume(...), all n: ...])` puts the intended conclusion
   inside the body list and yields
   `LPTP-Syntax: ... is not a list of induction steps`. The body is
   either a single proof term (`assume(...)`) or a list, and the
   conclusion is separate:
   `step(..., assume(...), all n: ...)`.
2. **Success-induction hypotheses order.** The step's hypothesis list
   must contain the IH conclusions first, then all body goals in clause
   order. Missing recursive-call goals produce
   `LPTP-Warning: mismatch in induction step` with the expected list.
3. **The step conclusion is the schema with the inducted predicate's
   antecedent consumed.** For a schema
   `all [t,n]: P(t,n) => Q(t) => R(n,t)`, the step conclusion is
   `Q(t(...)) => R(n_head, t(...))` (here `R(s(n), t(...))`), not
   `all n: P(t(...),n) => ...`.
4. **`@=<` is available from the nat library** with a full theory
   (`leq:transitive`, `leq:antisymmetric`, `leq:totality`,
   `leq:one:success`, `plus:leq:leq`, ...), so proofs should reuse it
   instead of reproving comparison lemmas.
5. **No rewriting under equalities.** After deriving `?m = s(?m0)` and
   `succeeds nat(s(?m0))`, the goal `succeeds nat(?m)` is rejected even
   inside an `exist` whose formula contains the equality. LPTP performs
   no substitution into predicate arguments; state goals already in the
   needed form or add a library lemma that transports the property.
