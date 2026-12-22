# Formal Verification of P50 with LPTP: Experiment Report

## 1. Problem Statement

P50: Huffman code. Given a frequency table `[fr(S,F),...]`, build the
Huffman code table `[hc(S,Code),...]` with `huffman/2`.

## 2. Prolog Code

`p50.pl` defines `huffman/2`, `huffman_tree/2`, `weight/2`,
`pick_two/4`, `remove_min/3`, `insert/3`, `codes/3`. Frequencies are
Peano naturals; code words are lists of `zero`/`one`; `plus/3` and
`append/3` come from P19.

## 3. Properties Proved

`p50.pr`; LPTP reports `p50 o.k.` with no errors or warnings.

| Name | Statement | Technique |
|------|-----------|-----------|
| `huffman:specification` | `huffman(Fs,Hs) <=> ex T: huffman_tree(Fs,T) & codes(T,[],Hs)` | completion, both directions |

Total: 1 lemma.

Not proved: optimality, prefix freeness, symbol preservation, weight
invariants.

## 4. Statistics

| File | Lines |
|------|-------|
| `p50.pl` | 53 |
| `p50.gr` | 80 |
| `p50.pr` | 28 |
| `p50_test.pl` | 36 |

- Tests: 6 checks, all `OK`.
- Example frequencies `45,13,12,16,9,5` give code lengths
  `a:1, b:3, c:3, d:3, e:4, f:4`.

## 5. Difficulties and Lessons Learned

- **Avoid if-then-else in `.gr`.** `remove_min/3` was rewritten into two
  head-unification clauses so the ground representation needs no
  equality or if-then-else in a body.
- **Negation is encoded as `[~, Goal]`.**
- **`tt` is a keyword.** Variables named `tt` (bare or `?tt`) are rejected
  with `keyword 'tt' at wrong place`; `tr` works.
