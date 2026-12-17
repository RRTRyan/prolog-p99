% P07: Flatten a nested list structure.
% Pure version: no is_list/1. A term is "a list cell" if it is [] or [_|_];
% anything else is a leaf and is copied as a singleton.

my_flatten([], []).
my_flatten([X|Xs], Zs) :-
    my_flatten(X, Ys1),
    my_flatten(Xs, Ys2),
    append(Ys1, Ys2, Zs).
my_flatten(X, [X]) :- \+ nil_or_cons(X).

nil_or_cons([]).
nil_or_cons([_X|_L]).

% nested(T): T is a finite nested-list structure (used as the
% induction measure for termination and existence).
nested([]).
nested([X|Xs]) :- nested(X), nested(Xs).
nested(X) :- \+ nil_or_cons(X).

% Library append/3 (lib/list/list), included for standalone testing.
append([], L, L).
append([X|L1], L2, [X|L3]) :- append(L1, L2, L3).
