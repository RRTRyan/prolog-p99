% P23: Extract a given number of randomly selected elements from a list.
% Pure ISO Prolog has no random/2, so the random numbers are an explicit
% input: Cs is a list of natural numbers (the "random stream"). The I'th
% choice C picks position (C mod Len) + 1 of the remaining list (P19 nmod/3)
% and removes it (P20 remove_at/4). Correctness is proved for every Cs.
% Load ../P04/p04.pl, ../P17/p17.pl, ../P19/p19.pl and ../P20/p20.pl first.
rnd_select(_L, 0, _Cs, []).
rnd_select([Y|Ys], s(N), [C|Cs], [X|R]) :-
    my_length([Y|Ys], Len), nmod(C, Len, K),
    remove_at(X, [Y|Ys], s(K), L1), rnd_select(L1, N, Cs, R).
