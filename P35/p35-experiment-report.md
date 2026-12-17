# Formal Verification of P35 with LPTP: Experiment Report

## 1. Problem Statement

P35: Determine the prime factors of a given positive integer, as a flat list in ascending order.
`prime_factors(315, L)` gives `L = [3,3,5,7]`.

## 2. Prolog Code

```prolog
prime_factors(s(0), []).
prime_factors(N, [D|L]) :-
    s(s(0)) @=< N, sdiv(N, s(s(0)), D), quot(N, D, Q), prime_factors(Q, L).
sdiv(N, D, D) :- nmod(N, D, 0).                          % smallest divisor >= D
sdiv(N, D, E) :- nmod(N, D, s(_K)), sdiv(N, s(D), E).
quot(0, _D, 0).                                          % exact division
quot(N, D, s(Q)) :- plus(D, N1, N), quot(N1, D, Q).
```

Specification: `prod/2` (the product of a list, via `times/3`) and `ascending/1`.

## 3. Properties Proved

Twenty-four results (20 lemmas, 4 theorems).

| Name | Statement | Technique |
|------|-----------|-----------|
| `(div):transitive` | `a∣b & b∣c ⇒ a∣c` | `times:associative` |
| `times:less:quotient` | `q·d = n ≠ 0 & d ≥ 2 ⇒ q < n` | `times:less:second` with `1 < d` |
| `plus:less:second`, `nmod:self` | `plus(s(d0),y,z) ⇒ y < z`; `n ≠ 0 ⇒ nmod(n,n,0)` | `less:plus:first`; clauses of `nmod` |
| `quot:spec` | `quot(n,d,q) ⇒ nat q & q·d = n` | success induction, `times:successor` |
| `quot:existence` | `quot(z·d, d, z)` | induction on `z` |
| `quot:uniqueness` | for `d ≠ 0` | success induction, `plus:cancel` (P19) |
| `quot:termination(:bound)` | `nat n ⇒ terminates quot(n,s(d0),q)` | bound induction |
| `sdiv:sound` | `sdiv(n,d,e) ⇒ nat e & nmod(n,e,0) & d ≤ e & ∀x∈[d,e): ¬x∣n` | success induction, `nmod:(div):zero` (P31) |
| `sdiv:uniqueness` | | `nmod:uniqueness` makes the two clauses exclusive |
| `sdiv:termination:existence` | both at once, for `d ≤ n` | induction on the distance; at `d = n`, `nmod(n,n,0)` stops the recursion |
| `sdiv:two`, `sdiv:prime` | the smallest divisor ≥ 2 is prime | `(div):transitive` and `is_prime:complete` (P31) |
| `prime_factors:types` | `nat n & nat_list l & gr l` | success induction |
| `prime_factors:prod`, `:member`, `:ascending` | product = n; members are primes dividing n; ascending | success induction; ascending: the next factor `d1` divides `n`, so `d1 < d` is impossible by minimality |
| **`prime_factors:termination`** (thm) | `nat n ⇒ terminates` | bound induction (quotient smaller) |
| **`prime_factors:existence`** (thm) | `n ≥ 1 ⇒ ∃l` | bound induction; `quot:existence` from `div` |
| **`prime_factors:uniqueness`** (thm) | | success induction with `sdiv` and `quot` uniqueness |
| **`prime_factors:correctness`** (thm) | `prod(l,n) & ascending(l) & ∀x∈l: is_prime(x)` | combination |

## 4. Statistics

| Metric | Value |
|--------|-------|
| Lines in `p35.pl` | 32 (7 program clauses, 5 specification clauses, 2 library clauses) |
| Lines in `p35.gr` | 50 |
| Lines in `p35.pr` | 891 |
| Lines in `p35_test.pl` | 46 (9 checks, all OK; comparison with a reference on 1..60) |
| Lemmas/theorems | 24 |
| LPTP runs | 4, plus 1 probe of 5 completion shapes |

## 5. Difficulties and Lessons Learned

- **Probe completions first.** Five completion shapes (`quot`, `sdiv`, `prime_factors`, `prod`, `plus(d,n1,0)`)
  were checked in one probe file before writing the proofs. One wrong guess remained: for an *instantiated* call
  such as `quot(0,?d,?q2)`, the trivially true equation `0 = 0` is dropped, so the disjunct is `?q2 = 0`.
- **Library clash.** `needs_gr($(lib)/sort/sort)` printed "predicate split/4 is already defined", because P17
  defines `split/4`. The library's `ordered/1` was therefore copied as `ascending/1`.
- **Termination and existence in one lemma.** For `sdiv`, both follow from the same induction on the distance
  `n - d`. Proving `(all e: terminates …) & (ex e: succeeds …)` together halves the work.
- **Minimality gives ordering.** `sdiv:sound` gives that no `x ∈ [d,e)` divides `n`. This one invariant proves
  both primality (any divisor of `e` would divide `n`) and ascending order (the next factor divides `n` too).
- **Small fixes:** `nat(x)` must be derived (`less:types`) before `leq:less`, and `?d @=< ?d1` from
  `?d1 = ?d` needs the intermediate `?d @=< ?d`.
