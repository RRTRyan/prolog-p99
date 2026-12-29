% P90: Eight queens problem.
%
% A board of size N is represented by a list Qs of N Peano naturals.
% The k-th element is the row occupied by the queen in column k.
% Generating a permutation of [1,...,N] guarantees one queen per row and
% one queen per column; safe/1 rejects diagonal attacks.
%
% Library predicates are repeated at the bottom for standalone testing.
% They are omitted from p90.gr and imported from the LPTP libraries.

queens(N, Qs) :-
    upto(N, Ns),
    permutation(Ns, Qs),
    safe(Qs).

upto(0, []).
upto(s(K), [s(K)|Ns]) :-
    upto(K, Ns).

safe([]).
safe([Q|Qs]) :-
    no_attack(Qs, Q, s(0)),
    safe(Qs).

no_attack([], _Q0, _D0).
no_attack([R|Rs], Q, D) :-
    not_diag(Q, R, D),
    no_attack(Rs, Q, s(D)).

not_diag(Q, R, D) :-
    \+ diag(Q, R, D).

diag(Q, R, D) :-
    plus(Q, D, R).
diag(Q, R, D) :-
    plus(R, D, Q).

% ---------------------------------------------------------------------
% LPTP library predicates, repeated for standalone SWI testing only.
% ---------------------------------------------------------------------

nat(0).
nat(s(X)) :- nat(X).

plus(0, Y, Y).
plus(s(X), Y, s(Z)) :- plus(X, Y, Z).

list([]).
list([_|L]) :- list(L).

member(X, [X|_]).
member(X, [_|L]) :- member(X, L).

delete(X, [X|L], L).
delete(X, [Y|L], [Y|L1]) :- delete(X, L, L1).

permutation([], []).
permutation(L, [X|L1]) :- delete(X, L, L2), permutation(L2, L1).
