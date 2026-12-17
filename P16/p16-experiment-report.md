# Formal Verification of P16 with LPTP: Experiment Report

## 1. Problem Statement

P16: Drop every N'th element from a list.
`drop([a,b,c,d,e,f,g,h,i,k],3,X)` gives `X = [a,b,d,e,g,h,k]`, with `3` written as a Peano natural.

## 2. Prolog Code

```prolog
drop(L, N, R) :- drop_aux(L, N, R, N).

drop_aux([], _N, [], _K).
drop_aux([_X|Xs], N, Ys, s(0)) :- drop_aux(Xs, N, Ys, N).
drop_aux([X|Xs], N, [X|Ys], s(s(K))) :- drop_aux(Xs, N, Ys, s(K)).
```

## 3. Properties Proved

Sixteen results (13 lemmas, 3 theorems).

| # | Name | Statement | Technique |
|---|------|-----------|-----------|
| 1 | `drop_aux:types` | `⇒ list(L) & list(R)` | success induction |
| 2 | `drop_aux:termination` | `list(L) ⇒ terminates` | list induction |
| 3 | `drop_aux:ground` | `gr(L) ⇒ gr(R)` | curried success induction |
| 4 | `drop_aux:uniqueness` | same `L,N,K` ⇒ same `R` | success induction; completion rules out the other counter clause |
| 5 | `drop_aux:existence` | `list(L) & nat(M) & nat(J) ⇒ ∃R: drop_aux(L,s(M),R,s(J))` | list induction, case split on `nat(J)` (`0` / `s(J1)`) |
| 6 | `drop_aux:member` | `member(E,R) ⇒ member(E,L)` | curried success induction |
| 7 | `drop_aux:block` | `append(A,[X\|B],L) & append(A,R1,R) & drop_aux(B,N,R1,N) ⇒ drop_aux(L,N,R,s(lh(A)))` | list induction on `A`, completion of `append` |
| 8 | `drop_aux:short` | `lh(L) @=< J ⇒ drop_aux(L,N,L,s(J))` | list induction, completion of `@=<` |
| 9–12 | `drop:types/termination/ground/uniqueness` | wrappers | completion of `drop` |
| 13 | `drop:existence` (thm) | `list(L) & nat(M) ⇒ ∃R: drop(L,s(M),R)` | 5 |
| 14 | `drop:member` | members are kept from `L` | 6 |
| 15 | **`drop:block`** (thm) | `lh(A) = M ⇒` first block `A ** [X]` keeps `A`, drops `X` | 7 |
| 16 | **`drop:short`** (thm) | `lh(L) @=< M ⇒ drop(L,s(M),L)` | 8 |

Theorems 15 and 16 with uniqueness give a complete description: cut `L`
into blocks of `N`, drop the last element of each full block, and keep the
final short block.

## 4. Statistics

| Metric | Value |
|--------|-------|
| Lines in `p16.pl` | 7 |
| Lines in `p16.gr` | 17 |
| Lines in `p16.pr` | 374 |
| Lines in `p16_test.pl` | 69 (12 checks, all OK) |
| Lemmas/theorems | 16 (13 lemmas, 3 theorems) |
| Proof-to-code ratio | ≈ 93:1 (374 / 4 clauses) |
| Errors on first attempt | 0 (after one probe run) |

## 5. Difficulties and Lessons Learned

### Counter patterns instead of arithmetic

Using `s(0)` and `s(s(K))` as the two counter cases keeps everything
structural. The completion of the clause that does not apply is
contradictory by unification, so uniqueness needs no `<>` reasoning, and
existence only needs a case split on `nat(J)`.

### Specification by blocks

"Position `i` is dropped iff `N` divides `i`" would need division. The block
formulation (`A ** [X] ** B` with `lh(A) = N-1`) gives the same
information using only `append` and `lh`. The test file also checks the
positional version for N = 4 and N = 1.

### Probe for `@=<` and `append` completions

The probe confirmed:
- `succeeds s(?a) @=< ?j` unfolds to `ex y: ?j = s(?y) & succeeds ?a @=< ?y`;
- `succeeds append([?y|?a1],?b,?l)` unfolds to `ex l1: ?l = [?y|?l1] & succeeds append(?a1,?b,?l1)`.

Both lemmas that use these checked on the first run.
