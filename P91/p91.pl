% P91: Knight's tour.
%
% Squares are pairs X/Y with Peano naturals 1..N on an NxN board.
% jump(N, X/Y, U/V): a legal knight move on the NxN board.
% knights_tour(N, Tour): Tour is a list of N*N squares visiting every
%   square of the board exactly once by legal knight jumps.
%
% @< and @=< are the LPTP nat order; on ground Peano naturals they agree
% with SWI's standard order of terms, so the program runs unchanged in SWI.
%
% Library predicates (from lib/nat/nat and lib/list/list) are repeated at
% the end of this file for standalone testing only; p91.gr omits them and
% the proofs import the library with needs_gr / needs_thm.

% ------------------------------------------------------------
% Step sizes and board membership
% ------------------------------------------------------------

one_apart(A, s(A)).
one_apart(s(A), A).

two_apart(A, s(s(A))).
two_apart(s(s(A)), A).

on_board(N, X/Y) :-
    nat(N),
    s(0) @=< X,
    X @=< N,
    s(0) @=< Y,
    Y @=< N.

knight_step(X, Y, U, V) :- one_apart(X, U), two_apart(Y, V).
knight_step(X, Y, U, V) :- two_apart(X, U), one_apart(Y, V).

jump(N, X/Y, U/V) :-
    on_board(N, X/Y),
    on_board(N, U/V),
    knight_step(X, Y, U, V).

% ------------------------------------------------------------
% Specifications used in the proof
% ------------------------------------------------------------

distinct([]).
distinct([X|Xs]) :- \+ member(X, Xs), distinct(Xs).

adjacent([U,V|T], U, V).
adjacent([X,Y|T], U, V) :- adjacent([Y|T], U, V).

jump_chain(N, [X]).
jump_chain(N, [X,Y|T]) :- jump(N, X, Y), jump_chain(N, [Y|T]).

% ------------------------------------------------------------
% Board generation: range(N) = [N, ..., 1], pairs of coordinates
% ------------------------------------------------------------

range(0, []).
range(s(K), [s(K)|L]) :- range(K, L).

row(X, [], []).
row(X, [Y|Ys], [X/Y|R]) :- row(X, Ys, R).

pairs([], Ys, []).
pairs([X|Xs], Ys, B) :-
    row(X, Ys, R),
    pairs(Xs, Ys, S),
    append(R, S, B).

board(N, B) :- range(N, Ns), pairs(Ns, Ns, B).

% ------------------------------------------------------------
% Tour search by deletion from the remaining squares
% ------------------------------------------------------------

tour_from(N, [], Prev, []).
tour_from(N, Rem, Prev, [S|T]) :-
    delete(S, Rem, Rem1),
    jump(N, Prev, S),
    tour_from(N, Rem1, S, T).

knights_tour(N, [S|T]) :-
    board(N, B),
    delete(S, B, B1),
    tour_from(N, B1, S, T).

% ------------------------------------------------------------
% Library predicates (repeated for standalone testing only)
% ------------------------------------------------------------

nat(0).
nat(s(X)) :- nat(X).

plus(0, Y, Y).
plus(s(X), Y, s(Z)) :- plus(X, Y, Z).

times(0, Y, 0).
times(s(X), Y, Z) :- times(X, Y, A), plus(Y, A, Z).

list([]).
list([X|L]) :- list(L).

member(X, [X|L]).
member(X, [Y|L]) :- member(X, L).

append([], L, L).
append([X|L1], L2, [X|L3]) :- append(L1, L2, L3).

delete(X, [X|L], L).
delete(X, [Y|L1], [Y|L2]) :- delete(X, L1, L2).
