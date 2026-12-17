# Formal Verification of P04 with LPTP: Experiment Report

## 1. Problem Statement

P04: Find the number of elements of a list. `my_length(L, N)` holds when
`N` (a Peano natural) is the number of elements of `L`.

## 2. Prolog Code

```prolog
my_length([], 0).
my_length([_X|L], s(N)) :- my_length(L, N).
```

This is clause-for-clause the library predicate `length/2` from
`lib/list/list`. A separate name is needed because `length/2` is a
built-in in SWI-Prolog and cannot be redefined for testing.

## 3. Properties Proved

Twelve results. The strategy is the "library reuse via equivalence"
pattern of lptp-reference §10: prove `my_length ⇔ length`, then transfer.

| # | Name | Statement | Technique |
|---|------|-----------|-----------|
| 1 | `my_length:length` | `my_length(L,N) ⇒ length(L,N)` | success induction |
| 2 | `length:my_length` | `length(L,N) ⇒ my_length(L,N)` | success induction |
| 3 | `my_length:equivalence` (thm) | `my_length(L,N) ⇔ length(L,N)` | combines 1, 2 |
| 4 | `my_length:types` | `⇒ list(L) & nat(N)` | via 1 + `length:types` |
| 5 | `my_length:termination:1` | `list(L) ⇒ terminates` | list induction |
| 6 | `my_length:termination:2` | `nat(N) ⇒ terminates` | nat induction |
| 7 | `my_length:ground` | `my_length(L,N) ⇒ gr(N)` | via 1 + `length:ground` |
| 8 | `my_length:existence` | `list(L) ⇒ ∃N my_length(L,N)` | via `length:existence` |
| 9 | `my_length:uniqueness` | same `L` ⇒ same `N` | via `length:uniqueness` |
| 10 | `my_length:lh` (cor) | `list(L) ⇒ my_length(L, lh(L))` | `existence(lh,1)` |
| 11 | `my_length:lh:equal` (cor) | `my_length(L,N) ⇒ lh(L) = N` | `uniqueness(lh,1)` |
| 12 | `my_length:append` (thm) | `append(L1,L2,L3) & my_length(L1,N1) & my_length(L2,N2) ⇒ my_length(L3, N1 @+ N2)` | via `append:lh` + 10, 11 |

Only the two equivalence lemmas and the two termination lemmas need
induction. Everything else is a 2–3 step transfer from the library.

Termination is proved in both directions (dual termination). The call
terminates if either the list is proper or the counter is a natural, so
`my_length(L, s(s(0)))` with `L` unbound also terminates. The tests check
that it generates a list of two fresh variables.

The groundness result only covers `N`. `L` may contain unbound elements
(`my_length([_,_],N)` succeeds), so nothing about `gr(L)` follows.

## 4. Statistics

| Metric | Value |
|--------|-------|
| Lines in `p04.pl` | 4 |
| Lines in `p04.gr` | 8 |
| Lines in `p04.pr` | 197 |
| Lines in `p04_test.pl` | 101 (19 checks, all OK) |
| Lemmas/theorems | 12 (8 lemmas, 2 theorems, 2 corollaries) |
| Proof-to-code ratio | ≈ 99:1 (197 / 2 clauses) |
| Errors on first attempt | 1 (`my_length:append`, fixed on 2nd attempt) |

## 5. Difficulties and Lessons Learned

### Equality chains for rewriting under a function

In `my_length:append`, LPTP did not derive `lh(?l3) = ?n1 @+ ?n2` directly
from `lh(?l1) @+ lh(?l2) = lh(?l3)`, `lh(?l1) = ?n1` and `lh(?l2) = ?n2`.
Writing the chain explicitly, as the library's `reverse.pr` does, fixed it:

```prolog
lh(?l3) = lh(?l1) @+ lh(?l2) = ?n1 @+ ?n2,
lh(?l3) = ?n1 @+ ?n2,
```

### Equivalence first, then transfer

Once both directions of `my_length ⇔ length` were proved, every remaining
property took 2–4 lines. This is a direct application of the reference's
"Library theorem reuse via equivalence" pattern, and it is the cheapest
route whenever an exercise coincides with a library predicate.
