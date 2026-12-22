# Formal Verification of P59 with LPTP: Experiment Report

## 1. Problem Statement

P59: Construct height-balanced binary trees for a given height. In a
height-balanced binary tree, at every node the heights of the left and
right subtrees differ by at most one. `hbal_tree(H, T)` must enumerate
all such trees of exact height `H` by backtracking, with the constant
`x` in every node. Heights are Peano naturals (`0`, `s(0)`, ...);
`nil` has height `0`.

## 2. Prolog Code

`p59.pl` defines:

```prolog
hbal_tree(0, nil).
hbal_tree(s(0), t(x, nil, nil)).
hbal_tree(s(s(H)), t(x, L, R)) :-
    hbal_tree(s(H), L),
    hbal_tree(s(H), R).
hbal_tree(s(s(H)), t(x, L, R)) :-
    hbal_tree(s(H), L),
    hbal_tree(H, R).
hbal_tree(s(s(H)), t(x, L, R)) :-
    hbal_tree(H, L),
    hbal_tree(s(H), R).

max_nat(0, B, B).
max_nat(s(A), 0, s(A)).
max_nat(s(A), s(B), s(M)) :-
    max_nat(A, B, M).

tree_height(nil, 0).
tree_height(t(_Node, L, R), s(H)) :-
    tree_height(L, HL),
    tree_height(R, HR),
    max_nat(HL, HR, H).

hbal(nil).
hbal(t(x, L, R)) :-
    hbal(L),
    hbal(R),
    tree_height(L, HL),
    tree_height(R, HR),
    almost_equal(HL, HR).
```

`p59.gr` encodes every clause. `hbal_tree/2` has five clauses (two base,
three recursive), `max_nat/3` three, `tree_height/2` two, `hbal/1` two.
The proof depends on P54 (`btree/1`) and P55 (`almost_equal/2`).

## 3. Properties Proved

All proofs are in `p59.pr`. LPTP reports `p59 o.k.` with no errors or
warnings.

| Name | Statement | Technique |
|------|-----------|-----------|
| `max_nat:types` | `nat(A) & nat(B) & max(A,B,M)` implies `nat(M)` | nat induction with inner universal over `B`, completion, cases on `B` |
| `max_nat:existence` | for natural `A`, every natural `B` has a maximum `M` | nat induction, completion |
| `max_nat:uniqueness` | `max(A,B,M1) & max(A,B,M2)` implies `M1 = M2` | nat induction, completion, cases |
| `max_nat:diag` | `max(A,A,A)` | completion |
| `max_nat:step:left` | `max(s(A),B,s(M))` if `max(A,B,M)` | completion |
| `max_nat:step:right` | `max(A,s(B),s(M))` if `max(A,B,M)` | completion |
| `max_nat:zero` | `max(A,B,0)` implies `A = 0 & B = 0` | completion |
| `almost_equal:zero_succ` | `almost_equal(0,s(N))` implies `N = 0` | completion |
| `almost_equal:succ_zero` | `almost_equal(s(N),0)` implies `N = 0` | completion |
| `almost_equal:pred` | `almost_equal(s(A),s(B))` implies `almost_equal(A,B)` | `almost_equal:shape` (P55), three-case analysis |
| `max_nat:balanced_lift` | `nat(N,A0,B0)` and a balanced pair at `N` yields the lifted pair at `s(N)` | direct case analysis on the pair shape |
| `max_nat:balanced_cases` | `almost_equal(A,B)` and `max(A,B,N)` imply `(A,B) = (N,N)` or `N = s(K)` and `(A,B) = (N,K)` or `(K,N)` | nat induction, completion of `max_nat`, `almost_equal` base lemmas |
| `tree_height:types` | `tree_height(T,H)` implies `nat(H)` | structural induction, `max_nat:types` |
| `tree_height:existence` | every binary tree has a height | structural induction, `max_nat:existence` |
| `tree_height:uniqueness` | two heights of the same tree are equal | structural induction, `max_nat:uniqueness` |
| `hbal:btree` | every height-balanced tree is a binary tree | structural induction, completion |
| `hbal_tree:zero:sound` | `hbal_tree(0,T)` implies `btree(T) & tree_height(T,0) & hbal(T)` | completion |
| `hbal_tree:one:sound` | same for height `s(0)` | completion |
| `hbal_tree:node:sound` | children balanced, typed and with max height `H` make `t(x,L,R)` balanced of height `s(H)` | completion |
| `hbal_tree:step:sound` | two-step induction step: IH for `H` and `s(H)` plus `hbal_tree(s(s(H)),T)` imply the invariant at `s(s(H))` | completion of `hbal_tree`, three recursive cases, `hbal_tree:node:sound` |
| `hbal_tree:sound` | for every natural `H`, both `hbal_tree(H,T)` and `hbal_tree(s(H),T)` imply `btree(T) & tree_height(T,H) & hbal(T)` | two-step nat induction (`P(H) & P(s(H))`), base via `zero/one:sound`, step via `step:sound` |
| `tree_height:zero` | `tree_height(T,0)` implies `T = nil` | completion |
| `tree_height:succ:shape` | `tree_height(T,s(H))` exposes a root with child heights and `max(HL,HR,H)` | completion |
| `hbal:shape` | `hbal(T)` is `nil` or a root `t(x,L,R)` with balanced children and almost-equal heights | completion |
| `hbal:node` | `hbal(t(Node,L,R))` implies `Node = x & hbal(L) & hbal(R)` | `hbal:shape`, constructor equality |
| `hbal_tree:zero:complete` | `btree(T) & tree_height(T,0) & hbal(T)` implies `hbal_tree(0,T)` | `tree_height:zero` |
| `hbal_tree:one:complete` | same for height `s(0)` | `tree_height:succ:shape`, `max_nat:zero`, `tree_height:zero`, `hbal:node` |
| `hbal:children` | from `hbal(t(Node,L,R))` and child heights, `Node = x`, children balanced and `almost_equal(HL,HR)` | `hbal:node`, `hbal:shape`, `tree_height:uniqueness` |
| `hbal_tree:step:complete` | two-step induction step: IH for `H` and `s(H)` plus `btree(T) & tree_height(T,s(s(H))) & hbal(T)` imply `hbal_tree(s(s(H)),T)` | `tree_height:succ:shape`, `hbal:children`, `max_nat:balanced_cases`, three height combinations, IH instantiation |
| `theorem(hbal_tree:complete)` | for every natural `H`, both completeness directions for `H` and `s(H)` | two-step nat induction, base via `zero/one:complete`, step via `step:complete` |
| `corollary(hbal_tree:sound:single)` | `nat(H) & hbal_tree(H,T)` implies `btree(T) & tree_height(T,H) & hbal(T)` | split `hbal_tree:sound` conjunction |
| `corollary(hbal_tree:complete:single)` | `nat(H) & btree(T) & tree_height(T,H) & hbal(T)` implies `hbal_tree(H,T)` | split `hbal_tree:complete` conjunction |
| `theorem(hbal_tree:specification)` | `nat(H)` implies `hbal_tree(H,T) <=> btree(T) & tree_height(T,H) & hbal(T)` | both directions from the corollaries |

Total: 29 lemmas + 2 corollaries + 2 theorems = 33 named results.

## 4. Statistics

| File | Lines |
|------|-------|
| `p59.pl` | 38 |
| `p59.gr` | 60 |
| `p59.pr` | 1521 |
| `p59_test.pl` | 78 |

- Proof-to-code ratio (`.pr` / (`.pl` + `.gr`)): about 15.5.
- Tests: 19 checks, all `OK`.
- Enumerated counts for height `0..5`:
  `1, 1, 3, 15, 315, 108675`.

## 5. Difficulties and Lessons Learned

- **Two-step induction is the right schema for `hbal_tree`.** The
  recursive clauses for height `s(s(H))` need both the IH at `H` and the
  IH at `s(H)`. Prove `all h: nat(h) => (P(h) & P(s(h)))` with base
  `P(0) & P(s(0))` and step `P(h) & P(s(h)) => P(s(h)) & P(s(s(h)))`.
  The `step` hypothesis list must contain the conjunction and
  `succeeds nat(?h)`; the conclusion is `P(s(h)) & P(s(s(h)))`.
- **`.gr` completion produces one case per clause.** For
  `max_nat(s(A),B,s(N))` the completion has three branches:
  `(A=..., B=...)` from the first two clauses plus the recursive branch
  `ex a0,b0: A=s(a0) & B=s(b0) & max(a0,b0,N)`. Keeping `succeeds
  nat(...)` conjuncts in each existential is mandatory for the disjunction
  to be derivable.
- **Factor balanced height reasoning into one lemma.** Repeating the
  three-way `max`/`almost_equal` case analysis for each recursive
  `hbal_tree` clause is error-prone; `max_nat:balanced_cases` proves it
  once by induction, and the three cases are then pure equality
  reasoning.
- **`by lemma` needs the exact instantiated conclusion.** For
  `all t: A(?t) => B(?t)`, write the instance `A(term) => B(term)` or the
  whole universal as a proof step before applying the lemma; LPTP does
  not combine an intermediate restatement with the lemma.
- **Each declaration kind has its own keyword.** Previously proven
  `:- lemma` is used with `by lemma(...)`, `:- theorem` with
  `by theorem(...)`, and `:- corollary` with `by corollary(...)`.
  Using `by lemma` on a theorem fails with "incorrect derivation step".
- **A comment cannot follow `:-` on the same line.** `:-% ====`
  is parsed as the directive operator `:-` followed by a comment, giving
  `Syntax error: Operator priority clash`. Put comments on their own
  lines.
- **`cases` on a constructor clash closes a branch.** In a branch with
  `t(...) = nil`, the step `ff` is accepted and finishes the branch.
- **Apply a `&`-conjunction lemma by first deriving the conjunction.**
  A lemma concluding `A & B` cannot be used to derive just `A`; state
  the conjunction, then split it with an `A` step (LPTP's conjunction
  elimination is implicit in the next line mentioning `A`).
