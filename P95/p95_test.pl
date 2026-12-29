:- set_prolog_flag(occurs_check,true).
:- [p95].

check(Name, Goal) :-
    (   call(Goal)
    ->  format("~w  OK~n", [Name])
    ;   format("~w  FAIL~n", [Name])
    ).

to_peano(0, 0).
to_peano(N, s(P)) :-
    N > 0,
    N1 is N - 1,
    to_peano(N1, P).

from_peano(0, 0).
from_peano(s(P), N) :-
    from_peano(P, N1),
    N is N1 + 1.

:- check('occurs check is on', \+ (X = s(X))).

% word/1
:- check('word zero', word(zero)).
:- check('word one', word(one)).
:- check('word nine', word(nine)).
:- check('not word ten', \+ word(ten)).
:- check('word has ten members', (findall(W, word(W), Ws), length(Ws, 10))).

% word_value/2
:- check('word_value zero', word_value(zero, 0)).
:- check('word_value one', word_value(one, s(0))).
:- check('word_value five', word_value(five, s(s(s(s(s(0))))))).
:- check('word_value nine', word_value(nine, s(s(s(s(s(s(s(s(s(0))))))))))).
:- check('word_value rejects non-word', \+ word_value(ten, _)).
:- check('word_value uniqueness',
         (word(W), findall(V, word_value(W, V), Vs), length(Vs, 1))).
:- check('word_value existence', (word(W), word_value(W, _))).
:- check('word_value ground', (word_value(W, V), ground(W), ground(V))).
:- check('word_value value types',
         (word_value(W, V), from_peano(V, _), word(W))).

% digit/3
:- check('digit 0', digit(0, zero, 0)).
:- check('digit 5', (to_peano(5, P), digit(P, five, 0))).
:- check('digit 9', (to_peano(9, P), digit(P, nine, 0))).
:- check('digit 10',
         (to_peano(10, P), to_peano(1, Q), digit(P, zero, Q))).
:- check('digit 17',
         (to_peano(17, P), to_peano(1, Q), digit(P, seven, Q))).
:- check('digit 175',
         (to_peano(175, P), to_peano(17, Q), digit(P, five, Q))).
:- check('digit fails below zero', (to_peano(5, P), \+ digit(P, zero, _))).
:- check('digit word and nat',
         (to_peano(175, P), digit(P, W, Q), word(W), from_peano(Q, _))).
:- check('digit correct for 0..19', \+ (
         between(0, 19, N),
         to_peano(N, P),
         digit(P, W, Q),
         word_value(W, V),
         from_peano(Q, Qi),
         from_peano(V, Vi),
         N =\= Vi + 10 * Qi)).
:- check('digit correct for 175',
         (to_peano(175, P), digit(P, W, Q), word_value(W, V),
          from_peano(Q, 17), from_peano(V, 5))).

% words_acc/3
:- check('words_acc zero keeps accumulator', words_acc(0, [a, b], [a, b])).
:- check('words_acc 17 from empty',
         (to_peano(17, P), words_acc(P, [], [one, seven]))).
:- check('words_acc 17 with suffix',
         (to_peano(17, P), words_acc(P, [five], [one, seven, five]))).
:- check('words_acc 10',
         (to_peano(10, P), words_acc(P, [], [one, zero]))).

% full_words/2
:- check('full_words 0', full_words(0, [zero])).
:- check('full_words 1',
         (to_peano(1, P), full_words(P, [one]))).
:- check('full_words 9',
         (to_peano(9, P), full_words(P, [nine]))).
:- check('full_words 10',
         (to_peano(10, P), full_words(P, [one, zero]))).
:- check('full_words 17',
         (to_peano(17, P), full_words(P, [one, seven]))).
:- check('full_words 99',
         (to_peano(99, P), full_words(P, [nine, nine]))).
:- check('full_words 175',
         (to_peano(175, P), full_words(P, [one, seven, five]))).
:- check('full_words 1000',
         (to_peano(1000, P), full_words(P, [one, zero, zero, zero]))).
:- check('full_words wrong list fails',
         (to_peano(10, P), \+ full_words(P, [one, one]))).
:- check('full_words output words and ground',
         (to_peano(175, P), full_words(P, Ws), ground(Ws),
          \+ (member(W, Ws), \+ word(W)))).

% cross-check full_words against repeated digit quotient aggregation
full_words_digit_check(0, [zero]).
full_words_digit_check(P, Ws) :-
    P = s(_),
    digit(P, W, Q),
    digits_quotient_rest(Q, [W], Ws).

digits_quotient_rest(0, Acc, Acc).
digits_quotient_rest(P, Acc, Ws) :-
    P = s(_),
    digit(P, W, Q),
    digits_quotient_rest(Q, [W|Acc], Ws).

:- check('full_words matches digit decomposition', \+ (
         between(0, 40, N),
         to_peano(N, P),
         full_words(P, Ws),
         \+ full_words_digit_check(P, Ws))).

:- halt.
