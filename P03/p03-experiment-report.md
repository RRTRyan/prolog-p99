# Formal Verification of P03 with LPTP: Experiment Report

## 1. Problem Statement

P03: Find the K'th element of a list. The first element has index 1. Indices
are Peano naturals (`1 = s(0)`, `3 = s(s(s(0)))`). `element_at(X, L, K)`
holds when `X` is the `K`-th element of `L`; it fails for index `0`, indices
past the end, and the empty list.

## 2. Prolog Code

```prolog
element_at(X, [X|T], s(0)).
element_at(X, [Y|L], s(K)) :- element_at(X, L, K).
```

The base clause matches index 1; the recursive clause peels one list cons and
one `s/1` constructor.

## 3. Type nuance (important)

Like the library `member/2`, the base clause leaves the tail `T`
unconstrained, so success does **not** imply `list(L)`:
`element_at(a, [a|foo], s(0))` succeeds. The `types` obligation therefore
concludes `nat(K)` (which is entailed), `list(L)` is the termination
precondition, and the append/length characterization states the exact
structural guarantee. This matches the library itself, which provides
`member:ground` and `member:termination` but no `member:types`.

## 4. Obligation-first process

All nine declarations were validated as gap proofs (nine gap warnings, no
errors) and frozen with `obligation_freeze.py snapshot P03`. One
infrastructure addition was made during the proof stage: explicit
`needs_gr`/`needs_thm` for the `nat` library (the frozen formulas already
mentioned `nat`; the list theorem file does not re-export nat clauses). No
frozen formula was changed. Final state: strict LPTP check clean, freeze check
clean, 30/30 runtime checks OK.

## 5. Properties Proved

1. **Termination** (`element_at:termination`): `list(L) => terminates
   element_at(X,L,K)`. List induction; the `s(K)` head pattern is handled with
   the library's side-condition shape `?k = s(?k0) => terminates ...`,
   generalized over `k0`, then `by completion`.
2. **Types** (`element_at:types`): success implies `nat(K)`. Success
   induction; base gives `nat(s(0))`, step gives `nat(s(K))` from the IH's
   `nat(K)`.
3. **Groundness** (`element_at:ground`): success with ground `L` gives ground
   `X`; same curried pattern as `member:ground`.
4. **Membership** (`element_at:member`): success implies `member(X,L)`.
5. **Uniqueness** (`element_at:uniqueness`): fixed `L,K` determine `X`.
   Success induction. The impossible branch is a call with index `0`, whose
   completion is `ff` (no clause matches `0`). In the recursive step the base
   clause branch is `?w = ?y & ?k = 0`; its conjunction order must match the
   completion exactly (see Lessons).
6. **Existence** (`element_at:existence`): every non-empty proper list has a
   first element at `s(0)`, by list-completion cases.
7. **Append/length characterization, forward** (`element_at:append`):
   success yields `ex [P,S,K0]: K = s(K0) & length(P,K0) &
   append(P,[X|S],L)`. The recursive step extends the prefix `P` with the
   skipped head and increments `K0` to `s(K0)`.
8. **Characterization converse auxiliary**: under `list(P)`,
   `length(P,K0) & append(P,[X|S],L) => element_at(X,L,s(K0))`, by induction
   on `list(P)` with two sequential existential eliminations (length
   decomposition, then append decomposition).
9. **Characterization converse main**: derives `list(P)` from
   `length:types` and applies the auxiliary.

Together 7–9 give the exact equivalence between an indexed element and an
append/length split.

## 6. Statistics

| Metric | Value |
|--------|-------|
| Lines in `p03.pl` | 5 |
| Lines in `p03.gr` | 8 |
| Lines in `p03.pr` | 284 |
| Lines in `p03_test.pl` | 129 |
| Lemmas/theorems | 9 |
| Runtime test cases | 30 (all OK) |
| Proof-to-code ratio | 56.8 : 1 |
| Freeze formula amendments | 0 |
| Infrastructure additions | explicit `nat` imports |
| Final LPTP gaps / errors | 0 / 0 |

## 7. Difficulties and lessons learned

- **Missing `nat` clauses.** The first types proof failed with
  `incorrect derivation step` on `succeeds nat(0)` because loading the list
  theorem module does not load the nat predicate clauses. Fix: explicit
  `needs_gr/needs_thm` for `$(lib)/nat/nat`. Recorded in
  `lptp-reference.md`.
- **Conjunction order in `cases`.** The recursive uniqueness step failed with
  `underivable formula` even though the case looked semantically right. The
  `debug` tactic (`(Disjunction) by [debug]` after completion) dumped Gamma
  and showed the completion used `?w = ?y & ?k = 0`; LPTP's matching is
  order-sensitive for conjuncts. Reordering the case formula fixed it.
- **Compound index in the call.** Stating the append theorem for a plain `?k`
  and putting `?k = s(?k0)` in the conclusion (the reference's P03 tip) lets
  LPTP generate the induction schema; the base step then uses `s(0)` and the
  recursive step uses `s(?k)`.
- **Two existentials in the converse.** Length and append completions each
  produce one existential; eliminating them with two nested `exist/4` blocks
  avoids the unsupported nested-`ex` witness form.
