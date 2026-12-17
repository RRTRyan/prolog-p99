# Formal Verification of P13 with LPTP: Experiment Report

## 1. Problem Statement

P13: Run-length encoding of a list (direct solution). Count the
duplicates directly instead of building the sublists of P09, and use the
P11 result format: `encode_direct([a,a,a,a,b,c,c,a,a,d,e,e,e,e], X)` gives
`X = [[4,a],b,[2,c],[2,a],d,[4,e]]`.

## 2. Prolog Code

```prolog
encode_direct([], []).
encode_direct([X|Xs], [T|Zs]) :-
    count(X, Xs, Ys, N), entry(N, X, T), encode_direct(Ys, Zs).

count(_X, [], [], s(0)).
count(X, [Y|Ys], [Y|Ys], s(0)) :- \+ X = Y.
count(X, [X|Xs], Ys, s(N)) :- count(X, Xs, Ys, N).

entry(s(0), X, X).
entry(s(s(N)), X, [s(s(N)),X]).
```

## 3. Properties Proved

Eighteen results (14 lemmas, 3 theorems, 1 corollary).

| # | Name | Statement | Technique |
|---|------|-----------|-----------|
| 1 | `count:transfer` | `count(X,Xs,Ys,N) ⇒ ∃Z: transfer(X,Xs,Ys,Z) & my_length(Z,N)` | success induction |
| 2 | `transfer:count` | `transfer(X,Xs,Ys,Z) & my_length(Z,N) ⇒ count(X,Xs,Ys,N)` | curried success induction + completion of `my_length` |
| 3 | `count:termination` | `list(Xs) & gr(X) & gr(Xs) ⇒ terminates` | list induction |
| 4 | `count:ground` | `gr(X) & gr(Xs) ⇒ gr(Ys) & gr(N)` | 1 + `transfer:ground` (P09) + `my_length:ground` (P04) |
| 5 | `count:bound` | `lh(Xs) @=< K ⇒ lh(Ys) @=< K` | 1 + `pack:bound` (P09) |
| 6 | `entry:modify` | `entry(N,X,T) & modify(R,Zs) ⇒ modify([[N,X]\|R],[T\|Zs])` | completion of `entry` |
| 7 | `modify:entry` | the converse decomposition | completion of `modify` (P11) |
| 8 | `encode_direct:encode_modified` | `encode_direct ⇒ encode_modified` | success induction, unfolding `encode`, `pack`, `transform` |
| 9 | `pack:encode_direct` | `pack(L,Ps) & transform(Ps,R) & modify(R,W) ⇒ encode_direct(L,W)` | curried induction on `pack` |
| 10 | `encode_modified:encode_direct` | `encode_modified ⇒ encode_direct` | 9 |
| 11 | **`encode_direct:correct`** (thm) | `encode_direct(L,Z) ⇔ encode_modified(L,Z)` | 8 + 10 |
| 12–14 | `encode_direct:types/ground/uniqueness` | inherited | through 8 and P11 |
| 15 | `encode_direct:existence` (thm) | `list(L) ⇒ ∃Z` | `encode_modified:existence` + 10 |
| 16 | `encode_direct:decode_modified` (cor) | round trip with P12 (pair-free lists) | 8 + P12 |
| 17 | `encode_direct:termination:bound` | nat-bound version | strengthened induction on `lh(L) @=< K` |
| 18 | `encode_direct:termination` (thm) | `list(L) & gr(L) ⇒ terminates` | 17 with `K = lh(L)` |

## 4. Statistics

| Metric | Value |
|--------|-------|
| Lines in `p13.pl` | 18 |
| Lines in `p13.gr` | 29 |
| Lines in `p13.pr` | 500 |
| Lines in `p13_test.pl` | 86 (15 checks, all OK) |
| Lemmas/theorems | 18 (14 lemmas, 3 theorems, 1 corollary) |
| Proof-to-code ratio | ≈ 71:1 (500 / 7 clauses) |
| Errors on first attempt | 0 (one probe file run first) |

## 5. Difficulties and Lessons Learned

### Prove equivalence once, inherit the rest

Once `encode_direct ⇔ encode_modified` is proved, types, groundness,
uniqueness, existence and the P12 round trip each take only a few lines.
Termination is the exception. It is not preserved by logical equivalence,
because it depends on the procedural form of the program, so it needs its
own proof.

### Mirror the earlier helper

`count/4` has the same clause structure as P09's `transfer/4`. That makes
the link (lemmas 1 and 2) a short success induction, and P09's lemmas
`transfer:head`, `transfer:ground` and `pack:bound` can be reused for
`count` without proving them again.

### The converse direction goes by induction on `pack`

`encode_modified ⇒ encode_direct` cannot use induction on `encode_direct`.
It is a curried success induction on P09's `pack`, with the later
`transform` and `modify` facts as hypotheses of the induction formula.

### Probe first

One probe run (5 candidate completions: `transform` on a cons, `modify` on a
pair, `entry`, `encode_direct`, `my_length([X],N)`) gave every disjunction
right. The 500-line proof then checked on its first run.
