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

Specification predicates are also defined in `p49.pl` and encoded in
`p49.gr`: `nodup/1` (no duplicate code words), `diff1/2` (two words
differ in exactly one bit), `all_adj/1` (all adjacent words differ in
one bit), and `adj_boundary/2` (join invariant used by the
`gray_next` proof).

## 3. Properties Proved

`p49.pr`; LPTP reports `p49 o.k.` with no errors or warnings.

### Core code shape and length

| Name | Statement | Technique |
|------|-----------|-----------|
| `gray:zero` | `gray(0,C) => C = [[]]` | completion |
| `gray:succ:shape` | `gray(s(N),C) => ex C1: gray(N,C1) & gray_next(C1,C,[])` | completion |
| `gray_next:list` | `gray_next(Ws,C,Tail) & list(Tail) => list(C)` | structural induction |
| `gray:list` | `gray(N,C) => list(C)` | structural induction + `gray_next:list` |
| `gray_next:words` | words of wrapped input and tail preserve length `s(N)` | strengthened structural induction |
| `gray:words` | every word of `gray(N,C)` is a list of length `N` | structural induction + `gray_next:words` |
| `gray:length` | `gray(N,C) & member(W,C) => lh(W) = N` | quantified consequence of `gray:words` |

### Distinctness

| Name | Statement | Technique |
|------|-----------|-----------|
| `nodup:list` | `nodup(L) => list(L)` | structural induction |
| `gray_next:member` | members of `gray_next` output come from prefixed input words or the tail | structural induction |
| `member:neq` | absent element differs from every member | contraposition/completion |
| `bits:neq:same` | different words stay different after equal-prefix cons | term contradiction |
| `bits:neq:diff` | `[one|W]` differs from `[zero|V]` | term contradiction |
| `nodup:cons` | absent head over duplicate-free tail is duplicate-free | completion |
| `gray_next:nodup` | `gray_next` preserves duplicate-freedom with tail separation invariant | strengthened structural induction |
| `gray:nodup` | `gray(N,C) => nodup(C)` | structural induction + `gray_next:nodup` |

### Adjacent single-bit difference

| Name | Statement | Technique |
|------|-----------|-----------|
| `diff1:symmetric` | `diff1(W1,W2) => diff1(W2,W1)` | structural induction |
| `diff1:zero_prefix` | `diff1(W1,W2) => diff1([zero|W1],[zero|W2])` | completion |
| `diff1:one_prefix` | `diff1(W1,W2) => diff1([one|W1],[one|W2])` | completion |
| `all_adj:tail` | tail of an adjacent-different list is adjacent-different | list decomposition/completion |
| `all_adj:singleton` | any singleton word list is `all_adj` | completion |
| `all_adj:cons` | `diff1(X,Y) & all_adj([Y|L]) => all_adj([X,Y|L])` | completion |
| `gray_next:all_adj` | `gray_next` preserves `all_adj` given `adj_boundary` between input and tail | strengthened structural induction |
| `gray:all_adj` | `gray(N,C) => all_adj(C)` | structural induction + `gray_next:all_adj` |

Total: 23 lemmas/theorems. No remaining obligations for the problem's
length, distinctness, or single-bit-difference specification.

## 4. Statistics

| File | Lines |
|------|-------|
| `p49.pl` | 36 |
| `p49.gr` | 53 |
| `p49.pr` | 808 |
| `p49_test.pl` | 62 |

- Proof-to-code ratio: about 22.4 proof lines per program line.
- Tests: 22 checks, all `OK`.
- `gray(3,C)` gives exactly the 8 expected words
  `000,001,011,010,110,111,101,100` (with `zero`/`one`).
- Runtime tests also check `nodup`, `diff1`, `all_adj`, `adj_boundary`,
  and the verified Gray-code properties up to 4 bits.

## 5. Difficulties and Lessons Learned

- **The base case must be `[[]]`, not `[]`.** The reflection construction
  maps a list of words to a list of prefixed words; with `gray(0,[])` the
  reflection is empty, so `gray(1,C)` wrongly gives `C = []`. The 0-bit
  code is the single empty word: `gray(0, [[]])`.
- **Difference lists avoid two helper predicates.** Passing the open
  tail through `gray_next/3` builds the reversed high half without
  `reverse/2` or `append/3`, keeping the ground representation small.
- **`all_adj` preservation needs a join invariant.** The recursive
  `gray_next` call receives a tail extended by a one-prefixed word. The
  `adj_boundary/2` predicate records that when both the remaining input
  and tail are non-empty, the tail's first word differs from the
  one-prefixed first input word. Without this boundary condition the
  recursion cannot reconstruct the adjacent-difference chain.
- **`all_adj` is not automatically a proper-list predicate.** Because a
  singleton clause `all_adj([_])` matches a cons cell regardless of the
  tail, list-hood assumptions are required to split on `tail`/`ws`.
  Adding explicit `list/1` preconditions made case splits exhaustive.
- **Existential case branches need `exist/4`.** A branch formula
  `ex [W2,Ws2]: ...` must be instantiated with `exist(...)` inside the
  branch before definitions can be unfolded with `by completion`.
- **Nested implication proof chains need balanced `assume/3` terms.**
  Generating the chain mechanically avoided mismatched parentheses when
  proving the multi-premise induction step.
