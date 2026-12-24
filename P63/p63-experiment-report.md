# Formal Verification of P63 with LPTP: Experiment Report

## 1. Problem Statement

P63: Construct a complete binary tree with `N` nodes.
`complete_binary_tree(N,T)` with Peano `N`.

## 2. Prolog Code

```prolog
nlist(0, []).
nlist(s(N), [x|L]) :- nlist(N, L).

nils([]).
nils([nil|Hs]) :- nils(Hs).

build_q([], Q) :- nils(Q).
build_q([X|Xs], [t(X,L,R)|Hs]) :-
    append(Hs, [L,R], Q1),
    build_q(Xs, Q1).

complete_binary_tree(N, T) :- nlist(N, L), build_q(L, [T]).
```

`build_q/2` fills the holes of the tree in level order; this yields exactly
the complete (left-adjusted) shape without any arithmetic on addresses.

## 3. Properties Proved

`p63.pr`; LPTP reports `p63 o.k.` with no errors.

| Name | Statement | Technique |
|------|-----------|-----------|
| `nlist:types` | `nlist(N,L) => list(L)` | structural induction, completion |
| `nlist:termination` | `nat(N) => terminates nlist(N,L)` | nat induction, completion |
| `nils:btree` | `nils(Q) => all H: member(H,Q) => btree(H)` | structural induction, completion |
| `nils:termination` | `list(Q) => terminates nils(Q)` | list induction, completion |
| `build_q:termination` | `list(L) & list(Q) => terminates build_q(L,Q)` | list induction on `L`, queue as inner universal |
| `build_q:btree` | `build_q(L,Q) & list(L) & list(Q) => all H: member(H,Q) => btree(H)` | success induction on `build_q`, queue invariant |
| `complete_binary_tree:types` | `complete_binary_tree(N,T) => btree(T)` | completion + `build_q:btree` |
| `complete_binary_tree:termination` | `nat(N) => terminates complete_binary_tree(N,T)` | `nlist:termination`, `nlist:types`, `build_q:termination` |

Total: 8 lemmas. The two `build_q` lemmas use the queue invariant: after
`build_q(L,Q)` succeeds every element of `Q` is a binary tree. The recursive
call's queue is `append(Hs,[L,R],Q1)`, so `append:types:2` gives `list(Q1)`
and `append:member:1/2` turn membership in `Hs`, `L` or `R` into membership
in `Q1`, where the induction hypothesis applies.

## 4. Statistics

| File | Lines |
|------|-------|
| `p63.pl` | 29 |
| `p63.gr` | 45 |
| `p63.pr` | 271 |
| `p63_test.pl` | 52 |

- 8 lemmas; proof-to-code ratio 271 / 29 ≈ 9.3 lines of proof per line
  of program.
- Tests: 10 checks, all `OK`.

## 5. Difficulties and Lessons Learned

- **A level-order split is not the alternating split.** A first version
  built the tree from a list by giving the left subtree the odd positions
  and the right subtree the even positions of the tail. This is the correct
  heap shape only when the last level is full: for 5 nodes it puts the
  fifth node at address 6 instead of 5. The queue-of-holes construction
  (`build_q/2`) is correct for every `N`.
- **Holes are ordinary logic variables.** Head unification
  `build_q([X|Xs],[t(X,L,R)|Hs])` instantiates the next hole in the queue,
  and `nils/1` instantiates the rest to `nil`; no if-then-else is needed.
- **Termination of `build_q` needs `list(Q)` for the base clause.** The
  empty-node clause calls `nils/1`, which terminates only on a proper
  list, so the termination lemma keeps `list(Q)` as an invariant. The step
  is an induction on `list(L)` only: the queue is the inner universal
  (`all q: ...`) and the recursive call's queue `Q1` gets `list(Q1)` from
  `append:types:2` (its second argument `[L,R]` is a list by `list:2`).
- **The queue invariant is a success induction on `build_q`.** The
  induction hypothesis is applied to the recursive call's queue `Q1`;
  membership in the new queue is obtained with `append:member:1` (from
  `Hs`) and `append:member:2` (from `[L,R]`).
- **Step variables must not shadow the schema variables.** The list
  induction schema uses `l0` for the whole list and `q` for the queue,
  while the step's clause variables are `x,l` (the `list/1` cons clause):
  the step conclusion expected by LPTP is
  `all q: list(q) => terminates build_q([x|l],q)` using the schema's own
  `q`. Clause variables of the *inducer* clause must all be listed in
  `step`; variables of the recursive predicate's clauses (`ll,r,hs,q1`)
  are introduced inside the proof and bound by an explicit `all` before
  the final `by completion`, exactly as in P68's traversal termination.
