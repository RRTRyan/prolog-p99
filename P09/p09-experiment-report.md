# Formal Verification of P09 with LPTP: Experiment Report

## 1. Problem Statement

P09: Pack consecutive duplicates of list elements into sublists. For
example, `pack([a,a,a,a,b,c,c,a,a,d,e,e,e,e], X)` gives
`X = [[a,a,a,a],[b],[c,c],[a,a],[d],[e,e,e,e]]`.

## 2. Prolog Code

```prolog
pack([], []).
pack([X|Xs], [Z|Zs]) :- transfer(X, Xs, Ys, Z), pack(Ys, Zs).

transfer(X, [], [], [X]).
transfer(X, [Y|Ys], [Y|Ys], [X]) :- \+ X = Y.
transfer(X, [X|Xs], Ys, [X|Zs]) :- transfer(X, Xs, Ys, Zs).

% specification predicates
concat([], []).
concat([L|Ls], R) :- concat(Ls, R1), append(L, R1, R).
run([_X]).
run([X,X|L]) :- run([X|L]).
```

This is the classic P-99 solution. `transfer` cuts the leading run off the
list, and `pack` recurses on the remainder `Ys`.

## 3. Properties Proved

Nineteen results.

### `transfer/4` (9 lemmas)

| Name | Statement | Technique |
|------|-----------|-----------|
| `transfer:append` | `transfer(X,Xs,Ys,Z) ⇒ append(Z, Ys, [X\|Xs])` | success induction |
| `transfer:suffix` | `⇒ ∃W: append(W, Ys, Xs)` | success induction |
| `transfer:head` | `⇒ ∃Z1: Z = [X\|Z1]` | success induction |
| `transfer:run` | `⇒ run(Z)` | success induction + `transfer:head` |
| `transfer:types` | `⇒ list(Z)` | success induction |
| `transfer:ground` | `gr(X) & gr(Xs) ⇒ gr(Ys) & gr(Z)` | success induction |
| `transfer:termination` | `list(Xs) & gr(X) & gr(Xs) ⇒ terminates` | list induction |
| `transfer:uniqueness` | equal inputs ⇒ `Ys` and `Z` equal | success induction; overlapping clauses refuted |
| `transfer:existence` | `list(Xs) ⇒ ∃Ys,Z: transfer(X,Xs,Ys,Z)` | list induction; `?x = ?y \/ ?x <> ?y` |

### `pack/2` (10 results)

| Name | Statement | Technique |
|------|-----------|-----------|
| `pack:types` | `⇒ list(L) & list(Ps)` | success induction + `transfer:append` |
| `pack:ground` | `gr(L) ⇒ gr(Ps)` | success induction |
| `pack:concat` (thm) | `pack(L,Ps) ⇒ concat(Ps, L)` | success induction + `transfer:append` |
| `pack:run` (thm) | `pack(L,Ps) & member(P,Ps) ⇒ run(P)` | success induction + `transfer:run` |
| `pack:uniqueness` | same `L` ⇒ same `Ps` | success induction + `transfer:uniqueness` |
| `pack:bound` | `transfer(X,Xs,Ys,Z) & list(Xs) & lh(Xs) =< N ⇒ list(Ys) & lh(Ys) =< N` | `transfer:suffix` + `append:lh:leq:second` + `leq:transitive` |
| `pack:termination:bound` | `nat(N) ⇒ ∀L: list(L) & gr(L) & lh(L) =< N ⇒ terminates pack(L,Ps)` | **nat induction on a length bound** |
| `pack:termination` (thm) | `list(L) & gr(L) ⇒ terminates pack(L,Ps)` | `N := lh(L)`, `leq:reflexive` |
| `pack:existence:bound` | same bound pattern, `⇒ ∃Ps` | nat induction on a length bound |
| `pack:existence` (thm) | `list(L) ⇒ ∃Ps: pack(L,Ps)` | `N := lh(L)` |

Functional correctness is the combination of `pack:concat` and `pack:run`.
Flattening the result one level gives back the input, and every sublist is a
non-empty run of equal elements.

## 4. Statistics

| Metric | Value |
|--------|-------|
| Lines in `p09.pl` | 22 (incl. specification predicates and `append/3`) |
| Lines in `p09.gr` | 38 |
| Lines in `p09.pr` | 578 |
| Lines in `p09_test.pl` | 96 (20 checks, all OK) |
| Lemmas/theorems | 19 (15 lemmas, 4 theorems) |
| Proof-to-code ratio | ≈ 116:1 (578 / 5 program clauses) |
| Errors on first attempt | 1 root cause in stage 1 (`transfer:head`, 3 errors); 0 in stage 2 |

## 5. Difficulties and Lessons Learned

### Recursion on a suffix needs a measure

`pack([X|Xs],…)` calls `pack(Ys,…)`, where `Ys` is a suffix of `Xs`, not the
tail itself. Structural list induction therefore gives no usable IH. The fix
is the reference's strengthened nat induction on a length bound:
`∀N. ∀L: lh(L) =< N ⇒ P(L)`. The induction is wrapped by choosing `N = lh(L)`.
The one key lemma, `pack:bound`, converts "suffix" (`transfer:suffix`)
into `lh(Ys) =< N` with two library corollaries. In each step, the bound
moves from `lh([X|Xs]) =< s(N)` to `lh(Xs) =< N` through `lh:cons` and
unfolding `s(_) @=< s(_)` by completion.

### Existential witnesses need an explicit equation

`ex z1: [?x] = [?x|?z1]` was rejected as a single step. It went through
once the witness equation was stated first:

```prolog
[[?x] = [?x|[]],
 ex z1: [?x] = [?x|?z1]]
```

### Probe files remain the fastest way to find a completion

The shape of the completion of `transfer(?x,[?y|?ys],?v,?w)` was found with
one probe run, as in P08. In the clause-3 branch, the merged variable is
`?x` (`?x = ?y & ?w = [?x|?zs] & …`). An equation between identical terms
(`?x = ?x`) is dropped from the completion, but `?x <> ?x` is kept.

### Plain `by completion` was enough for `transfer:termination`

Unlike P07 and P08, `transfer:termination` needed no explicit per-clause
conjuncts. With `gr(?x)`, `gr(?y)` and `all zs: terminates transfer(?x,?l,?ys,?zs)`
in context, LPTP derived both implications of the termination completion
by itself. Explicit conjuncts are only needed when a branch must be
*refuted*, as with the cons branch of P07's leaf case.
