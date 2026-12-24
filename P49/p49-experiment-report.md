# Formal Verification of P49 with LPTP: Experiment Report

## 1. Problem Statement

P49: Gray code. An `n`-bit Gray code is a sequence of `n`-bit strings:
`C(1) = ['0','1']`, `C(2) = ['00','01','11','10']`,
`C(3) = ['000','001','011','010','110','111','101','100']`.
The construction is `C(n+1) = [0·w | w ∈ C(n)] ++ [1·w | w ∈ reverse(C(n))]`.

## 2. Prolog Code

```prolog
gray(0, [[]]).
gray(s(N), C) :-
    gray(N, C1),
    gray_next(C1, C, []).

% gray_next(Ws, C, Tail): reflection of Ws into a difference list.
gray_next([], C, C).
gray_next([W|Ws], [[zero|W]|Low], Tail) :-
    gray_next(Ws, Low, [[one|W]|Tail]).
```

Bits are `zero`/`one`. The difference-list helper builds the low half
left-to-right and the high half right-to-left in one pass, avoiding
`reverse/2` and `append/3`.

## 3. Properties Proved

`p49.pr`; LPTP reports `p49 o.k.` with no errors or warnings.

| Name | Statement | Technique |
|------|-----------|-----------|
| `gray:zero` | `gray(0,C) => C = [[]]` | completion |
| `gray:succ:shape` | `gray(s(N),C) => ex C1: gray(N,C1) & gray_next(C1,C,[])` | completion |
| `gray_next:list` | `gray_next(Ws,C,Tail) & list(Tail) => list(C)` | structural induction on `gray_next/3` |
| `gray:list` | `gray(N,C) => list(C)` | structural induction on `gray/2` + `gray_next:list` |

Total: 4 lemmas.

Not proved in this version: word length `N`, distinctness, and the
single-bit-difference property.

## 4. Statistics

| File | Lines |
|------|-------|
| `p49.pl` | 14 |
| `p49.gr` | 16 |
| `p49.pr` | 71 |
| `p49_test.pl` | 27 |

- Tests: 6 checks, all `OK`.
- `gray(3,C)` gives exactly the 8 expected words
  `000,001,011,010,110,111,101,100` (with `zero`/`one`).

## 5. Difficulties and Lessons Learned

- **The base case must be `[[]]`, not `[]`.** The reflection construction
  maps a list of words to a list of prefixed words; with `gray(0,[])` the
  reflection is empty, so `gray(1,C)` wrongly gives `C = []`. The 0-bit
  code is the single empty word: `gray(0, [[]])`.
- **Difference lists avoid two helper predicates.** Passing the open
  tail through `gray_next/3` builds the reversed high half without
  `reverse/2` or `append/3`, keeping the ground representation small.
- **A `gray_next:shape` existential was rejected.** Completion of
  `gray_next([W|Ws], C, Tail)` does not present the result in the exact
  `ex low: C = [[zero|W]|low] & ...` form expected by the lemma, so that
  lemma was dropped rather than forced.
