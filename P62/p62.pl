% P62: Collect the internal nodes of a binary tree in a list.
% An internal node has at least one non-empty successor.

% Specification: binary trees.
btree(nil).
btree(t(_Node, L, R)) :- btree(L), btree(R).

% append/3 is the LPTP list library predicate (included for standalone use).
append([], L, L).
append([X|Xs], Ys, [X|Zs]) :- append(Xs, Ys, Zs).

% internals(T, S): S is the list of labels of the internal nodes of T,
% in preorder (node before its subtrees).
internals(nil, []).
internals(t(_X, nil, nil), []).
internals(t(X, t(LN, LL, LR), R), [X|S]) :-
    internals(t(LN, LL, LR), SL),
    internals(R, SR),
    append(SL, SR, S).
internals(t(X, nil, t(RN, RL, RR)), [X|SR]) :-
    internals(t(RN, RL, RR), SR).
