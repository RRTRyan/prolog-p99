# Formal Verification of P07 with LPTP: Experiment Report

## 1. Problem Statement

P07: Flatten a nested list structure. A list whose elements may themselves
be lists becomes a flat list: each list element is replaced by its elements,
recursively. For example, `my_flatten([a,[b,[c,d],e]], X)` gives
`X = [a,b,c,d,e]`.

## 2. Prolog Code

```prolog
my_flatten([], []).
my_flatten([X|Xs], Zs) :-
    my_flatten(X, Ys1), my_flatten(Xs, Ys2), append(Ys1, Ys2, Zs).
my_flatten(X, [X]) :- \+ nil_or_cons(X).

nil_or_cons([]).
nil_or_cons([_X|_L]).

nested([]).
nested([X|Xs]) :- nested(X), nested(Xs).
nested(X) :- \+ nil_or_cons(X).
```

The problem's hint uses `is_list/1`, which the project conventions forbid.
The pure replacement is `nil_or_cons/1`, which tests whether a term is a
list *cell*, together with negation as failure. With this test, the three
clauses are mutually exclusive on ground terms:

- `[]` matches clause 1, and clause 3 fails because `nil_or_cons([])` succeeds.
- `[X|Xs]` matches clause 2, and clause 3 fails.
- Any other ground term matches clause 3 only.

`nested/1` is a specification predicate with the same three-way shape. It
serves as the induction measure for termination and existence. LPTP
cannot induct over arbitrary terms, so the measure has to be an inductive
predicate.

## 3. Properties Proved

Eleven results.

| # | Name | Statement | Technique |
|---|------|-----------|-----------|
| 1 | `nil_or_cons:termination` | `terminates nil_or_cons(X)` | completion |
| 2 | `my_flatten:types` | `my_flatten(X,Y) ⇒ list(Y)` | success induction, 3 steps; `append:types:2` |
| 3 | `my_flatten:ground` | `gr(X) ⇒ gr(Y)` | success induction; `append:ground:1` |
| 4 | `my_flatten:nil` | `my_flatten([],Y) ⇒ Y = []` | completion; the leaf branch contradicts `nil_or_cons([])` |
| 5 | `my_flatten:leaf` | `fails nil_or_cons(X) & my_flatten(X,Y) ⇒ Y = [X]` | completion, **3-way** `cases([case(..),..])` |
| 6 | `my_flatten:cons` | `my_flatten([X|Xs],Y) ⇒ ∃Ys1,Ys2: …` | completion; the leaf branch is refuted |
| 7 | `my_flatten:uniqueness` | same `X` ⇒ same `Y` | success induction + unfolding lemmas 4–6 + `append:uniqueness` |
| 8 | `my_flatten:termination` | `nested(X) & gr(X) ⇒ terminates my_flatten(X,Z)` | induction on `nested`; triple-conjunction termination; explicit per-clause completion conjuncts |
| 9 | `my_flatten:existence` | `nested(X) & gr(X) ⇒ ∃Y my_flatten(X,Y)` | induction on `nested`; `append:existence` |
| 10 | `my_flatten:flat` (thm) | `my_flatten(X,Y) & member(E,Y) ⇒ fails nil_or_cons(E)` | success induction; `append:member:3` |
| 11 | `my_flatten:idempotent` (thm) | `list(L) & (∀E∈L: fails nil_or_cons(E)) ⇒ my_flatten(L,L)` | list induction |

Results 10 and 11 give the functional specification. The output never
contains a list cell, and on a list that already has no list cells,
`my_flatten` is the identity. So flattening twice is the same as flattening
once.

## 4. Statistics

| Metric | Value |
|--------|-------|
| Lines in `p07.pl` | 23 (incl. `append/3`) |
| Lines in `p07.gr` | 34 |
| Lines in `p07.pr` | 424 |
| Lines in `p07_test.pl` | 100 (23 checks, all OK) |
| Lemmas/theorems | 11 (9 lemmas, 2 theorems) |
| Proof-to-code ratio | ≈ 53:1 (424 / 8 clauses) |
| Errors on first attempt | 0 in stages 1 and 3; 2 in stage 2 (termination of the leaf step, fixed on the 3rd attempt) |

## 5. Difficulties and Lessons Learned

### Termination completion on a variable argument

In the leaf step of `my_flatten:termination`, the call is
`my_flatten(?x,?z)` with an unknown `?x`. `terminates … by completion` then
requires one conjunct **per clause**, of the form
`all Vars: HeadEquations => terminates Body`. This comes from `cmp.pl`,
`cmp__op_clause(terminates, …)`:

- The fact clause contributes `tt` automatically.
- The cons clause must be given as
  `all [x0,xs,ys1,ys2]: ?x = [?x0|?xs] => terminates (my_flatten(?x0,?ys1) & …)`.
  It is proved by `assume(?x = [?x0|?xs], […, ff], terminates (…))`, using
  `fails nil_or_cons(?x)`.
- The leaf clause needs `terminates nil_or_cons(?x)` and `gr(?x)`, because
  the body is a negation.

Stating `all [x0,xs]: ?x = [?x0|?xs] => ff` instead is not enough. LPTP does
not turn it into the termination conjunct itself.

### Negation in success induction

In a success-induction step for a clause `H :- \+ G`, the step hypothesis is
`fails G`, as in the `mgu` example. In completions, a negated body appears as
`fails G`, and a `succeeds G` derived in the same branch closes it with
`ff`. Deriving `succeeds nil_or_cons(?x)` from `?x = []` works through
LPTP's equality reasoning.

### Three-way case analysis

A predicate with three clauses gives a 3-way completion disjunction. LPTP's
list form `cases([case(F1,D1), case(F2,D2), case(F3,D3)], Concl)` (see
`examples/alpha`) handles it directly. The 5-argument `cases` form is only
for two branches.

### Unfolding lemmas pay off

Factoring the completion of `my_flatten` on `[]`, on a cons cell and on a
leaf into three small lemmas (4–6) kept the uniqueness proof short. Each
step of the induction calls one unfolding lemma instead of redoing a 3-way
case analysis.
