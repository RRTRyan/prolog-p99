# Formal Verification of P37 with LPTP: Experiment Report

## 1. Problem Statement

P37: Calculate Euler's totient function phi(m) (improved). If `[[p1,m1],[p2,m2],...]` is the factorization of
m (P36), then phi(m) = (p1-1)·p1^(m1-1) · (p2-1)·p2^(m2-1) · ...

## 2. Prolog Code

```prolog
totient_phi_2(N, Phi) :- prime_factors_mult(N, L), phi_prod(L, Phi).
phi_prod([], s(0)).
phi_prod([[s(P0),s(M0)]|L], Phi) :-
    power(s(P0), M0, Q), phi_prod(L, R), times(P0, Q, A), times(A, R, Phi).
power(_X, 0, s(0)).
power(X, s(N), P) :- power(X, N, Q), times(X, Q, P).
```

## 3. Properties Proved

Twenty results (16 lemmas, 4 theorems).

| Name | Statement | Technique |
|------|-----------|-----------|
| `power:types/termination/existence/uniqueness` | for `nat x`, `nat n` | induction on `n` / success induction; `times:uniqueness` (library) |
| `transform:nat`, `encode:nat` | the counts of the P10 code are naturals | `my_length:types` (P04) |
| `swap:ppairs` | a swapped code with positive natural entries satisfies `ppairs` | success induction on `swap` with a member premise |
| `prime_factors_mult:ppairs` | output of P36 satisfies `ppairs` | `encode:positive`, `encode:nat`, `decode:member`, `is_prime:sound` |
| `phi_prod:types/termination/existence/uniqueness` | under `ppairs(l)` | induction on `ppairs` / success induction |
| `totient_phi_2:types/ground` | `nat(phi)`, `gr(phi)` | |
| **`totient_phi_2:termination/existence/uniqueness`** (thm) | for `nat n` / `n ≥ 1` | composition |
| `prime_factors:prime` | `is_prime(p) ⇒ prime_factors(p,[p])` | the smallest divisor `e` of a prime satisfies `e ≤ p` (`(div):leq`, P34) and not `e < p` |
| `prime_factors_mult:prime` | `is_prime(p) ⇒ prime_factors_mult(p,[[p,1]])` | explicit success derivation of `pack`, `transform`, `encode`, `swap` |
| **`totient_phi_2:prime`** (thm) | `is_prime(s(p0)) ⇒ totient_phi_2(s(p0),p0)` | `p0·1·1 = p0` |

## 4. Statistics

| Metric | Value |
|--------|-------|
| Lines in `p37.pl` | 21 (5 program clauses, 2 specification clauses) |
| Lines in `p37.gr` | 35 |
| Lines in `p37.pr` | 532 |
| Lines in `p37_test.pl` | 42 (7 checks, all OK; agreement with Euler's phi on 1..60) |
| Lemmas/theorems | 20 |
| LPTP runs | 1, plus 1 probe |

## 5. Difficulties and Lessons Learned

- **First-run success.** Probing all completion shapes beforehand (`phi_prod`, `power`, `transform`, a `pack`
  derivation) and reusing proof patterns from P34–P36 made the 532-line proof pass on the first LPTP run.
- **A precondition predicate.** Pattern matching on `[[s(P0),s(M0)]|L]` makes `phi_prod` partial. Introducing
  `ppairs/1` as a specification predicate, and doing induction on `succeeds ppairs(l)`, kept the termination
  and existence proofs structural.
- **Concrete derivations.** `prime_factors_mult(p,[[p,1]])` is obtained by stating each intermediate success
  (`transfer`, `pack`, `my_length`, `transform`, `encode`, `swap`) as its own line. LPTP checks each step
  against a single clause.
- **Limits.** That `totient_phi_2 = totient_phi` (P34) holds for all `n` depends on the multiplicativity of phi.
  This is out of reach here; the two agree provably on primes and are tested on 1..60.
