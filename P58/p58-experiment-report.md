# Formal Verification of P58 with LPTP: Experiment Report

## 1. Problem Statement

P58: Generate-and-test paradigm. Construct all symmetric, completely
balanced binary trees with a given number of nodes. Node labels are `x`.
A completely balanced tree has left/right subtree node counts differing
by at most one at every node; a symmetric tree is its own mirror image
(P56). The result must be returned as a list in generator order.

## 2. Prolog Code

`p58.pl` defines:

```prolog
sym_cbal_trees(N, Ts) :-
    all_cbal_trees(N, Cs),
    filter_symmetric(Cs, Ts).

all_cbal_trees(0, [nil]).
all_cbal_trees(s(N), Ts) :-
    sum_pairs(N, Pairs),
    balanced_pairs(Pairs, BPs),
    trees_for_pairs(BPs, Ts).

sum_pairs(0, [p(0,0)]).
sum_pairs(s(N), [p(0,s(N))|Rest]) :-
    sum_pairs(N, Pairs),
    shift_pairs(Pairs, Rest).

shift_pairs([], []).
shift_pairs([p(L,R)|Ps], [p(s(L),R)|Rest]) :-
    shift_pairs(Ps, Rest).

balanced_pairs([], []).
balanced_pairs([p(L,R)|Ps], [p(L,R)|Rest]) :-
    almost_equal(L, R),
    balanced_pairs(Ps, Rest).
balanced_pairs([p(L,R)|Ps], Rest) :-
    \+ almost_equal(L, R),
    balanced_pairs(Ps, Rest).

trees_for_pairs([], []).
trees_for_pairs([p(L,R)|Ps], Ts) :-
    all_cbal_trees(L, Ls),
    all_cbal_trees(R, Rs),
    combine(Ls, Rs, Here),
    trees_for_pairs(Ps, Rest),
    append(Here, Rest, Ts).

combine([], _, []).
combine([L|Ls], Rs, Ts) :-
    pair_with(L, Rs, Here),
    combine(Ls, Rs, Rest),
    append(Here, Rest, Ts).

pair_with(_, [], []).
pair_with(L, [R|Rs], [t(x,L,R)|Ts]) :-
    pair_with(L, Rs, Ts).

filter_symmetric([], []).
filter_symmetric([T|Ts], [T|Rest]) :-
    symmetric(T),
    filter_symmetric(Ts, Rest).
filter_symmetric([T|Ts], Rest) :-
    \+ symmetric(T),
    filter_symmetric(Ts, Rest).
```

`p58.gr` encodes every clause; the base list `[nil]` is encoded as a cons
cell `[n('.',2),[n(nil,0)],[n([],0)]]`.

## 3. Properties Proved

All proofs are in `p58.pr`. LPTP reports `p58 o.k.` with no errors or
warnings.

| Name | Statement | Technique |
|------|-----------|-----------|
| `shift_pairs:member:1` | every pair in the shifted list has a predecessor pair in the source | structural induction on `shift_pairs/2`, completion |
| `shift_pairs:member:2` | every source pair appears shifted in the result | structural induction |
| `shift_pairs:plus` | shifting preserves `plus(L,R,N)` at `N := s(N)` | induction + `plus` lemmas |
| `sum_pairs:sound` | every pair in `sum_pairs(N,Ps)` satisfies `plus(L,R,N)` | nat induction, completion, `shift_pairs:plus` |
| `sum_pairs:complete` | every pair satisfying `plus(L,R,N)` is in `sum_pairs(N,Ps)` | nat induction, completion |
| `sum_pairs:nat` | `sum_pairs(N,Ps)` implies `nat(N)` | nat induction |
| `balanced_pairs:sound` | every output pair is in the input and satisfies `almost_equal` | list induction |
| `balanced_pairs:complete` | every input pair satisfying `almost_equal` is kept | list induction + completion |
| `balanced_pairs:pairs_ok` | combined pair invariant for `sum_pairs` + `balanced_pairs` | composition of soundness lemmas |
| `pair_with:sound` | every tree yielded for `L` uses an `R` from the list | list induction |
| `pair_with:complete` | every `t(x,L,R)` for `R` in the list is yielded | list induction |
| `combine:sound` | every tree in the Cartesian product uses members of both lists | list induction, `pair_with:sound`, `append:member:1/2` |
| `combine:complete` | every `t(x,a,b)` from both lists is in the product | list induction, `pair_with:complete`, `append:member` |
| `combine:shape` | every member of the product has shape `t(x,a,b)` with members `a,b` | list induction, `pair_with:sound`, completion |
| `pair_conditions:tail` | pair invariant passes from a cons list to its tail | direct implication proof |
| `trees_for_pairs:sound` | bounded invariant: every produced tree is a `cbal_tree` of the successor size | list induction with flattened bounded universal; uses `combine:shape`, `plus:leq:children`, and child type/soundness assumptions |
| `trees_for_pairs:complete` | bounded invariant: every combination of child `cbal_tree`s occurs in the result | list induction; uses `plus:leq:children`, `combine:sound`, `append:member` |
| `filter_symmetric:sound` | every kept tree came from the input and is symmetric | list induction |
| `filter_symmetric:complete` | every symmetric input tree is kept | list induction |
| `plus:leq:children` | if `plus(l,r,n)` and `nat(n)` then `l <= n` and `r <= n` | arithmetic, `uniqueness(@+,2)`, `plus:commutative`, `leq:transitive` |
| `cbal_sound:curry` | curry a triple-quantified soundness IH into the inner-universal form needed by `trees_for_pairs` | direct quantifier manipulation |
| `cbal_complete:curry` | dual currying for completeness | direct quantifier manipulation |
| `all_cbal_trees:zero:sound` | base case `N = 0` soundness via completion and `[nil]` membership | completion + cases |
| `all_cbal_trees:zero:complete` | base case `N = 0` completeness | completion + cases |
| `all_cbal_trees:sound` (lemma) | bounded soundness: `nat(n)`, `n <= bound`, `all_cbal_trees(n,ts)`, `member(t,ts)` imply `cbal_tree(n,t)` | induction on `bound`; base via `n <= 0`, step via `nat(n)` cases and `trees_for_pairs:sound` |
| `all_cbal_trees:complete` (lemma) | bounded completeness: every `cbal_tree(n,t)` with `n <= bound` appears in `ts` | dual bounded induction; completion of `cbal_tree`, `sum_pairs:complete`, `balanced_pairs:complete`, `trees_for_pairs:complete` |
| `theorem(all_cbal_trees:sound)` | unbounded soundness for any natural `N` | instantiate bounded lemma with `bound := N` using `leq:reflexive` |
| `theorem(all_cbal_trees:complete)` | unbounded completeness for any natural `N` | dual instantiation |
| `theorem(sym_cbal_trees:specification)` | `succeeds member(t,Ts) <=> succeeds cbal_tree(N,t) & succeeds symmetric(t)` for a successful `sym_cbal_trees(N,Ts)` and natural `N` | completion of `sym_cbal_trees`, both directions using `all_cbal_trees` sound/complete and `filter_symmetric` sound/complete |

Total: 26 lemmas + 3 theorems = 29 named results.

## 4. Statistics

| File | Lines |
|------|-------|
| `p58.pl` | 68 |
| `p58.gr` | 112 |
| `p58.pr` | 1609 |
| `p58_test.pl` | 69 |

- Proof-to-code ratio (`.pr` / (`.pl` + `.gr`)): about 8.9.
- Tests: 14 checks, all `OK`.
- Checked counts for `N = 0..15`: `1,1,0,1,0,2,0,1,0,4,0,4,0,4,0,1`;
  `N = 57` yields 256 symmetric trees.

## 5. Difficulties and Lessons Learned

- **`.gr` must encode `[nil]` as a cons.** An early `.gr` entry used
  `[n(nil,0)]` (the term `nil`) instead of
  `[n('.',2),[n(nil,0)],[n([],0)]]` (the singleton list `[nil]`).
  Completion then produced `?ts = nil`, so the proof step `?ts = [nil]`
  was rejected as underivable. Fixing the ground representation made the
  base-case sound/complete proofs immediately work.
- **Completion of `nat(?n)` needs the recursive body in the case.** For
  `def succeeds nat(?n) by completion`, the two cases are `?n = 0` and
  `ex j: ?n = s(?j) & succeeds nat(?j)`. Omitting `succeeds nat(?j)`
  leaves the disjunction `?n = 0 \/ ex j: ?n = s(?j)` underivable.
- **Bounded induction for all `N <= bound`.** Use the induction formula
  `all bound: succeeds nat(?bound) => all n: ... n @=< bound ...`; in the
  step, first complete `nat(?n)` and split on `?n = 0` versus `?n = s(?j)`.
  From `s(?j) @=< s(?bound)`, completion gives `?j @=< ?bound`, allowing
  the IH at `bound` and child calls from `plus:leq:children`.
- **Currying helps nested universals.** `trees_for_pairs:sound/complete`
  expect an inner `all t0: member(t0,ls) => cbal_tree(m,t0)` under a
  bounded quantifier. Proving `cbal_sound:curry` and
  `cbal_complete:curry` as separate lemmas avoids nested `exist`/`assume`
  difficulties when the induction hypothesis has a triple quantifier.
- **Flattened bounded universals avoid variable-goal issues.** For
  `trees_for_pairs:sound`, put the bound, size, and membership condition
  in one flat implication with a conjunction antecedent. Inside the
  `combine:shape` branch, deriving `l,r <= bound` via
  `plus:leq:children` + `leq:transitive` was essential to apply the
  bounded child-soundness hypothesis.
- **`by lemma` with existential consequents** works best when the needed
  predicate fact (e.g. `succeeds trees_for_pairs(...)`) and the two
  quantified hypotheses are restated explicitly in the branch before
  invoking `trees_for_pairs:sound/complete`.
- **Instantiate bounded theorems with reflexivity.** The unbounded
  `all_cbal_trees:sound/complete` theorems follow in two lines from the
  bounded lemmas using `theorem(leq:reflexive)` to obtain `N @=< N`.
- **Classes of helpers as direct lemmas.** `filter_symmetric` and
  `balanced_pairs` complete/soundness proofs are simplest as separate
  list inductions; the full `sym_cbal_trees` theorem then only needs
  completion plus the four implication lemmas.
