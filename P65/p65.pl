% P65: Layout a binary tree (2).
% Nodes are extended to t(W,X,Y,L,R). Y is the depth. X is chosen so that on
% every level the horizontal distance between neighbouring nodes is constant:
% for a tree of height H the root sits at 2^(H-1) and the offset is halved at
% every level.

% Specification: binary trees and positioned binary trees.
btree(nil).
btree(t(_W, L, R)) :- btree(L), btree(R).

ptree(nil).
ptree(t(_W, _X, _Y, L, R)) :- ptree(L), ptree(R).

% grid(PT, Y, D, X): PT is the positioned tree obtained from the offset D
% at row Y with the node at column X: the children of a node at X sit at
% X-D/2 and X+D/2, and the offset is halved at every level.
grid(nil, _Y, _D, _X).
grid(t(W, X, Y, L, R), Y, D, X) :-
    half(D, D2),
    minus(X, D2, XL),
    plus(X, D2, XR),
    grid(L, s(Y), D2, XL),
    grid(R, s(Y), D2, XR).

% Peano helpers (plus/3 is the LPTP nat library predicate).
plus(0, Y, Y).
plus(s(X), Y, s(Z)) :- plus(X, Y, Z).

leq(0, _).
leq(s(X), s(Y)) :- leq(X, Y).

max(X, Y, X) :- leq(Y, X).
max(X, Y, Y) :- leq(X, Y).

minus(X, Y, Z) :- plus(Y, Z, X).

height(nil, 0).
height(t(_W, L, R), s(M)) :-
    height(L, HL),
    height(R, HR),
    max(HL, HR, M).

pow2(0, s(0)).
pow2(s(N), P) :- pow2(N, P0), plus(P0, P0, P).

half(0, 0).
half(s(0), 0).
half(s(s(N)), s(H)) :- half(N, H).

layout_binary_tree(nil, nil).
layout_binary_tree(t(W, L, R), PT) :-
    height(t(W, L, R), s(H0)),
    pow2(H0, D0),
    layout2(t(W, L, R), D0, s(0), D0, PT).

% layout2(T, X, Y, D, PT): PT is T laid out with root at column X, row Y,
% and child offset D/2.
layout2(nil, _X, _Y, _D, nil).
layout2(t(W, L, R), X, Y, D, t(W, X, Y, PL, PR)) :-
    half(D, D2),
    minus(X, D2, XL),
    plus(X, D2, XR),
    layout2(L, XL, s(Y), D2, PL),
    layout2(R, XR, s(Y), D2, PR).
