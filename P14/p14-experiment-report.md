# Formal Verification of P14 with LPTP: Experiment Report

## 1. Problem Statement

P14: Duplicate the elements of a list.
`dupli([a,b,c,c,d], X)` gives `X = [a,a,b,b,c,c,c,c,d,d]`.

## 2. Prolog Code

```prolog
dupli([], []).
dupli([X|Xs], [X,X|Ys]) :- dupli(Xs, Ys).
```

## 3. Properties Proved

Eleven results (10 lemmas, 1 theorem).

| # | Name | Statement | Technique |
|---|------|-----------|-----------|
| 1 | `dupli:types` | `⇒ list(L) & list(R)` | success induction |
| 2 | `dupli:ground:1` | `gr(L) ⇒ gr(R)` | curried success induction |
| 3 | `dupli:ground:2` | `gr(R) ⇒ gr(L)` | curried success induction |
| 4 | `dupli:termination:1` | `list(L) ⇒ terminates dupli(L,R)` | list induction |
| 5 | `dupli:termination:2` | `list(R) ⇒ terminates dupli(L,R)` | list induction on a **pair** of statements (for `R` and for every `[Y\|R]`) |
| 6 | `dupli:uniqueness:1` | `dupli(L,R) & dupli(L,W) ⇒ R = W` | success induction + completion |
| 7 | `dupli:uniqueness:2` | `dupli(L,R) & dupli(K,R) ⇒ L = K` | success induction + completion |
| 8 | `dupli:existence` | `list(L) ⇒ ∃R` | list induction |
| 9 | **`dupli:lh`** (thm) | `lh(R) = lh(L) @+ lh(L)` | success induction + equality chain with `plus:successor` (lemma and corollary) |
| 10 | `dupli:member:1` | `member(E,L) ⇒ member(E,R)` | curried success induction |
| 11 | `dupli:member:2` | `member(E,R) ⇒ member(E,L)` | curried success induction, two nested completions |

## 4. Statistics

| Metric | Value |
|--------|-------|
| Lines in `p14.pl` | 3 |
| Lines in `p14.gr` | 8 |
| Lines in `p14.pr` | 310 |
| Lines in `p14_test.pl` | 69 (13 checks, all OK) |
| Lemmas/theorems | 11 (10 lemmas, 1 theorem) |
| Proof-to-code ratio | ≈ 155:1 (310 / 2 clauses) |
| LPTP runs | 2 |

## 5. Difficulties and Lessons Learned

### Termination when the output shrinks by two

In mode `dupli(-,+)`, each call takes **two** elements off `R`. Plain list
induction on `R` gives the hypothesis only for the tail, not for the
tail's tail. The fix is to prove a pair of facts at once:
`(all l: terminates dupli(l,r)) & (all [y,l]: terminates dupli(l,[y|r]))`.
In the step for `[z|r]`, the first half is the second half of the
hypothesis, and the second half follows by completion from the first half
of the hypothesis.

### `lh([]) = 0` is not automatic

`lh` is a function defined through `length/2`, so `lh([]) = 0` needs
`corollary(lh:nil)`, just as `lh([X|L]) = s(lh(L))` needs `lh:cons`.

### Arithmetic with chains

`s(a) @+ s(a) = s(s(a @+ a))` takes three library facts:
- `plus:successor` as a corollary (`s(x) @+ y = s(x @+ y)`), used twice;
- `plus:successor` as a lemma (`x @+ s(y) = s(x) @+ y`);
- one equality chain to put them together.
