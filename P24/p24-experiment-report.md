# Formal Verification of P24 with LPTP: Experiment Report

## 1. Problem Statement

P24: Lotto: draw N different random numbers from the set 1..M.
`lotto(6,49,L)` gives, for example, `L = [23,1,17,33,21,37]`.

## 2. Prolog Code

```prolog
lotto(N, M, Cs, L) :- range(s(0), M, R), rnd_select(R, N, Cs, L).

nodup([]).                                   % specification predicate
nodup([X|L]) :- \+ member(X, L), nodup(L).
```

As in P23, the random numbers `Cs` are an explicit input.

## 3. Properties Proved

Sixteen results (13 lemmas, 3 theorems).

| Group | Results | Technique |
|-------|---------|-----------|
| `nodup` / `remove_at` | `nodup:list`, `remove_at:member` (`member(Z,R) ⇒ member(Z,L)`), `remove_at:in` (`member(X,L)`), **`remove_at:nodup`** (`nodup(L) ⇒ nodup(R) & fails member(X,R)`) | success induction; `member:termination` dichotomy (`succeeds ∨ fails`) to prove `fails`; `fails member(x,[y\|l]) by completion` from `x <> y` |
| duplicate-freeness | `rnd_select:nodup`, `seq:nodup` (via `seq:member:sound` + `leq:one:failure`), `range:nodup` | curried success induction |
| arithmetic | `range:one:lh` (`range(1,M,R) ⇒ lh(R) = M`) | `range:lh`, `plus:successor`, `plus:zero` |
| `lotto` | `cases`, `types` (`lh(L) = N`), **`lotto:range`** (thm, `member(X,L) ⇒ 1 @=< X @=< M`), **`lotto:nodup`** (thm), `ground`, `uniqueness`, `termination` (`nat(M) & nat_list(Cs)`), **`lotto:existence`** (thm, `1 @=< M & N @=< M & N @=< lh(Cs)`) | wrappers over P22/P23 |

Together, `lotto:types`, `lotto:range` and `lotto:nodup` give the full
specification: **N different numbers from 1..M**.

## 4. Statistics

| Metric | Value |
|--------|-------|
| Lines in `p24.pl` | 13 (3 clauses + `member/2` for testing) |
| Lines in `p24.gr` | 14 |
| Lines in `p24.pr` | 346 |
| Lines in `p24_test.pl` | 81 (11 checks, all OK; 2 run 30 random trials) |
| Lemmas/theorems | 16 (13 lemmas, 3 theorems) |
| Proof-to-code ratio | ≈ 115:1 (346 / 3 clauses) |
| LPTP runs | 3 |

## 5. Difficulties and Lessons Learned

### Proving `fails` goals

`nodup` uses `\+ member`, so building `nodup([X|R])` needs `fails
member(X,R)`. The pattern is:

1. derive `succeeds member(?x,?r) \/ fails member(?x,?r)` from the
   library corollary `member:termination` (it needs `list(?r)`);
2. refute the `succeeds` branch with `ff`.

When a disequality is known, `fails member(?x,[?y|?ys])` follows directly
`by completion` from `?x <> ?y` and `fails member(?x,?ys)`.

### Equality chains do not give the end-to-end equation for free

After `s(lh(?r)) = s(0 @+ lh(?r)) = s(0) @+ lh(?r) = s(?m)`, the step
`lh(?r) = ?m` was rejected. Stating `s(lh(?r)) = s(?m)` explicitly first
lets constructor injectivity apply.

### Composition pays off

The lotto-level proofs are all short wrappers. The real work went into the
reusable `nodup` lemmas about `remove_at` and `rnd_select`, which P25
reuses.
