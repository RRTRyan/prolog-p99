% P08: Eliminate consecutive duplicates of list elements.
compress([], []).
compress([X], [X]).
compress([X,X|Xs], Zs) :- compress([X|Xs], Zs).
compress([X,Y|Ys], [X|Zs]) :- \+ X = Y, compress([Y|Ys], Zs).

% compressed(L): no two consecutive elements of L are equal
% (specification predicate, used to state correctness).
compressed([]).
compressed([_X]).
compressed([X,Y|L]) :- \+ X = Y, compressed([Y|L]).
