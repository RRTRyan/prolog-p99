# Formal Verification of P23 with LPTP: Experiment Report

## 1. Problem Statement

P23: Extract a given number of randomly selected elements from a list.
`rnd_select([a,b,c,d,e,f,g,h],3,L)` gives, for example, `L = [e,d,a]`.

## 2. Prolog Code

```prolog
rnd_select(_L, 0, _Cs, []).
rnd_select([Y|Ys], s(N), [C|Cs], [X|R]) :-
    my_length([Y|Ys], Len), nmod(C, Len, K),
    remove_at(X, [Y|Ys], s(K), L1), rnd_select(L1, N, Cs, R).
```

**Modelling randomness.** The project allows only ISO Prolog with no
built-ins, so `random/2` cannot be used. The random numbers become an
input list `Cs` of naturals, read as a stream from a random number
generator. Each choice is reduced modulo the current length (P19's `nmod`)
and the element at that position is removed (P20's `remove_at`). The
theorems hold for **every** choice list, which is the strongest guarantee
available about a randomised algorithm whose generator is unspecified.

## 3. Properties Proved

Eight results (5 lemmas, 2 theorems, 1 corollary).

| # | Name | Statement | Technique |
|---|------|-----------|-----------|
| 1 | `remove_at:delete` | `remove_at(X,L,K,R) ⇒ delete(X,L,R)` (P20 ↔ library) | success induction |
| 2 | `rnd_select:types` | `⇒ nat(N) & list(R) & lh(R) = N` | success induction |
| 3 | **`rnd_select:permutation`** (thm) | `list(L) ⇒ ∃Rest,P: append(R,Rest,P) & permutation(L,P)` | curried success induction; `permutation` clause with 1; `permutation:reflexive` |
| 4 | `rnd_select:member` (cor) | `member(X,R) ⇒ member(X,L)` | 3 + `append:member:1`, `permutation:symmetric/member` |
| 5 | `rnd_select:ground` | `gr(L) ⇒ gr(R)` | curried success induction + `remove_at:ground` |
| 6 | `rnd_select:uniqueness` | same `L,N,Cs` ⇒ same `R` | success induction; uniqueness of `my_length`, `nmod`, `remove_at` |
| 7 | `rnd_select:termination` | `list(L) & nat_list(Cs) ⇒ terminates` | induction on `nat_list(Cs)`; nested conditional termination of the 4-goal body |
| 8 | **`rnd_select:existence`** (thm) | `list(L) & nat_list(Cs) & N @=< lh(L) & N @=< lh(Cs) ⇒ ∃R` | nat induction on `N`; case analysis on `list` and `nat_list` |

Theorem 3 says that `R` is a sub-multiset of `L`: no element is invented
and none is taken twice. With `lh(R) = N` (lemma 2), this is the full
specification of "select N elements".

## 4. Statistics

| Metric | Value |
|--------|-------|
| Lines in `p23.pl` | 10 (2 clauses) |
| Lines in `p23.gr` | 11 |
| Lines in `p23.pr` | 353 |
| Lines in `p23_test.pl` | 68 (10 checks, all OK; 2 run 50 random trials) |
| Lemmas/theorems | 8 (5 lemmas, 2 theorems, 1 corollary) |
| Proof-to-code ratio | ≈ 176:1 (353 / 2 clauses) |
| LPTP runs | 3 |

## 5. Difficulties and Lessons Learned

### Termination by induction on the choice list

Every recursive call consumes exactly one choice. So induction on
`nat_list(Cs)` handles termination without any measure on `L`, and it also
supplies `nat(C)`, which `nmod:termination` needs. The completion
conjunct for the clause with head `[Y|Ys]` is given as
`all [y,ys,n0,x,r0,len,k,l1]: ?l = [?y|?ys] => terminates (body)`. This
works the same way as in P19 and P20.

### Rewriting inside `@=<` and `lh`

From `?l = []` and `lh([]) = 0`, LPTP does not derive
`succeeds s(?n) @=< 0` from `succeeds s(?n) @=< lh(?l)` in one step. It needs
the intermediate atom `succeeds s(?n) @=< lh([])`. Similarly, `?len =
s(lh(?ys))` must be stated before `nmod(?c,s(lh(?ys)),?k)` can be turned
into `nmod(?c,?len,?k)`.

### Using the library permutation

The library defines `permutation(L1,[X|L3]) :- delete(X,L1,L2),
permutation(L2,L3)`. This has exactly the shape of one step of
`rnd_select`, so the only bridge needed is `remove_at:delete`.
