% P28: Sorting a list of lists according to length of sublists.
% Both sorts are stable insertion sorts on a natural-number key.
% Uses my_length/2 from P04 (load ../P04/p04.pl first).

% a) lsort(L,S): sort by length, short lists first.
lsort([], []).
lsort([X|Xs], S) :- lsort(Xs, S0), linsert(X, S0, S).

linsert(X, [], [X]).
linsert(X, [Y|Ys], [X,Y|Ys]) :- my_length(X, N), my_length(Y, M), N @=< M.
linsert(X, [Y|Ys], [Y|Zs]) :- my_length(X, N), my_length(Y, M), M @< N, linsert(X, Ys, Zs).

% b) lfsort(L,S): sort by length frequency, lists with rare lengths first.
lfsort(L, S) :- fsort(L, L, S).

fsort(_A, [], []).
fsort(A, [X|Xs], S) :- fsort(A, Xs, S0), finsert(A, X, S0, S).

finsert(_A, X, [], [X]).
finsert(A, X, [Y|Ys], [X,Y|Ys]) :- lfreq(X, A, N), lfreq(Y, A, M), N @=< M.
finsert(A, X, [Y|Ys], [Y|Zs]) :- lfreq(X, A, N), lfreq(Y, A, M), M @< N, finsert(A, X, Ys, Zs).

% lfreq(X,A,F): F lists of A have the same length as X.
lfreq(_X, [], 0).
lfreq(X, [Y|Ys], F) :- lfreq(X, Ys, F0), my_length(X, N), my_length(Y, M), bump(N, M, F0, F).

bump(N, N, F, s(F)).
bump(N, M, F, F) :- N @< M.
bump(N, M, F, F) :- M @< N.

% Specification predicates.
lists([]).
lists([X|Xs]) :- list(X), lists(Xs).

lsorted([]).
lsorted([_X]).
lsorted([X,Y|L]) :- my_length(X, N), my_length(Y, M), N @=< M, lsorted([Y|L]).

fsorted(_A, []).
fsorted(_A, [_X]).
fsorted(A, [X,Y|L]) :- lfreq(X, A, N), lfreq(Y, A, M), N @=< M, fsorted(A, [Y|L]).

% --- LPTP library predicates, repeated for testing (not in p28.gr) ---
list([]).
list([_X|L]) :- list(L).
