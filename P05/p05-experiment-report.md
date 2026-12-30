# Formal Verification of P05 with LPTP: Experiment Report

## 1. Problem Statement

P05: Reverse a list. `my_reverse(L, R)` holds when `R` is `L` reversed.

## 2. Prolog Code

```prolog
my_reverse([], []).
my_reverse([X|L], R) :- my_reverse(L, R1), append(R1, [X], R).
```

This is clause-for-clause the LPTP library `n_reverse/2` (naive reverse).

## 3. Obligation-first process

Eight declarations were frozen as gap obligations before proof terms were
written. No formula changed; no amendment was needed. Final strict LPTP check
clean (0 errors, 0 gap warnings), freeze check clean, 19/19 runtime checks OK.

## 4. Properties Proved

1. **Equivalence forward/backward** (`my_reverse:n_reverse:forward`,
   `:backward`): both directions by success induction; the recursive step
   includes both body goals (`my_reverse(L,R1)`, `append(R1,[X],R)`) as step
   hypotheses.
2. **Types** (`my_reverse:types`): transferred through the forward
   equivalence to `n_reverse:types`, giving `list(L) & list(R)`.
3. **Termination** (`my_reverse:termination`): proved directly (success
   equivalence does not transfer `terminates`). List induction; the
   two-goal body is handled exactly as in `n_reverse:termination`: derive
   termination of the recursive call, case on its success/failure, use
   `my_reverse:types` to obtain `list(R1)`, then
   `append:termination:1`, generalize over the intermediate `R1`, and close
   by completion.
4. **Groundness** (`my_reverse:ground`): transferred to
   `n_reverse:ground`.
5. **Uniqueness** (`my_reverse:uniqueness`): nested-implication wrapper;
   both calls are translated to `n_reverse` and closed by
   `n_reverse:uniqueness`.
6. **Existence** (`my_reverse:existence`): transferred from
   `n_reverse:existence` with existential elimination and the backward
   equivalence.
7. **Involution** (`my_reverse:involution`): `my_reverse(L,R) =>
   my_reverse(R,L)`, via `n_reverse:involution` and the backward equivalence.

## 5. Statistics

| Metric | Value |
|--------|-------|
| Lines in `p05.pl` | 3 |
| Lines in `p05.gr` | 9 |
| Lines in `p05.pr` | 153 |
| Lines in `p05_test.pl` | 81 |
| Lemmas/theorems | 8 |
| Runtime test cases | 19 (all OK) |
| Proof-to-code ratio | 51 : 1 |
| Freeze amendments | 0 |
| Final LPTP gaps / errors | 0 / 0 |

## 6. Lessons learned

- When the new predicate is clause-identical to a library predicate, proving
  both equivalence directions first unlocks nearly all library theorems in
  three-line transfer proofs; only `terminates` must be proved directly.
- The ground representation of a two-goal recursive clause must list the
  body-only intermediate variable (`r1`) in the clause variable list, and the
  body is encoded as `[&, Goal1, Goal2]`.
- Nested-implication uniqueness transfers cleanly with an inner `assume`
  whose resulting implication is generalized to the inner `all`.
