# Formal Verification of P04 with LPTP: Experiment Report

## 1. Problem Statement

P04: Find the number of elements of a list. `my_length(L, N)` holds when `N`
is the length of `L`, represented as a Peano natural.

## 2. Prolog Code

```prolog
my_length([], 0).
my_length([X|L], s(N)) :- my_length(L, N).
```

The definition is clause-for-clause identical to the LPTP library
`length/2`; the proof file establishes both directions of equivalence.

## 3. Obligation-first process

Seven declarations were validated as gap proofs and frozen before any proof
term was written. No formula changed and no amendment was needed. Final
strict LPTP check: 0 errors, 0 gap warnings; freeze check clean; 22/22
runtime checks OK.

## 4. Properties Proved

1. **Termination** (`my_length:termination`): list induction with the
   `?n = s(?m)` side condition generalized over `m`, mirroring
   `length:termination`.
2. **Types** (`my_length:types`): success implies `list(L) & nat(N)`, by
   success induction; base `list([]) & nat(0)`, step
   `list([X|L]) & nat(s(N))`.
3. **Groundness** (`my_length:ground`): success implies `gr(N)`; the count is
   built entirely from `0`/`s/1` constructors.
4. **Uniqueness** (`my_length:uniqueness`): nested-implication curried
   induction; the cons step completes the second call to
   `ex K: ?n = s(K) & my_length(L,K)`, eliminates it with `exist/3`, and
   combines `M = K` with `s(M) = N`.
5. **Existence** (`my_length:existence`): every proper list has a count, by
   list induction with an existential witness.
6. **Equivalence forward** (`my_length:length:forward`):
   `my_length(L,N) => length(L,N)`, success induction.
7. **Equivalence backward** (`my_length:length:backward`):
   `length(L,N) => my_length(L,N)`, success induction.

The two equivalence lemmas mean every library `length` theorem (including the
`lh` function results) transfers to `my_length`.

## 5. Statistics

| Metric | Value |
|--------|-------|
| Lines in `p04.pl` | 4 |
| Lines in `p04.gr` | 8 |
| Lines in `p04.pr` | 161 |
| Lines in `p04_test.pl` | 92 |
| Lemmas/theorems | 7 |
| Runtime test cases | 22 (all OK) |
| Proof-to-code ratio | 40.3 : 1 |
| Freeze amendments | 0 |
| Final LPTP gaps / errors | 0 / 0 |

## 6. Lessons learned

- When the new predicate is a renaming of a library predicate, copying the
  library proof structure (here `length.pr`) and renaming the predicate gives
  first-pass proofs; the freeze still forces an independent statement of the
  contract.
- The output-groundness lemma is stronger than the usual
  ground-input/ground-output form because the count is synthesized by the
  predicate; `success => gr(N)` is directly provable.
