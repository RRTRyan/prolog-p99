% P59: Construct height-balanced binary trees with a given height.
% Heights and node counts are Peano naturals. Node labels are x.
% Depends on P54 btree/1 and P55 almost_equal/2 (standalone tests load them).

% hbal_tree(H, T): T is a height-balanced binary tree of exact height H.
hbal_tree(0, nil).
hbal_tree(s(0), t(x, nil, nil)).
hbal_tree(s(s(H)), t(x, L, R)) :-
    hbal_tree(s(H), L),
    hbal_tree(s(H), R).
hbal_tree(s(s(H)), t(x, L, R)) :-
    hbal_tree(s(H), L),
    hbal_tree(H, R).
hbal_tree(s(s(H)), t(x, L, R)) :-
    hbal_tree(H, L),
    hbal_tree(s(H), R).

% max_nat(A, B, M): M is the maximum of Peano naturals A and B.
max_nat(0, B, B).
max_nat(s(A), 0, s(A)).
max_nat(s(A), s(B), s(M)) :-
    max_nat(A, B, M).

% tree_height(T, H): T is a binary tree of height H (nil has height 0).
tree_height(nil, 0).
tree_height(t(_Node, L, R), s(H)) :-
    tree_height(L, HL),
    tree_height(R, HR),
    max_nat(HL, HR, H).

% hbal(T): T is a height-balanced binary tree with x labels.
hbal(nil).
hbal(t(x, L, R)) :-
    hbal(L),
    hbal(R),
    tree_height(L, HL),
    tree_height(R, HR),
    almost_equal(HL, HR).
