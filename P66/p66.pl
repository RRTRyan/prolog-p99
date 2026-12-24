% P66: Layout a binary tree (3).
% A compact layout: nodes are numbered in inorder and placed on odd columns
% (one empty column between neighbouring nodes), at a row equal to their
% depth. Node x = 2*(inorder rank) - 1.

btree(nil).
btree(t(_W, L, R)) :- btree(L), btree(R).

ptree(nil).
ptree(t(_W, _X, _Y, L, R)) :- ptree(L), ptree(R).

plus(0, Y, Y).
plus(s(X), Y, s(Z)) :- plus(X, Y, Z).

pred(s(X), X).

% append/3 is the LPTP list library predicate; it is kept here for
% standalone use and omitted from p66.gr (needs_gr of $(lib)/list/list).
append([], L, L).
append([X|Xs], L, [X|Ys]) :- append(Xs, L, Ys).

layout_binary_tree(T, PT) :- layout(T, s(0), s(0), PT, _End).

% layout(T, C, Y, PT, CEnd): C is the inorder rank of the next node, Y the
% depth, CEnd the rank after the subtree.
layout(nil, C, _Y, nil, C).
layout(t(W, L, R), C0, Y, t(W, X, Y, PL, PR), C2) :-
    layout(L, C0, s(Y), PL, C1),
    plus(C1, C1, CC),
    pred(CC, X),
    layout(R, s(C1), s(Y), PR, C2).

% --- specification predicates ---

% tree_size(T, N): T is a binary tree with N nodes.
tree_size(nil, 0).
tree_size(t(_W, L, R), s(N)) :-
    tree_size(L, NL),
    tree_size(R, NR),
    plus(NL, NR, N).

% inorder_x(PT, Xs): the columns X of the positioned tree PT, in inorder.
inorder_x(nil, []).
inorder_x(t(_W, X, _Y, L, R), Xs) :-
    inorder_x(L, XL),
    append(XL, [X|XR], Xs),
    inorder_x(R, XR).

% columns(C, N, Xs): Xs is the column sequence of N inorder-consecutive
% nodes whose first node has rank C: [2*C-1, 2*(C+1)-1, ...].
columns(_C, 0, []).
columns(C, s(N), [X|Xs]) :-
    plus(C, C, CC),
    pred(CC, X),
    columns(s(C), N, Xs).
