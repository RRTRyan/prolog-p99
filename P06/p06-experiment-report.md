# Formal Verification of P06 with LPTP: Experiment Report

## 1. Problem Statement

P06: Find out whether a list is a palindrome, i.e. whether it reads the
same forward and backward, e.g. `[x,a,m,a,x]`.

## 2. Prolog Code

```prolog
palindrome(L) :- my_reverse(L, L).
```

This is a one-clause wrapper around `my_reverse/2` from **P05**.

## 3. Properties Proved

Ten results. Only `rev:app:general` needs induction.

| # | Name | Statement | Technique |
|---|------|-----------|-----------|
| 1 | `palindrome:rev:1` | `palindrome(L) ⇒ list(L) & rev(L) = L` | completion + `my_reverse:rev` (P05) |
| 2 | `palindrome:rev:2` | `list(L) & rev(L) = L ⇒ palindrome(L)` | `my_reverse:existence` (P05) |
| 3 | `palindrome:rev` (thm) | `palindrome(L) ⇔ list(L) & rev(L) = L` | combines 1, 2 |
| 4 | `palindrome:types` | `palindrome(L) ⇒ list(L)` | from 1 |
| 5 | `palindrome:termination` | `list(L) ⇒ terminates palindrome(L)` | wrapper |
| 6 | `palindrome:failure` (thm) | `list(L) & rev(L) <> L ⇒ fails palindrome(L)` | termination ⇒ succeeds ∨ fails; the success case contradicts 1 |
| 7 | `rev:app:general` | `list(A) & list(B) ⇒ rev(A ** B) = rev(B) ** rev(A)` | list induction on `A`, curried over `B`; equality chains |
| 8 | `palindrome:even` (thm) | `list(L) ⇒ palindrome(L ** rev(L))` | 7 + `rev:involution` |
| 9 | `palindrome:odd` (thm) | `list(L) ⇒ palindrome(L ** [X|rev(L)])` | 7 + `rev:cons` + `app:associative` |
| 10 | `palindrome:example` (cor) | `palindrome([x,a,m,a,x])` | instance of 9 with `L = [x,a]`, `X = m` |

Results 3 and 6 together show that, on proper ground lists, `palindrome`
is a **decision procedure** for `rev(L) = L`. It succeeds exactly on
palindromes and finitely fails on everything else.

Results 8 and 9 are the converse direction. Every list of the form
`L ++ rev(L)` or `L ++ [X|rev(L)]` is a palindrome. The example from the
problem statement is then a 6-line corollary, with no SLD run needed.

## 4. Statistics

| Metric | Value |
|--------|-------|
| Lines in `p06.pl` | 3 |
| Lines in `p06.gr` | 5 |
| Lines in `p06.pr` | 198 |
| Lines in `p06_test.pl` | 70 (16 checks, all OK) |
| Lemmas/theorems | 10 (5 lemmas, 4 theorems, 1 corollary) |
| Proof-to-code ratio | ≈ 198:1 (1 clause) |
| Errors on first attempt | 0 |

## 5. Difficulties and Lessons Learned

### The gap in the library: `rev` of a concatenation

`lib/list/reverse` proves only the singleton case `rev(L ** [Y]) = [Y|rev(L)]`.
The general anti-homomorphism `rev(A ** B) = rev(B) ** rev(A)` had to be
proved (result 7). It is a standard list induction whose step is one long
equality chain:

```
rev([x|a] ** b) = rev([x|a ** b]) = rev(a ** b) ** [x]
               = (rev(b) ** rev(a)) ** [x] = rev(b) ** (rev(a) ** [x])
               = rev(b) ** rev([x|a])
```

Each link is justified by an earlier step in the same derivation
(`app:cons`, `rev:cons`, the IH, `app:associative`, `rev:cons`). LPTP checks
the whole chain at once. It is the library's own style (`rev:app`) and
worked on the first attempt.

### Decidability via termination

`palindrome:failure` is the template for proving finite failure. From
`terminates P`, LPTP accepts `succeeds P \/ fails P`. The `succeeds` branch is
then refuted. The library's `reverse:failure` uses the same shape.

### `by concatenation` for concrete lists

`[x,a] ** [m,a,x] = [x,a,m,a,x] by concatenation` evaluates `**` on
concrete lists directly. It also gives `[?x] ** ?l = [?x|?l]` for a
symbolic tail, which `palindrome:odd` uses.

### Dependency chain

P06 → P05 → P04. The `.pr` must list `needs_gr`/`needs_thm` for every
module whose definitions or theorems appear, including P04's, which P05
uses only internally.
