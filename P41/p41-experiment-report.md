# Formal Verification of P41 with LPTP: Experiment Report

## 1. Problem Statement

P41: a list of Goldbach compositions. For a range `A..B`, return
`[N,P,Q]` for every even `N >= 4` in the range, where `P + Q = N` and
`P`, `Q` are primes as produced by P40's `goldbach/2`. The four-argument
version keeps only compositions whose smaller prime is above `Limit`.

## 2. Prolog Code

```prolog
goldbach_list(A, B, L) :- range(A, B, R), gb_evens(R, L).
goldbach_list(A, B, Limit, L) :-
    goldbach_list(A, B, L0), above(L0, Limit, L).

gb_evens([], []).
gb_evens([N|Ns], L) :-
    (   big_even(N) ->
        goldbach(N, G),
        L = [[N|G]|L1]
    ;   L = L1
    ),
    gb_evens(Ns, L1).

big_even(N) :- s(s(s(s(0)))) @=< N, even(N).

even(0).
even(s(s(N))) :- even(N).

above([], _Limit, []).
above([[N,P,Q]|Es], Limit, L) :-
    (   Limit @< P ->
        L = [[N,P,Q]|L1]
    ;   L = L1
    ),
    above(Es, Limit, L1).
```

`gb_evens/2` and `above/3` are structural filters over the range and the
composition list. The proofs use P22's range properties and P40's
Goldbach correctness results.

## 3. Properties Proved

All results are in `p41.pr`; LPTP reports `p41 o.k.` with no errors or
warnings.

| Group | Properties | Technique |
|-------|------------|-----------|
| `even/1`, `big_even/1` | termination | two-step nat induction and leq termination |
| `gb_evens/2` | soundness, completeness, types, groundness, termination, existence, uniqueness | success induction, completion, P40 `goldbach` lemmas, `append`/`member` |
| `goldbach_list/3` | soundness, completeness, types, termination, existence, uniqueness | completion of `range/3`, `gb_evens/2` results, list preservation |
| `above/3` | soundness, completeness, termination, existence, uniqueness | success induction on the composition list |
| `goldbach_list/4` | soundness, completeness, termination, existence, uniqueness | composition of `goldbach_list/3` and `above/3` |

`gb_evens` soundness states that every returned triple has an even range
member `N >= 4`, a valid Goldbach pair, and primes `P,Q`; completeness
states that every valid composition found by `goldbach/2` for a range
member occurs in the output. `above` soundness/completeness characterise
the strict `Limit @< P` filter. The four-argument results lift both to
`goldbach_list/4`.

## 4. Statistics

| File | Lines |
|------|-------|
| `p41.pl` | 31 |
| `p41.gr` | 50 |
| `p41.pr` | 813 |
| `p41_test.pl` | 42 |

- Declarations in `.pr`: 25 lemmas/theorems/corollaries.
- Proof-to-code ratio (`.pr` / (`.pl` + `.gr`)): about 10.0.
- Tests cover typical ranges, empty, no-even, limit-filtered ranges,
  soundness/completeness/uniqueness on a sample range, and `big_even/1`.

## 5. Difficulties and Lessons Learned

- **Filtered ranges need both directions.** Soundness and completeness of
  `gb_evens/2` are best stated as mutual `member` characterisations: one
  for every output element, and one for every qualifying input element.
  This lets `goldbach_list/3` and the `Limit` variant reuse the same
  induction without reproving the Goldbach property.
- **`above/3` must state the retained triple literally.** The filter
  changes only the list tail; the triple itself is preserved, so the
  soundness lemma must carry `member(?e,?L0)` and the strict bound
  `?limit @< ?p0` as separate conjuncts.
- **Test expectations for range limits.** The `1..100` with limit 10 and
  `1..60` with limit 3 cases originally listed an incomplete subset. The
  actual generator returns every even number in the range whose first
  prime exceeds the limit; the corrected expectations include `98 = 19+79`
  and the full list of qualifying compositions up to 60.
- **No `print` in verified code.** Printing the compositions is replaced
  by returning the triple list, keeping the program in the ISO subset.
