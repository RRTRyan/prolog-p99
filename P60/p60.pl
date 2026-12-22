% P60: Height-balanced binary trees with a given number of nodes.
% Heights and node counts are Peano naturals. Node labels are x.
% Depends on P19 plus/3 (tests), P55 tree_size/2 and almost_equal/2,
% P59 tree_height/2.

% min_nodes(H, N): N is the minimum number of nodes in a height-balanced
% binary tree of height H.
min_nodes(0, 0).
min_nodes(s(0), s(0)).
min_nodes(s(s(H)), s(M)) :-
    min_nodes(s(H), NL),
    min_nodes(H, NR),
    plus(NL, NR, M).

% height_upto(N, H): H is a Peano natural less than or equal to N.
height_upto(0, 0).
height_upto(s(_), 0).
height_upto(s(N), s(H)) :-
    height_upto(N, H).

% max_height(N, H): H is the maximum height of a height-balanced binary
% tree with N nodes.
max_height(N, H) :-
    height_upto(N, H),
    min_nodes(H, M),
    M @=< N,
    min_nodes(s(H), M1),
    s(N) @=< M1.

% hbal_tree_nodes(N, T): T is a height-balanced binary tree with N nodes.
hbal_tree_nodes(0, nil).
hbal_tree_nodes(s(N), t(x, L, R)) :-
    plus(NL, NR, N),
    hbal_tree_nodes(NL, L),
    hbal_tree_nodes(NR, R),
    tree_height(L, HL),
    tree_height(R, HR),
    almost_equal(HL, HR).
