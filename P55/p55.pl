% P55: Construct completely balanced binary trees with a given number
% of nodes. Node counts are Peano naturals; plus/3 comes from the LPTP
% nat library (tests load P19 for standalone execution).
% Node labels are x.

cbal_tree(0, nil).
cbal_tree(s(N), t(x, L, R)) :-
    plus(NL, NR, N),
    almost_equal(NL, NR),
    cbal_tree(NL, L),
    cbal_tree(NR, R).

% almost_equal(A,B): |A-B| =< 1 on Peano naturals.
almost_equal(N, N).
almost_equal(N, s(N)).
almost_equal(s(N), N).

% --- specification predicates ---

% tree_size(T,N): T is a binary tree with N nodes.
tree_size(nil, 0).
tree_size(t(_Node, L, R), s(N)) :-
    tree_size(L, NL),
    tree_size(R, NR),
    plus(NL, NR, N).

% cbal(T): T is completely balanced (labels are x).
cbal(nil).
cbal(t(x, L, R)) :-
    cbal(L),
    cbal(R),
    tree_size(L, NL),
    tree_size(R, NR),
    almost_equal(NL, NR).
