% P10: Run-length encoding of a list.
% Uses pack/2 from P09 and my_length/2 from P04
% (load ../P04/p04.pl and ../P09/p09.pl first).
% Counts are Peano naturals: [[s(s(0)),a],[s(0),b]] encodes [a,a,b].

encode(L1, L2) :- pack(L1, L), transform(L, L2).

transform([], []).
transform([[X|Xs]|Ys], [[N,X]|Zs]) :- my_length([X|Xs], N), transform(Ys, Zs).

% Specification predicates (used to state correctness).
% replicate(N, X, L): L consists of N copies of X.
replicate(0, _X, []).
replicate(s(N), X, [X|L]) :- replicate(N, X, L).

% decode(R, L): L is the list encoded by the run-length code R.
decode([], []).
decode([[N,X]|R], L) :- replicate(N, X, P), decode(R, L1), append(P, L1, L).
