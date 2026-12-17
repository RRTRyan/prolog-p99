% P19: Rotate a list N places to the left.
% N is an integer in the LPTP form: a Peano natural, or -s(M) for a
% negative number. Uses my_length/2 (P04) and split/4 (P17); load
% ../P04/p04.pl and ../P17/p17.pl first.
% @< and @=< are the LPTP nat order; on ground Peano numerals they agree
% with the standard order of terms, so the program also runs in SWI.

rotate([], _N, []).
rotate([X|Xs], N, R) :-
    my_length([X|Xs], Len), shift(N, Len, K), split([X|Xs], K, A, B),
    append(B, A, R).

% shift(N, Len, K): K = N mod Len, with 0 =< K < Len.
shift(N, Len, K) :- nat(N), nmod(N, Len, K).
shift(-s(M), Len, 0) :- nmod(s(M), Len, 0).
shift(-s(M), Len, K) :- nmod(s(M), Len, s(K0)), plus(K, s(K0), Len).

% nmod(N, D, K): K is the remainder of N divided by D (D >= 1).
nmod(N, D, N) :- N @< D.
nmod(N, D, K) :- D @=< N, plus(D, N1, N), nmod(N1, D, K).

% Library predicates (lib/nat/nat, lib/list/list), repeated for
% standalone testing; they are not in p19.gr.
nat(0).
nat(s(X)) :- nat(X).
plus(0, Y, Y).
plus(s(X), Y, s(Z)) :- plus(X, Y, Z).
append([], L, L).
append([X|L1], L2, [X|L3]) :- append(L1, L2, L3).
