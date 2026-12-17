% P09: Pack consecutive duplicates of list elements into sublists.
pack([], []).
pack([X|Xs], [Z|Zs]) :- transfer(X, Xs, Ys, Z), pack(Ys, Zs).

% transfer(X, Xs, Ys, Z): Z is the run of X's that starts with X
% followed by the leading X's of Xs; Ys is what remains of Xs.
transfer(X, [], [], [X]).
transfer(X, [Y|Ys], [Y|Ys], [X]) :- \+ X = Y.
transfer(X, [X|Xs], Ys, [X|Zs]) :- transfer(X, Xs, Ys, Zs).

% Specification predicates (used to state correctness).
% concat(Ls, L): L is the concatenation of the lists in Ls.
concat([], []).
concat([L|Ls], R) :- concat(Ls, R1), append(L, R1, R).

% run(Z): Z is a non-empty list whose elements are all equal.
run([_X]).
run([X,X|L]) :- run([X|L]).

% Library append/3 (lib/list/list), included for standalone testing.
append([], L, L).
append([X|L1], L2, [X|L3]) :- append(L1, L2, L3).
