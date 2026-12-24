% P63: Construct a complete binary tree.
% A complete binary tree with N nodes is obtained by filling the holes of
% a binary tree in level order (left to right) with N node values; all
% remaining holes are nil. This gives exactly the "left-adjusted" shape of
% the problem statement.

% Specification: binary trees.
btree(nil).
btree(t(_Node, L, R)) :- btree(L), btree(R).

% nlist(N, L): L is a list of N copies of the node label x.
nlist(0, []).
nlist(s(N), [x|L]) :- nlist(N, L).

% nils(Q): every hole in Q becomes nil.
nils([]).
nils([nil|Hs]) :- nils(Hs).

% build_q(L, Q): fill the queue of holes Q with the elements of L in
% level order; leftover holes become nil.
build_q([], Q) :- nils(Q).
build_q([X|Xs], [t(X, L, R)|Hs]) :-
    append(Hs, [L, R], Q1),
    build_q(Xs, Q1).

% complete_binary_tree(N, T): T is a complete binary tree with N nodes.
complete_binary_tree(N, T) :-
    nlist(N, L),
    build_q(L, [T]).
