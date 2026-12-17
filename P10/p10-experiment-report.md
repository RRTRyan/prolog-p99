# Formal Verification of P10 with LPTP: Experiment Report

## 1. Problem Statement

P10: Run-length encoding of a list. Using the result of P09, each run of
consecutive duplicates is encoded as a term `[N,E]`, where `N` is the
number of copies of `E`. For example, `encode([a,a,a,a,b,c,c,a,a,d,e,e,e,e], X)`
gives `X = [[4,a],[1,b],[2,c],[2,a],[1,d],[4,e]]`, with `N` as a Peano natural.

## 2. Prolog Code

```prolog
encode(L1, L2) :- pack(L1, L), transform(L, L2).

transform([], []).
transform([[X|Xs]|Ys], [[N,X]|Zs]) :- my_length([X|Xs], N), transform(Ys, Zs).

% specification predicates
replicate(0, _X, []).
replicate(s(N), X, [X|L]) :- replicate(N, X, L).

decode([], []).
decode([[N,X]|R], L) :- replicate(N, X, P), decode(R, L1), append(P, L1, L).
```

`pack/2` comes from **P09** and `my_length/2` from **P04**. `decode/2` is
the inverse operation, close to P12. It is used here only to state
correctness.

## 3. Properties Proved

Eighteen results.

| # | Name | Statement | Technique |
|---|------|-----------|-----------|
| 1 | `run:types` | `run(P) ⇒ list(P)` | success induction |
| 2 | `run:cons` | `run(P) ⇒ ∃X,Xs: P = [X\|Xs]` | success induction |
| 3 | `run:member` | `run(P) & member(U,P) & member(E,P) ⇒ E = U` | success induction, curried |
| 4 | `replicate:my_length:aux` | `my_length(L,N) ⇒ ∀A: (∀E∈L: E = A) ⇒ replicate(N,A,L)` | induction on `my_length` |
| 5 | `replicate:run` (cor) | `run([X\|Xs]) & my_length([X\|Xs],N) ⇒ replicate(N,X,[X\|Xs])` | 3 + 4 |
| 6 | `transform:types` | `⇒ list(L) & list(R)` | success induction |
| 7 | `transform:ground` | `gr(L) ⇒ gr(R)` | success induction + `my_length:ground` (P04) |
| 8 | `transform:termination` | `list(L) & (∀Q∈L: list(Q)) ⇒ terminates` | list induction, explicit clause conjunct |
| 9 | `transform:uniqueness` | same `L` ⇒ same `R` | success induction + `my_length:uniqueness` |
| 10 | `transform:existence` | `list(L) & (∀Q∈L: run(Q)) ⇒ ∃R` | list induction + 1, 2 + `my_length:existence` |
| 11 | `transform:decode` | `transform(Ps,R) & concat(Ps,L) & (∀Q∈Ps: run(Q)) ⇒ decode(R,L)` | success induction + 5 |
| 12 | `pack:runs` | `pack(L,Ps) ⇒ ∀Q∈Ps: run(Q)` | restates `pack:run` (P09) with a bound variable |
| 13 | **`encode:decode`** (thm) | `encode(L,R) ⇒ decode(R,L)` | `pack:concat` (P09) + 12 + 11 |
| 14 | `encode:types` | `⇒ list(L) & list(R)` | wrapper |
| 15 | `encode:ground` | `gr(L) ⇒ gr(R)` | wrapper |
| 16 | `encode:termination` | `list(L) & gr(L) ⇒ terminates` | `pack:termination` + 12 + 1 + 8 |
| 17 | `encode:uniqueness` | same `L` ⇒ same `R` | `pack:uniqueness` + 9 |
| 18 | `encode:existence` (thm) | `list(L) ⇒ ∃R: encode(L,R)` | `pack:existence` + 12 + 10 |

The main theorem, 13, is a **round-trip correctness** statement: decoding
the run-length code of a list gives the list back. Together with 17, it
shows that `encode` is a function and that `decode` is its left inverse.

## 4. Statistics

| Metric | Value |
|--------|-------|
| Lines in `p10.pl` | 18 |
| Lines in `p10.gr` | 33 |
| Lines in `p10.pr` | 525 |
| Lines in `p10_test.pl` | 100 (17 checks, all OK) |
| Lemmas/theorems | 18 (14 lemmas, 3 theorems, 1 corollary) |
| Proof-to-code ratio | ≈ 175:1 (525 / 3 program clauses) |
| Errors on first attempt | 0 (both stages) |

## 5. Difficulties and Lessons Learned

### Cross-problem reuse is where the earlier effort pays off

Every hard part of P10 was already done. Termination and existence of
`pack` came from P09 (the nat-bound induction), and the facts about
`my_length` came from P04. The new proofs are a list induction for
`transform` and one-screen wrappers for `encode`. Both stages checked on
the first run.

### Preconditions on the elements of a list

`transform` needs each element to be a non-empty list for termination and
existence. These preconditions are stated as bounded universals,
`∀Q: member(Q,L) ⇒ list(Q)` or `run(Q)`. In the induction step, the hypothesis
for the tail is rebuilt with a small `assume(member(?q,?l), […], …)` that goes
through `member(?q,[?p|?l])`. P09's `pack:run` has `p` among its quantified
variables, so lemma 12 restates it in this bounded form for direct use.

### Variable-name hygiene in curried formulas

The step variables of `transform`'s clauses (`x`, `p`, …) must not be reused as
bound variables of the curried formula. That is why the bound variables are
named `q`, `a` and `u` (P02's shadowing pitfall again).
