% P68: Preorder and inorder sequences of binary trees.
%
% Sequences are represented as lists of one-letter atoms: the atom
% 'abdecfg' of the problem statement is the list [a,b,d,e,c,f,g].
% Packing a list of letters into a single atom needs atom_concat/3 or
% name/2, which are outside the ISO-pure subset used in this project.

% Specification: binary trees (node labels are not constrained).
btree(nil).
btree(t(_Node, L, R)) :- btree(L), btree(R).

% append/3 is the LPTP list library predicate (included for standalone use).
append([], L, L).
append([X|Xs], Ys, [X|Zs]) :- append(Xs, Ys, Zs).

% preorder(T, S): S is the preorder sequence of T (node, left, right).
preorder(nil, []).
preorder(t(X, L, R), [X|S]) :-
    preorder(L, SL),
    preorder(R, SR),
    append(SL, SR, S).

% inorder(T, S): S is the inorder sequence of T (left, node, right).
inorder(nil, []).
inorder(t(X, L, R), S) :-
    inorder(L, SL),
    inorder(R, SR),
    append(SL, [X|SR], S).

% pre_in_tree(Pre, In, T): T is a tree whose preorder sequence is Pre and
% whose inorder sequence is In.  Repeated node labels admit several trees,
% as the problem's pre_in_tree(aba,baa,T) remark says.
pre_in_tree(Pre, In, T) :-
    split_pre_in(Pre, In, T, []).

% split_pre_in(Pre, In, T, Rest): T is parsed from its preorder prefix Pre
% and its inorder sequence In; Rest is the part of Pre left after T
% (Pre = preorder(T) ++ Rest).
split_pre_in(Pre, [], nil, Pre).
split_pre_in([X|Ps], In, t(X, L, R), Rest) :-
    left_inorder(In, X, LeftIn, RightIn),
    split_pre_in(Ps, LeftIn, L, Ps1),
    split_pre_in(Ps1, RightIn, R, Rest).

% left_inorder(In, X, Left, Right): In is Left ++ [X] ++ Right.
left_inorder([X|Right], X, [], Right).
left_inorder([Y|In], X, [Y|Left], Right) :-
    left_inorder(In, X, Left, Right).
