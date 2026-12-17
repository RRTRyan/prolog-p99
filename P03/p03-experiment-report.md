# Formal Verification of P03 with LPTP: Experiment Report

## 1. Problem Statement

P03: Find the K'th element of a list, where the first element is number 1.
`element_at(X, L, K)` unifies `X` with the K'th element of `L`. `K` is a
Peano natural. The call fails for `K = 0` and for `K` past the end of the
list.

## 2. Prolog Code

```prolog
element_at(X, [X|_L], s(0)).
element_at(X, [_Y|L], s(K)) :- element_at(X, L, K).
```

The recursive clause peels **one** `s` off the index per step (`s(K)` →
`K`). A more common formulation in the literature is
`element_at(X,[_|L],s(s(K))) :- element_at(X,L,s(K))`. It avoids the
overlap with clause 1, but it has a two-level head pattern that
lptp-reference §10 flags as needing a strengthened IH. The chosen version
overlaps with clause 1 on `s(0)`, but the overlapping branch calls
`element_at(_, _, 0)`, which matches no clause. That costs a single
`def … by completion` step to refute.

## 3. Properties Proved

Twelve results: 7 lemmas and 5 theorems. They use the `nat` and `list` libraries and
the ground representation of P01.

### 3.1 Termination on the list (`element_at:termination:1`)

```
all [x,l,k]: succeeds list(?l) => terminates element_at(?x,?l,?k)
```

Induction on `list(?l)`, curried over `x` and `k`. In the cons step, the
completion's side condition for clause 2,
`all k0: ?k = s(?k0) => terminates element_at(?x,?l,?k0)`, is stated
explicitly, following `length:termination` in the library.

### 3.2 Termination on the index (`element_at:termination:2`)

```
all [x,l,k]: succeeds nat(?k) => terminates element_at(?x,?l,?k)
```

Induction on `nat(?k)`, curried over `x` and `l`. This is the dual-termination
pattern: the call terminates if *either* the list or the index is
well-formed. The step states `all [y,l1]: ?l = [?y|?l1] => terminates …`
before `by completion`.

### 3.3 Types (`element_at:types`)

```
all [x,l,k]: succeeds element_at(?x,?l,?k) => succeeds nat(?k)
```

Induction on success. No claim is made about `L`: clause 1 leaves its tail
unconstrained (`element_at(a,[a|foo],s(0))` succeeds). This applies the
"pass-through arguments" rule of the reference.

### 3.4 Groundness (`element_at:ground`)

```
all [x,l,k]: succeeds element_at(?x,?l,?k) & gr(?l) => gr(?x)
```

Same shape as in P01 and P02.

### 3.5 Membership (`element_at:member`)

```
all [x,l,k]: succeeds element_at(?x,?l,?k) => succeeds member(?x,?l)
```

### 3.6 Uniqueness (`element_at:uniqueness`)

```
all [x,l,k]: succeeds element_at(?x,?l,?k) =>
  (all w: succeeds element_at(?w,?l,?k) => ?x = ?w)
```

Induction on the first success.
- **Base:** the completion of `element_at(?w,[?x|?l],s(0))` is
  `?w = ?x \/ succeeds element_at(?w,?l,0)`, and the second branch is
  refuted by one completion.
- **Step:** the completion of `element_at(?w,[?y|?l],s(?k))` is
  `(?w = ?y & ?k = 0) \/ succeeds element_at(?w,?l,?k)`. In the first
  branch, the IH premise becomes `element_at(?x,?l,0)`, which is refuted the
  same way.

### 3.7 Index bound (`element_at:bound`)

```
all [x,l,k,n]: succeeds element_at(?x,?l,?k) & succeeds length(?l,?n) =>
  succeeds ?k @=< ?n
```

Induction on success, curried over `n`. Each step unfolds
`length([_|_],?n)` to `?n = s(?m)`. Clause 1 then needs `s(0) @=< s(?m)`,
from the fact `0 @=< ?m`. Clause 2 needs `s(?k) @=< s(?m)` from the IH.

### 3.8 Append characterization, forward (`element_at:append`)

```
all [x,l,k]: succeeds element_at(?x,?l,?k) =>
  (ex [n,l1,l2]: ?k = s(?n) & succeeds append(?l1,[?x|?l2],?l) &
     succeeds length(?l1,?n))
```

Induction on success. The index equation `?k = s(?n)` is part of the
existential, so the induction formula keeps a plain variable `?k` in
`element_at`, as LPTP's schema generation requires. Base witness:
`n = 0, l1 = [], l2 = L`. Step: a three-variable `exist([n,l1,l2], …)`,
with witness `s(n), [Y|l1], l2`.

### 3.9 Append characterization, converse (`element_at:append:converse`)

```
all [x,l,l1,l2,n]: succeeds append(?l1,[?x|?l2],?l) &
  succeeds length(?l1,?n) => succeeds element_at(?x,?l,s(?n))
```

Induction on `length(?l1,?n)`, as in lptp-reference §11, "Induction on
`length`". This gives both the prefix shape and the counter in a single
induction, so no auxiliary lemma is needed. Each step unfolds `append` by
completion, as in P01 and P02.

Together, 3.8 and 3.9 characterize `element_at` completely:
`element_at(X, L, s(N))` holds if and only if `L = L1 ++ [X|L2]` with
`|L1| = N`.

### 3.10 Existence, length form (`element_at:existence:length`)

```
all [l,n,k]: succeeds length(?l,?n) & succeeds ?k @< ?n =>
  (ex x: succeeds element_at(?x,?l,s(?k)))
```

Induction on `length(?l,?n)`, curried over `k`.
- **Base:** `?k @< 0` unfolds to `ff`.
- **Step:** `?k @< s(?n)` unfolds to `?k = 0 \/ ex k0: ?k = s(?k0) & ?k0 @< ?n`.
  In the first case, the witness is the head `?z`. In the second case, the
  IH gives a witness for `s(?k0)` in the tail.

### 3.11 Existence (`element_at:existence`)

```
all [l,k]: succeeds list(?l) & succeeds ?k @< lh(?l) =>
  (ex x: succeeds element_at(?x,?l,s(?k)))
```

The user-facing form uses the library length function `lh`. It is
obtained from 3.10 via `existence(lh,1)`, which gives
`succeeds length(?l,lh(?l))`.

### 3.12 Link with P01 (`element_at:my_last`)

```
all [x,l,n]: succeeds my_last(?x,?l) & succeeds length(?l,?n) =>
  succeeds element_at(?x,?l,?n)
```

The last element is the N'th one. The proof is an induction on
`my_last` success, curried over `n`, with `length` unfolded in each
step. In the base case `[?x]`, two unfoldings are needed:
`length([?x],?n)` gives `?n = s(?m)`, and `length([],?m)` gives `?m = 0`.

## 4. Statistics

| Metric | Value |
|--------|-------|
| Lines in `p03.pl` | 4 |
| Lines in `p03.gr` | 8 |
| Lines in `p03.pr` | 418 |
| Lines in `p03_test.pl` | 158 (29 checks, all OK) |
| Lemmas/theorems | 12 (7 lemmas, 5 theorems) |
| Proof-to-code ratio | ≈ 209:1 (418 / 2 clauses) |
| Errors on first attempt | 0 |

## 5. Difficulties and Lessons Learned

### Choice of recursion pattern drives proof cost

Writing the recursive head as `s(K)` instead of `s(s(K))` keeps every
proof on plain structural induction. The price is an overlapping clause
on index `s(0)`, but the dead branch is `element_at(_,_,0)`, and one
completion refutes it. This is cheaper than the strengthened IH that a
`s(s(K))` head needs (reference §10, "Two-level head patterns").

### Keep compound terms out of the induction formula

`element_at:append` is stated for an arbitrary `?k`, with `?k = s(?n)`
inside the existential, rather than for `element_at(?x,?l,s(?n))`. With
a compound index, LPTP cannot generate the success-induction schema.

### `length` induction replaces the aux/main pattern

For P01 and P02, the append converse needed an auxiliary lemma by
induction on `list`, followed by `append:types:1`. Here the extra
`length(?l1,?n)` hypothesis is itself a good induction predicate. It
carries both the prefix shape and the counter, so one lemma is enough.

### Termination completion side conditions

For a clause whose head destructures the argument that is *not* the
induction argument, writing the side condition explicitly before `by
completion` mirrors the library's `length:termination`:
`all k0: ?k = s(?k0) => …` (list induction) or
`all [y,l1]: ?l = [?y|?l1] => …` (nat induction). Both versions were
accepted on the first run.

### Cross-problem dependency is lightweight

`element_at:my_last` needs only `my_last/2`'s *definition*, so
`needs_gr($(tmp)/p01)` is enough. No `needs_thm` is required. `p01.gr` must
already be present in `LPTP/tmp`.

### Verification hygiene

A deliberately false step (`s(?m) @=< s(?k)` in `element_at:bound`) was
injected into a copy of the file. LPTP rejected it with
`LPTP-Error: incorrect derivation step`, and still printed `o.k.`. The
real file produces no `LPTP-Error` and no `ERROR:` lines.
