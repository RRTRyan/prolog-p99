# Formal Verification of P06 with LPTP: Experiment Report

## 1. Problem Statement

P06: Determine whether a list is a palindrome. `palindrome(L)` holds when `L`
is equal to its reverse.

## 2. Prolog Code

```prolog
palindrome(L) :- my_reverse(L, L).
```

The P05 `my_reverse/2` clauses are included in `p06.pl` for standalone
testing but are imported from P05 in the LPTP development
(`needs_gr`/`needs_thm($(tmp)/p05)`); `p06.gr` contains only the new
`palindrome/1` clause.

## 3. Obligation-first process

Seven declarations were frozen as gap obligations and validated before
proofs. No formula changed; no amendment was needed. Final strict LPTP check
clean, freeze check clean, 19/19 runtime checks OK.

## 4. Properties Proved

1. **Types** (`palindrome:types`): completion exposes `my_reverse(L,L)`;
   `my_reverse:types` gives `list(L)`.
2. **Termination** (`palindrome:termination`): wrapper proof —
   `my_reverse:termination` for the shared variable, then completion.
3. **Reverse equivalence** (`palindrome:reverse:forward/backward`): the
   definition unfolded and refolded; the backward direction uses the
   completion closure rule.
4. **Determinism** (`palindrome:deterministic`, uniqueness class): a
   palindrome is its own unique reverse; two calls to `my_reverse` are closed
   by `my_reverse:uniqueness`.
5. **Base facts** (`palindrome:nil`, `palindrome:singleton`): `[]` and every
   `[X]` are palindromes, built from the reverse and append facts.

## 5. Statistics

| Metric | Value |
|--------|-------|
| Lines in `p06.pl` | 7 |
| Lines in `p06.gr` | 5 |
| Lines in `p06.pr` | 103 |
| Lines in `p06_test.pl` | 72 |
| Lemmas/theorems | 7 |
| Runtime test cases | 19 (all OK) |
| Proof-to-code ratio | 14.7 : 1 (vs `p06.pl`) |
| Cross-problem dependency | P05 (`my_reverse`) |
| Freeze amendments | 0 |
| Final LPTP gaps / errors | 0 / 0 |

## 6. Lessons learned

- A unary check predicate has no output argument, so the uniqueness property
  is stated on the underlying relation ("its reverse is unique and equals
  itself").
- Cross-problem `needs_thm($(tmp)/p05)` works once P05 has been verified in
  `tmp/`; loading the reverse library too keeps every symbol referenced by
  `p05.thm` declared.
- Wrapper predicates need no induction: completion plus the imported
  relation's lemmas close every property.
