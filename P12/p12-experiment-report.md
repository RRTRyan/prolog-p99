# Formal Verification of P12 with LPTP: Experiment Report

## 1. Problem Statement

P12: Decode a run-length encoded list. Given a code list in the P11 format,
for example `[[4,a],b,[2,c],[2,a],d,[4,e]]` (with Peano counts), build the
uncompressed list `[a,a,a,a,b,c,c,a,a,d,e,e,e,e]`.

## 2. Prolog Code

```prolog
decode_modified(L1, L2) :- unmodify(L1, L), decode(L, L2).

unmodify([], []).
unmodify([[s(s(N)),X]|Ys], [[s(s(N)),X]|Zs]) :- unmodify(Ys, Zs).
unmodify([X|Ys], [[s(0),X]|Zs]) :- \+ pair(X), unmodify(Ys, Zs).

pair([s(s(_N)),_X]).

% specification predicate: well-formed modified code
mcode([]).
mcode([[s(s(N)),_X]|R]) :- nat(N), mcode(R).
mcode([X|R]) :- \+ pair(X), mcode(R).
```

`decode/2` and `replicate/3` come from **P10**. In P10 they were only
specification predicates, so P12 is where their own properties get proved.

## 3. Properties Proved

Twenty-seven results (25 lemmas, 2 theorems).

| Part | Results | Technique |
|------|---------|-----------|
| A. `replicate` | `types` (nat & list), `termination` (nat n), `ground`, `uniqueness`, `existence` | nat induction / success induction |
| B. `decode` | `types`, `ground`, `uniqueness`, `termination` (`code(R)`), `existence` (`code(R)`) | success induction + `append:*` (lib); induction on `code/1` (P11) |
| C. `unmodify` | `types`, `ground`, `termination` (`list & gr`), `uniqueness`, `existence` (`mcode`), `unmodify:code` (`mcode(Z) ⇒ code(R)`), `mcode:types` | success induction; completion with `fails pair` |
| D. `decode_modified` | `types`, `ground`, `termination` (`mcode & gr`), `uniqueness`, **`existence`** (thm, `mcode(Z)`) | wrappers |
| E. Round trip | `transform:member`, `concat:member`, `encode:member` (`[K,E] ∈ encode(L) ⇒ E ∈ L`), `modify:unmodify`, **`decode_modified:encode_modified`** (thm) | success induction + `append:member:1/2` (lib) + `pack:concat` (P09) + `encode:decode` (P10) |

Main theorem:

```
all [l,z]: succeeds encode_modified(?l,?z) &
  (all e: succeeds member(?e,?l) => fails pair(?e)) =>
  succeeds decode_modified(?z,?l)
```

## 4. Statistics

| Metric | Value |
|--------|-------|
| Lines in `p12.pl` | 19 |
| Lines in `p12.gr` | 37 |
| Lines in `p12.pr` | 788 |
| Lines in `p12_test.pl` | 98 (17 checks, all OK) |
| Lemmas/theorems | 27 (25 lemmas, 2 theorems) |
| Proof-to-code ratio | ≈ 197:1 (788 / 4 clauses of `decode_modified`/`unmodify`) |
| LPTP runs | 4 (one garbled hypothesis, one completion shape) |

## 5. Difficulties and Lessons Learned

### The P11 format is ambiguous, and the proof shows it

The round trip cannot be proved without a precondition. In P11, a list
element such as `[s(s(0)),a]` is a single run, so it is copied unchanged.
`decode_modified` then reads it as "two `a`s". The theorem's hypothesis
`fails pair(E)` for every element `E` of the list is exactly what is
needed, and the test file shows the counterexample.

### Completion splits list equations

The completion of `member([?k,?e],[[?n,?x]|?zs])` does not contain
`[?k,?e] = [?n,?x]`. It contains `?k = ?n & ?e = ?x`, because unification is
unfolded. The case split has to use that form.

### Probe file for the completion of `unmodify`

As in P08 and P09, a throw-away probe file settled in one run the exact shape
of the 3-clause completion with a head pattern and a negation:
`(ex [n,x0,zs]: ?x = [s(s(?n)),?x0] & ?w = … & …) \/ (ex zs: ?w = … & fails pair(?x) & …)`.
All the proofs that use it then checked on the first try.

### Bound variable names in an induction formula

The first try of `unmodify:existence` used `ex r` in the induction formula
while one of the clauses also had a step variable `r`. Renaming the
bound variable to `q` fixed it (P02's shadowing pitfall again).
