# Formal Verification of P95 with LPTP: Experiment Report

## 1. Problem Statement

P95 (99 Prolog Problems): *English number words*.
On financial documents numbers are sometimes written in full words; for
example 175 is written as one-seven-five.  The exercise asks for a
predicate that renders a non-negative integer in full words.

In this formalisation the integer is a Peano natural and the result is a
list of digit words, most significant digit first:

- `full_words(N, Ws)` -- for a non-negative Peano integer `N`, `Ws` is the
  list of English digit words whose values are the decimal digits of `N`
  (`full_words(175, [one,seven,five])`).

The auxiliary predicates are `digit/3`, `words_acc/3`, `word/1` and
`word_value/2`.  The printing interface of the original wording is
represented relationally by the output list `Ws`, which keeps the program
pure and suitable for LPTP verification.

## 2. Prolog Code

```prolog
full_words(0, [zero]).
full_words(s(N), Ws) :-
    digit(s(N), W, Q),
    words_acc(Q, [W], Ws).

words_acc(0, Acc, Acc).
words_acc(s(Q), Acc, Ws) :-
    digit(s(Q), W, Q1),
    words_acc(Q1, [W|Acc], Ws).

% digit(N, D, Q): least significant digit D of positive N,
% with N = value(D) + 10 * Q.
digit(0, zero, 0).
...
digit(s^9(0), nine, 0).
digit(s^10(N), D, s(Q)) :-
    digit(N, D, Q).

word(zero).
...
word(nine).

word_value(zero, 0).
...
word_value(nine, s^9(0)).
```

- `digit/3` has one fact for each decimal digit `0..9`.  The recursive
  clause removes ten successors at a time, so `digit(s^10(N), D, s(Q))`
  follows from `digit(N, D, Q)`.  This both computes the least significant
  digit and returns the quotient by ten.
- `words_acc/3` peels digits from the quotient and prepends each new word
  to an accumulator, producing the words in most significant digit first
  order.
- `word/1` and `word_value/2` give the finite digit vocabulary and its
  Peano valuation, used in the correctness proof.

## 3. Properties Proved

| Name | Statement | Technique |
|------|-----------|-----------|
| `word_value:types` | `word_value(W,V) => nat(V)` | completion over the ten facts, one `step` per fact |
| `word_value:word` | `word_value(W,V) => word(W)` | completion over the ten facts |
| `word_value:ground` | `word_value(W,V) => gr(W) & gr(V)` | completion over the ten facts |
| `word_value:termination` | `word_value(W,V) => terminates word_value(W,V)` | completion: every fact terminates immediately |
| `word_value:uniqueness` | `word_value(W,V) & word_value(W,V1) => V = V1` | cases over the ten digit facts |
| `word_value:existence` | `word(W) => ex V: word_value(W,V)` | completion of `word/1` and the ten cases |
| `digit:word` | `digit(N,D,Q) => word(D) & nat(Q)` | strengthened induction on `N`; base cases for `0..9`, recursive case removes ten successors |
| `digit:nat` | `digit(N,D,Q) => nat(N)` | induction on the digit recursion: the ten base numerals plus the recursive clause |
| `digit:termination` | `nat(N) => terminates digit(N,D,Q)` | strengthened 10-fold induction: the step proves termination for ten consecutive arguments `k, s(k), ..., s^9(k)`, supplying the next recursive call after ten successors are removed |
| `digit:correct` | `digit(N,D,Q) & word_value(D,V) => N = V + 10 * Q` | strengthened induction; base cases compute the ten small numerals, the step uses `plus:successor` to commute ten successors past `Q` |

The two central results are `digit:correct`, which states the decimal
invariant `N = value(D) + 10 * Q` of every `digit/3` answer, and
`digit:termination`, which shows that the ten-successor recursion is
well-founded on Peano naturals.  Together with `digit:word` and
`digit:nat`, they describe the decomposition used by `full_words/2`.
All ten lemmas are verified; none is left to `by gap`.

## 4. Statistics

| File | Lines |
|------|-------|
| `p95.pl` | 59 |
| `p95.gr` | 119 |
| `p95.pr` | 914 |
| `p95_test.pl` | 118 |

- Lemmas: 10.
- Proof-to-code ratio (`.pr` / (`.pl` + `.gr`)): about 5.1.

Verification:

```
cd /home/TRyan/Documents/HEI/ALT/LPTP
printf "io__exec_file('tmp/p95.pr').\nhalt.\n" | swipl --traditional bin/lptp.qlf
-> ! LPTP-Message: p95 o.k.   (no LPTP-Error, no LPTP-Warning, no gap)
```

## 5. Difficulties and Lessons Learned

- **Ten-successor recursion needs a strengthened induction.**  The
  recursive `digit/3` clause removes ten successors, so ordinary
  one-successor induction on `N` does not directly give the induction
  hypothesis for the recursive argument.  The invariant is strengthened to
  a conjunction of ten copies, for `N`, `s(N)`, ..., `s^9(N)`; one step
  proves all ten, using the first nine hypothesis copies and `completion`
  for the tenth.
- **Completion on the digit clauses is componentwise.**  For a concrete
  numeral, `by completion` yields the corresponding digit fact with its
  quotient; for the recursive clause it yields the recursive call on the
  numeral with ten successors removed.  The exact direction of the
  arithmetic equality `N = V + 10 * Q` was made explicit in the induction
  property; LPTP does not rewrite predicate arguments through equalities
  automatically.
- **Arithmetic side conditions need library results.**  The type of
  `V + 10 * Q` was supplied with `corollary(times:types)` and
  `corollary(plus:types)` rather than an existential `existence` step:
  the type corollary directly matches the `succeeds nat(...)` goal and
  keeps the proof short.
- **Equality chains are accepted as one formula when every link is in
  context.**  In the base cases of `digit:correct`, the chain
  `s^i(0) = s^i(0) + 0 = s^i(0) + 10 * 0` is stated as a single formula
  after listing the arithmetic facts and numeral chains as separate
  steps.  Splitting the chain into many separate bridge steps triggered
  `incorrect derivation step`; keeping one chain with all supporting
  equalities present avoided the issue.
- **Relational specification instead of printing.**  The original
  exercise asks `full_words/1` to print; this development exposes
  `full_words/2` returning the list of words, which is pure ISO Prolog
  and directly testable and verifiable.
