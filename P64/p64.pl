% P64: Layout a binary tree (1).
% Nodes are extended to t(W,X,Y,L,R): label W at position (X,Y), where
% X is the inorder position and Y the depth (both Peano, starting at 1).

% Specification: binary trees and positioned binary trees.
btree(nil).
btree(t(_W, L, R)) :- btree(L), btree(R).

ptree(nil).
ptree(t(_W, _X, _Y, L, R)) :- ptree(L), ptree(R).

% append/3 is the LPTP list library predicate (kept here for standalone use).
append([], L, L).
append([X|Xs], Ys, [X|Zs]) :- append(Xs, Ys, Zs).

% inorder_positions(PT, L): L is the inorder sequence of the X positions of
% the positioned tree PT.
inorder_positions(nil, []).
inorder_positions(t(_W, X, _Y, L, R), S) :-
    inorder_positions(L, SL),
    inorder_positions(R, SR),
    append(SL, [X|SR], S).

% count(X0, L, XEnd): L is [X0, s(X0), ..., s^(n-1)(X0)] and XEnd = s^n(X0):
% the list of successive positions starting at X0, and the next free one.
count(X, [], X).
count(X0, [X0|L], XEnd) :- count(s(X0), L, XEnd).

% depths(T, Y, D): D is the inorder sequence of the depths of the binary
% tree T, its root being at depth Y.
depths(nil, _Y, []).
depths(t(_W, L, R), Y, D) :-
    depths(L, s(Y), DL),
    depths(R, s(Y), DR),
    append(DL, [Y|DR], D).

% depths_pt(PT, D): D is the inorder sequence of the Y values of PT.
depths_pt(nil, []).
depths_pt(t(_W, _X, Y, L, R), D) :-
    depths_pt(L, DL),
    depths_pt(R, DR),
    append(DL, [Y|DR], D).

layout_binary_tree(T, PT) :-
    layout(T, s(0), s(0), PT, _XEnd).

% layout(T, X0, Y, PT, XEnd): PT is T laid out with inorder positions
% starting at X0 and depth Y; XEnd is the next free position.
layout(nil, X, _Y, nil, X).
layout(t(W, L, R), X0, Y, t(W, X1, Y, PL, PR), X2) :-
    layout(L, X0, s(Y), PL, X1),
    layout(R, s(X1), s(Y), PR, X2).
