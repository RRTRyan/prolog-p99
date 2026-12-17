# Formal Verification of P39 with LPTP: Experiment Report

## 1. Problem Statement

P39: Given a range of integers by its lower and upper limit, construct a list of all prime numbers in that range.

## 2. Prolog Code

```prolog
prime_list(A, B, L) :- range(A, B, R), filter_primes(R, L).
filter_primes([], []).
filter_primes([X|Xs], L) :-
    ( is_prime(X) -> L = [X|L1] ; L = L1 ),
    filter_primes(Xs, L1).
```

## 3. Properties Proved

Thirteen results (8 lemmas, 5 theorems).

| Name | Statement | Technique |
|------|-----------|-----------|
| `filter_primes:types`, `:ground` | lists; ground output | success induction with the if-then-else disjunction among the hypotheses |
| **`filter_primes:member`** (thm) | `y ∈ l ⇔ y ∈ r & is_prime(y)` | success induction; the mixed case `y = x`, `fails is_prime(x)` gives `ff` |
| `filter_primes:termination`, `:existence` | for lists of naturals | induction on `list`; `is_prime:termination` (P31) and `gr` for the negation |
| `filter_primes:uniqueness` | | success induction |
| `range:nat` | members of a range are naturals | `range:member` (P22), `leq:types` |
| **`prime_list:member`** (thm) | `x ∈ l ⇔ a ≤ x ≤ b & is_prime(x)` | combination of the two `member` theorems |
| `prime_list:types`, `:ground` | | |
| **`prime_list:termination/existence/uniqueness`** (thm) | `nat a & nat b` / `nat b & a ≤ b` | composition with P22 |

## 4. Statistics

| Metric | Value |
|--------|-------|
| Lines in `p39.pl` | 13 (3 clauses) |
| Lines in `p39.gr` | 16 |
| Lines in `p39.pr` | 369 |
| Lines in `p39_test.pl` | 36 (7 checks, all OK; exhaustive comparison for 0 ≤ A ≤ B ≤ 30) |
| Lemmas/theorems | 13 |
| LPTP runs | 4 |

## 5. Difficulties and Lessons Learned

- **Instantiate the IH equivalence explicitly.** With an IH of the form `all y: A(y) <=> B(y) & C(y)`, each
  use needs the instance `A(?y) <=> B(?y) & C(?y)` stated first, then the conjunction `B(?y) & C(?y)`, then
  `A(?y)`. Skipping either intermediate line is rejected.
- **`gr` of a cons cell.** `gr([?x|?l1])` needs `gr(?x)` stated on its own, even when `gr([?x|?xs])` is a
  hypothesis.
- **Termination of an if-then-else followed by a goal.** Here the body is `(A \/ B) & C`. Stating
  `terminates A`, `terminates B`, `terminates C` and then `terminates ((A \/ B) & C)` was accepted. In P34,
  where the disjunction came last, a standalone `terminates (A \/ B)` was not.
