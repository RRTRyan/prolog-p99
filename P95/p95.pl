% P95: English number words.
%
% full_words(N, Ws): Ws is the list of English words for the non-negative
% Peano integer N, most significant digit first.  For example,
% full_words(175, [one,seven,five]).
%
% The program decomposes N by decimal digits with digit/3, which satisfies
% N = value(D) + 10 * Q, and accumulates the words most significant first.

full_words(0, [zero]).
full_words(s(N), Ws) :-
    digit(s(N), W, Q),
    words_acc(Q, [W], Ws).

% words_acc(Q, Acc, Ws): Q is the remaining high-order part after the
% digits in Acc have been peeled off; Ws is the full word list.
words_acc(0, Acc, Acc).
words_acc(s(Q), Acc, Ws) :-
    digit(s(Q), W, Q1),
    words_acc(Q1, [W|Acc], Ws).

% digit(N, D, Q): the least significant decimal digit of N is D and
% N = value(D) + 10 * Q, where N is a positive Peano integer.
digit(0, zero, 0).
digit(s(0), one, 0).
digit(s(s(0)), two, 0).
digit(s(s(s(0))), three, 0).
digit(s(s(s(s(0)))), four, 0).
digit(s(s(s(s(s(0))))), five, 0).
digit(s(s(s(s(s(s(0)))))), six, 0).
digit(s(s(s(s(s(s(s(0))))))), seven, 0).
digit(s(s(s(s(s(s(s(s(0)))))))), eight, 0).
digit(s(s(s(s(s(s(s(s(s(0))))))))), nine, 0).
digit(s(s(s(s(s(s(s(s(s(s(N)))))))))), D, s(Q)) :-
    digit(N, D, Q).

% word(W): W is an English digit word.
word(zero).
word(one).
word(two).
word(three).
word(four).
word(five).
word(six).
word(seven).
word(eight).
word(nine).

% word_value(W, V): V is the Peano value of the digit word W.
word_value(zero, 0).
word_value(one, s(0)).
word_value(two, s(s(0))).
word_value(three, s(s(s(0)))).
word_value(four, s(s(s(s(0))))).
word_value(five, s(s(s(s(s(0)))))).
word_value(six, s(s(s(s(s(s(0))))))).
word_value(seven, s(s(s(s(s(s(s(0)))))))).
word_value(eight, s(s(s(s(s(s(s(s(0))))))))).
word_value(nine, s(s(s(s(s(s(s(s(s(0)))))))))).
