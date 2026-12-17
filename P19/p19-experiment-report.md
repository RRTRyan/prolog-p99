# Formal Verification of P19 with LPTP: Experiment Report

## 1. Problem Statement

P19: Rotate a list N places to the left.
- `rotate([a,b,c,d,e,f,g,h],3,X)` gives `X = [d,e,f,g,h,a,b,c]`.
- `rotate([a,b,c,d,e,f,g,h],-2,X)` gives `X = [g,h,a,b,c,d,e,f]`.

Integers use the LPTP `int` form: a Peano natural, or `-s(M)` for a negative number.

## 2. Prolog Code

```prolog
rotate([], _N, []).
rotate([X|Xs], N, R) :-
    my_length([X|Xs], Len), shift(N, Len, K), split([X|Xs], K, A, B),
    append(B, A, R).

shift(N, Len, K) :- nat(N), nmod(N, Len, K).
shift(-s(M), Len, 0) :- nmod(s(M), Len, 0).
shift(-s(M), Len, K) :- nmod(s(M), Len, s(K0)), plus(K, s(K0), Len).

nmod(N, D, N) :- N @< D.
nmod(N, D, K) :- D @=< N, plus(D, N1, N), nmod(N1, D, K).
```

`my_length/2` comes from **P04** and `split/4` from **P17**, following the hint.

## 3. Properties Proved

Twenty-eight results (22 lemmas, 4 theorems, 2 corollaries).

| Group | Results | Technique |
|-------|---------|-----------|
| `plus` helpers | `plus:function` (`plus(x,y,z) ⇒ x @+ y = z`), `plus:cancel`, `plus:bound`, `plus:less` | `uniqueness(@+,2)`, `plus:injective:second`, completion |
| `nmod` | `types`, `less` (`K @< D`), **`spec`** (`∃Q: Q @* D @+ K = N`), `uniqueness`, `termination:bound`/`termination` (`nat(N) & nat(D) ⇒ terminates nmod(N,s(D),K)`), `existence:bound`/`existence` | success induction; length-bound induction on `N` (as in P09); exclusivity of the clauses via `leq:less:transitive` + `less:strictness` |
| `shift` | `cases` (completion as a lemma), `types` (`nat(K) & K @< Len`), **`shift:nat`** (thm: `Q @* Len @+ K = N`), **`shift:neg`** (thm: `K @+ s(M) = Q @* Len`), `uniqueness` (9 sub-cases), `termination` (`int(N)`), `existence` | case analysis on `int/1`; algebra with `times:successor`, `plus:commutative`, `plus:associative` |
| `rotate` | `cases`, **`rotate:append`** (thm: `R = B ** A`, `A ** B = L`, `shift(N,lh(L),lh(A))`), **`rotate:nat`** / **`rotate:neg`** (cor), `types`, `ground`, `uniqueness`, `termination` (`list(L) & int(N)`), **`existence`** (thm) | wrappers; nested conditional termination of a 4-goal body |

Main specification (corollaries `rotate:nat` and `rotate:neg`): for a non-empty `L`,
`rotate(L,N,R)` gives `R = B ** A` with `A ** B = L` and `lh(A) < lh(L)`, where
- if `N ≥ 0`: `N = Q·lh(L) + lh(A)`;
- if `N = -s(M) < 0`: `lh(A) + s(M) = Q·lh(L)`.

In both cases `lh(A) ≡ N (mod lh(L))`.

## 4. Statistics

| Metric | Value |
|--------|-------|
| Lines in `p19.pl` | 29 (6 clauses + library predicates for testing) |
| Lines in `p19.gr` | 32 |
| Lines in `p19.pr` | 968 |
| Lines in `p19_test.pl` | 74 (17 checks, all OK) |
| Lemmas/theorems | 28 (22 lemmas, 4 theorems, 2 corollaries) |
| Proof-to-code ratio | ≈ 161:1 (968 / 6 clauses) |
| LPTP runs | 5 (plus one probe) |

## 5. Difficulties and Lessons Learned

### Integer arithmetic on Peano numbers

Negative rotation needs `K ≡ N (mod Len)` for `N < 0`. With `s(M) = Q·Len + s(K0)`
and `K + s(K0) = Len`, the chain
`K + s(M) = K + (Q·Len + s(K0)) = K + (s(K0) + Q·Len) = (K + s(K0)) + Q·Len = Len + Q·Len = s(Q)·Len`
needs `plus:commutative`, `plus:associative`, `times:successor` and `nat` facts
for every sub-term. Each library equation must be instantiated explicitly
before the chain.

### State a completion as a lemma once

`shift` and `rotate` are each unfolded in several proofs. Proving their
completions once, as `shift:cases` and `rotate:cases` (shapes checked with a
probe), keeps the case analyses short and avoids repeating
`def … by completion`.

### Clauses ruled out by `nat`

The clauses for `-s(M)` and `nat(N)` are mutually exclusive only because
`nat(-s(M))` fails. In each impossible case,
`succeeds nat(-s(?m)), def succeeds nat(-s(?m)) by completion, ff` closes it.

### Termination of `nmod` needs a positive divisor

`nmod(N,0,K)` loops (`plus(0,N1,N)` gives `N1 = N`). So the termination and
existence lemmas are stated for `nmod(N,s(D),K)`. `rotate` has a separate
clause for `[]`, so the length passed to `shift` always has the form `s(M)`.

### Substitution before `ex`

As in P08, `ex r: succeeds rotate(?l,?n,?r)` cannot be derived directly from
`succeeds rotate([],?n,[])` and `?l = []`. Stating
`succeeds rotate(?l,?n,[])` first fixes it.
