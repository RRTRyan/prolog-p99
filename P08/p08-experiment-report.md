# Formal Verification of P08 with LPTP: Experiment Report

## 1. Problem Statement

P08: Eliminate consecutive duplicates of list elements. Each run of
repeated elements is replaced with a single copy, and the order is kept.
For example, `compress([a,a,a,a,b,c,c,a,a,d,e,e,e,e], X)` gives
`X = [a,b,c,a,d,e]`.

## 2. Prolog Code

```prolog
compress([], []).
compress([X], [X]).
compress([X,X|Xs], Zs) :- compress([X|Xs], Zs).
compress([X,Y|Ys], [X|Zs]) :- \+ X = Y, compress([Y|Ys], Zs).

compressed([]).
compressed([_X]).
compressed([X,Y|L]) :- \+ X = Y, compressed([Y|L]).
```

Equal neighbours are caught by head unification (`[X,X|Xs]`), and
different neighbours by `\+ X = Y`. `compressed/1` is a specification
predicate. It is not used by `compress`; it exists to state correctness.

## 3. Properties Proved

Thirteen results.

| # | Name | Statement | Technique |
|---|------|-----------|-----------|
| 1 | `compress:types` | `⇒ list(L) & list(Z)` | success induction, 4 steps |
| 2 | `compress:ground` | `gr(L) ⇒ gr(Z)` | success induction |
| 3 | `compress:termination` | `list(L) & gr(L) ⇒ terminates compress(L,Z)` | list induction; explicit per-clause completion conjuncts; `gr` for the negation |
| 4 | `compress:head` | `compress(L,Z) ⇒ ∀U,L1: L = [U\|L1] ⇒ ∃Z1: Z = [U\|Z1]` | success induction with the shape as a hypothesis |
| 5 | `compress:head:cons` (cor) | `compress([X\|L],Z) ⇒ ∃Z1: Z = [X\|Z1]` | instance of 4 |
| 6 | `compress:uniqueness` | same `L` ⇒ same `Z` | success induction; the overlapping clauses are refuted (`?x <> ?x`, or `?x = ?y` against `?x <> ?y`) |
| 7 | `compress:existence:cons` | `list(L) ⇒ ∃Z: compress([X\|L],Z)` | list induction; case split `?x = ?y \/ ?x <> ?y` |
| 8 | `compress:existence` (thm) | `list(L) ⇒ ∃Z: compress(L,Z)` | unfold `list` + 7 |
| 9 | `compress:compressed` (thm) | `compress(L,Z) ⇒ compressed(Z)` | success induction + 5 |
| 10 | `compress:member:1` | `member(E,Z) ⇒ member(E,L)` | success induction |
| 11 | `compress:member:2` | `member(E,L) ⇒ member(E,Z)` | success induction |
| 12 | `compress:fixpoint` (thm) | `compressed(L) ⇒ compress(L,L)` | induction on `compressed` |
| 13 | `compress:compressed:identity` (cor) | `compressed(L) & compress(L,Z) ⇒ Z = L` | 12 + 6 |

Functional correctness is the combination of 9, 10/11 and 12/13. The output
has no adjacent duplicates and the same elements as the input, and
`compress` leaves any list that already has no adjacent duplicates unchanged.

Uniqueness and existence hold for **all** lists, not just ground ones:
LPTP's success semantics does not need `gr`. Only termination needs it,
because of the negation.

## 4. Statistics

| Metric | Value |
|--------|-------|
| Lines in `p08.pl` | 11 |
| Lines in `p08.gr` | 26 |
| Lines in `p08.pr` | 489 |
| Lines in `p08_test.pl` | 110 (24 checks, all OK) |
| Lemmas/theorems | 13 (7 lemmas, 4 theorems, 2 corollaries) |
| Proof-to-code ratio | ≈ 70:1 (489 / 7 clauses) |
| Errors on first attempt | 0 in stage 1; 3 in stage 2 (2 root causes, fixed on 2nd attempt) |

## 5. Difficulties and Lessons Learned

### Probing the exact completion formula

For the call `compress([?x,?y|?ys],?w)`, clause 3 (`[X,X|Xs]`) contributes
`?x = ?y & succeeds compress([?x|?ys],?w)`. LPTP picks `?x` as the
representative of the merged variable. Guessing `?y = ?x & … [?x|?ys]` gave
`underivable formula`. A throw-away **probe file** in `LPTP/tmp` with four
candidate disjunctions, each stated as `assume(…, [def … by completion], D)`,
identified the right one in a single run. This is much faster than
iterating on the real proof.

### A shape property needs the shape as a hypothesis

`compress:head` cannot be stated as `succeeds compress([?x|?l],?z) ⇒ …`,
because LPTP refuses compound arguments in the induction formula. Instead,
the shape is a hypothesis: `succeeds compress(?l,?z) ⇒ ∀u,l1: ?l = [?u|?l1] ⇒ …`.
The cons form is then a corollary obtained by instantiating `u, l1`.

### Again: no substitution after a case equation

In `compress:existence`, the `?l = []` branch needed the explicit step
`succeeds compress(?l,[])` between `succeeds compress([],[])` and
`ex z: succeeds compress(?l,?z)`. This is the same pitfall as in P01.

### Overlapping clauses on equal neighbours

On `[X,X|Xs]`, clause 4 also matches, but its body is `\+ X = X`. In the
completion, this branch carries `?x <> ?x`. LPTP closes it as soon as
`?x = ?x` is stated, which gives `ff`. In the other direction, clause 3's branch
`?x = ?y & …` contradicts the step hypothesis `?x <> ?y` directly.
