% P13: Run-length encoding of a list (direct solution).
% Runs are counted directly, without building the sublists of P09.
% Result format as in P11 (load ../P04, ../P09, ../P10, ../P11 first
% for the specification encode_modified/2).

encode_direct([], []).
encode_direct([X|Xs], [T|Zs]) :-
    count(X, Xs, Ys, N), entry(N, X, T), encode_direct(Ys, Zs).

% count(X, Xs, Ys, N): N is 1 + the number of leading X's in Xs,
% and Ys is what remains of Xs.
count(_X, [], [], s(0)).
count(X, [Y|Ys], [Y|Ys], s(0)) :- \+ X = Y.
count(X, [X|Xs], Ys, s(N)) :- count(X, Xs, Ys, N).

% entry(N, X, T): T is X for a single copy, [N,X] otherwise.
entry(s(0), X, X).
entry(s(s(N)), X, [s(s(N)),X]).
