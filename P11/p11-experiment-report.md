# Formal Verification of P11 with LPTP: Experiment Report

## 1. Problem Statement

P11: Modified run-length encoding. Change the result of P10 so that an element
with no duplicates is simply copied into the result list. Only runs of
length at least 2 are written as `[N,E]` terms:
`encode_modified([a,a,a,a,b,c,c,a,a,d,e,e,e,e], X)` gives
`X = [[4,a],b,[2,c],[2,a],d,[4,e]]`, with Peano counts.

## 2. Prolog Code

```prolog
encode_modified(L1, L2) :- encode(L1, L), modify(L, L2).

modify([], []).
modify([[s(0),X]|Ys], [X|Zs]) :- modify(Ys, Zs).
modify([[s(s(N)),X]|Ys], [[s(s(N)),X]|Zs]) :- modify(Ys, Zs).

% specification predicate
code([]).
code([[s(N),_X]|R]) :- nat(N), code(R).
```

`encode/2` comes from **P10**, which builds on P09 and P04. The two
recursive clauses of `modify` have disjoint heads (`s(0)` against `s(s(N))`),
so the predicate needs no `\+`.

## 3. Properties Proved

Fourteen results.

| # | Name | Statement | Technique |
|---|------|-----------|-----------|
| 1 | `transform:code` | `transform(Ps,R) ⇒ code(R)` | success induction + completion of `my_length` + `my_length:types` |
| 2 | `encode:code` (cor) | `encode(L,R) ⇒ code(R)` | completion of `encode` + 1 |
| 3 | `modify:types` | `⇒ list(R) & list(Z)` | success induction (3 steps) |
| 4 | `modify:termination` | `list(R) ⇒ terminates modify(R,Z)` | list induction, `by completion` |
| 5 | `modify:ground` | `gr(R) ⇒ gr(Z)` | curried success induction |
| 6 | `modify:uniqueness` | same `R` ⇒ same `Z` | success induction + completion |
| 7 | `modify:existence` | `code(R) ⇒ ∃Z` | induction on `code`, case `N = 0` or `N = s(N0)` via completion of `nat` |
| 8 | `modify:length` | `modify(R,Z) & length(R,K) ⇒ length(Z,K)` | curried success induction |
| 9 | `encode_modified:types` | `⇒ list(L) & list(Z)` | wrapper over `encode:types` + 3 |
| 10 | `encode_modified:ground` | `gr(L) ⇒ gr(Z)` | wrapper |
| 11 | `encode_modified:termination` | `list(L) & gr(L) ⇒ terminates` | `encode:termination` + 4 |
| 12 | `encode_modified:uniqueness` | same `L` ⇒ same `Z` | `encode:uniqueness` + 6 |
| 13 | `encode_modified:existence` (thm) | `list(L) ⇒ ∃Z` | `encode:existence` + 2 + 7 |
| 14 | `encode_modified:length` (thm) | same number of entries as the P10 code | `encode:uniqueness` + 8 |

## 4. Statistics

| Metric | Value |
|--------|-------|
| Lines in `p11.pl` | 19 |
| Lines in `p11.gr` | 28 |
| Lines in `p11.pr` | 360 |
| Lines in `p11_test.pl` | 74 (12 checks, all OK) |
| Lemmas/theorems | 14 (11 lemmas, 2 theorems, 1 corollary) |
| Proof-to-code ratio | ≈ 90:1 (360 / 4 clauses of `modify`/`encode_modified`) |
| Errors on first attempt | 0 |

## 5. Difficulties and Lessons Learned

### Pattern matching instead of negation

The obvious version, `[1,X] → X` and otherwise `[N,X]` with `\+ N = s(0)`,
would bring back the ground-only termination of P07–P09. Splitting the
count into `s(0)` and `s(s(N))` in the heads keeps `modify` free of
negation. Termination then needs only `list(R)`, and the uniqueness proof
needs no `<>` reasoning, because the completion already rules out the
other clause.

### Existence needs to know the count is at least 1

`modify` fails on `[0,X]`, so existence needs a precondition. The
specification predicate `code/1` records exactly what P10 produces. One
unfolding of `my_length([X|Xs],N)` by completion gives `N = s(M)` with
`nat(M)` (lemma 1), and in the proof of lemma 7 one unfolding of `nat(N)`
picks the `modify` clause.

### Reuse

All the hard facts (termination and existence of `pack`, uniqueness of
`encode`) come from P09 and P10. The proof checked on the first run.
