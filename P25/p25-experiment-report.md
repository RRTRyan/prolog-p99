# Formal Verification of P25 with LPTP: Experiment Report

## 1. Problem Statement

P25: Generate a random permutation of the elements of a list.
`rnd_permu([a,b,c,d,e,f],L)` gives, for example, `L = [b,a,d,c,e,f]`.

## 2. Prolog Code

```prolog
rnd_permu(L, Cs, P) :- my_length(L, N), rnd_select(L, N, Cs, P).
```

As in P23, the random numbers `Cs` are an explicit input.

## 3. Properties Proved

Eight results (5 lemmas, 2 theorems, 1 corollary).

| # | Name | Statement | Technique |
|---|------|-----------|-----------|
| 1 | `rnd_permu:cases` | completion of `rnd_permu` | completion |
| 2 | **`rnd_permu:permutation`** (thm) | `⇒ permutation(L,P)` (library) | `rnd_select:permutation` gives `P ** Rest ~ L`; lengths give `lh(Rest) = 0` (`append:lh`, `permutation:length`, `plus:injective:second`), so `Rest = []` (`lh:zero`) and `P ** [] = P` (`uniqueness(**,2)`, `app:nil`) |
| 3 | `rnd_permu:types` | `⇒ list(P) & lh(P) = lh(L)` | 2 + `permutation:types/length` |
| 4 | `rnd_permu:member` (cor) | `member(X,L) ⇔ member(X,P)` | 2 + `permutation:symmetric/member` |
| 5 | `rnd_permu:ground` | `gr(L) ⇒ gr(P)` | 2 + `permutation:ground` |
| 6 | `rnd_permu:uniqueness` | same `L,Cs` ⇒ same `P` | `my_length:uniqueness`, `rnd_select:uniqueness` |
| 7 | `rnd_permu:termination` | `list(L) & nat_list(Cs) ⇒ terminates` | `my_length:termination:1`, `rnd_select:termination` |
| 8 | **`rnd_permu:existence`** (thm) | `list(L) & nat_list(Cs) & lh(L) @=< lh(Cs) ⇒ ∃P` | `rnd_select:existence` with `N = lh(L)` |

The tests also check, outside LPTP, that all 6 permutations of `[a,b,c]`
are reachable by some choice list. The algorithm is a Fisher–Yates
shuffle, so every permutation corresponds to exactly one choice sequence
with `C_i < lh(L) - i`.

## 4. Statistics

| Metric | Value |
|--------|-------|
| Lines in `p25.pl` | 4 (1 clause) |
| Lines in `p25.gr` | 5 |
| Lines in `p25.pr` | 150 |
| Lines in `p25_test.pl` | 75 (9 checks, all OK) |
| Lemmas/theorems | 8 (5 lemmas, 2 theorems, 1 corollary) |
| Proof-to-code ratio | 150:1 |
| LPTP runs | 2 |

## 5. Difficulties and Lessons Learned

### From a "prefix of a permutation" to a permutation

P23 proved the weaker but more general `∃Rest: permutation(L, P ** Rest)`.
Choosing `N = lh(L)` and comparing lengths forces `Rest = []`. That needed
five library facts (`append:lh`, `permutation:length`, `plus:zero`,
`plus:injective:second`, `lh:zero`) and the function axiom
`uniqueness(**,2)` to turn `append(P,[],Q)` into `P ** [] = Q`.

### Equality chains once more

`?n @+ lh(?rest) = ?n` was not derived from the separate equations
`lh(?p) = ?n`, `lh(?p) @+ lh(?rest) = lh(?q)` and `lh(?l) = lh(?q)`. Writing
the explicit chain `?n @+ lh(?rest) = lh(?p) @+ lh(?rest) = lh(?q) =
lh(?l) = ?n` worked.
