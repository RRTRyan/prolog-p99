% P71: Determine the internal path length of a multiway tree.
% Multiway trees are t(X, F) where F is a forest (a list of multiway
% trees).  The internal path length is the total sum of the path lengths
% from the root to all nodes of the tree, as a Peano natural.

% ipl(Tree, IPL): IPL is the internal path length of the multiway tree
% Tree.  The root has path length 0, its children 1, and so on.
ipl(t(_X, F), IPL) :- ipl_f(F, s(0), 0, IPL).

% ipl_f(F, D, A, IPL): IPL = A + the sum of the depths of all nodes of
% the forest F, where the roots of F are at depth D.  A is an
% accumulator for the sum computed so far.
ipl_f([], _D, A, A).
ipl_f([t(_X, F1)|F2], D, A, IPL) :-
    plus(D, A, A1),
    ipl_f(F1, s(D), A1, A2),
    ipl_f(F2, D, A2, IPL).

% istree(T): T is a multiway tree; forest(F): F is a forest of
% multiway trees.
istree(t(_X, F)) :- forest(F).
forest([]).
forest([T|Ts]) :- istree(T), forest(Ts).

% plus(X, Y, Z): Peano addition Z = X + Y.  This is the LPTP nat library
% predicate, repeated here for standalone testing.
plus(0, Y, Y).
plus(s(X), Y, s(Z)) :- plus(X, Y, Z).
