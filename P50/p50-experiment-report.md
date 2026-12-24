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
| `codes:list` | `codes(T,C,Hs) => list(Hs)` | structural induction, `append:types:2` |
| `codes:ground` | `codes(T,C,Hs) & gr(T) & gr(C) => gr(Hs)` | structural induction, `append:ground:1` |
| `huffman:list` | `huffman(Fs,Hs) => list(Hs)` | completion + `codes:list` |

Total: 4 lemmas.

Not proved: optimality, prefix freeness, symbol preservation, weight
invariants, termination (the recursive calls are on `Fs1` from
`insert/3`, whose length relationship to `Fs` is not established).

## 4. Statistics

| File | Lines |
|------|-------|
| `p50.pl` | 53 |
| `p50.gr` | 80 |
| `p50.pr` | 94 |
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
- **The induction variable list must follow the clause's variable
  order.** `step([f,l,r,code,hs,hs1,hs2], ...)` matches the `.gr` head
  `codes(nd(F,L,R),Code,Hs) :- codes(L,[zero|Code],Hs1), ...`; any other
  order silently renames the variables and produces a
  `mismatch in induction step` warning.
- **Curried conclusions.** With the induction formula
  `codes(...) => gr(T) => gr(C) => gr(Hs)`, each step's conclusion must
  be the curried form `gr(T) => gr(C) => gr(Hs)`, proved by nested
  `assume`; writing the antecedent as a conjunction triggers the same
  mismatch warning.
- **`gr` of a constructor term needs no derivation.** `gr([hc(?s,?c)])`
  is accepted as a step with an empty derivation once `gr(?s)` and
  `gr(?c)` are in context; `by completion` wrongly tries to unfold
  `hc/2` as a predicate.
