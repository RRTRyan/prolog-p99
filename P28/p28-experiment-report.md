# Formal Verification of P28 with LPTP: Experiment Report

## 1. Problem Statement

P28: Sort a list of lists:

- **a)** `lsort`: by length of the sublists;
- **b)** `lfsort`: by length frequency, so lists with rare lengths come first.

## 2. Prolog Code

```prolog
lsort([], []).
lsort([X|Xs], S) :- lsort(Xs, S0), linsert(X, S0, S).
linsert(X, [], [X]).
linsert(X, [Y|Ys], [X,Y|Ys]) :- my_length(X, N), my_length(Y, M), N @=< M.
linsert(X, [Y|Ys], [Y|Zs]) :- my_length(X, N), my_length(Y, M), M @< N, linsert(X, Ys, Zs).

lfsort(L, S) :- fsort(L, L, S).
fsort(_A, [], []).
fsort(A, [X|Xs], S) :- fsort(A, Xs, S0), finsert(A, X, S0, S).
finsert(...)                       % as linsert, with key lfreq(X, A, N)

lfreq(_X, [], 0).
lfreq(X, [Y|Ys], F) :- lfreq(X, Ys, F0), my_length(X, N), my_length(Y, M), bump(N, M, F0, F).
bump(N, N, F, s(F)).
bump(N, M, F, F) :- N @< M.
bump(N, M, F, F) :- M @< N.
```

Specification predicates:

- `lists/1`: every element is a list;
- `lsorted/1`: consecutive lengths are non-decreasing;
- `fsorted/2`: consecutive frequencies, in the input list, are non-decreasing.

## 3. Properties Proved

Forty-seven results (38 lemmas, 9 theorems). There are 16 per sort, generated from one template; the remaining ones
cover `lfreq`/`bump` and the wrappers.

| Group | Results (for `linsert`/`lsort` and again for `finsert`/`fsort`) | Technique |
|-------|-------|-----------|
| insertion | `delete` (`ins(X,L,S) ⇒ delete(X,S,L)`), `lists`, `head` (`S = [X\|L]` or same head as `L`), **`sorted`**, `termination`, `uniqueness`, `existence` | success induction (3 clauses); nested conditional termination; contradiction `m @< n & n @=< m ⇒ m @< m` (`less:leq:transitive`, `less:failure`); `less:leq:total` for existence |
| sortedness spec | `lsorted:tail` / `fsorted:tail` | induction on the spec with an equation `l = [y\|ys]`, plus explicit modus ponens |
| sort | **`permutation`** (thm), **`sorted`** (thm), `lists`, `termination` (`lists(L)`), `uniqueness`, **`existence`** (thm) | the library `permutation` clause from `delete` + `permutation:symmetric` |
| `bump` / `lfreq` | `bump:cases`, `types`, `uniqueness`, `termination`, `existence`; `lfreq:types`, `uniqueness`, `termination` (`list(X) & lists(A)`), `existence` | probed completion; 3-way `cases`; `less:totality` |
| wrappers | `lsort:types/ground`; `lfsort:cases`, **`permutation`**, **`sorted`**, `types`, `ground`, `uniqueness`, `termination`, **`existence`** | short derivations |

## 4. Statistics

| Metric | Value |
|--------|-------|
| Lines in `p28.pl` | 45 (24 clauses incl. spec predicates + `list/1` for testing) |
| Lines in `p28.gr` | 101 (generated) |
| Lines in `p28.pr` | 1204 (generated from a ~600-line template) |
| Lines in `p28_test.pl` | 73 (11 checks, all OK) |
| Lemmas/theorems | 47 (38 lemmas, 9 theorems) |
| Proof-to-code ratio | ≈ 50:1 (1204 / 24 clauses) |
| LPTP runs | 3 (plus one probe) |

## 5. Difficulties and Lessons Learned

### No higher-order predicates, so the proof is templated instead

Plain ISO Prolog without `call/N` cannot parameterise a sort by its key.
The two sorts are therefore separate predicates. Their proofs share all
structure, so one template was written with placeholders: the predicate
names, an optional extra argument `?a`, the key atom, and the key lemmas
(`types`, `uniqueness`, `termination`, `existence`). It was instantiated
twice by a Python script. The `.gr` file was generated in the same way.

### Avoiding negation keeps the proofs simple

Comparing `N @=< M` with `M @< N` makes the clauses exclusive without
`\+`. So no groundness preconditions are needed (cf. the reference note
"Negation in termination"), and uniqueness follows from
`less:leq:transitive` + `less:failure`.

### Trivial premises need explicit modus ponens

From `all [y1,ys1]: [?y|?ys] = [?y1|?ys1] => P(?ys1)`, LPTP did not derive
`P(?ys)` in one step. The instance `[?y|?ys] = [?y|?ys] => P(?ys)` and the
equation `[?y|?ys] = [?y|?ys]` must both be written out.

### Template pitfalls

An empty optional argument produced `step([a,],…)` in one instance, which
is a Prolog syntax error. The same template also generated
`all []: …` in the variant without the extra argument. The two lemmas
affected (sort termination and existence) were written separately for
each variant.
