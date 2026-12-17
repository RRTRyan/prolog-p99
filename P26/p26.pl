% P26: Generate the combinations of K distinct objects chosen from the
% N elements of a list (on backtracking). K is a Peano natural.
combination(0, _L, []).
combination(s(K), L, [X|Xs]) :- el(X, L, R), combination(K, R, Xs).

% el(X,L,R): X is an element of L and R is the list of elements after it.
el(X, [X|L], L).
el(X, [_Y|L], R) :- el(X, L, R).

% Specification predicate: Xs is a subsequence of Ys.
subseq([], []).
subseq([X|Xs], [X|Ys]) :- subseq(Xs, Ys).
subseq(Xs, [_Y|Ys]) :- subseq(Xs, Ys).
